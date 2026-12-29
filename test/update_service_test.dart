import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/update_network.dart';
import 'package:inventory/services/update_service.dart';

Future<int> _closedPort() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final port = server.port;
  await server.close(force: true);
  return port;
}

class _FakeFallback implements UpdateFallback {
  Future<UpdateHttpResponse> Function(Uri uri)? textHandler;
  Future<void> Function(
    Uri uri,
    File target,
    int? totalBytes,
    void Function(int received, int? total)? onProgress,
  )?
  downloadHandler;

  final List<Uri> textRequests = [];
  final List<Uri> downloadRequests = [];

  @override
  Future<UpdateHttpResponse> fetchText(
    Uri uri, {
    Map<String, String> headers = const {},
  }) async {
    textRequests.add(uri);
    final handler = textHandler;
    if (handler == null) {
      throw StateError('No text handler for $uri');
    }
    return handler(uri);
  }

  @override
  Future<void> download(
    Uri uri,
    File target, {
    int? totalBytes,
    void Function(int received, int? total)? onProgress,
  }) async {
    downloadRequests.add(uri);
    final handler = downloadHandler;
    if (handler == null) {
      throw StateError('No download handler for $uri');
    }
    await handler(uri, target, totalBytes, onProgress);
  }
}

String _releaseJson({
  String tag = 'v1.7.6',
  String installerName = 'BonInv-1.7.6-windows-setup.exe',
  bool includeInstaller = true,
  bool includeSha = true,
  bool prerelease = false,
  String body = 'Catatan rilis',
}) {
  final assets = <Map<String, dynamic>>[];
  if (includeInstaller) {
    assets.add({
      'name': installerName,
      'browser_download_url':
          'https://example.test/releases/download/$tag/$installerName',
      'size': 1234,
    });
    if (includeSha) {
      assets.add({
        'name': '$installerName.sha256',
        'browser_download_url':
            'https://example.test/releases/download/$tag/$installerName.sha256',
      });
    }
  }
  return jsonEncode({
    'tag_name': tag,
    'body': body,
    'draft': false,
    'prerelease': prerelease,
    'assets': assets,
  });
}

void main() {
  group('normalizeVersion', () {
    test('strips leading v and suffixes', () {
      expect(UpdateService.normalizeVersion('v1.7.6'), '1.7.6');
      expect(UpdateService.normalizeVersion('1.7.6-pro'), '1.7.6');
      expect(UpdateService.normalizeVersion('  V2.0 '), '2.0');
      expect(UpdateService.normalizeVersion('abc'), '');
      expect(UpdateService.normalizeVersion(''), '');
    });
  });

  group('compareVersions', () {
    test('compares numbers, not text', () {
      expect(UpdateService.compareVersions('1.7.6', '1.7.5'), greaterThan(0));
      expect(UpdateService.compareVersions('1.7.10', '1.7.9'), greaterThan(0));
      expect(UpdateService.compareVersions('1.7.5', '1.7.6'), lessThan(0));
      expect(UpdateService.compareVersions('1.7.5', '1.7.5'), 0);
      expect(UpdateService.compareVersions('1.7', '1.7.0'), 0);
      expect(UpdateService.compareVersions('2.0', '1.9.9'), greaterThan(0));
    });
  });

  group('parseRelease', () {
    test('returns update when release is newer and has a Windows installer', () {
      final update = UpdateService.parseRelease(
        _releaseJson(),
        currentVersion: '1.7.5',
      );
      expect(update, isNotNull);
      expect(update!.version, '1.7.6');
      expect(update.installerName, 'BonInv-1.7.6-windows-setup.exe');
      expect(
        update.downloadUrl,
        'https://example.test/releases/download/v1.7.6/BonInv-1.7.6-windows-setup.exe',
      );
      expect(
        update.sha256Url,
        'https://example.test/releases/download/v1.7.6/BonInv-1.7.6-windows-setup.exe.sha256',
      );
      expect(update.notes, 'Catatan rilis');
      expect(update.sizeBytes, 1234);
    });

    test('returns null when same or older', () {
      expect(
        UpdateService.parseRelease(_releaseJson(), currentVersion: '1.7.6'),
        isNull,
      );
      expect(
        UpdateService.parseRelease(_releaseJson(), currentVersion: '1.8.0'),
        isNull,
      );
    });

    test('returns null without a Windows installer or for prerelease', () {
      expect(
        UpdateService.parseRelease(
          _releaseJson(includeInstaller: false),
          currentVersion: '1.7.5',
        ),
        isNull,
      );
      expect(
        UpdateService.parseRelease(
          _releaseJson(prerelease: true),
          currentVersion: '1.7.5',
        ),
        isNull,
      );
    });

    test('sha256 is optional', () {
      final update = UpdateService.parseRelease(
        _releaseJson(includeSha: false),
        currentVersion: '1.7.5',
      );
      expect(update, isNotNull);
      expect(update!.sha256Url, isNull);
    });
  });

  group('downloadUpdate', () {
    late HttpServer server;
    late Directory tempDir;
    final payload = List<int>.generate(64 * 1024, (i) => i % 251);
    final digest = sha256.convert(payload).toString();

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('update_service_test_');
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        if (request.uri.path == '/BonInv-1.7.6-windows-setup.exe') {
          request.response.statusCode = HttpStatus.ok;
          request.response.contentLength = payload.length;
          request.response.add(payload);
        } else if (request.uri.path ==
            '/BonInv-1.7.6-windows-setup.exe.sha256') {
          request.response.statusCode = HttpStatus.ok;
          request.response.write('$digest  BonInv-1.7.6-windows-setup.exe\n');
        } else if (request.uri.path == '/bad.sha256') {
          request.response.statusCode = HttpStatus.ok;
          request.response.write('${'0' * 64}  file.exe\n');
        } else {
          request.response.statusCode = HttpStatus.notFound;
        }
        await request.response.close();
      });
    });

    tearDown(() async {
      await server.close(force: true);
      await tempDir.delete(recursive: true);
    });

    AppUpdate update({String? shaPath}) => AppUpdate(
      version: '1.7.6',
      installerName: 'BonInv-1.7.6-windows-setup.exe',
      downloadUrl:
          'http://${server.address.address}:${server.port}/BonInv-1.7.6-windows-setup.exe',
      sha256Url: shaPath == null
          ? null
          : 'http://${server.address.address}:${server.port}/$shaPath',
    );

    test('downloads file and reports progress', () async {
      final progress = <int>[];
      final file = await UpdateService().downloadUpdate(
        update(shaPath: 'BonInv-1.7.6-windows-setup.exe.sha256'),
        targetDir: tempDir,
        onProgress: (received, _) => progress.add(received),
      );
      expect(file.path, endsWith('BonInv-1.7.6-windows-setup.exe'));
      expect(await file.readAsBytes(), payload);
      expect(progress, isNotEmpty);
      expect(progress.last, payload.length);
    });

    test('rejects a file that does not match the checksum', () async {
      await expectLater(
        UpdateService().downloadUpdate(
          update(shaPath: 'bad.sha256'),
          targetDir: tempDir,
        ),
        throwsA(isA<UpdateVerificationException>()),
      );
      final file = File('${tempDir.path}/BonInv-1.7.6-windows-setup.exe');
      expect(await file.exists(), isFalse);
    });

    test('throws when server answers 404', () async {
      await expectLater(
        UpdateService().downloadUpdate(
          AppUpdate(
            version: '1.7.6',
            installerName: 'missing.exe',
            downloadUrl:
                'http://${server.address.address}:${server.port}/missing.exe',
          ),
          targetDir: tempDir,
        ),
        throwsA(isA<HttpException>()),
      );
    });
  });

  test('checkForUpdate returns null when no release exists yet', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    });
    try {
      final service = UpdateService(
        feedUri: Uri.parse(
          'http://${server.address.address}:${server.port}/releases/latest',
        ),
      );
      final update = await service.checkForUpdate(currentVersion: '1.7.5');
      expect(update, isNull);
    } finally {
      await server.close(force: true);
    }
  });

  test('install script runs the setup silently and reopens the app', () {
    final script = UpdateService.buildInstallScript(
      installerPath: r'C:\Temp\u\BonInv-1.7.6-windows-setup.exe',
      exePath: r'C:\Users\shop\AppData\Local\Programs\BonInv\boninv.exe',
    );
    expect(script, contains('/SILENT'));
    expect(script, contains('/SUPPRESSMSGBOXES'));
    expect(script, contains('/NORESTART'));
    expect(script, contains(r'C:\Temp\u\BonInv-1.7.6-windows-setup.exe'));
    expect(
      script,
      contains(
        r'start "" "C:\Users\shop\AppData\Local\Programs\BonInv\boninv.exe"',
      ),
    );
    expect(script, contains('del "%~f0"'));
  });

  group('Windows proxy settings', () {
    test('parses an enabled global proxy and bypass list', () {
      final env = parseWindowsProxyRegistry('''
HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings\r
    ProxyEnable    REG_DWORD    0x1\r
    ProxyServer    REG_SZ    127.0.0.1:7890\r
    ProxyOverride    REG_SZ    <local>;*.local\r
''');
      expect(env['http_proxy'], '127.0.0.1:7890');
      expect(env['https_proxy'], '127.0.0.1:7890');
      expect(env['no_proxy'], contains('localhost'));
      expect(env['no_proxy'], contains('.local'));
    });

    test('parses per-scheme proxy servers', () {
      final env = parseWindowsProxyRegistry('''
    ProxyEnable    REG_DWORD    0x1
    ProxyServer    REG_SZ    http=10.0.0.5:8080;https=10.0.0.5:8443
''');
      expect(env['http_proxy'], '10.0.0.5:8080');
      expect(env['https_proxy'], '10.0.0.5:8443');
    });

    test('returns nothing when the proxy is disabled or missing', () {
      expect(
        parseWindowsProxyRegistry('''
    ProxyEnable    REG_DWORD    0x0
    ProxyServer    REG_SZ    127.0.0.1:7890
'''),
        isEmpty,
      );
      expect(
        parseWindowsProxyRegistry('''
    ProxyEnable    REG_DWORD    0x1
'''),
        isEmpty,
      );
      expect(parseWindowsProxyRegistry('not registry output'), isEmpty);
    });

    test('checkForUpdate routes through the configured proxy', () async {
      final proxy = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      var hits = 0;
      proxy.listen((request) async {
        hits++;
        request.response.headers.contentType = ContentType.json;
        request.response.write(_releaseJson(tag: 'v1.8.0'));
        await request.response.close();
      });
      try {
        final service = UpdateService(
          feedUri: Uri.parse('http://update.invalid/releases/latest'),
          proxyEnvironmentProvider: () async => {
            'http_proxy': '127.0.0.1:${proxy.port}',
            'no_proxy': '',
          },
        );
        final update = await service.checkForUpdate(currentVersion: '1.7.6');
        expect(hits, 1);
        expect(update?.version, '1.8.0');
      } finally {
        await proxy.close(force: true);
      }
    });
  });

  group('native fallback', () {
    test(
      'checkForUpdate uses the fallback when direct request fails',
      () async {
        final port = await _closedPort();
        final fallback = _FakeFallback()
          ..textHandler = (uri) async =>
              UpdateHttpResponse(200, _releaseJson(tag: 'v1.8.0'));
        final service = UpdateService(
          feedUri: Uri.parse('http://127.0.0.1:$port/releases/latest'),
          proxyEnvironmentProvider: () async => const {},
          fallback: fallback,
        );

        final update = await service.checkForUpdate(currentVersion: '1.7.6');

        expect(fallback.textRequests, hasLength(1));
        expect(update?.version, '1.8.0');
      },
    );

    test('fallback 404 means no release has been published yet', () async {
      final port = await _closedPort();
      final fallback = _FakeFallback()
        ..textHandler = (uri) async => const UpdateHttpResponse(404, '');
      final service = UpdateService(
        feedUri: Uri.parse('http://127.0.0.1:$port/releases/latest'),
        proxyEnvironmentProvider: () async => const {},
        fallback: fallback,
      );

      expect(await service.checkForUpdate(currentVersion: '1.7.6'), isNull);
    });

    test('fallback 403 is reported as a rate limit, not offline', () async {
      final port = await _closedPort();
      final fallback = _FakeFallback()
        ..textHandler = (uri) async => const UpdateHttpResponse(403, '');
      final service = UpdateService(
        feedUri: Uri.parse('http://127.0.0.1:$port/releases/latest'),
        proxyEnvironmentProvider: () async => const {},
        fallback: fallback,
      );

      await expectLater(
        service.checkForUpdate(currentVersion: '1.7.6'),
        throwsA(
          isA<UpdateCheckException>().having(
            (e) => e.kind,
            'kind',
            UpdateFailureKind.rateLimited,
          ),
        ),
      );
    });

    test(
      'direct connection failure is classified when no fallback exists',
      () async {
        final port = await _closedPort();
        final service = UpdateService(
          feedUri: Uri.parse('http://127.0.0.1:$port/releases/latest'),
          proxyEnvironmentProvider: () async => const {},
        );

        await expectLater(
          service.checkForUpdate(currentVersion: '1.7.6'),
          throwsA(
            isA<UpdateCheckException>().having(
              (e) => e.kind,
              'kind',
              UpdateFailureKind.offline,
            ),
          ),
        );
      },
    );

    test('downloadUpdate uses the fallback and checks its checksum', () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'update_fallback_test_',
      );
      final port = await _closedPort();
      final payload = List<int>.generate(8 * 1024, (i) => i % 241);
      final digest = sha256.convert(payload).toString();
      final fallback = _FakeFallback()
        ..textHandler = ((uri) async {
          return UpdateHttpResponse(200, '$digest  installer.exe\n');
        })
        ..downloadHandler = (uri, target, totalBytes, onProgress) async {
          await target.writeAsBytes(payload);
          onProgress?.call(payload.length, totalBytes);
        };
      final service = UpdateService(
        proxyEnvironmentProvider: () async => const {},
        fallback: fallback,
      );
      final update = AppUpdate(
        version: '1.8.0',
        installerName: 'BonInv-1.8.0-windows-setup.exe',
        downloadUrl: 'http://127.0.0.1:$port/BonInv-1.8.0-windows-setup.exe',
        sha256Url:
            'http://127.0.0.1:$port/BonInv-1.8.0-windows-setup.exe.sha256',
      );

      try {
        final progress = <int>[];
        final file = await service.downloadUpdate(
          update,
          targetDir: tempDir,
          onProgress: (received, _) => progress.add(received),
        );
        expect(await file.readAsBytes(), payload);
        expect(progress, contains(payload.length));
        expect(fallback.downloadRequests, hasLength(1));
        expect(fallback.textRequests, hasLength(1));
        expect(fallback.textRequests.single.path, endsWith('.sha256'));
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'fallback download HTTP error is classified with its status',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'update_fallback_error_test_',
        );
        final port = await _closedPort();
        final fallback = _FakeFallback()
          ..downloadHandler = (uri, target, totalBytes, onProgress) async {
            throw UpdateHttpStatusException(404, uri);
          };
        final service = UpdateService(
          proxyEnvironmentProvider: () async => const {},
          fallback: fallback,
        );
        final update = AppUpdate(
          version: '1.8.0',
          installerName: 'BonInv-1.8.0-windows-setup.exe',
          downloadUrl: 'http://127.0.0.1:$port/BonInv-1.8.0-windows-setup.exe',
        );

        try {
          await expectLater(
            service.downloadUpdate(update, targetDir: tempDir),
            throwsA(
              isA<UpdateCheckException>()
                  .having((e) => e.kind, 'kind', UpdateFailureKind.httpStatus)
                  .having((e) => e.statusCode, 'statusCode', 404),
            ),
          );
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );
  });

  test('parses the PowerShell HTTP status marker', () {
    expect(parsePowerShellHttpStatus('noise\nBONINV_HTTP_STATUS:404\n'), 404);
    expect(parsePowerShellHttpStatus('no marker'), isNull);
  });
}
