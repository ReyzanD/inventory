import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'update_network.dart';

/// Info about a newer Windows release that the app can install.
@immutable
class AppUpdate {
  /// Release version without the leading `v`, e.g. `1.7.6`.
  final String version;

  /// File name of the Windows setup exe attached to the release.
  final String installerName;

  /// Public HTTPS link to that setup exe.
  final String downloadUrl;

  /// Optional link to a `<installerName>.sha256` file for verification.
  final String? sha256Url;

  /// Release notes (the GitHub release body).
  final String notes;

  /// Expected file size in bytes, 0 when unknown.
  final int sizeBytes;

  const AppUpdate({
    required this.version,
    required this.installerName,
    required this.downloadUrl,
    this.sha256Url,
    this.notes = '',
    this.sizeBytes = 0,
  });
}

/// The downloaded file did not match the published checksum.
class UpdateVerificationException implements Exception {
  final String message;

  const UpdateVerificationException(this.message);

  @override
  String toString() => message;
}

/// Broad reason an update check or download failed, used to show an accurate
/// message instead of always claiming the device is offline.
enum UpdateFailureKind {
  offline,
  timeout,
  tls,
  proxy,
  rateLimited,
  httpStatus,
  unknown,
}

/// An update request failed; [kind] tells the UI what to say and [detail]
/// keeps the technical description for logs and unexpected errors.
///
/// Also implements [HttpException] so callers that treated HTTP failures as
/// [HttpException] keep working.
class UpdateCheckException implements HttpException {
  final UpdateFailureKind kind;
  final int? statusCode;
  final String detail;

  const UpdateCheckException({
    required this.kind,
    this.statusCode,
    this.detail = '',
  });

  @override
  String get message => detail;

  @override
  Uri? get uri => null;

  @override
  String toString() =>
      detail.isEmpty ? 'Update request failed ($kind)' : detail;
}

/// Checks GitHub Releases for a newer BonInv build and installs it.
///
/// The app reads the newest published release of the public repository (so
/// there is no separate version file to edit). The Windows setup exe is
/// attached to the release by CI. When a newer version exists the app
/// downloads it, verifies its SHA-256 checksum (when the release has one),
/// then runs the installer silently and opens the app again.
class UpdateService {
  /// Newest published (non-draft, non-prerelease) release of the repo.
  static const String defaultFeedUrl =
      'https://api.github.com/repos/ReyzanD/inventory/releases/latest';

  /// Release asset names end with this, e.g. `BonInv-1.7.6-windows-setup.exe`.
  static const String windowsAssetSuffix = '-windows-setup.exe';

  static const Duration _connectTimeout = Duration(seconds: 15);
  static const Duration _requestTimeout = Duration(seconds: 20);
  static const Duration _bodyTimeout = Duration(seconds: 20);
  static const Duration _downloadChunkTimeout = Duration(seconds: 60);

  final Uri feedUri;
  final HttpClient Function() _clientFactory;
  final Future<Map<String, String>> Function() _proxyEnvironmentProvider;
  final UpdateFallback? _fallback;

  UpdateService({
    Uri? feedUri,
    HttpClient Function()? clientFactory,
    Future<Map<String, String>> Function()? proxyEnvironmentProvider,
    UpdateFallback? fallback,
  }) : feedUri =
           feedUri ??
           Uri.parse(
             const String.fromEnvironment(
               'BONINV_UPDATE_FEED_URL',
               defaultValue: defaultFeedUrl,
             ),
           ),
       _clientFactory = clientFactory ?? HttpClient.new,
       _proxyEnvironmentProvider =
           proxyEnvironmentProvider ?? resolveUpdateProxyEnvironment,
       _fallback =
           fallback ??
           ((!kIsWeb && Platform.isWindows)
               ? const WindowsPowerShellFallback()
               : null);

  /// Only Windows supports the in-app updater for now.
  static bool get isSupported => !kIsWeb && Platform.isWindows;

  /// Returns the newer release, or `null` when the app is already current
  /// (also when no release has been published yet).
  Future<AppUpdate?> checkForUpdate({required String currentVersion}) async {
    final response = await _fetchText(
      feedUri,
      headers: const {HttpHeaders.acceptHeader: 'application/vnd.github+json'},
    );
    if (response.statusCode == 404) {
      // No release published yet.
      return null;
    }
    if (response.statusCode != 200) {
      throw _statusException(response.statusCode, feedUri);
    }
    try {
      return parseRelease(response.body, currentVersion: currentVersion);
    } catch (e) {
      throw UpdateCheckException(
        kind: UpdateFailureKind.unknown,
        detail: 'Invalid response from update server: ${_errorDetail(e)}',
      );
    }
  }

  /// Parses the GitHub `releases/latest` JSON body. Exposed for tests.
  static AppUpdate? parseRelease(
    String responseBody, {
    required String currentVersion,
  }) {
    final decoded = jsonDecode(responseBody);
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['draft'] == true || decoded['prerelease'] == true) return null;

    final tag = decoded['tag_name'] as String? ?? '';
    final version = normalizeVersion(tag);
    if (version.isEmpty) return null;
    if (compareVersions(version, normalizeVersion(currentVersion)) <= 0) {
      return null;
    }

    final assets =
        (decoded['assets'] as List?)?.whereType<Map<String, dynamic>>() ??
        const <Map<String, dynamic>>[];

    Map<String, dynamic>? installer;
    for (final asset in assets) {
      final name = (asset['name'] as String? ?? '').toLowerCase();
      if (name.endsWith(windowsAssetSuffix)) {
        installer = asset;
        break;
      }
    }
    if (installer == null) return null;

    final downloadUrl = (installer['browser_download_url'] as String? ?? '')
        .trim();
    final installerName = (installer['name'] as String? ?? '').trim();
    if (downloadUrl.isEmpty || installerName.isEmpty) return null;

    String? sha256Url;
    for (final asset in assets) {
      if ((asset['name'] as String? ?? '') == '$installerName.sha256') {
        final url = (asset['browser_download_url'] as String? ?? '').trim();
        if (url.isNotEmpty) sha256Url = url;
        break;
      }
    }

    return AppUpdate(
      version: version,
      installerName: installerName,
      downloadUrl: downloadUrl,
      sha256Url: sha256Url,
      notes: (decoded['body'] as String? ?? '').trim(),
      sizeBytes: (installer['size'] as num?)?.toInt() ?? 0,
    );
  }

  /// Downloads the setup exe into a temp folder and checks its checksum.
  ///
  /// [onProgress] receives bytes downloaded and the total when known.
  /// Throws [UpdateVerificationException] when the file does not match the
  /// published SHA-256 checksum.
  Future<File> downloadUpdate(
    AppUpdate update, {
    Directory? targetDir,
    void Function(int received, int? total)? onProgress,
  }) async {
    final dir =
        targetDir ?? await Directory.systemTemp.createTemp('boninv_update_');
    final file = File(p.join(dir.path, update.installerName));
    if (await file.exists()) await file.delete();

    final downloadUri = Uri.parse(update.downloadUrl);
    try {
      await _downloadWithDart(downloadUri, file, update, onProgress);
    } catch (e) {
      await _deleteIfExists(file);
      if (!_isTransportError(e)) rethrow;
      final fallback = _fallback;
      if (fallback == null) throw _failure(e);
      try {
        await fallback.download(
          downloadUri,
          file,
          totalBytes: update.sizeBytes > 0 ? update.sizeBytes : null,
          onProgress: onProgress,
        );
      } catch (fallbackError) {
        await _deleteIfExists(file);
        if (fallbackError is UpdateHttpStatusException) {
          throw _statusException(fallbackError.statusCode, downloadUri);
        }
        throw _failure(e, fallbackError);
      }
    }

    final checksumUrl = update.sha256Url;
    if (checksumUrl != null && checksumUrl.isNotEmpty) {
      final expected = await _fetchSha256(checksumUrl);
      final actual = await _sha256OfFile(file);
      if (expected.isNotEmpty && actual != expected) {
        await file.delete();
        throw const UpdateVerificationException(
          'The downloaded file does not match the published checksum.',
        );
      }
    }
    return file;
  }

  /// Starts the installer and exits the app so the installer can replace the
  /// running files. The app opens again by itself after the install finishes.
  Future<void> launchInstallerAndExit(
    File installer, {
    void Function(int code)? exitApp,
  }) async {
    final exePath = Platform.resolvedExecutable;
    final script = File(p.join(installer.parent.path, 'install_update.bat'));
    await script.writeAsString(
      buildInstallScript(installerPath: installer.path, exePath: exePath),
    );
    await Process.start('cmd.exe', [
      '/c',
      'start',
      '""',
      '/min',
      script.path,
    ], mode: ProcessStartMode.detached);
    (exitApp ?? exit)(0);
  }

  /// Batch script that waits for the app to finish, runs the setup silently,
  /// then opens the app again and deletes itself. Exposed for tests.
  static String buildInstallScript({
    required String installerPath,
    required String exePath,
  }) {
    return [
      '@echo off',
      'rem Wait for BonInv to exit before the installer replaces its files.',
      'ping -n 3 127.0.0.1 >nul',
      'start "" /wait "$installerPath" /SILENT /SUPPRESSMSGBOXES /NORESTART /CLOSEAPPLICATIONS /FORCECLOSEAPPLICATIONS',
      'start "" "$exePath"',
      'del "%~f0" >nul 2>&1',
      '',
    ].join('\r\n');
  }

  /// Strips a leading `v` and any suffix after the numeric version.
  /// `v1.7.6`, `1.7.6-pro` → `1.7.6`. Returns `''` when unreadable.
  static String normalizeVersion(String raw) {
    final match = RegExp(r'^\s*[vV]?(\d+(?:\.\d+)*)').firstMatch(raw);
    return match?.group(1) ?? '';
  }

  /// Numeric version compare. `1.7.10` is newer than `1.7.9`.
  /// Returns negative, zero or positive like [String.compareTo].
  static int compareVersions(String a, String b) {
    final left = normalizeVersion(a);
    final right = normalizeVersion(b);
    final leftParts = left.isEmpty
        ? [0]
        : left.split('.').map(int.parse).toList();
    final rightParts = right.isEmpty
        ? [0]
        : right.split('.').map(int.parse).toList();
    final length = leftParts.length > rightParts.length
        ? leftParts.length
        : rightParts.length;
    for (var i = 0; i < length; i++) {
      final l = i < leftParts.length ? leftParts[i] : 0;
      final r = i < rightParts.length ? rightParts[i] : 0;
      if (l != r) return l < r ? -1 : 1;
    }
    return 0;
  }

  Future<HttpClient> _openClient() async {
    final client = _clientFactory()..connectionTimeout = _connectTimeout;
    Map<String, String> proxyEnvironment;
    try {
      proxyEnvironment = await _proxyEnvironmentProvider();
    } catch (_) {
      proxyEnvironment = const {};
    }
    client.findProxy = (uri) {
      if (_isLoopbackHost(uri.host)) return 'DIRECT';
      return HttpClient.findProxyFromEnvironment(
        uri,
        environment: proxyEnvironment,
      );
    };
    return client;
  }

  static bool _isLoopbackHost(String host) {
    if (host == 'localhost') return true;
    final address = InternetAddress.tryParse(host);
    return address != null && address.isLoopback;
  }

  Future<UpdateHttpResponse> _fetchText(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    Object? primaryError;
    try {
      final response = await _fetchTextWithDart(uri, headers: headers);
      if (response.statusCode != HttpStatus.proxyAuthenticationRequired) {
        return response;
      }
      primaryError = UpdateHttpStatusException(response.statusCode, uri);
    } catch (e) {
      if (!_isTransportError(e)) rethrow;
      primaryError = e;
    }

    final fallback = _fallback;
    if (fallback == null) throw _failure(primaryError);
    try {
      return await fallback.fetchText(uri, headers: headers);
    } catch (fallbackError) {
      throw _failure(primaryError, fallbackError);
    }
  }

  Future<UpdateHttpResponse> _fetchTextWithDart(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    final client = await _openClient();
    try {
      final request = await client.getUrl(uri).timeout(_requestTimeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'BonInv-Updater');
      headers.forEach((key, value) => request.headers.set(key, value));
      final response = await request.close().timeout(_requestTimeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_bodyTimeout);
      return UpdateHttpResponse(response.statusCode, body);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _downloadWithDart(
    Uri uri,
    File file,
    AppUpdate update,
    void Function(int received, int? total)? onProgress,
  ) async {
    final client = await _openClient();
    try {
      final request = await client.getUrl(uri).timeout(_requestTimeout);
      request.headers.set(HttpHeaders.userAgentHeader, 'BonInv-Updater');
      final response = await request.close().timeout(_requestTimeout);
      if (response.statusCode != 200) {
        throw _statusException(response.statusCode, uri);
      }

      final total = response.contentLength > 0
          ? response.contentLength
          : (update.sizeBytes > 0 ? update.sizeBytes : null);
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.timeout(_downloadChunkTimeout)) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<String> _fetchSha256(String url) async {
    final uri = Uri.parse(url);
    final response = await _fetchText(uri);
    if (response.statusCode != 200) {
      throw _statusException(response.statusCode, uri, prefix: 'Checksum file');
    }
    // Format: "<hash>  <file name>" or just the hash.
    final token = response.body.trim().split(RegExp(r'\s+')).firstOrNull ?? '';
    final hex = token.toLowerCase();
    return RegExp(r'^[0-9a-f]{64}$').hasMatch(hex) ? hex : '';
  }

  static bool _isTransportError(Object error) {
    // UpdateCheckException implements HttpException, so check it first: an
    // explicit HTTP status from the server is not a transport failure.
    if (error is UpdateCheckException) return false;
    return error is SocketException ||
        error is HandshakeException ||
        error is TlsException ||
        error is TimeoutException ||
        error is HttpException ||
        error is UpdateHttpStatusException;
  }

  UpdateCheckException _statusException(
    int statusCode,
    Uri uri, {
    String prefix = 'Server',
  }) {
    final kind = switch (statusCode) {
      HttpStatus.forbidden || 429 => UpdateFailureKind.rateLimited,
      HttpStatus.proxyAuthenticationRequired => UpdateFailureKind.proxy,
      _ => UpdateFailureKind.httpStatus,
    };
    return UpdateCheckException(
      kind: kind,
      statusCode: statusCode,
      detail: '$prefix answered $statusCode (${uri.host})',
    );
  }

  UpdateCheckException _failure(Object primary, [Object? fallbackError]) {
    var kind = _classify(primary);
    var statusCode = _statusCodeOf(primary);
    if (fallbackError != null) {
      final fallbackKind = _classify(fallbackError);
      if (kind == UpdateFailureKind.offline &&
          fallbackKind != UpdateFailureKind.offline) {
        kind = fallbackKind;
        statusCode = _statusCodeOf(fallbackError);
      }
    }
    final details = <String>[_errorDetail(primary)];
    if (fallbackError != null) {
      final fallbackDetail = _errorDetail(fallbackError);
      if (fallbackDetail.isNotEmpty && fallbackDetail != details.first) {
        details.add('native: $fallbackDetail');
      }
    }
    return UpdateCheckException(
      kind: kind,
      statusCode: statusCode,
      detail: details.join(' | '),
    );
  }

  static UpdateFailureKind _classify(Object error) {
    if (error is UpdateCheckException) return error.kind;
    if (error is UpdateHttpStatusException) {
      if (error.statusCode == HttpStatus.proxyAuthenticationRequired) {
        return UpdateFailureKind.proxy;
      }
      if (error.statusCode == HttpStatus.forbidden || error.statusCode == 429) {
        return UpdateFailureKind.rateLimited;
      }
      return UpdateFailureKind.httpStatus;
    }
    if (error is TimeoutException) return UpdateFailureKind.timeout;
    if (error is HandshakeException || error is TlsException) {
      return UpdateFailureKind.tls;
    }
    if (error is SocketException || error is HttpException) {
      return UpdateFailureKind.offline;
    }
    return UpdateFailureKind.unknown;
  }

  static int? _statusCodeOf(Object error) {
    if (error is UpdateCheckException) return error.statusCode;
    if (error is UpdateHttpStatusException) return error.statusCode;
    return null;
  }

  static String _errorDetail(Object error) {
    if (error is UpdateCheckException) return error.detail;
    if (error is UpdateHttpStatusException) {
      return 'Server answered ${error.statusCode}';
    }
    final text = error
        .toString()
        .replaceFirst(RegExp(r'^\w*Exception:?\s*'), '')
        .trim();
    return text.length > 180 ? '${text.substring(0, 180)}…' : text;
  }

  static Future<String> _sha256OfFile(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
