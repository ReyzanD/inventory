import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/waste_event.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/waste_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late LocalDatabaseService database;
  late WasteService wasteService;
  late Directory dir;

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_waste');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
    wasteService = WasteService(database: database);
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  WasteEvent event({
    String id = 'waste-1',
    double quantity = 2,
    double unitCost = 12000,
    DateTime? createdAt,
  }) {
    return WasteEvent(
      id: id,
      inventoryItemId: 'item-gula',
      itemName: 'Gula Pasir',
      quantity: quantity,
      unit: 'kg',
      reason: WasteReason.expired,
      note: 'Kemasan bocor',
      unitCost: unitCost,
      createdAt: createdAt ?? DateTime(2026, 12, 10, 10),
      recordedBy: 'Sari',
    );
  }

  test('waste cost is snapshotted at the time it is recorded', () async {
    await wasteService.insert(event(unitCost: 12000));

    final rows = await wasteService.getAll();
    expect(rows, hasLength(1));
    expect(rows.single.unitCost, 12000);
    expect(rows.single.totalCost, 24000);
    expect(rows.single.note, 'Kemasan bocor');
    expect(rows.single.isApplied, isFalse);

    // Harga bahan naik: catatan lama tidak berubah.
    await wasteService.insert(event(id: 'waste-2', unitCost: 15000));
    final total = await wasteService.totalCost(
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31),
    );
    expect(total, 24000 + 30000);
  });

  test('waste outside the period is excluded from the total', () async {
    await wasteService.insert(event(id: 'a', createdAt: DateTime(2026, 11, 2)));
    await wasteService.insert(event(id: 'b', createdAt: DateTime(2026, 12, 2)));

    final total = await wasteService.totalCost(
      start: DateTime(2026, 12, 1),
      end: DateTime(2026, 12, 31, 23, 59),
    );
    expect(total, 24000);
  });

  test('importing the same waste event twice applies it once', () async {
    final incoming = event();

    Future<int> applyOnce() async {
      if (await wasteService.exists(incoming.id)) return 0;
      await wasteService.insert(incoming.withAppliedAt(DateTime.now()));
      return 1;
    }

    expect(await applyOnce(), 1);
    expect(await applyOnce(), 0);
    expect(await wasteService.exists(incoming.id), isTrue);
  });
}
