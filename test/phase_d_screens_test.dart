import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/screens/sales_analytics_screen.dart';
import 'package:inventory/screens/shopping_list_screen.dart';
import 'package:inventory/services/local_database_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Alur utama dua layar baru: layar terbuka, memuat data, lalu menampilkan
/// isinya tanpa error.
///
/// Database sungguhan dipakai lewat FFI. Karena isinya I/O nyata, tes ini
/// memakai `runAsync` agar pemuatan data benar-benar selesai sebelum layar
/// diperiksa.
void main() {
  sqfliteFfiInit();

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  Widget wrap(Widget child) => MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_phase_d_ui');
    await databaseFactory.setDatabasesPath(dir.path);
    final db = await LocalDatabaseService().database;
    final now = DateTime.now();
    await db.insert('pos_transactions', {
      'id': 'sale-1',
      'subtotal': 40000.0,
      'tax': 0.0,
      'discount': 0.0,
      'total': 40000.0,
      'paymentMethod': 0,
      'transactionDate': now
          .subtract(const Duration(hours: 2))
          .millisecondsSinceEpoch,
      'status': 'completed',
      'refundAmount': 0.0,
    });
    await db.insert('pos_transaction_items', {
      'transactionId': 'sale-1',
      'productId': 'p1',
      'productName': 'Kopi Susu',
      'quantity': 2,
      'unitPrice': 20000.0,
      'totalItemPrice': 40000.0,
      'unitCogs': 8000.0,
    });
  });

  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  /// Setiap langkah muat butuh I/O nyata, lalu satu frame untuk melanjutkan
  /// rantai await. Jadi ulangi: beri waktu nyata, lalu putar frame.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('analytics screen shows the products it loaded', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(const SalesAnalyticsScreen()));
    await settle(tester);

    expect(find.text('Analisis Penjualan'), findsOneWidget);
    expect(find.text('Kopi Susu'), findsWidgets);
  });

  testWidgets('shopping list screen shows its empty state', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(wrap(const ShoppingListScreen()));
    await settle(tester);

    expect(find.text('Daftar Belanja Supplier'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Belum ada bahan yang perlu dibeli.'), findsOneWidget);
  });
}
