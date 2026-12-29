import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/expense.dart';
import '../models/inventory_item.dart';
import '../models/pos_transaction.dart';
import '../models/product.dart';
import '../models/waste_event.dart';
import '../providers/settings_provider.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import '../services/pos_export_service.dart';
import '../models/shift_report.dart';
import '../services/store_handoff_service.dart';
import '../services/waste_service.dart';
import '../services/pending_shift_files_service.dart';
import '../utils/currency_utils.dart';
import '../utils/rupiah_input_formatter.dart';
import '../models/extensions/inventory_item_extensions.dart';
import '../utils/error_handler.dart';
import 'shift_history_screen.dart';
import '../utils/list_extensions.dart';
import '../widgets/security/owner_pin_dialog.dart';
import '../widgets/financial/revenue_payment_chart.dart'
    show paymentMethodLabel;
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

/// Layar kasir untuk memulai shift dengan modal awal, melihat ringkasan
/// pendapatan/laba shift, dan membagikan transaksinya ke pemilik.
class CashierClosingScreen extends ConsumerStatefulWidget {
  const CashierClosingScreen({super.key});

  @override
  ConsumerState<CashierClosingScreen> createState() =>
      _CashierClosingScreenState();
}

class _CashierClosingScreenState extends ConsumerState<CashierClosingScreen> {
  final StoreHandoffService _handoff = StoreHandoffService();
  final PosExportService _exportService = PosExportService();
  final TextEditingController _openingCashController = TextEditingController();
  final PendingShiftFilesService _pendingShiftFiles =
      PendingShiftFilesService();

  bool _isLoading = true;
  bool _isSharing = false;
  List<PosTransaction> _transactions = const [];

  /// Pengeluaran tunai dari kasir selama shift (mis. beli es mendadak).
  List<Expense> _drawerExpenses = const [];
  Map<String, Product> _productsById = const {};
  Map<String, InventoryItem> _inventoryById = const {};

  /// Limbah yang dicatat selama shift ini.
  List<WasteEvent> _wasteEvents = const [];

  /// File laporan shift yang sudah disimpan tetapi belum dikirim.
  List<PendingShiftFile> _unsentFiles = const [];

  DateTime _shiftStart() {
    final settings = ref.read(settingsProvider);
    if (settings.shiftStartedAtMillis > 0) {
      return DateTime.fromMillisecondsSinceEpoch(settings.shiftStartedAtMillis);
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _openingCashController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final db = LocalDatabaseService.shared;
      final service = await db.posTransactionService;
      final all = await service.getAllPosTransactions();
      final products = await db.getAllProducts();
      final inventory = await db.getAllInventoryItems();
      final expenseService = await db.expenseService;
      final expenses = await expenseService.getAllExpenses();
      final allWaste = await WasteService().getAll();
      final unsent = await _pendingShiftFiles.loadUnsent();

      final active = ref.read(settingsProvider).shiftStartedAtMillis > 0;
      final start = _shiftStart();
      final waste = active
          ? allWaste
                .where((event) => !event.createdAt.isBefore(start))
                .toList()
          : <WasteEvent>[];
      final current = active
          ? (all.where((t) => !t.transactionDate.isBefore(start)).toList()
              ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate)))
          : <PosTransaction>[];
      final drawerExpenses = active
          ? expenses
                .where(
                  (expense) =>
                      expense.paidFromDrawer &&
                      !expense.expenseDate.isBefore(start),
                )
                .toList()
          : <Expense>[];

      if (!mounted) return;
      setState(() {
        _transactions = current;
        _drawerExpenses = drawerExpenses;
        _wasteEvents = waste;
        _unsentFiles = unsent;
        _productsById = {for (final product in products) product.id: product};
        _inventoryById = inventory.toMapById();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: AppLocalizations.of(context)!.shiftLoadFailed,
      );
    }
  }

  /// Penjualan bersih shift ini: void tidak dihitung dan refund mengurangi
  /// total.
  double get _total => _transactions.fold(
    0.0,
    (sum, transaction) => sum + transaction.netTotal,
  );

  int get _itemCount => _transactions.fold(
    0,
    (sum, transaction) =>
        sum +
        transaction.effectiveItems.fold(0, (s, item) => s + item.quantity),
  );

  /// Penjualan tunai bersih saja, untuk memperkirakan uang fisik di kasir.
  /// Refund tunai mengurangi uang di laci.
  double get _cashSales => _transactions
      .where((t) => t.paymentMethod == PaymentMethod.cash)
      .fold(0.0, (sum, t) => sum + t.netTotal);

  /// Total penjualan shift ini dikelompokkan per metode pembayaran (bersih).
  Map<String, double> get _paymentBreakdown {
    final totals = <String, double>{};
    for (final transaction in _transactions) {
      if (transaction.netTotal == 0 && transaction.isVoided) continue;
      totals.update(
        transaction.paymentMethod.name,
        (value) => value + transaction.netTotal,
        ifAbsent: () => transaction.netTotal,
      );
    }
    return totals;
  }

  /// Barang terjual pada tiap metode pembayaran selama shift ini.
  Map<String, Map<String, int>> get _itemsByPayment =>
      ShiftReport.itemsByPaymentFromTransactions(_transactions);

  /// Uang tunai yang keluar dari kasir untuk pengeluaran selama shift.
  double get _drawerExpenseTotal =>
      _drawerExpenses.fold(0.0, (sum, expense) => sum + expense.amount);

  /// Uang kas yang seharusnya masih ada: modal + penjualan tunai − pengeluaran
  /// tunai dari kasir.
  double get _expectedCash =>
      ref.read(settingsProvider).shiftOpeningCash +
      _cashSales -
      _drawerExpenseTotal;

  /// HPP barang yang terjual pada shift ini, dihitung dari resep produk.
  double get _cogs {
    var total = 0.0;
    for (final transaction in _transactions) {
      for (final item in transaction.effectiveItems) {
        final product = _productsById[item.productId];
        if (product == null) continue;
        total +=
            product.calculateCogsWithOptions(
              inventory: _inventoryById,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            ) *
            item.quantity;
      }
    }
    return total;
  }

  double get _grossProfit => _total - _cogs;

  /// Harga pokok limbah shift ini.
  double get _wasteTotal =>
      _wasteEvents.fold(0.0, (sum, event) => sum + event.totalCost);

  Future<void> _startShift() async {
    final l10n = AppLocalizations.of(context)!;
    final openingCash = CurrencyUtils.tryParseRupiah(
      _openingCashController.text,
    );
    if (openingCash == null || openingCash < 0) {
      ErrorHandler.showWarningToast(context, l10n.shiftStartInvalidCash);
      return;
    }

    final success = await ref
        .read(settingsProvider.notifier)
        .startShift(openingCash: openingCash);
    if (!mounted) return;
    if (!success) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception(l10n.shiftStartFailed),
        customMessage: l10n.shiftStartFailed,
      );
      return;
    }

    _openingCashController.clear();
    await _loadTransactions();
    if (!mounted) return;
    ErrorHandler.showSuccessSnackBar(
      context,
      l10n.shiftStartSuccess(CurrencyUtils.formatRupiah(openingCash)),
    );
  }

  /// Minta kasir menghitung uang fisik sebelum shift ditutup.
  ///
  /// Mengembalikan null bila dialog dibatalkan, sehingga shift tetap terbuka
  /// dan kasir bisa menghitung ulang.
  Future<double?> _askCountedCash() {
    final settings = ref.read(settingsProvider);
    return showDialog<double>(
      context: context,
      builder: (_) => _CountedCashDialog(
        openingCash: settings.shiftOpeningCash,
        expectedCash: _expectedCash,
        total: _total,
        cogs: _cogs,
        grossProfit: _grossProfit,
        cashSales: _cashSales,
        drawerExpenseTotal: _drawerExpenseTotal,
        paymentBreakdown: _paymentBreakdown,
        itemsByPayment: _itemsByPayment,
      ),
    );
  }

  /// Simpan rekap shift beserta selisih kas sebelum pengaturan shift direset.
  Future<bool> _saveShiftReport(double countedCash) async {
    try {
      final settings = ref.read(settingsProvider);
      final service = await LocalDatabaseService.shared.shiftReportService;
      await service.insertShiftReport(
        ShiftReport(
          id: 'shift_${DateTime.now().millisecondsSinceEpoch}',
          startedAt: _shiftStart(),
          closedAt: DateTime.now(),
          cashierName: settings.cashierName,
          storeName: settings.storeName,
          transactionCount: _transactions.length,
          totalSales: _total,
          cashSales: _cashSales,
          drawerExpenses: _drawerExpenseTotal,
          openingCash: settings.shiftOpeningCash,
          expectedCash: _expectedCash,
          countedCash: countedCash,
          cogs: _cogs,
          grossProfit: _grossProfit,
          wasteTotal: _wasteTotal,
          paymentBreakdown: _paymentBreakdown,
          itemsByPayment: _itemsByPayment,
        ),
      );
      return true;
    } catch (e) {
      if (!mounted) return false;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: AppLocalizations.of(context)!.shiftReportSaveFailed,
      );
      return false;
    }
  }

  Future<void> _endShift() async {
    final l10n = AppLocalizations.of(context)!;
    final countedCash = await _askCountedCash();
    if (countedCash == null || !mounted) return;

    // Simpan file laporan lebih dulu, walau kasir melewatkan langkah bagikan.
    File? savedFile;
    try {
      savedFile = await _saveShiftFile();
    } catch (e) {
      LoggingService.warning('Gagal menyimpan file laporan shift: $e');
    }
    if (!mounted) return;

    if (!await _saveShiftReport(countedCash) || !mounted) return;

    final success = await ref.read(settingsProvider.notifier).endShift();
    if (!mounted) return;
    if (!success) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception(l10n.shiftEndFailed),
        customMessage: l10n.shiftEndFailed,
      );
      return;
    }

    await _loadTransactions();
    if (!mounted) return;

    if (savedFile == null) {
      ErrorHandler.showWarningToast(context, l10n.shiftFileSaveFailed);
      return;
    }

    // Tawarkan bagikan file atau ringkasan teks, tanpa memaksa.
    final shareChoice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.shiftFileSavedTitle),
        content: Text(l10n.shiftFileSavedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.shiftLater),
          ),
          TextButton(
            key: const Key('shift-share-summary-button'),
            onPressed: () => Navigator.pop(context, 'summary'),
            child: Text(l10n.shiftShareSummary),
          ),
          FilledButton(
            key: const Key('shift-share-now-button'),
            onPressed: () => Navigator.pop(context, 'file'),
            child: Text(l10n.shiftShareNow),
          ),
        ],
      ),
    );

    if (shareChoice == 'summary') {
      try {
        await _exportService.shareText(_buildSummaryText(l10n, countedCash));
      } catch (e) {
        if (!mounted) return;
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: l10n.shiftShareFailed,
        );
        return;
      }
    } else if (shareChoice == 'file') {
      try {
        await _exportService.shareExportFile(
          savedFile,
          text: l10n.shiftShareText,
        );
        await _pendingShiftFiles.markSent(savedFile.path);
      } catch (e) {
        if (!mounted) return;
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: l10n.shiftShareFailed,
        );
        return;
      }
    }

    if (!mounted) return;
    ErrorHandler.showSuccessSnackBar(context, l10n.shiftEndSuccess);
  }

  /// Teks ringkasan singkat untuk WhatsApp.
  ///
  /// Di perangkat kasir teks ini tidak memuat laba/HPP, kecuali pemilik
  /// mengaktifkan "sertakan laba di ringkasan kasir".
  String _buildSummaryText(AppLocalizations l10n, double countedCash) {
    final settings = ref.read(settingsProvider);
    final grouped = <String, int>{};
    for (final transaction in _transactions) {
      for (final item in transaction.effectiveItems) {
        grouped.update(
          item.productName,
          (value) => value + item.quantity,
          ifAbsent: () => item.quantity,
        );
      }
    }
    final top = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final buffer = StringBuffer()
      ..writeln(l10n.shiftSummaryHeader)
      ..writeln(
        '${l10n.shiftSummaryDate}: '
        '${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
      )
      ..writeln(
        '${l10n.shiftSummarySales}: '
        '${CurrencyUtils.formatRupiah(_total)}',
      )
      ..writeln('${l10n.shiftSummaryTransactions}: ${_transactions.length}')
      ..writeln(
        '${l10n.shiftSummaryCashDifference}: '
        '${CurrencyUtils.formatRupiah(countedCash - _expectedCash)}',
      );

    if (top.isNotEmpty) {
      buffer.writeln(l10n.shiftSummaryTopProducts);
      for (var i = 0; i < top.length && i < 3; i++) {
        buffer.writeln('${i + 1}. ${top[i].key} (${top[i].value})');
      }
    }

    final lowStock = _inventoryById.values
        .where((item) => item.isLowStock)
        .length;
    buffer.writeln('${l10n.shiftSummaryLowStock}: $lowStock');
    if (_wasteTotal > 0) {
      buffer.writeln(
        '${l10n.shiftSummaryWaste}: '
        '${CurrencyUtils.formatRupiah(_wasteTotal)}',
      );
    }
    if (settings.includeProfitInCashierSummary) {
      buffer.writeln(
        '${l10n.shiftSummaryProfit}: '
        '${CurrencyUtils.formatRupiah(_grossProfit - _drawerExpenseTotal)}',
      );
    }
    return buffer.toString().trimRight();
  }

  /// Membuat file laporan shift dan menyimpannya di folder aplikasi.
  ///
  /// Nama file memakai waktu mulai shift, jadi menekan simpan dua kali tidak
  /// membuat dua file berbeda untuk shift yang sama.
  Future<File> _saveShiftFile() async {
    final settings = ref.read(settingsProvider);
    final content = _handoff.buildShiftJson(
      storeName: settings.storeName,
      cashierName: settings.cashierName,
      shiftStartedAt: _shiftStart(),
      transactions: _transactions,
      openingCash: settings.shiftOpeningCash,
      expectedCash: _expectedCash,
      cashSales: _cashSales,
      drawerExpenses: _drawerExpenseTotal,
      wasteEvents: _wasteEvents,
    );

    final stamp = _shiftStart();
    String two(int value) => value.toString().padLeft(2, '0');
    final filename =
        'shift_${stamp.year}${two(stamp.month)}${two(stamp.day)}_'
        '${two(stamp.hour)}${two(stamp.minute)}.json';

    final file = await _exportService.saveExportFile(
      content,
      filename,
      isJson: true,
    );
    await _pendingShiftFiles.register(file);
    return file;
  }

  /// Bagikan ulang file shift yang belum terkirim, lalu tandai terkirim.
  Future<void> _sharePendingFile(PendingShiftFile pending) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _exportService.shareExportFile(
        File(pending.path),
        text: l10n.shiftShareText,
      );
      await _pendingShiftFiles.markSent(pending.path);
      await _loadTransactions();
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.shiftShareFailed,
      );
    }
  }

  List<Widget> _buildUnsentFiles(BuildContext context) {
    if (_unsentFiles.isEmpty) return const [];
    final l10n = AppLocalizations.of(context)!;
    return [
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.send_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.unsentShiftsTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final pending in _unsentFiles)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined, size: 18),
                  title: Text(
                    pending.fileName,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  subtitle: Text(
                    DateFormat('dd/MM/yyyy HH:mm').format(pending.createdAt),
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: TextButton(
                    onPressed: () => _sharePendingFile(pending),
                    child: Text(l10n.unsentShareAction),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  Future<void> _openShiftHistory() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const ShiftHistoryScreen()));
  }

  Widget _recapRow(String label, double value, {bool bold = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyUtils.formatRupiah(value),
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// Baris total per metode pembayaran, lalu barang yang dibayar dengan metode
  /// itu di bawahnya.
  List<Widget> _paymentItemRows(
    BuildContext context,
    Map<String, double> totals,
    Map<String, Map<String, int>> itemsByPayment,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final keys = <String>{
      ...itemsByPayment.keys,
      for (final entry in totals.entries)
        if (entry.value != 0) entry.key,
    };
    return [
      for (final key in ShiftReport.sortedPaymentKeys(keys)) ...[
        _recapRow(_paymentLabel(key, l10n), totals[key] ?? 0, bold: true),
        for (final item in ShiftReport.sortedItems(
          itemsByPayment[key] ?? const {},
        ))
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(item.key, style: theme.textTheme.bodySmall),
                ),
                Text(
                  '×${item.value}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    ];
  }

  String _paymentLabel(String key, AppLocalizations l10n) {
    for (final method in PaymentMethod.values) {
      if (method.name == key) return paymentMethodLabel(method, l10n);
    }
    return key;
  }

  Future<void> _shareShift() async {
    final l10n = AppLocalizations.of(context)!;
    if (_transactions.isEmpty) {
      ErrorHandler.showWarningToast(context, l10n.shiftNoTransactions);
      return;
    }

    setState(() => _isSharing = true);
    try {
      final file = await _saveShiftFile();
      await _exportService.shareExportFile(file, text: l10n.shiftShareText);
      await _pendingShiftFiles.markSent(file.path);
      if (mounted) await _loadTransactions();

      if (!mounted) return;
      final closeShift = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.shiftSharedTitle),
          content: Text(l10n.shiftSharedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.shiftLater),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.shiftClose),
            ),
          ],
        ),
      );

      if (closeShift == true) {
        final countedCash = await _askCountedCash();
        if (countedCash == null || !mounted) return;
        if (!await _saveShiftReport(countedCash) || !mounted) return;
        await ref.read(settingsProvider.notifier).endShift();
        if (!mounted) return;
        await _loadTransactions();
        if (!mounted) return;
        ErrorHandler.showSuccessSnackBar(context, l10n.shiftSharedCloseSuccess);
      }
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage: l10n.shiftShareFailed,
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  Future<void> _backToOwner() async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmOwnerPin(
      context,
      title: l10n.shiftOwnerLoginTitle,
      description: l10n.ownerPinExitDescription,
      actionLabel: l10n.shiftLogin,
    );
    if (!ok || !mounted) return;

    await ref.read(settingsProvider.notifier).updateStoreRole('owner');
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final active = settings.shiftStartedAtMillis > 0;
    final start = _shiftStart();
    final store = settings.storeName.isEmpty
        ? l10n.shiftStoreFallback
        : settings.storeName;

    return Scaffold(
      appBar: PageHeader(
        title: l10n.shiftCashierTitle,
        subtitle: l10n.shiftCashierSubtitle,
        actions: [
          IconButton(
            tooltip: l10n.shiftReloadTooltip,
            onPressed: _isLoading ? null : _loadTransactions,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTransactions,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (active)
                      ..._buildActiveShift(context, settings, start, store)
                    else
                      ..._buildStartShift(context, store),
                    ..._buildUnsentFiles(context),
                    const SizedBox(height: 24),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    // Aksi keluar dari mode kasir adalah aksi tersier, terpisah
                    // dari alur utama shift.
                    Center(
                      child: TextButton.icon(
                        key: const Key('shift-back-to-owner-button'),
                        onPressed: _backToOwner,
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          size: 18,
                        ),
                        label: Text(l10n.shiftBackToOwner),
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant,
                          minimumSize: const Size(0, 44),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildStartShift(BuildContext context, String store) {
    final l10n = AppLocalizations.of(context)!;
    return [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(l10n.shiftNoActive),
              const SizedBox(height: 16),
              TextField(
                key: const Key('shift-opening-cash-field'),
                controller: _openingCashController,
                keyboardType: TextInputType.number,
                inputFormatters: const [RupiahInputFormatter()],
                decoration: InputDecoration(
                  labelText: l10n.startShiftOpeningCashLabel,
                  hintText: l10n.shiftOpeningCashHint,
                  prefixText: 'Rp ',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _startShift(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('shift-start-button'),
                  onPressed: _startShift,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l10n.shiftStartButton),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildActiveShift(
    BuildContext context,
    AppSettings settings,
    DateTime start,
    String store,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return [
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.shiftCashierLabel(
                  settings.cashierName.isEmpty ? '-' : settings.cashierName,
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                l10n.shiftStartedAt(_formatDateTime(start)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Divider(height: 24),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: _summaryTile(
                        context,
                        '${_transactions.length}',
                        l10n.shiftTransactionsLabel,
                        Icons.receipt_long_outlined,
                      ),
                    ),
                    Expanded(
                      child: _summaryTile(
                        context,
                        '$_itemCount',
                        l10n.shiftItemsSoldLabel,
                        Icons.local_mall_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.appColors.accentSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.shiftRevenueLabel,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        CurrencyUtils.formatRupiah(_total),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: context.appColors.accent,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _recapRow(
                  l10n.startShiftOpeningCashLabel,
                  settings.shiftOpeningCash,
                ),
                _recapRow(l10n.shiftCogsLabel, _cogs),
                _recapRow(l10n.shiftGrossProfitLabel, _grossProfit, bold: true),
                if (_drawerExpenseTotal > 0)
                  _recapRow(
                    l10n.shiftDrawerExpensesLabel,
                    -_drawerExpenseTotal,
                  ),
                _recapRow(l10n.shiftExpectedCashLabel, _expectedCash),
                if (_itemsByPayment.isNotEmpty) ...[
                  const Divider(height: 24),
                  Text(
                    l10n.paymentMethodBreakdown,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._paymentItemRows(
                    context,
                    _paymentBreakdown,
                    _itemsByPayment,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      // Aksi utama: bagikan laporan shift.
      FilledButton.icon(
        key: const Key('shift-share-button'),
        onPressed: _isLoading || _isSharing ? null : _shareShift,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
        ),
        icon: _isSharing
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.ios_share),
        label: Text(l10n.shiftShareReport),
      ),
      const SizedBox(height: 10),
      // Aksi sekunder: akhiri shift dan lihat rekap kas.
      OutlinedButton.icon(
        key: const Key('shift-end-button'),
        onPressed: _isLoading ? null : _endShift,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(44),
          foregroundColor: context.appColors.accent,
          side: BorderSide(
            color: context.appColors.accent.withValues(alpha: 0.6),
          ),
        ),
        icon: const Icon(Icons.lock_clock_outlined),
        label: Text(l10n.shiftEndAndRecap),
      ),
      const SizedBox(height: 16),
      // Aksi tersier: riwayat shift beserta keterangannya dalam satu kartu.
      Card(
        key: const Key('shift-history-card'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: const Key('shift-history-button'),
              onTap: _openShiftHistory,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.history,
                      size: 20,
                      color: context.appColors.accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.shiftHistoryTitle,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: context.appColors.muted,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Text(
                l10n.shiftShareHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _summaryTile(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(icon, color: context.appColors.accent),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontSize: 13),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}

/// Dialog hitung uang fisik sebelum tutup shift.
///
/// Controller dimiliki widget ini, jadi baru dibuang setelah dialog benar-benar
/// hilang dari layar, bukan saat `showDialog` selesai (masih ada animasi tutup).
class _CountedCashDialog extends StatefulWidget {
  final double openingCash;
  final double expectedCash;
  final double total;
  final double cogs;
  final double grossProfit;
  final double cashSales;
  final double drawerExpenseTotal;
  final Map<String, double> paymentBreakdown;
  final Map<String, Map<String, int>> itemsByPayment;

  const _CountedCashDialog({
    required this.openingCash,
    required this.expectedCash,
    required this.total,
    required this.cogs,
    required this.grossProfit,
    required this.cashSales,
    required this.drawerExpenseTotal,
    this.paymentBreakdown = const {},
    this.itemsByPayment = const {},
  });

  @override
  State<_CountedCashDialog> createState() => _CountedCashDialogState();
}

class _CountedCashDialogState extends State<_CountedCashDialog> {
  late final TextEditingController _controller;
  late double _counted;

  @override
  void initState() {
    super.initState();
    _counted = widget.expectedCash;
    _controller = TextEditingController(
      text: editableRupiah(widget.expectedCash),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _row(String label, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Text(
            CurrencyUtils.formatRupiah(value),
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _paymentLabel(String key, AppLocalizations l10n) {
    for (final method in PaymentMethod.values) {
      if (method.name == key) return paymentMethodLabel(method, l10n);
    }
    return key;
  }

  /// Total per metode pembayaran beserta barang yang dibayar dengan metode
  /// itu, supaya kasir tahu apa saja yang terjual sebelum menutup shift.
  List<Widget> _paymentRows(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final keys = <String>{
      ...widget.itemsByPayment.keys,
      for (final entry in widget.paymentBreakdown.entries)
        if (entry.value != 0) entry.key,
    };
    if (keys.isEmpty) return const [];
    return [
      const Divider(height: 20),
      Text(
        l10n.paymentMethodBreakdown,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      for (final key in ShiftReport.sortedPaymentKeys(keys)) ...[
        _row(_paymentLabel(key, l10n), widget.paymentBreakdown[key] ?? 0),
        for (final item in ShiftReport.sortedItems(
          widget.itemsByPayment[key] ?? const {},
        ))
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(item.key, style: theme.textTheme.bodySmall),
                ),
                Text(
                  '×${item.value}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final variance = _counted - widget.expectedCash;
    final varianceColor = variance.abs() < 0.5
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (variance > 0
              ? const Color(0xFF059669)
              : const Color(0xFFDC2626));

    return AlertDialog(
      title: Text(l10n.shiftRecapTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(l10n.startShiftOpeningCashLabel, widget.openingCash),
            _row(l10n.shiftRevenueLabel, widget.total),
            _row(l10n.shiftCogsLabel, widget.cogs),
            _row(l10n.shiftGrossProfitLabel, widget.grossProfit, bold: true),
            const Divider(height: 20),
            _row(l10n.shiftCashSalesLabel, widget.cashSales),
            if (widget.drawerExpenseTotal > 0)
              _row(l10n.shiftDrawerExpensesLabel, -widget.drawerExpenseTotal),
            _row(l10n.shiftExpectedCashLabel, widget.expectedCash, bold: true),
            ..._paymentRows(context, l10n),
            const SizedBox(height: 12),
            TextField(
              key: const Key('shift-counted-cash-field'),
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: const [RupiahInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.shiftCountedCashLabel,
                prefixText: 'Rp ',
                prefixIcon: const Icon(Icons.payments_outlined),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                final parsed = CurrencyUtils.tryParseRupiah(value) ?? 0;
                setState(() => _counted = parsed);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.shiftVarianceLabel,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Text(
                  CurrencyUtils.formatRupiah(variance),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: varianceColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.shiftRecapHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final parsed = CurrencyUtils.tryParseRupiah(_controller.text);
            if (parsed == null || parsed < 0) {
              ErrorHandler.showWarningToast(
                context,
                l10n.shiftCountedCashInvalid,
              );
              return;
            }
            Navigator.pop(context, parsed);
          },
          child: Text(l10n.shiftClose),
        ),
      ],
    );
  }
}
