import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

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

  final Uri feedUri;
  final HttpClient Function() _clientFactory;

  UpdateService({Uri? feedUri, HttpClient Function()? clientFactory})
    : feedUri =
          feedUri ??
          Uri.parse(
            const String.fromEnvironment(
              'BONINV_UPDATE_FEED_URL',
              defaultValue: defaultFeedUrl,
            ),
          ),
      _clientFactory = clientFactory ?? HttpClient.new;

  /// Only Windows supports the in-app updater for now.
  static bool get isSupported => !kIsWeb && Platform.isWindows;

  /// Returns the newer release, or `null` when the app is already current
  /// (also when no release has been published yet).
  Future<AppUpdate?> checkForUpdate({required String currentVersion}) async {
    final client = _clientFactory()
      ..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client
          .getUrl(feedUri)
          .timeout(const Duration(seconds: 10));
      request.headers.set(HttpHeaders.userAgentHeader, 'BonInv-Updater');
      request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) {
        // No release published yet.
        return null;
      }
      if (response.statusCode != 200) {
        throw HttpException(
          'Server answered ${response.statusCode}',
          uri: feedUri,
        );
      }
      return parseRelease(body, currentVersion: currentVersion);
    } finally {
      client.close(force: true);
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

    final assets = (decoded['assets'] as List?)
            ?.whereType<Map<String, dynamic>>() ??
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
    final client = _clientFactory()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final dir =
          targetDir ?? await Directory.systemTemp.createTemp('boninv_update_');
      final file = File(p.join(dir.path, update.installerName));
      if (await file.exists()) await file.delete();

      final request = await client.getUrl(Uri.parse(update.downloadUrl));
      request.headers.set(HttpHeaders.userAgentHeader, 'BonInv-Updater');
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException(
          'Server answered ${response.statusCode}',
          uri: Uri.parse(update.downloadUrl),
        );
      }

      final total = response.contentLength > 0
          ? response.contentLength
          : (update.sizeBytes > 0 ? update.sizeBytes : null);
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }

      final checksumUrl = update.sha256Url;
      if (checksumUrl != null && checksumUrl.isNotEmpty) {
        final expected = await _fetchSha256(client, checksumUrl);
        final actual = await _sha256OfFile(file);
        if (expected.isNotEmpty && actual != expected) {
          await file.delete();
          throw const UpdateVerificationException(
            'The downloaded file does not match the published checksum.',
          );
        }
      }
      return file;
    } finally {
      client.close(force: true);
    }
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
    await Process.start(
      'cmd.exe',
      ['/c', 'start', '""', '/min', script.path],
      mode: ProcessStartMode.detached,
    );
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
    final leftParts = left.isEmpty ? [0] : left.split('.').map(int.parse).toList();
    final rightParts =
        right.isEmpty ? [0] : right.split('.').map(int.parse).toList();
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

  Future<String> _fetchSha256(HttpClient client, String url) async {
    final request = await client
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 10));
    request.headers.set(HttpHeaders.userAgentHeader, 'BonInv-Updater');
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw HttpException(
        'Checksum file answered ${response.statusCode}',
        uri: Uri.parse(url),
      );
    }
    final text = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 10));
    // Format: "<hash>  <file name>" or just the hash.
    final token = text.trim().split(RegExp(r'\s+')).firstOrNull ?? '';
    final hex = token.toLowerCase();
    return RegExp(r'^[0-9a-f]{64}$').hasMatch(hex) ? hex : '';
  }

  static Future<String> _sha256OfFile(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}
