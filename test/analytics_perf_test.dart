import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:inventory/services/sales_analytics_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Benchmark analisis penjualan pada 20.000 transaksi.
///
/// Jalankan hanya saat mengukur:
///   RUN_PERF=1 flutter test test/analytics_perf_test.dart
void main() {
  sqfliteFfiInit();
  final enabled = Platform.environment.containsKey('RUN_PERF');

  test('analytics stays under 200 ms on 20k seeded transactions', () async {
    sqflite.databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('boninv_perf_analytics');
    await databaseFactory.setDatabasesPath(dir.path);
    final database = LocalDatabaseService();
    final posService = await database.posTransactionService;
    final db = await database.database;

    final now = DateTime.now();
    final batch = db.batch();
    for (var i = 0; i < 20000; i++) {
      final date = now.subtract(Duration(minutes: i * 7));
      final id = 'perf-$i';
      batch.insert('pos_transactions', {
        'id': id,
        'subtotal': 40000.0,
        'tax': 0.0,
        'discount': 0.0,
        'total': 40000.0,
        'paymentMethod': 0,
        'transactionDate': date.millisecondsSinceEpoch,
        'status': 'completed',
        'refundAmount': 0.0,
      });
      batch.insert('pos_transaction_items', {
        'transactionId': id,
        'productId': 'p1',
        'productName': 'Kopi Susu',
        'quantity': 2,
        'unitPrice': 20000.0,
        'totalItemPrice': 40000.0,
        'unitCogs': 8000.0,
      });
    }
    await batch.commit(noResult: true);

    final stopwatch = Stopwatch()..start();
    final data = await SalesAnalyticsService(posService).load(
      start: now.subtract(const Duration(days: 365)),
      end: now,
    );
    stopwatch.stop();

    // ignore: avoid_print
    print(
      'ANALYTICS_PERF transactions=${data.transactionCount} '
      'ms=${stopwatch.elapsedMilliseconds}',
    );
    expect(data.transactionCount, 20000);
    expect(stopwatch.elapsedMilliseconds, lessThan(200));

    await db.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }, skip: enabled ? false : 'Set RUN_PERF=1 to run the analytics benchmark.');
}
