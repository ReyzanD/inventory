import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/shift_report.dart';
import 'package:inventory/screens/sales_reports_screen.dart';
import 'package:inventory/services/local_database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory dir;
  late LocalDatabaseService database;

  Future<void> pumpAsync(WidgetTester tester, {int rounds = 30}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
  }

  setUpAll(() {
    sqflite.databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('boninv_sales_reports');
    await databaseFactory.setDatabasesPath(dir.path);
    database = LocalDatabaseService();
    await database.database;
  });

  tearDown(() async {
    await (await database.database).close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<void> seed() async {
    final now = DateTime.now();
    // Pakai awal hari ini supaya transaksi tidak pernah berada di masa depan
    // saat tes dijalankan dini hari.
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final posService = await database.posTransactionService;
    await posService.insertPosTransaction(
      PosTransaction(
        id: 't-today',
        items: [
          PosTransactionItem(
            productId: 'p1',
            productName: 'Es Kopi',
            quantity: 2,
            unitPrice: 10000,
            totalItemPrice: 20000,
            unitCogs: 5000,
          ),
        ],
        subtotal: 20000,
        tax: 0,
        discount: 0,
        total: 20000,
        paymentMethod: PaymentMethod.cash,
        transactionDate: today,
      ),
    );
    await posService.insertPosTransaction(
      PosTransaction(
        id: 't-yesterday',
        items: [
          PosTransactionItem(
            productId: 'p1',
            productName: 'Es Kopi',
            quantity: 1,
            unitPrice: 15000,
            totalItemPrice: 15000,
            unitCogs: 5000,
          ),
        ],
        subtotal: 15000,
        tax: 0,
        discount: 0,
        total: 15000,
        paymentMethod: PaymentMethod.other,
        transactionDate: yesterday,
      ),
    );
    final shiftService = await database.shiftReportService;
    await shiftService.insertShiftReport(
      ShiftReport(
        id: 'shift-1',
        startedAt: today.subtract(const Duration(hours: 2)),
        closedAt: today.add(const Duration(minutes: 30)),
        cashierName: 'Rizal',
        storeName: 'Toko Tes',
        transactionCount: 1,
        totalSales: 20000,
        cashSales: 20000,
        drawerExpenses: 5000,
        openingCash: 50000,
        expectedCash: 65000,
        countedCash: 65000,
        cogs: 10000,
        grossProfit: 10000,
        paymentBreakdown: const {'cash': 20000},
      ),
    );
    // Shift kedua di hari lain; transaksi tidak cocok lewat rentang waktu,
    // jadi rincian pembayaran tersimpan yang menjadi acuan angka kas.
    await shiftService.insertShiftReport(
      ShiftReport(
        id: 'shift-2',
        startedAt: yesterday.add(const Duration(hours: 12)),
        closedAt: yesterday.add(const Duration(hours: 18)),
        cashierName: 'Dewi',
        storeName: 'Toko Tes',
        transactionCount: 2,
        totalSales: 15000,
        cashSales: 10000,
        drawerExpenses: 5000,
        openingCash: 40000,
        expectedCash: 45000,
        countedCash: 45000,
        cogs: 5000,
        grossProfit: 10000,
        paymentBreakdown: const {'cash': 10000, 'eWallet': 5000},
      ),
    );
  }

  Widget wrap() => const MaterialApp(
    locale: Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: SalesReportsScreen(),
  );

  testWidgets('shows sales summary, history, and cashier shift detail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(seed);

    await tester.pumpWidget(wrap());
    await pumpAsync(tester);

    // Tab Laporan Penjualan.
    expect(find.text('Laporan Penjualan'), findsOneWidget);
    expect(find.text('Laporan Kasir'), findsOneWidget);
    expect(find.text('Nilai Penjualan Hari Ini'), findsOneWidget);
    expect(find.text('Rp 20.000'), findsWidgets);
    expect(find.text('1 Transaksi'), findsOneWidget);
    expect(find.text('Rp 10.000'), findsWidgets);
    expect(find.text('Penjualan 7 hari sebelumnya'), findsOneWidget);
    expect(find.text('Rp 15.000'), findsWidgets);
    expect(find.text('Riwayat Transaksi'), findsOneWidget);
    expect(find.text('1 produk, 1 item'), findsOneWidget);
    expect(find.text('Tunai'), findsOneWidget);

    // Buka dialog Rekap Hari Ini.
    await tester.tap(find.byKey(const Key('report-today-recap-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Judul dialog + tombol di belakangnya.
    expect(find.text('Rekap Hari Ini'), findsWidgets);
    await tester.tap(find.text('Tutup'));
    await tester.pump(const Duration(milliseconds: 300));

    // Tab Laporan Kasir.
    await tester.tap(find.byKey(const Key('sales-reports-tab-cashier')));
    await tester.pump();
    expect(find.text('Rizal'), findsOneWidget);
    expect(find.text('Selesai'), findsNWidgets(2));
    expect(find.text('Rp 50.000'), findsOneWidget);
    expect(find.text('Rp 65.000'), findsOneWidget);

    // Buka rincian shift.
    await tester.tap(find.byKey(const Key('shift-report-card-shift-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    Finder inDialog(String text) =>
        find.descendant(of: find.byType(Dialog), matching: find.text(text));

    expect(inDialog('Waktu Buka Kasir'), findsOneWidget);
    expect(inDialog('Total Penjualan'), findsOneWidget);
    expect(inDialog('Metode Penjualan'), findsOneWidget);
    expect(inDialog('Ringkasan Kas'), findsOneWidget);
    expect(inDialog('Total Kas Awal'), findsOneWidget);
    expect(inDialog('Total Kas Akhir'), findsOneWidget);
    expect(inDialog('QTY: 2'), findsOneWidget);

    // Sembunyikan Metode Penjualan lewat tombol Tidak.
    expect(inDialog('Lain-lain'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('shift-detail-toggle-methods')),
        matching: find.text('Tidak'),
      ),
    );
    await tester.pump();
    expect(inDialog('Lain-lain'), findsNothing);

    await tester.tap(find.byKey(const Key('shift-detail-close-button')));
    await tester.pump(const Duration(milliseconds: 300));

    // Shift kedua: total tunai di Ringkasan Kas cocok dengan rincian
    // pembayaran yang tersimpan, walau transaksi tidak ada di rentang waktu.
    await tester.tap(find.byKey(const Key('shift-report-card-shift-2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    Finder inSecondDialog(String text) =>
        find.descendant(of: find.byType(Dialog), matching: find.text(text));

    expect(inSecondDialog('Ringkasan Kas'), findsOneWidget);
    expect(inSecondDialog('Total Transaksi Tunai'), findsOneWidget);
    // Dua baris Tunai: transaksi tunai di header dan metode pembayaran.
    expect(inSecondDialog('Tunai'), findsOneWidget);
    expect(inSecondDialog('Rp 10.000'), findsAtLeastNWidgets(2));
    expect(inSecondDialog('E-Wallet'), findsOneWidget);
    expect(inSecondDialog('Rp 5.000'), findsAtLeastNWidgets(1));

    await tester.tap(find.byKey(const Key('shift-detail-close-button')));
    await tester.pump(const Duration(milliseconds: 300));
  });
}
