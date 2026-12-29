import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Raw response returned by an [UpdateFallback] text request.
class UpdateHttpResponse {
  final int statusCode;
  final String body;

  const UpdateHttpResponse(this.statusCode, this.body);
}

/// Raised by a fallback when the server answered with an HTTP error status.
class UpdateHttpStatusException implements Exception {
  final int statusCode;
  final Uri uri;

  const UpdateHttpStatusException(this.statusCode, this.uri);

  @override
  String toString() => 'Server answered $statusCode';
}

/// Secondary network implementation used when dart:io's [HttpClient] cannot
/// reach GitHub on Windows (for example when the machine needs a system proxy
/// or a Windows root certificate that dart:io does not load by itself).
abstract class UpdateFallback {
  Future<UpdateHttpResponse> fetchText(
    Uri uri, {
    Map<String, String> headers = const {},
  });

  Future<void> download(
    Uri uri,
    File target, {
    int? totalBytes,
    void Function(int received, int? total)? onProgress,
  });
}

/// Reads the configured proxy, adding the Windows Internet Settings proxy when
/// no explicit `http_proxy`/`https_proxy` environment variable is set.
///
/// Dart's `HttpClient` ignores the Windows system proxy by default, which makes
/// the app look offline on machines where the browser works through a proxy.
Future<Map<String, String>> resolveUpdateProxyEnvironment() async {
  final environment = Map<String, String>.from(Platform.environment);
  if (_hasExplicitProxy(environment) || !Platform.isWindows) {
    return environment;
  }
  final output = await _readWindowsInternetSettings();
  if (output == null) return environment;
  final registryProxy = parseWindowsProxyRegistry(output);
  for (final entry in registryProxy.entries) {
    if (entry.key == 'no_proxy' && _hasAnyKey(environment, 'no_proxy')) {
      continue;
    }
    environment[entry.key] = entry.value;
  }
  return environment;
}

bool _hasExplicitProxy(Map<String, String> environment) {
  for (final entry in environment.entries) {
    final key = entry.key.toLowerCase();
    if ((key == 'http_proxy' || key == 'https_proxy') &&
        entry.value.trim().isNotEmpty) {
      return true;
    }
  }
  return false;
}

bool _hasAnyKey(Map<String, String> environment, String lowerKey) {
  return environment.keys.any((key) => key.toLowerCase() == lowerKey);
}

Future<String?> _readWindowsInternetSettings() async {
  try {
    final result = await Process.run('reg', [
      'query',
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings',
    ]).timeout(const Duration(seconds: 4));
    if (result.exitCode != 0) return null;
    final stdout = result.stdout;
    return stdout is String ? stdout : null;
  } catch (_) {
    return null;
  }
}

/// Parses `reg query` output for the Windows Internet Settings key into the
/// environment map understood by [HttpClient.findProxyFromEnvironment].
Map<String, String> parseWindowsProxyRegistry(String output) {
  String? valueOf(String name) {
    final pattern = RegExp(
      '^\\s*${RegExp.escape(name)}\\s+REG_\\w+\\s+(.*?)\\s*\$',
      caseSensitive: false,
    );
    for (final line in const LineSplitter().convert(output)) {
      final match = pattern.firstMatch(line);
      if (match != null) return match.group(1)?.trim();
    }
    return null;
  }

  final enable = valueOf('ProxyEnable');
  if (enable == null) return const {};
  final normalizedEnable = enable.toLowerCase().replaceFirst('0x', '');
  final enabled = int.tryParse(normalizedEnable, radix: 16);
  if (enabled != 1) return const {};

  final server = valueOf('ProxyServer');
  if (server == null || server.isEmpty) return const {};

  String? http;
  String? https;
  if (server.contains('=')) {
    for (final part in server.split(';')) {
      final index = part.indexOf('=');
      if (index <= 0) continue;
      final scheme = part.substring(0, index).trim().toLowerCase();
      final value = part.substring(index + 1).trim();
      if (value.isEmpty) continue;
      if (scheme == 'http') http = value;
      if (scheme == 'https') https = value;
    }
  } else {
    http = server.trim();
    https = server.trim();
  }
  https ??= http;
  http ??= https;

  final environment = <String, String>{};
  if (http != null && http.isNotEmpty) environment['http_proxy'] = http;
  if (https != null && https.isNotEmpty) environment['https_proxy'] = https;
  final override = valueOf('ProxyOverride');
  if (override != null && override.isNotEmpty) {
    final noProxy = _parseProxyOverride(override);
    if (noProxy.isNotEmpty) environment['no_proxy'] = noProxy;
  }
  return environment;
}

String _parseProxyOverride(String raw) {
  final entries = <String>[];
  for (final part in raw.split(';')) {
    final value = part.trim();
    if (value.isEmpty) continue;
    if (value.toLowerCase() == '<local>') {
      entries.addAll(const ['localhost', '127.0.0.1', '::1']);
      continue;
    }
    if (value.contains('<')) continue;
    if (value.startsWith('*.')) {
      entries.add(value.substring(1).toLowerCase());
      continue;
    }
    if (value.contains('*')) continue;
    entries.add(value.toLowerCase());
  }
  return entries.join(',');
}

/// Fallback using Windows PowerShell and .NET's `WebClient`, which follows the
/// Windows certificate store and system proxy (including proxy auto-config).
class WindowsPowerShellFallback implements UpdateFallback {
  const WindowsPowerShellFallback();

  static const String _textScript = r'''
$ErrorActionPreference = 'Stop'
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
$url = $env:BONINV_UPDATE_URL
$out = $env:BONINV_UPDATE_OUT
$client = New-Object System.Net.WebClient
$client.Headers.Add('User-Agent', 'BonInv-Updater')
$exitCode = 0
try {
    $bytes = $client.DownloadData($url)
    [System.IO.File]::WriteAllBytes($out, $bytes)
} catch [System.Net.WebException] {
    $response = $_.Exception.Response
    if ($null -ne $response) {
        $code = [int]$response.StatusCode
        [Console]::Out.WriteLine("BONINV_HTTP_STATUS:$code")
        $exitCode = 2
    } else {
        [Console]::Error.WriteLine($_.Exception.Message)
        $exitCode = 1
    }
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    $exitCode = 1
} finally {
    $client.Dispose()
}
exit $exitCode
''';

  static const String _downloadScript = r'''
$ErrorActionPreference = 'Stop'
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
$url = $env:BONINV_UPDATE_URL
$out = $env:BONINV_UPDATE_OUT
$client = New-Object System.Net.WebClient
$client.Headers.Add('User-Agent', 'BonInv-Updater')
$exitCode = 0
try {
    $client.DownloadFile($url, $out)
} catch [System.Net.WebException] {
    $response = $_.Exception.Response
    if ($null -ne $response) {
        $code = [int]$response.StatusCode
        [Console]::Out.WriteLine("BONINV_HTTP_STATUS:$code")
        $exitCode = 2
    } else {
        [Console]::Error.WriteLine($_.Exception.Message)
        $exitCode = 1
    }
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    $exitCode = 1
} finally {
    $client.Dispose()
}
exit $exitCode
''';

  @override
  Future<UpdateHttpResponse> fetchText(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    final dir = await Directory.systemTemp.createTemp('boninv_update_req_');
    try {
      final script = File(p.join(dir.path, 'fetch.ps1'));
      final out = File(p.join(dir.path, 'response.bin'));
      await script.writeAsString(_textScript);
      final result = await Process.run(
        'powershell.exe',
        [
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-File',
          script.path,
        ],
        environment: {
          'BONINV_UPDATE_URL': uri.toString(),
          'BONINV_UPDATE_OUT': out.path,
        },
        stdoutEncoding: const Utf8Codec(allowMalformed: true),
        stderrEncoding: const Utf8Codec(allowMalformed: true),
      ).timeout(const Duration(seconds: 30));
      final stdoutText = result.stdout.toString();
      final status = parsePowerShellHttpStatus(stdoutText);
      if (result.exitCode == 0) {
        if (!await out.exists()) {
          throw HttpException(
            'Native update request returned no data',
            uri: uri,
          );
        }
        final bytes = await out.readAsBytes();
        return UpdateHttpResponse(
          200,
          utf8.decode(bytes, allowMalformed: true),
        );
      }
      if (result.exitCode == 2 && status != null) {
        return UpdateHttpResponse(status, '');
      }
      final message = result.stderr.toString().trim();
      throw HttpException(
        message.isEmpty
            ? 'Native update request failed (exit ${result.exitCode})'
            : message,
        uri: uri,
      );
    } finally {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  @override
  Future<void> download(
    Uri uri,
    File target, {
    int? totalBytes,
    void Function(int received, int? total)? onProgress,
  }) async {
    final dir = await Directory.systemTemp.createTemp('boninv_update_req_');
    try {
      final script = File(p.join(dir.path, 'download.ps1'));
      await script.writeAsString(_downloadScript);
      if (await target.exists()) await target.delete();

      final process = await Process.start(
        'powershell.exe',
        [
          '-NoProfile',
          '-NonInteractive',
          '-ExecutionPolicy',
          'Bypass',
          '-File',
          script.path,
        ],
        environment: {
          'BONINV_UPDATE_URL': uri.toString(),
          'BONINV_UPDATE_OUT': target.path,
        },
      );
      final stdoutFuture = process.stdout
          .transform(const Utf8Decoder(allowMalformed: true))
          .join();
      final stderrFuture = process.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .join();

      var timedOut = false;
      var lastSize = -1;
      var lastGrowth = DateTime.now();
      final startedAt = DateTime.now();
      final monitor = Timer.periodic(const Duration(milliseconds: 250), (_) {
        try {
          final size = target.existsSync() ? target.lengthSync() : 0;
          if (size != lastSize) {
            lastSize = size;
            lastGrowth = DateTime.now();
            if (size > 0) onProgress?.call(size, totalBytes);
            return;
          }
          final now = DateTime.now();
          final stalled = size > 0
              ? now.difference(lastGrowth) > const Duration(seconds: 60)
              : now.difference(startedAt) > const Duration(seconds: 90);
          if (stalled) {
            timedOut = true;
            process.kill();
          }
        } catch (_) {}
      });

      int exitCode;
      try {
        exitCode = await process.exitCode.timeout(
          const Duration(minutes: 10),
          onTimeout: () {
            timedOut = true;
            process.kill();
            return -1;
          },
        );
      } finally {
        monitor.cancel();
      }
      final stdoutText = await stdoutFuture;
      final stderrText = await stderrFuture;

      if (timedOut) {
        await _deleteIfExists(target);
        throw TimeoutException(
          'Native update download timed out',
          const Duration(seconds: 60),
        );
      }
      final status = parsePowerShellHttpStatus(stdoutText);
      if (status != null) {
        await _deleteIfExists(target);
        throw UpdateHttpStatusException(status, uri);
      }
      if (exitCode != 0) {
        await _deleteIfExists(target);
        final message = stderrText.trim();
        throw HttpException(
          message.isEmpty
              ? 'Native update download failed (exit $exitCode)'
              : message,
          uri: uri,
        );
      }
      if (!await target.exists()) {
        throw HttpException(
          'Native update download produced no file',
          uri: uri,
        );
      }
    } finally {
      try {
        await dir.delete(recursive: true);
      } catch (_) {}
    }
  }

  static Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}

/// Extracts the HTTP status printed by the PowerShell helper scripts.
int? parsePowerShellHttpStatus(String output) {
  for (final line in const LineSplitter().convert(output)) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('BONINV_HTTP_STATUS:')) continue;
    final value = int.tryParse(
      trimmed.substring('BONINV_HTTP_STATUS:'.length).trim(),
    );
    if (value != null) return value;
  }
  return null;
}
