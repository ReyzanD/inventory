import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/barcode_action.dart';
import 'package:inventory/models/pos_transaction.dart';
import 'package:inventory/models/product.dart';
import 'package:inventory/services/audit_service.dart';
import 'package:inventory/services/update_service.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/widgets/audit_failure_banner.dart';
import 'package:inventory/widgets/barcode/barcode_not_found_dialog.dart';
import 'package:inventory/widgets/barcode/product_assignment_dialog.dart';
import 'package:inventory/widgets/common/pdf_export_button.dart';
import 'package:inventory/widgets/currency_widgets.dart';
import 'package:inventory/widgets/form_widgets.dart';
import 'package:inventory/widgets/loading_widgets.dart';
import 'package:inventory/widgets/pos/product_selection_dialog.dart';
import 'package:inventory/widgets/pos/transaction_import_summary_card.dart';
import 'package:inventory/widgets/pos/transaction_item_editor.dart';
import 'package:inventory/widgets/pos/transaction_receipt_dialog.dart';
import 'package:inventory/widgets/responsive_layout.dart';
import 'package:inventory/widgets/shell/global_search_dialog.dart';
import 'package:inventory/widgets/transaction_history/delete_transaction_history_dialog.dart';
import 'package:inventory/widgets/transaction_history/transaction_history_selection_bar.dart';
import 'package:inventory/widgets/update_dialog.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('id'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: InventoryTheme.theme,
  home: Scaffold(body: child),
);

class _FailingUpdateService extends UpdateService {
  final Object error;

  _FailingUpdateService(this.error);

  @override
  Future<AppUpdate?> checkForUpdate({required String currentVersion}) async {
    throw error;
  }
}

void main() {
  group('currency and number text', () {
    testWidgets('formats rupiah and plain numbers', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              RupiahText(amount: 15000),
              RupiahText(amount: 15000.5, withDecimals: true),
              NumberText(number: 1234),
            ],
          ),
        ),
      );

      expect(find.text('Rp 15.000'), findsOneWidget);
      expect(find.text('Rp 15.000,50'), findsOneWidget);
      expect(find.text('1.234'), findsOneWidget);
    });
  });

  group('form widgets', () {
    testWidgets('currency field formats and reports the typed value', (
      tester,
    ) async {
      String? changed;
      await tester.pumpWidget(
        _wrap(
          CurrencyTextFormField(
            label: 'Harga',
            onChanged: (value) => changed = value,
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), '15000');
      await tester.pump();

      expect(find.text('Rp '), findsOneWidget);
      expect(changed, isNotNull);
    });

    testWidgets('unit dropdown localizes the pieces unit', (tester) async {
      await tester.pumpWidget(
        _wrap(UnitDropdownFormField(value: 'kg', onChanged: (_) {})),
      );

      expect(find.text('Satuan'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      expect(find.text('buah'), findsOneWidget);
    });

    testWidgets('category dropdown adds a new category', (tester) async {
      String? added;
      await tester.pumpWidget(
        _wrap(
          CategoryDropdownFormField(
            value: 'Bahan Baku',
            categories: const ['Bahan Baku'],
            onChanged: (_) {},
            onAddCategory: (name) async => added = name,
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah Kategori Baru...'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Kategori Baru'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Minuman');
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();

      expect(added, 'Minuman');
    });
  });

  group('barcode dialogs', () {
    testWidgets('not-found dialog returns the chosen action', (tester) async {
      BarcodeAction? action;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                action = await BarcodeNotFoundDialog.show(context, '123456');
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Produk Tidak Ditemukan'), findsOneWidget);
      expect(find.text('Barcode: 123456'), findsOneWidget);
      await tester.tap(find.text('Buat Produk Baru'));
      await tester.pumpAndSettle();

      expect(action, BarcodeAction.createNew);
    });

    testWidgets('assignment dialog returns the selected product', (
      tester,
    ) async {
      Product? selected;
      final product = Product(
        id: 'p1',
        name: 'Kopi Susu',
        description: '',
        sellingPrice: 18000,
        components: const [],
        dateCreated: DateTime(2026, 1, 1),
        category: 'Minuman',
      );

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                selected = await ProductAssignmentDialog.show(context, [
                  product,
                ]);
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.text('Kaitkan Barcode ke Produk'), findsOneWidget);
      await tester.tap(find.text('Kopi Susu'));
      await tester.pump();
      await tester.tap(find.text('Kaitkan'));
      await tester.pumpAndSettle();

      expect(selected?.id, 'p1');
    });

    testWidgets('assignment dialog explains an empty product list', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(const ProductAssignmentDialog(products: [])),
      );
      await tester.pump();

      expect(
        find.text('Tidak ada produk tanpa barcode ditemukan'),
        findsOneWidget,
      );
    });
  });

  group('delete history confirmation', () {
    testWidgets('returns true only when confirmed', (tester) async {
      bool? result;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await showDeleteTransactionHistoryDialog(context, 3);
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      expect(find.text('Konfirmasi Hapus Riwayat'), findsOneWidget);

      await tester.tap(find.byKey(const Key('cancel-delete-history')));
      await tester.pumpAndSettle();
      expect(result, isFalse);

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete-history')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });
  });

  testWidgets('PdfExportButton calls export and disables while loading', (
    tester,
  ) async {
    var exports = 0;
    await tester.pumpWidget(
      _wrap(PdfExportButton(onExport: () async => exports++)),
    );

    expect(find.text('Ekspor PDF'), findsOneWidget);
    await tester.tap(find.text('Ekspor PDF'));
    await tester.pump();
    expect(exports, 1);

    await tester.pumpWidget(
      _wrap(PdfExportButton(onExport: () async {}, isLoading: true)),
    );
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('LoadingIndicator and ErrorBoundary show localized messages', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const LoadingIndicator()));
    expect(find.text('Memuat...'), findsOneWidget);

    await tester.pumpWidget(_wrap(const ErrorBoundary(child: Text('Isi'))));
    expect(find.text('Isi'), findsOneWidget);

    final dynamic state = tester.state(find.byType(ErrorBoundary));
    state.debugDidCatchError(Exception('rusak'), StackTrace.current);
    await tester.pump();

    expect(find.text('Terjadi kesalahan'), findsOneWidget);
    expect(find.textContaining('rusak'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pump();
    expect(find.text('Isi'), findsOneWidget);
  });

  testWidgets('AuditFailureBanner appears only after a failed audit write', (
    tester,
  ) async {
    final counter = AuditService().failedWriteCount;
    counter.value = 0;
    await tester.pumpWidget(_wrap(const AuditFailureBanner()));
    expect(find.textContaining('gagal disimpan'), findsNothing);

    counter.value = 2;
    await tester.pump();
    expect(find.text('2 entri riwayat stok gagal disimpan'), findsOneWidget);
    counter.value = 0;
  });

  testWidgets(
    'TransactionHistorySelectionBar reports selected count and actions',
    (tester) async {
      var deleted = 0;
      var cleared = 0;
      await tester.pumpWidget(
        _wrap(
          TransactionHistorySelectionBar(
            selectedCount: 2,
            onDelete: () => deleted++,
            onClear: () => cleared++,
          ),
        ),
      );

      expect(find.text('2 dipilih'), findsOneWidget);
      await tester.tap(find.byKey(const Key('transaction-bulk-delete-button')));
      expect(deleted, 1);
      await tester.tap(find.byKey(const Key('transaction-clear-selection')));
      expect(cleared, 1);
    },
  );

  testWidgets('global search filters entries and returns the selection', (
    tester,
  ) async {
    GlobalSearchEntry? selected;
    final entries = [
      const GlobalSearchEntry(
        category: 'Menu',
        title: 'Dashboard',
        subtitle: 'Ringkasan toko',
        icon: Icons.dashboard,
        destinationIndex: 0,
      ),
      const GlobalSearchEntry(
        category: 'Menu',
        title: 'Pengaturan',
        subtitle: 'Toko, peran, tampilan',
        icon: Icons.settings,
        destinationIndex: 1,
      ),
    ];

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showGlobalSearch(
              context,
              entries: entries,
              onSelected: (entry) => selected = entry,
            ),
            child: const Text('Cari'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Cari'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'pengaturan');
    await tester.pump();
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tidak-ada');
    await tester.pump();
    expect(find.text('Tidak ada hasil untuk "tidak-ada".'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'pengaturan');
    await tester.pump();
    await tester.tap(find.text('Pengaturan'));
    await tester.pumpAndSettle();
    expect(selected?.title, 'Pengaturan');
  });

  testWidgets('ResponsiveLayout picks the widget for each width', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const layout = ResponsiveLayout(
      mobile: Text('mobile'),
      tablet: Text('tablet'),
      desktop: Text('desktop'),
    );

    tester.view.physicalSize = const Size(500, 800);
    await tester.pumpWidget(_wrap(layout));
    expect(find.text('mobile'), findsOneWidget);

    tester.view.physicalSize = const Size(1000, 800);
    await tester.pumpWidget(_wrap(layout));
    expect(find.text('tablet'), findsOneWidget);

    tester.view.physicalSize = const Size(1400, 800);
    await tester.pumpWidget(_wrap(layout));
    expect(find.text('desktop'), findsOneWidget);
  });

  testWidgets('transaction import widgets edit and summarize items', (
    tester,
  ) async {
    final item = PosTransactionItem(
      productId: 'p1',
      productName: 'Kopi Susu',
      quantity: 2,
      unitPrice: 10000,
      totalItemPrice: 20000,
    );
    final transaction = PosTransaction(
      id: 't1',
      items: [item],
      subtotal: 20000,
      tax: 0,
      discount: 0,
      total: 20000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: DateTime(2026, 1, 1),
    );

    var edited = 0;
    var changed = 0;
    var removed = 0;

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            TransactionImportSummaryCard(transactions: [transaction]),
            TransactionItemEditor(
              item: item,
              itemIndex: 0,
              onEditQuantity: (_, _) => edited++,
              onSelectProduct: (_, _) => changed++,
              onRemoveItem: (_) => removed++,
            ),
          ],
        ),
      ),
    );

    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Kopi Susu'), findsOneWidget);

    await tester.tap(find.byKey(const Key('transaction-item-edit-0')));
    await tester.tap(find.byKey(const Key('transaction-item-change-0')));
    await tester.tap(find.byKey(const Key('transaction-item-remove-0')));
    expect(edited, 1);
    expect(changed, 1);
    expect(removed, 1);
  });

  testWidgets('product selection dialog returns the tapped product', (
    tester,
  ) async {
    Product? selected;
    final product = Product(
      id: 'p1',
      name: 'Kopi Susu',
      description: '',
      sellingPrice: 18000,
      components: const [],
      dateCreated: DateTime(2026, 1, 1),
      category: 'Minuman',
    );

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              selected = await showDialog<Product>(
                context: context,
                builder: (_) => ProductSelectionDialog(
                  products: [product],
                  itemName: 'Kopi Susu',
                ),
              );
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Produk'), findsOneWidget);
    await tester.tap(find.text('Kopi Susu'));
    await tester.pumpAndSettle();
    expect(selected?.id, 'p1');
  });

  testWidgets('receipt dialog shows the completed transaction', (tester) async {
    final transaction = PosTransaction(
      id: 't1',
      items: [
        PosTransactionItem(
          productId: 'p1',
          productName: 'Kopi Susu',
          quantity: 2,
          unitPrice: 10000,
          totalItemPrice: 20000,
        ),
      ],
      subtotal: 20000,
      tax: 0,
      discount: 0,
      total: 20000,
      paymentMethod: PaymentMethod.cash,
      transactionDate: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      _wrap(TransactionReceiptDialog(transaction: transaction)),
    );

    expect(find.text('Transaksi Selesai'), findsOneWidget);
    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Tutup'), findsOneWidget);
    expect(find.text('Batalkan Transaksi'), findsOneWidget);
  });

  testWidgets('update dialog shows the new version and can be postponed', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const UpdateDialog(
          update: AppUpdate(
            version: '2.0.0',
            installerName: 'boninv-2.0.0.exe',
            downloadUrl: 'https://example.com/boninv-2.0.0.exe',
            notes: 'Perbaikan bug penting',
          ),
          currentVersion: '1.0.0',
        ),
      ),
    );

    expect(find.text('Pembaruan tersedia'), findsOneWidget);
    expect(find.text('Perbaikan bug penting'), findsOneWidget);
    expect(find.text('Nanti'), findsOneWidget);
    expect(find.text('Unduh & Pasang'), findsOneWidget);
  });

  testWidgets('manual update check shows the real TLS failure reason', (
    tester,
  ) async {
    final service = _FailingUpdateService(
      const UpdateCheckException(
        kind: UpdateFailureKind.tls,
        detail: 'HandshakeException: CERTIFICATE_VERIFY_FAILED',
      ),
    );
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => runManualUpdateCheck(
                context,
                currentVersion: '1.7.6',
                service: service,
              ),
              child: const Text('Cek pembaruan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Cek pembaruan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('sertifikat/TLS'), findsOneWidget);
    expect(find.textContaining('Periksa koneksi internet'), findsNothing);
  });

  testWidgets('manual update check still reports a connection problem', (
    tester,
  ) async {
    final service = _FailingUpdateService(
      const UpdateCheckException(
        kind: UpdateFailureKind.offline,
        detail: 'SocketException: Failed host lookup',
      ),
    );
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => runManualUpdateCheck(
                context,
                currentVersion: '1.7.6',
                service: service,
              ),
              child: const Text('Cek pembaruan'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Cek pembaruan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('tidak ada koneksi internet'), findsOneWidget);
  });
}
