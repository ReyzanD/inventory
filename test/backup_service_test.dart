import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/backup_service.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

ArchiveFile? _entry(Archive archive, String name) {
  for (final entry in archive) {
    if (entry.name == name) return entry;
  }
  return null;
}

/// Every real database starts with this 16-byte SQLite header.
final List<int> _sqliteHeader = <int>[...utf8.encode('SQLite format 3'), 0];

Map<String, dynamic> _manifest({
  required int schemaVersion,
  required int databaseSize,
}) => <String, dynamic>{
  'app': BackupService.appId,
  'formatVersion': BackupService.formatVersion,
  'schemaVersion': schemaVersion,
  'appVersion': '1.3.0',
  'createdAt': DateTime.now().toUtc().toIso8601String(),
  'databaseFile': BackupService.databaseEntry,
  'settingsFile': BackupService.settingsEntry,
  'databaseSize': databaseSize,
  'settingsCount': 0,
};

Uint8List _archiveBytes({
  required Map<String, dynamic> manifest,
  required List<int> databaseBytes,
}) {
  final archive = Archive()
    ..add(ArchiveFile.string(BackupService.manifestEntry, jsonEncode(manifest)))
    ..add(ArchiveFile.bytes(BackupService.databaseEntry, databaseBytes))
    ..add(
      ArchiveFile.string(
        BackupService.settingsEntry,
        jsonEncode(<String, dynamic>{'entries': <dynamic>[]}),
      ),
    );
  return ZipEncoder().encodeBytes(archive);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late Directory docsDir;
  late Directory downloadsDir;
  late File databaseFile;
  late List<int> databaseBytes;
  late BackupService service;

  setUpAll(() {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('boninv_backup_test_');
    docsDir = Directory('${tempDir.path}/app_documents');
    downloadsDir = Directory('${tempDir.path}/downloads');
    databaseFile = File('${tempDir.path}/InventoryManagement.db');
    // Database nyata supaya pemeriksaan integrity_check di stageRestore lolos.
    final db = await sqflite.openDatabase(
      databaseFile.path,
      singleInstance: false,
    );
    await db.execute('CREATE TABLE sample (id INTEGER PRIMARY KEY, name TEXT)');
    await db.insert('sample', <String, Object?>{'name': 'kopi'});
    await db.close();
    databaseBytes = await databaseFile.readAsBytes();

    SharedPreferences.setMockInitialValues(<String, Object>{
      'languageCode': 'id',
      'enableAutoBackup': false,
      'profitTarget': 500000.0,
    });

    service = BackupService(
      documentsDirectory: () async => docsDir,
      downloadsDirectory: () async => downloadsDir,
      databaseFilePath: () async => databaseFile.path,
      preferences: SharedPreferences.getInstance,
      appVersion: () async => '1.3.0',
    );
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('createBackupArchive', () {
    test('bundles the database, settings and a manifest', () async {
      final bytes = await service.createBackupArchive();
      expect(bytes, isNotEmpty);

      final archive = ZipDecoder().decodeBytes(bytes);
      final manifestEntry = _entry(archive, BackupService.manifestEntry);
      final databaseEntry = _entry(archive, BackupService.databaseEntry);
      final settingsEntry = _entry(archive, BackupService.settingsEntry);

      expect(manifestEntry, isNotNull);
      expect(databaseEntry, isNotNull);
      expect(settingsEntry, isNotNull);

      final manifest =
          jsonDecode(utf8.decode(manifestEntry!.content))
              as Map<String, dynamic>;
      expect(manifest['app'], BackupService.appId);
      expect(manifest['formatVersion'], BackupService.formatVersion);
      expect(manifest['schemaVersion'], LocalDatabaseService.databaseVersion);
      expect(manifest['appVersion'], '1.3.0');
      expect(manifest['databaseSize'], databaseBytes.length);

      expect(
        Uint8List.fromList(databaseEntry!.content),
        equals(Uint8List.fromList(databaseBytes)),
      );

      final settings =
          jsonDecode(utf8.decode(settingsEntry!.content))
              as Map<String, dynamic>;
      final entries = settings['entries'] as List<dynamic>;
      final keys = entries
          .map((entry) => (entry as Map<String, dynamic>)['key'] as String)
          .toSet();
      expect(keys, containsAll(<String>['languageCode', 'profitTarget']));
    });

    test('reports the manifest through inspectBackup', () async {
      final bytes = await service.createBackupArchive();
      final manifest = await service.inspectBackup(bytes);

      expect(manifest.formatVersion, BackupService.formatVersion);
      expect(manifest.schemaVersion, LocalDatabaseService.databaseVersion);
      expect(manifest.databaseSize, databaseBytes.length);
      expect(manifest.createdAt.isUtc, isTrue);
    });

    test('fails when the database file is missing', () async {
      await databaseFile.delete();

      expect(service.createBackupArchive, throwsA(isA<BackupException>()));
    });
  });

  group('stageRestore', () {
    test('does not touch the live database until applied', () async {
      final bytes = await service.createBackupArchive();
      await databaseFile.writeAsBytes(<int>[9, 9, 9]);

      await service.stageRestore(bytes);

      expect(await service.hasPendingRestore(), isTrue);
      expect(await databaseFile.readAsBytes(), <int>[9, 9, 9]);
    });

    test('rejects an archive from a newer schema', () async {
      final bytes = _archiveBytes(
        manifest: _manifest(
          schemaVersion: LocalDatabaseService.databaseVersion + 1,
          databaseSize: databaseBytes.length,
        ),
        databaseBytes: databaseBytes,
      );

      expect(service.stageRestore(bytes), throwsA(isA<BackupException>()));
      expect(await service.hasPendingRestore(), isFalse);
    });

    test('rejects a SQLite file that fails integrity_check', () async {
      // Header benar, tetapi isi halaman rusak.
      final corrupt = <int>[
        ..._sqliteHeader,
        ...List<int>.filled(1024, 7),
      ];
      final bytes = _archiveBytes(
        manifest: _manifest(
          schemaVersion: LocalDatabaseService.databaseVersion,
          databaseSize: corrupt.length,
        ),
        databaseBytes: corrupt,
      );

      expect(service.stageRestore(bytes), throwsA(isA<BackupException>()));
      expect(await service.hasPendingRestore(), isFalse);
    });

    test('rejects a database that is not a SQLite file', () async {
      final corrupt = <int>[1, 2, 3, 4];
      final bytes = _archiveBytes(
        manifest: _manifest(
          schemaVersion: LocalDatabaseService.databaseVersion,
          databaseSize: corrupt.length,
        ),
        databaseBytes: corrupt,
      );

      expect(service.stageRestore(bytes), throwsA(isA<BackupException>()));
      expect(await service.hasPendingRestore(), isFalse);
    });

    test('rejects data that is not a backup archive', () async {
      final bytes = Uint8List.fromList(<int>[1, 2, 3, 4, 5]);

      expect(service.stageRestore(bytes), throwsA(isA<BackupException>()));
      expect(service.inspectBackup(bytes), throwsA(isA<BackupException>()));
    });
  });

  group('applyPendingRestore', () {
    test('restores database and settings and keeps a safety copy', () async {
      final bytes = await service.createBackupArchive();

      await databaseFile.writeAsBytes(<int>[7, 7, 7]);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('languageCode', 'en');
      await prefs.remove('profitTarget');

      await service.stageRestore(bytes);
      final applied = await service.applyPendingRestore();

      expect(applied, isTrue);
      expect(await service.hasPendingRestore(), isFalse);
      expect(await databaseFile.readAsBytes(), databaseBytes);

      final restoredPrefs = await SharedPreferences.getInstance();
      expect(restoredPrefs.getString('languageCode'), 'id');
      expect(restoredPrefs.getDouble('profitTarget'), 500000.0);
      expect(restoredPrefs.getInt(BackupService.lastRestoreAtKey), isNotNull);
      expect(restoredPrefs.getInt(BackupService.lastBackupAtKey), isNotNull);

      final safetyDir = Directory('${docsDir.path}/backups/pre_restore');
      final safetyCopies = safetyDir.listSync().whereType<File>().toList();
      expect(safetyCopies, isNotEmpty);
      expect(await safetyCopies.first.readAsBytes(), <int>[7, 7, 7]);
    });

    test('returns false when no restore is staged', () async {
      expect(await service.applyPendingRestore(), isFalse);
    });
  });

  group('runAutoBackupIfDue', () {
    test('creates a backup when due and records the timestamp', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('enableAutoBackup', true);
      await prefs.setInt('autoBackupIntervalDays', 7);

      final file = await service.runAutoBackupIfDue();

      expect(file, isNotNull);
      expect(file!.existsSync(), isTrue);
      expect(await service.lastBackupAt(), isNotNull);

      final secondRun = await service.runAutoBackupIfDue();
      expect(secondRun, isNull);
    });

    test('is skipped when disabled', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('enableAutoBackup', false);

      expect(await service.runAutoBackupIfDue(), isNull);
      expect(Directory('${docsDir.path}/backups/auto').existsSync(), isFalse);
    });

    test('prunes older automatic backups', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('enableAutoBackup', true);
      await prefs.setInt('autoBackupIntervalDays', 1);
      await prefs.setInt(
        BackupService.lastBackupAtKey,
        DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
      );

      final autoDir = Directory('${docsDir.path}/backups/auto');
      await autoDir.create(recursive: true);
      for (var i = 0; i < 6; i++) {
        await File(
          '${autoDir.path}/BonInv-backup-old-$i.zip',
        ).writeAsBytes(<int>[i]);
      }

      final file = await service.runAutoBackupIfDue();

      expect(file, isNotNull);
      final backups = autoDir.listSync().whereType<File>().toList();
      expect(backups.length, lessThanOrEqualTo(BackupService.maxAutoBackups));
      expect(backups.any((f) => f.path == file!.path), isTrue);
    });
  });

  group('desktop backup files', () {
    test('saveBackupCopy writes to downloads and records the time', () async {
      final bytes = await service.createBackupArchive();

      final file = await service.saveBackupCopy(bytes);

      expect(file.path, startsWith(downloadsDir.path));
      expect(file.path, endsWith('.zip'));
      expect(await file.readAsBytes(), bytes);
      expect(await service.lastBackupAt(), isNotNull);
    });

    test('saveBackupCopy never overwrites an existing backup', () async {
      final bytes = await service.createBackupArchive();

      final first = await service.saveBackupCopy(bytes);
      final second = await service.saveBackupCopy(bytes);

      expect(second.path, isNot(first.path));
      expect(first.existsSync(), isTrue);
      expect(second.existsSync(), isTrue);
    });

    test(
      'findLocalBackupFiles lists downloads and automatic backups newest first',
      () async {
        await downloadsDir.create(recursive: true);
        final manual = File(
          '${downloadsDir.path}/BonInv-backup-20261210-101010-000.zip',
        );
        await manual.writeAsBytes(<int>[1]);
        await manual.setLastModified(DateTime(2026, 12, 10, 10));
        // Zips unrelated to backups (including the Windows installer) and
        // non-zip files are not offered.
        await File(
          '${downloadsDir.path}/WhatsApp-chat.zip',
        ).writeAsBytes(<int>[2]);
        await File(
          '${downloadsDir.path}/BonInv-1.3.0-windows-setup.zip',
        ).writeAsBytes(<int>[4]);
        await File('${downloadsDir.path}/notes.txt').writeAsString('x');

        final autoDir = Directory('${docsDir.path}/backups/auto');
        await autoDir.create(recursive: true);
        final auto = File(
          '${autoDir.path}/BonInv-backup-20261211-101010-000.zip',
        );
        await auto.writeAsBytes(<int>[3]);
        await auto.setLastModified(DateTime(2026, 12, 11, 10));

        final files = await service.findLocalBackupFiles();

        expect(files.map((file) => file.path).toList(), <String>[
          auto.path,
          manual.path,
        ]);
      },
    );
  });
}
