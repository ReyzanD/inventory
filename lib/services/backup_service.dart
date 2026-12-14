import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'local_database_service.dart';
import 'logging_service.dart';
import 'owner_pin_service.dart';

/// Thrown when a backup cannot be created or a restore file is not usable.
class BackupException implements Exception {
  final String message;

  const BackupException(this.message);

  @override
  String toString() => message;
}

/// Contents of `manifest.json` inside a BonInv backup archive.
class BackupManifest {
  final String app;
  final int formatVersion;
  final int schemaVersion;
  final String appVersion;
  final DateTime createdAt;
  final String databaseFile;
  final String settingsFile;
  final int databaseSize;
  final int settingsCount;

  const BackupManifest({
    required this.app,
    required this.formatVersion,
    required this.schemaVersion,
    required this.appVersion,
    required this.createdAt,
    required this.databaseFile,
    required this.settingsFile,
    required this.databaseSize,
    required this.settingsCount,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'app': app,
    'formatVersion': formatVersion,
    'schemaVersion': schemaVersion,
    'appVersion': appVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'databaseFile': databaseFile,
    'settingsFile': settingsFile,
    'databaseSize': databaseSize,
    'settingsCount': settingsCount,
  };

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    final createdAt =
        DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

    return BackupManifest(
      app: json['app'] as String? ?? '',
      formatVersion: (json['formatVersion'] as num?)?.toInt() ?? 0,
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 0,
      appVersion: json['appVersion'] as String? ?? '',
      createdAt: createdAt.toUtc(),
      databaseFile:
          json['databaseFile'] as String? ?? BackupService.databaseEntry,
      settingsFile:
          json['settingsFile'] as String? ?? BackupService.settingsEntry,
      databaseSize: (json['databaseSize'] as num?)?.toInt() ?? 0,
      settingsCount: (json['settingsCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Creates and applies full-device backups.
///
/// A backup is a zip file containing:
/// - `manifest.json` — format/schema/app version and sizes
/// - `InventoryManagement.db` — the complete SQLite database
/// - `settings.json` — every SharedPreferences entry (role, store name, PIN,
///   target, auto-backup preference, ...)
///
/// Restoring is staged on disk and applied during the next app start, before
/// any provider opens the database. That avoids closing SQLite connections
/// that are already in use and guarantees a clean reopen after the swap.
class BackupService {
  static const String appId = 'boninv';
  static const int formatVersion = 1;

  static const String manifestEntry = 'manifest.json';
  static const String databaseEntry = LocalDatabaseService.databaseName;
  static const String settingsEntry = 'settings.json';
  static const String readyMarker = 'ready';
  static const String pendingRestoreDirName = 'pending_restore';

  static const String lastBackupAtKey = 'lastBackupAtMillis';
  static const String lastBackupFileKey = 'lastBackupFileName';
  static const String lastRestoreAtKey = 'lastRestoreAtMillis';

  static const int maxAutoBackups = 5;

  final Future<Directory> Function() _documentsDirectory;
  final Future<Directory?> Function() _downloadsDirectory;
  final Future<String> Function() _databaseFilePath;
  final Future<SharedPreferences> Function() _preferences;
  final Future<String> Function() _appVersion;

  BackupService({
    Future<Directory> Function()? documentsDirectory,
    Future<Directory?> Function()? downloadsDirectory,
    Future<String> Function()? databaseFilePath,
    Future<SharedPreferences> Function()? preferences,
    Future<String> Function()? appVersion,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _downloadsDirectory = downloadsDirectory ?? getDownloadsDirectory,
       _databaseFilePath =
           databaseFilePath ??
           (() async => p.join(await getDatabasesPath(), databaseEntry)),
       _preferences = preferences ?? SharedPreferences.getInstance,
       _appVersion = appVersion ?? _readPackageVersion;

  static Future<String> _readPackageVersion() async {
    try {
      return (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      return 'unknown';
    }
  }

  /// Builds the zip archive for the current database and settings.
  Future<Uint8List> createBackupArchive() async {
    final database = File(await _databaseFilePath());
    if (!await database.exists()) {
      throw const BackupException('Database tidak ditemukan.');
    }

    final databaseBytes = await database.readAsBytes();
    if (databaseBytes.isEmpty) {
      throw const BackupException('Database kosong; backup dibatalkan.');
    }

    final settings = await _exportSettings();
    final manifest = BackupManifest(
      app: appId,
      formatVersion: formatVersion,
      schemaVersion: LocalDatabaseService.databaseVersion,
      appVersion: await _appVersion(),
      createdAt: DateTime.now().toUtc(),
      databaseFile: databaseEntry,
      settingsFile: settingsEntry,
      databaseSize: databaseBytes.length,
      settingsCount: settings.length,
    );

    final archive = Archive()
      ..add(ArchiveFile.string(manifestEntry, jsonEncode(manifest.toJson())))
      ..add(ArchiveFile.bytes(databaseEntry, databaseBytes))
      ..add(
        ArchiveFile.string(
          settingsEntry,
          jsonEncode(<String, dynamic>{'entries': settings}),
        ),
      );

    final bytes = ZipEncoder().encodeBytes(archive);
    LoggingService.info(
      'Backup created: ${bytes.length} bytes, '
      'schema ${manifest.schemaVersion}, app ${manifest.appVersion}',
    );
    return bytes;
  }

  /// Reads the manifest and validates that this app can restore the archive.
  Future<BackupManifest> inspectBackup(Uint8List bytes) async {
    final archive = _decodeArchive(bytes);
    final manifest = _readManifest(archive);
    _validateManifest(manifest);
    return manifest;
  }

  /// Copies the archive contents into a pending-restore folder.
  ///
  /// The live database and settings are not touched here. Call
  /// [applyPendingRestore] on the next app start to complete the process.
  Future<void> stageRestore(Uint8List bytes) async {
    final archive = _decodeArchive(bytes);
    final manifest = _readManifest(archive);
    _validateManifest(manifest);

    final databaseEntryFile = _findFile(archive, databaseEntry);
    if (databaseEntryFile == null) {
      throw const BackupException('File database tidak ada di dalam backup.');
    }
    final databaseContent = _readEntry(databaseEntryFile, 'database');
    if (databaseContent.isEmpty) {
      throw const BackupException('File database tidak ada di dalam backup.');
    }
    if (databaseContent.length != manifest.databaseSize) {
      throw const BackupException('Ukuran database di backup tidak cocok.');
    }
    if (!_hasSqliteHeader(databaseContent)) {
      throw const BackupException('Database di dalam backup rusak.');
    }
    // Header saja tidak cukup: file bisa terpotong atau halamannya rusak.
    await _verifyDatabaseIntegrity(databaseContent);

    final settingsEntryFile = _findFile(archive, settingsEntry);
    if (settingsEntryFile == null) {
      throw const BackupException('File pengaturan tidak ada di dalam backup.');
    }
    final settingsContent = _readEntry(settingsEntryFile, 'pengaturan');

    // Parse settings before writing anything, so a malformed file is rejected
    // while the current installation is still untouched.
    final settingsEntries = _decodeSettingsEntries(settingsContent);

    final pending = await _pendingRestoreDirectory();
    final temp = Directory('${pending.path}.tmp');
    try {
      await _deleteDirectory(temp);
      await temp.create(recursive: true);

      await File(
        p.join(temp.path, databaseEntry),
      ).writeAsBytes(databaseContent, flush: true);
      await File(
        p.join(temp.path, settingsEntry),
      ).writeAsBytes(settingsContent, flush: true);
      await File(
        p.join(temp.path, manifestEntry),
      ).writeAsString(jsonEncode(manifest.toJson()), flush: true);
      await File(
        p.join(temp.path, readyMarker),
      ).writeAsString(manifest.createdAt.toIso8601String(), flush: true);

      await _deleteDirectory(pending);
      await temp.rename(pending.path);

      LoggingService.info(
        'Restore staged from backup created ${manifest.createdAt.toIso8601String()} '
        '(${settingsEntries.length} settings)',
      );
    } catch (e) {
      await _deleteDirectory(temp);
      if (e is BackupException) rethrow;
      throw BackupException('Gagal menyiapkan restore: $e');
    }
  }

  Future<bool> hasPendingRestore() async {
    final pending = await _pendingRestoreDirectory();
    return File(p.join(pending.path, readyMarker)).exists();
  }

  /// Applies a staged restore. Must run before the database is opened.
  ///
  /// Returns `true` when a restore was applied, `false` when nothing was
  /// staged.
  Future<bool> applyPendingRestore() async {
    final pending = await _pendingRestoreDirectory();
    final ready = File(p.join(pending.path, readyMarker));
    if (!await ready.exists()) return false;

    final manifestFile = File(p.join(pending.path, manifestEntry));
    if (!await manifestFile.exists()) {
      await _deleteDirectory(pending);
      throw const BackupException('Manifest restore tidak ditemukan.');
    }

    final manifest = BackupManifest.fromJson(
      jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>,
    );
    _validateManifest(manifest);

    final stagedDatabase = File(p.join(pending.path, databaseEntry));
    if (!await stagedDatabase.exists()) {
      throw const BackupException('Database restore tidak ditemukan.');
    }
    final stagedHeader = await _readFileHeader(stagedDatabase);
    if (!_hasSqliteHeader(stagedHeader)) {
      throw const BackupException('Database restore rusak.');
    }

    final stagedSettings = File(p.join(pending.path, settingsEntry));
    final settingsEntries = await stagedSettings.exists()
        ? _decodeSettingsEntries(await stagedSettings.readAsBytes())
        : <Map<String, dynamic>>[];

    var settingsSnapshot = <Map<String, dynamic>>[];
    var haveSettingsSnapshot = false;
    try {
      settingsSnapshot = await _exportSettings();
      haveSettingsSnapshot = true;
    } catch (e) {
      LoggingService.warning('Could not snapshot settings before restore: $e');
    }

    final databasePath = await _databaseFilePath();
    final database = File(databasePath);
    await database.parent.create(recursive: true);

    File? safetyCopy;
    if (await database.exists()) {
      final safetyDirectory = Directory(
        p.join((await _documentsDirectory()).path, 'backups', 'pre_restore'),
      );
      await safetyDirectory.create(recursive: true);
      safetyCopy = File(
        p.join(
          safetyDirectory.path,
          'InventoryManagement-pre-restore-${_timestamp()}.db',
        ),
      );
      await database.copy(safetyCopy.path);
      LoggingService.info('Safety copy written: ${safetyCopy.path}');
    }

    try {
      await _deleteSidecars(database);
      await stagedDatabase.copy(databasePath);

      if (settingsEntries.isNotEmpty || await stagedSettings.exists()) {
        await _restoreSettings(settingsEntries);
      }

      final prefs = await _preferences();
      await prefs.setInt(
        lastRestoreAtKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      // The restored data is only as fresh as the backup it came from, so
      // report the backup date instead of "never backed up".
      await prefs.setInt(
        lastBackupAtKey,
        manifest.createdAt.millisecondsSinceEpoch,
      );

      await _deleteDirectory(pending);
      LoggingService.info('Pending restore applied from ${manifest.createdAt}');
      return true;
    } catch (e) {
      if (safetyCopy != null && await safetyCopy.exists()) {
        try {
          await _deleteSidecars(database);
          await safetyCopy.copy(databasePath);
          LoggingService.warning('Database dikembalikan ke salinan pengaman.');
        } catch (restoreError) {
          LoggingService.severe(
            'Gagal mengembalikan salinan pengaman: $restoreError',
          );
        }
      }
      if (haveSettingsSnapshot) {
        try {
          await _restoreSettings(settingsSnapshot);
          LoggingService.warning(
            'Pengaturan dikembalikan ke salinan pengaman.',
          );
        } catch (settingsError) {
          LoggingService.severe(
            'Gagal mengembalikan pengaturan: $settingsError',
          );
        }
      }
      LoggingService.severe('Gagal menerapkan restore: $e');
      throw BackupException('Gagal menerapkan restore: $e');
    }
  }

  /// Runs an automatic backup when the interval has elapsed.
  ///
  /// Returns the new file, or `null` when backups are disabled, not due yet,
  /// or a restore is waiting to be applied.
  /// Membuka salinan database di folder sementara lalu menjalankan
  /// `PRAGMA integrity_check`. Restore ditolak bila hasilnya bukan `ok`.
  Future<void> _verifyDatabaseIntegrity(Uint8List bytes) async {
    final temp = await Directory.systemTemp.createTemp('boninv_integrity');
    final file = File(p.join(temp.path, 'check.db'));
    Database? db;
    try {
      await file.writeAsBytes(bytes, flush: true);
      db = await openDatabase(
        file.path,
        readOnly: true,
        singleInstance: false,
      );
      final rows = await db.rawQuery('PRAGMA integrity_check');
      final result = rows.isEmpty
          ? ''
          : rows.first.values.first.toString().toLowerCase();
      if (result != 'ok') {
        throw BackupException('Database di dalam backup rusak: $result');
      }
    } on BackupException {
      rethrow;
    } catch (e) {
      LoggingService.warning('Integrity check gagal dijalankan: $e');
      throw const BackupException(
        'Database di dalam backup rusak dan tidak bisa dibuka.',
      );
    } finally {
      try {
        await db?.close();
      } catch (_) {}
      if (await temp.exists()) await temp.delete(recursive: true);
    }
  }

  Future<File?> runAutoBackupIfDue() async {
    final prefs = await _preferences();
    if (prefs.getBool('enableAutoBackup') != true) return null;
    if (await hasPendingRestore()) return null;

    final intervalDays = (prefs.getInt('autoBackupIntervalDays') ?? 7).clamp(
      1,
      365,
    );
    final lastBackupMillis = prefs.getInt(lastBackupAtKey);
    final now = DateTime.now();
    if (lastBackupMillis != null &&
        now.millisecondsSinceEpoch - lastBackupMillis <
            Duration(days: intervalDays).inMilliseconds) {
      return null;
    }

    final database = File(await _databaseFilePath());
    if (!await database.exists() || await database.length() == 0) return null;

    try {
      final bytes = await createBackupArchive();
      final directory = Directory(
        p.join((await _documentsDirectory()).path, 'backups', 'auto'),
      );
      await directory.create(recursive: true);

      final file = File(
        p.join(directory.path, 'BonInv-backup-${_timestamp()}.zip'),
      );
      await file.writeAsBytes(bytes, flush: true);
      // Jumlah salinan otomatis yang disimpan bisa diatur lewat preferensi.
      final keepCount = (prefs.getInt('autoBackupKeepCount') ?? maxAutoBackups)
          .clamp(1, 100);
      await _pruneAutoBackups(
        directory,
        keepPath: file.path,
        keepCount: keepCount,
      );

      await prefs.setInt(lastBackupAtKey, now.millisecondsSinceEpoch);
      await prefs.setString(lastBackupFileKey, file.path);
      LoggingService.info('Automatic backup written: ${file.path}');
      return file;
    } catch (e) {
      LoggingService.severe('Automatic backup failed: $e');
      return null;
    }
  }

  Future<DateTime?> lastBackupAt() async {
    final prefs = await _preferences();
    final millis = prefs.getInt(lastBackupAtKey);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<DateTime?> lastRestoreAt() async {
    final prefs = await _preferences();
    final millis = prefs.getInt(lastRestoreAtKey);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// Records that a manual backup just completed successfully.
  Future<void> recordBackup({String? filePath}) async {
    final prefs = await _preferences();
    await prefs.setInt(lastBackupAtKey, DateTime.now().millisecondsSinceEpoch);
    if (filePath != null) {
      await prefs.setString(lastBackupFileKey, filePath);
    }
  }

  /// Saves a copy of the backup in the user's Downloads folder, or in the
  /// documents folder when no Downloads folder exists.
  ///
  /// Used on desktop, where the portal-based save dialog is unreliable.
  Future<File> saveBackupCopy(Uint8List bytes, {Directory? directory}) async {
    final targetDirectory = directory ?? await _downloadsDirectorySafe();
    await targetDirectory.create(recursive: true);

    final base = 'BonInv-backup-${_timestamp()}';
    var file = File(p.join(targetDirectory.path, '$base.zip'));
    var suffix = 1;
    while (await file.exists()) {
      file = File(p.join(targetDirectory.path, '$base-$suffix.zip'));
      suffix++;
    }

    await file.writeAsBytes(bytes, flush: true);

    await recordBackup(filePath: file.path);
    LoggingService.info('Backup copy saved: ${file.path}');
    return file;
  }

  /// Lists backup archives a desktop user can restore from: BonInv files in
  /// Downloads plus the automatic and manual backups kept by the app.
  Future<List<File>> findLocalBackupFiles() async {
    final downloads = await _downloadsDirectorySafe();
    final documents = await _documentsDirectory();
    final directories = <Directory>[
      downloads,
      Directory(p.join(documents.path, 'backups', 'auto')),
      Directory(p.join(documents.path, 'backups', 'manual')),
    ];

    final files = <String, File>{};
    for (final directory in directories) {
      if (!await directory.exists()) continue;
      final onlyBonInv = directory.path == downloads.path;
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = p.basename(entity.path).toLowerCase();
        if (!name.endsWith('.zip')) continue;
        if (onlyBonInv && !name.contains('boninv-backup')) continue;
        files[entity.path] = entity;
      }
    }

    final result = files.values.toList();
    result.sort((a, b) {
      final aTime = _modifiedOrEpoch(a);
      final bTime = _modifiedOrEpoch(b);
      return bTime.compareTo(aTime);
    });
    return result;
  }

  DateTime _modifiedOrEpoch(File file) {
    try {
      return file.statSync().modified;
    } catch (_) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
  }

  Future<Directory> _downloadsDirectorySafe() async {
    try {
      final directory = await _downloadsDirectory();
      if (directory != null) return directory;
    } catch (e) {
      LoggingService.warning('Downloads folder unavailable: $e');
    }
    return _documentsDirectory();
  }

  Future<Directory> _pendingRestoreDirectory() async {
    final documents = await _documentsDirectory();
    return Directory(p.join(documents.path, 'backups', pendingRestoreDirName));
  }

  Uint8List _readEntry(ArchiveFile entry, String label) {
    try {
      return entry.content;
    } catch (e) {
      LoggingService.warning('Backup entry $label could not be read: $e');
      throw BackupException('File $label di dalam backup rusak.');
    }
  }

  Future<List<int>> _readFileHeader(File file) async {
    final handle = await file.open();
    try {
      return await handle.read(16);
    } finally {
      await handle.close();
    }
  }

  bool _hasSqliteHeader(List<int> bytes) {
    const magic = 'SQLite format 3';
    if (bytes.length < 16) return false;
    for (var index = 0; index < magic.length; index++) {
      if (bytes[index] != magic.codeUnitAt(index)) return false;
    }
    return bytes[15] == 0;
  }

  Archive _decodeArchive(Uint8List bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes);
    } catch (e) {
      LoggingService.warning('Backup archive could not be decoded: $e');
      throw const BackupException('File backup tidak valid atau rusak.');
    }
  }

  BackupManifest _readManifest(Archive archive) {
    final entry = _findFile(archive, manifestEntry);
    if (entry == null) {
      throw const BackupException('File backup tidak memiliki manifest.');
    }

    try {
      return BackupManifest.fromJson(
        jsonDecode(utf8.decode(entry.content)) as Map<String, dynamic>,
      );
    } catch (e) {
      throw const BackupException('Manifest backup tidak bisa dibaca.');
    }
  }

  void _validateManifest(BackupManifest manifest) {
    if (manifest.app != appId) {
      throw const BackupException('File ini bukan backup BonInv.');
    }
    if (manifest.formatVersion != formatVersion) {
      throw const BackupException(
        'Format backup tidak didukung oleh versi aplikasi ini.',
      );
    }
    if (manifest.schemaVersion <= 0) {
      throw const BackupException('Versi database di backup tidak diketahui.');
    }
    if (manifest.schemaVersion > LocalDatabaseService.databaseVersion) {
      throw const BackupException(
        'Backup dibuat oleh aplikasi yang lebih baru. Perbarui BonInv dulu.',
      );
    }
    if (manifest.createdAt.millisecondsSinceEpoch == 0) {
      throw const BackupException('Tanggal pembuatan backup tidak valid.');
    }
    if (manifest.databaseSize <= 0) {
      throw const BackupException('Backup tidak berisi database.');
    }
  }

  ArchiveFile? _findFile(Archive archive, String name) {
    for (final entry in archive) {
      if (entry.name == name) return entry;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> _exportSettings() async {
    final prefs = await _preferences();
    final entries = <Map<String, dynamic>>[];

    for (final key in prefs.getKeys().toList()..sort()) {
      final value = prefs.get(key);
      final type = _settingsType(value);
      if (type == null) {
        LoggingService.warning(
          'Skipping setting with unsupported type: $key (${value.runtimeType})',
        );
        continue;
      }
      entries.add(<String, dynamic>{'key': key, 'type': type, 'value': value});
    }

    return entries;
  }

  String? _settingsType(Object? value) {
    if (value is bool) return 'bool';
    if (value is int) return 'int';
    if (value is double) return 'double';
    if (value is String) return 'string';
    if (value is List<String>) return 'stringList';
    return null;
  }

  List<Map<String, dynamic>> _decodeSettingsEntries(Uint8List bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final entries = decoded['entries'] as List<dynamic>? ?? <dynamic>[];
      return entries
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList();
    } catch (e) {
      throw const BackupException('File pengaturan tidak bisa dibaca.');
    }
  }

  Future<void> _restoreSettings(List<Map<String, dynamic>> entries) async {
    final prefs = await _preferences();

    for (final key in prefs.getKeys().toList()) {
      await prefs.remove(key);
    }

    for (final entry in entries) {
      final key = entry['key'] as String?;
      final type = entry['type'] as String?;
      final value = entry['value'];
      if (key == null || type == null) continue;

      switch (type) {
        case 'bool':
          if (value is bool) await prefs.setBool(key, value);
        case 'int':
          if (value is int) await prefs.setInt(key, value);
        case 'double':
          if (value is num) await prefs.setDouble(key, value.toDouble());
        case 'string':
          if (value is String) {
            final stored =
                key == 'ownerPin' &&
                    value.isNotEmpty &&
                    !OwnerPinService.isHashed(value)
                ? OwnerPinService.hashPin(value)
                : value;
            await prefs.setString(key, stored);
          }
        case 'stringList':
          if (value is List) {
            await prefs.setStringList(key, value.whereType<String>().toList());
          }
      }
    }
  }

  Future<void> _deleteSidecars(File database) async {
    for (final suffix in <String>['-wal', '-shm', '-journal']) {
      final sidecar = File('${database.path}$suffix');
      if (await sidecar.exists()) await sidecar.delete();
    }
    if (await database.exists()) await database.delete();
  }

  Future<void> _pruneAutoBackups(
    Directory directory, {
    required String keepPath,
    int keepCount = maxAutoBackups,
  }) async {
    final files = directory
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.zip'))
        .where((file) => file.path != keepPath)
        .toList();

    files.sort((a, b) {
      final modified = a.statSync().modified.compareTo(b.statSync().modified);
      return modified != 0 ? modified : a.path.compareTo(b.path);
    });

    var excess = files.length + 1 - keepCount;
    for (final file in files) {
      if (excess <= 0) break;
      await file.delete();
      excess--;
    }
  }

  Future<void> _deleteDirectory(Directory directory) async {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  String _timestamp() {
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}${two(now.second)}'
        '-${now.millisecond.toString().padLeft(3, '0')}';
  }
}
