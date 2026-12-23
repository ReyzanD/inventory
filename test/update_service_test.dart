import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/update_service.dart';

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
        } else if (request.uri.path == '/BonInv-1.7.6-windows-setup.exe.sha256') {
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
      contains(r'start "" "C:\Users\shop\AppData\Local\Programs\BonInv\boninv.exe"'),
    );
    expect(script, contains('del "%~f0"'));
  });
}
