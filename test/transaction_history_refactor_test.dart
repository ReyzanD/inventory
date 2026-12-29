import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/l10n/generated/app_localizations.dart';
import 'package:inventory/models/inventory_transaction.dart';
import 'package:inventory/screens/transaction_history_screen.dart';
import 'package:inventory/themes/app_theme.dart';
import 'package:inventory/utils/transaction_history_utils.dart';
import 'package:inventory/widgets/transaction_history/delete_transaction_history_dialog.dart';
import 'package:inventory/widgets/transaction_history/transaction_history_table.dart';
import 'package:inventory/widgets/transaction_history/transaction_history_toolbar.dart';

InventoryTransaction _tx({
  required String id,
  required String item,
  required TransactionType type,
  required double quantity,
  required DateTime timestamp,
  String unit = 'kg',
  String? reason,
}) {
  return InventoryTransaction(
    id: id,
    inventoryItemId: 'inv-$id',
    itemName: item,
    type: type,
    quantity: quantity,
    unit: unit,
    reason: reason,
    timestamp: timestamp,
    userId: 'owner',
  );
}

final DateTime _timestamp = DateTime(2026, 12, 8, 21, 23, 10);

List<InventoryTransaction> _sampleTransactions() => [
  _tx(
    id: 'tx-1',
    item: 'Kopi Arabika',
    type: TransactionType.deduction,
    quantity: 0.5,
    timestamp: _timestamp,
    reason: 'Used in product: Es Kopi Susu',
  ),
  _tx(
    id: 'tx-2',
    item: 'Gula Aren',
    type: TransactionType.deduction,
    quantity: 0.1,
    timestamp: _timestamp.add(const Duration(milliseconds: 200)),
    reason: 'Used in product: Es Kopi Susu',
  ),
  _tx(
    id: 'tx-3',
    item: 'Susu Oat',
    type: TransactionType.addition,
    quantity: 5,
    timestamp: _timestamp.add(const Duration(minutes: 1)),
    unit: 'liter',
    reason: 'Pembelian supplier',
  ),
];

Widget _wrapApp(
  Widget child, {
  ThemeData? theme,
  Size surfaceSize = const Size(1280, 800),
}) {
  return MediaQuery(
    data: MediaQueryData(size: surfaceSize),
    child: MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? InventoryTheme.theme,
      home: child,
    ),
  );
}

void main() {
  group('transaction history formatting', () {
    test('formats local timestamps in Bahasa Indonesia', () {
      expect(
        formatTransactionTimestamp(DateTime(2026, 12, 8, 21, 23)),
        '8 Des 2026, 21:23',
      );
      expect(
        formatTransactionTimestamp(DateTime(2026, 1, 2, 4, 5)),
        '2 Jan 2026, 04:05',
      );
    });

    test('builds a full reference and a short monospace reference', () {
      final timestamp = DateTime.fromMillisecondsSinceEpoch(1796454086143);
      expect(
        transactionReference(timestamp, TransactionType.deduction),
        'TXN-1796454086143-deduction',
      );
      expect(shortTransactionReference(timestamp), '#TXN-...6143');
    });

    test('formats signed quantity changes for each transaction type', () {
      expect(
        formatSignedQuantity(TransactionType.deduction, 0.5, 'kg'),
        '-0.50 kg',
      );
      expect(
        formatSignedQuantity(TransactionType.addition, 12, 'kg'),
        '+12 kg',
      );
      expect(
        formatSignedQuantity(TransactionType.transfer, 2.5, 'kg'),
        '↔ 2.50 kg',
      );
      // Nilai sangat kecil tidak boleh tampil sebagai -0.00.
      expect(
        formatSignedQuantity(TransactionType.deduction, 0.004, 'kg'),
        '-0.004 kg',
      );
      expect(
        formatSignedQuantity(TransactionType.deduction, 0, 'kg'),
        '0 kg',
      );
    });
  });

  group('transaction history grouping and filtering', () {
    test('groups product usage in the same second into one audit entry', () {
      final entries = groupInventoryTransactions(_sampleTransactions());

      expect(entries, hasLength(2));
      expect(entries.first.type, TransactionType.addition);

      final usage = entries.firstWhere(
        (entry) => entry.type == TransactionType.deduction,
      );
      expect(usage.itemCount, 2);
      expect(usage.productName, 'Es Kopi Susu');
      expect(usage.primary.itemName, 'Kopi Arabika');
      expect(usage.signedQuantity, '-0.50 kg');
    });

    test('filters by item, product, transaction reference, type, and date', () {
      final txs = _sampleTransactions();

      expect(
        filterInventoryTransactions(transactions: txs, searchQuery: 'kopi'),
        hasLength(2),
      );
      expect(
        filterInventoryTransactions(
          transactions: txs,
          searchQuery: 'es kopi susu',
        ),
        hasLength(2),
      );
      expect(
        filterInventoryTransactions(
          transactions: txs,
          searchQuery: 'TXN-${_timestamp.millisecondsSinceEpoch}-deduction',
        ),
        hasLength(1),
      );
      expect(
        filterInventoryTransactions(
          transactions: txs,
          type: TransactionType.addition,
        ),
        hasLength(1),
      );
      expect(
        filterInventoryTransactions(
          transactions: txs,
          startDate: DateTime(2026, 12, 9),
          endDate: DateTime(2026, 12, 9),
        ),
        isEmpty,
      );
      expect(
        filterInventoryTransactions(
          transactions: txs,
          startDate: DateTime(2026, 12, 8),
          endDate: DateTime(2026, 12, 8),
        ),
        hasLength(3),
      );
    });
  });

  testWidgets('toolbar is a compact single row with the requested filters', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    String search = '';
    TransactionType? type;
    DateTimeRange? range;

    await tester.pumpWidget(
      _wrapApp(
        StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: TransactionHistoryToolbar(
                searchQuery: search,
                onSearchChanged: (value) => setState(() => search = value),
                selectedType: type,
                onTypeChanged: (value) => setState(() => type = value),
                dateRange: range,
                onDateRangeChanged: (value) => setState(() => range = value),
              ),
            );
          },
        ),
      ),
    );

    final toolbar = find.byKey(const Key('transaction-history-toolbar'));
    expect(toolbar, findsOneWidget);
    expect(tester.getSize(toolbar).height, 48);

    expect(
      find.text('Cari ID transaksi, nama bahan, atau produk...'),
      findsOneWidget,
    );
    expect(find.text('Semua Tipe'), findsOneWidget);
    expect(find.text('Rentang Tanggal'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('transaction-search-input')),
      'kopi',
    );
    await tester.pump();
    expect(search, 'kopi');

    await tester.tap(find.byKey(const Key('transaction-type-filter')));
    await tester.pumpAndSettle();

    expect(find.text('Penambahan Stok'), findsOneWidget);
    expect(find.text('Pengurangan / Penjualan'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);

    await tester.tap(find.text('Pengurangan / Penjualan'));
    await tester.pumpAndSettle();
    expect(type, TransactionType.deduction);
    expect(find.text('Pengurangan / Penjualan'), findsOneWidget);

    await tester.tap(find.byKey(const Key('transaction-reset-filters')));
    await tester.pumpAndSettle();
    expect(search, '');
    expect(type, isNull);
    expect(range, isNull);
  });

  testWidgets('table replaces raw ID rows with audit columns and row actions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final entries = groupInventoryTransactions(_sampleTransactions());
    final usage = entries.firstWhere(
      (entry) => entry.type == TransactionType.deduction,
    );

    bool? toggledValue;
    bool? selectAllValue;
    TransactionHistoryEntry? detailedEntry;
    TransactionHistoryEntry? copiedEntry;

    await tester.pumpWidget(
      _wrapApp(
        Scaffold(
          body: TransactionHistoryTable(
            entries: entries,
            selectedReferences: const {},
            onToggleSelection: (_, value) => toggledValue = value,
            onToggleAll: (value) => selectAllValue = value,
            onDetail: (entry) => detailedEntry = entry,
            onCopy: (entry) => copiedEntry = entry,
          ),
        ),
      ),
    );

    expect(find.text('Waktu'), findsOneWidget);
    expect(find.text('Tipe'), findsOneWidget);
    expect(find.text('Detail Item'), findsOneWidget);
    expect(find.text('ID Transaksi'), findsOneWidget);
    expect(find.text('Aksi'), findsOneWidget);

    expect(find.text('8 Des 2026, 21:23'), findsOneWidget);
    expect(find.text('Penambahan'), findsOneWidget);
    expect(find.text('Pengurangan'), findsOneWidget);
    expect(find.text('Susu Oat (+5 liter)'), findsOneWidget);
    expect(find.text('Kopi Arabika (-0.50 kg)'), findsOneWidget);
    expect(find.text('+1 item lainnya'), findsOneWidget);
    final usageRow = find.byKey(Key('transaction-row-${usage.referenceId}'));
    expect(
      find.descendant(
        of: usageRow,
        matching: find.text(shortTransactionReference(_timestamp)),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(Key('transaction-copy-${usage.referenceId}')));
    expect(copiedEntry?.referenceId, usage.referenceId);

    await tester.tap(
      find.byKey(Key('transaction-detail-${usage.referenceId}')),
    );
    expect(detailedEntry?.referenceId, usage.referenceId);

    await tester.tap(
      find.byKey(Key('transaction-select-${usage.referenceId}')),
    );
    expect(toggledValue, isTrue);

    await tester.tap(find.byKey(const Key('transaction-select-all')));
    expect(selectAllValue, isTrue);
  });

  testWidgets('delete confirmation requires an explicit destructive action', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    bool? confirmed;

    await tester.pumpWidget(
      _wrapApp(
        Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () async {
                  confirmed = await showDeleteTransactionHistoryDialog(
                    context,
                    2,
                  );
                },
                child: const Text('Buka'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi Hapus Riwayat'), findsOneWidget);
    expect(find.textContaining('2 entri riwayat'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('confirm-delete-history')));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });

  testWidgets(
    'screen selects a row, confirms bulk delete, and reloads the audit trail',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final transactions = _sampleTransactions();
      final deletedIds = <String>[];
      final usage = groupInventoryTransactions(
        transactions,
      ).firstWhere((entry) => entry.type == TransactionType.deduction);

      await tester.pumpWidget(
        _wrapApp(
          TransactionHistoryScreen(
            loadTransactions: () async => transactions
                .where((tx) => !deletedIds.contains(tx.id))
                .toList(),
            deleteTransactions: (ids) async => deletedIds.addAll(ids),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TransactionHistoryTable), findsOneWidget);
      expect(find.text('Kopi Arabika (-0.50 kg)'), findsOneWidget);

      await tester.tap(
        find.byKey(Key('transaction-select-${usage.referenceId}')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('transaction-selection-bar')),
        findsOneWidget,
      );
      expect(find.text('1 dipilih'), findsOneWidget);

      await tester.tap(find.byKey(const Key('transaction-bulk-delete-button')));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Hapus Riwayat'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-delete-history')));
      await tester.pumpAndSettle();

      expect(deletedIds, containsAll(['tx-1', 'tx-2']));
      expect(find.text('Kopi Arabika (-0.50 kg)'), findsNothing);
      expect(find.text('Riwayat dihapus'), findsOneWidget);
    },
  );
}
