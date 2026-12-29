import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Consumer, Provider;
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/open_bill.dart';
import '../models/expense.dart';
import '../models/product.dart';
import '../widgets/pos_widgets.dart';
import '../utils/currency_utils.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/local_database_service.dart';
import '../services/logging_service.dart';
import '../services/pos_export_service.dart';
import '../services/pos_preferences_service.dart';
import '../utils/error_handler.dart';
import '../utils/app_icons.dart';
import 'package:toastification/toastification.dart';
import '../providers/pos_product_provider.dart';
import '../services/backup_restore_service.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../widgets/pos/manual_expense_dialog.dart';
import '../widgets/pos/manual_sale_item_dialog.dart';
import '../widgets/pos/product_import_preview_dialog.dart';
import '../widgets/pos/transaction_receipt_dialog.dart';
import '../widgets/pos/payment_dialog.dart';
import '../providers/inventory_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/pos/start_shift_dialog.dart';
import '../models/discount_preset.dart';
import '../widgets/security/owner_pin_dialog.dart';
import 'cashier_closing_screen.dart';
import 'pos_transaction_list_screen.dart';
import '../config/app_flavor_config.dart';
import 'barcode_scanner_screen.dart';
import '../services/barcode_service.dart';
import '../widgets/barcode/barcode_not_found_dialog.dart';
import '../widgets/barcode/product_assignment_dialog.dart';
import '../models/barcode_action.dart';
import 'add_product_screen.dart';
import '../widgets/pos/product_variant_dialog.dart';
import '../widgets/pos/product_addon_dialog.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

class POSScreen extends ConsumerStatefulWidget {
  const POSScreen({super.key});

  @override
  ConsumerState<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends ConsumerState<POSScreen> {
  List<PosTransactionItem> _cart = [];
  double _taxRate = 0.0;
  double _discount = 0.0;

  bool _isAddingToCart = false; // Flag to prevent rapid updates
  bool _isExporting = false;
  bool _isImporting = false;

  /// Bill yang ditahan dan belum dibayar.
  List<OpenBill> _openBills = [];

  final LocalDatabaseService _databaseService = LocalDatabaseService.shared;
  final PosPreferencesService _posPreferences = PosPreferencesService();
  final PosExportService _exportService = PosExportService();
  final BackupRestoreService _backupService = BackupRestoreService();
  final BarcodeService _barcodeService = BarcodeService();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Load POS products when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshProducts();
        _refreshOpenBills();
        _restoreLastTaxRate();
      }
    });
  }

  /// Pakai lagi tarif pajak terakhir setelah aplikasi ditutup.
  Future<void> _restoreLastTaxRate() async {
    try {
      final taxRate = await _posPreferences.lastTaxRate();
      if (!mounted || taxRate <= 0) return;
      setState(() => _taxRate = taxRate);
    } catch (e) {
      debugPrint('POS: gagal memuat tarif pajak terakhir: $e');
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusProductSearch() {
    if (!_searchFocusNode.hasFocus) {
      _searchFocusNode.requestFocus();
    }
  }

  Future<void> _refreshOpenBills() async {
    try {
      final service = await _databaseService.openBillService;
      final bills = await service.getOpenBills();
      if (!mounted) return;
      setState(() {
        _openBills = bills;
      });
    } catch (e) {
      // Daftar bill bersifat tambahan; kegagalan membaca tidak boleh
      // menghentikan kasir memproses transaksi biasa.
      debugPrint('POS: gagal memuat open bill: $e');
    }
  }

  Future<String?> _askBillLabel(int nextNumber) async {
    final controller = TextEditingController(text: 'Bill #$nextNumber');
    final l10n = AppLocalizations.of(context);
    final label = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-hold-bill-dialog'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(l10n?.holdBillTitle ?? 'Tahan Bill'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n?.billNameLabel ?? 'Nama bill',
              labelStyle: const TextStyle(fontSize: 13),
              hintText: l10n?.billNameHint ?? 'Mis. Meja 3',
              helperText:
                  l10n?.billNameHelper ??
                  'Nama ini akan tampil di daftar Bill Terbuka.',
              helperMaxLines: 2,
            ),
            onSubmitted: (value) =>
                Navigator.of(dialogContext).pop(value.trim()),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n?.cancel ?? 'Batal'),
          ),
          FilledButton(
            key: const Key('pos-hold-bill-confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n?.save ?? 'Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (label == null || label.isEmpty) return null;
    return label;
  }

  /// Simpan keranjang saat ini sebagai open bill lalu kosongkan keranjang.
  Future<void> _holdCurrentBill() async {
    if (_cart.isEmpty) return;

    final label = await _askBillLabel(_openBills.length + 1);
    if (label == null || !mounted) return;

    final now = DateTime.now();
    final bill = OpenBill(
      id: now.microsecondsSinceEpoch.toString(),
      label: label,
      items: List<PosTransactionItem>.from(_cart),
      taxRate: _taxRate,
      discount: _discount,
      createdAt: now,
      updatedAt: now,
    );

    try {
      final service = await _databaseService.openBillService;
      await service.saveOpenBill(bill);
      if (!mounted) return;

      setState(() {
        _cart = [];
        _taxRate = 0.0;
        _discount = 0.0;
      });
      await _refreshOpenBills();
      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)?.billHeldMessage(label) ??
            'Bill "$label" ditahan. Buka lagi dari tombol Bill Terbuka.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.billHoldFailed ??
            'Gagal menyimpan bill',
      );
    }
  }

  Future<void> _resumeOpenBill(OpenBill bill) async {
    if (_cart.isNotEmpty) {
      final l10n = AppLocalizations.of(context);
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n?.replaceCartTitle ?? 'Ganti keranjang?'),
          content: Text(
            l10n?.replaceCartBody(_cart.length.toString(), bill.label) ??
                'Keranjang saat ini berisi ${_cart.length} item. '
                    'Membuka "${bill.label}" akan menggantinya.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n?.cancel ?? 'Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n?.replaceAction ?? 'Ganti'),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    try {
      final service = await _databaseService.openBillService;
      await service.deleteOpenBill(bill.id);
      if (!mounted) return;

      setState(() {
        _cart = List<PosTransactionItem>.from(bill.items);
        _taxRate = bill.taxRate;
        _discount = bill.discount;
      });
      await _refreshOpenBills();
      if (!mounted) return;
      ErrorHandler.showInfoToast(
        context,
        AppLocalizations.of(context)?.billOpenedMessage(bill.label) ??
            'Bill "${bill.label}" dibuka',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.billOpenFailed ??
            'Gagal membuka bill',
      );
    }
  }

  Future<void> _showOpenBills() async {
    await _refreshOpenBills();
    if (!mounted) return;

    final selected = await showDialog<OpenBill>(
      context: context,
      builder: (dialogContext) {
        final bills = List<OpenBill>.from(_openBills);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final l10n = AppLocalizations.of(context);
            final muted = Theme.of(context).colorScheme.onSurfaceVariant;
            return AlertDialog(
              key: const Key('pos-open-bills-dialog'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                l10n?.openBillsTitle(bills.length.toString()) ??
                    'Bill Terbuka (${bills.length})',
              ),
              content: SizedBox(
                width: 380,
                child: bills.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 44,
                              color: muted,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n?.openBillsEmptyTitle ??
                                  'Belum ada bill ditahan',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n?.openBillsEmpty ??
                                  'Belum ada bill yang ditahan. Keranjang yang '
                                      'ditahan akan muncul di sini.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: bills.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final bill = bills[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              bill.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${l10n?.posItemsCount(bill.unitCount.toString()) ?? '${bill.unitCount} item'} • '
                              '${CurrencyUtils.formatRupiah(bill.total)}',
                            ),
                            trailing: IconButton(
                              tooltip: l10n?.deleteBillTooltip ?? 'Hapus bill',
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () async {
                                final service =
                                    await _databaseService.openBillService;
                                await service.deleteOpenBill(bill.id);
                                if (!mounted) return;
                                setDialogState(() => bills.removeAt(index));
                                await _refreshOpenBills();
                              },
                            ),
                            onTap: () => Navigator.of(dialogContext).pop(bill),
                          );
                        },
                      ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l10n?.closeAction ?? 'Tutup'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selected != null) {
      await _resumeOpenBill(selected);
    }
  }

  void _refreshProducts() {
    final posProvider = Provider.of<PosProductProvider>(context, listen: false);
    posProvider.loadImportedProducts(forceRefresh: true);
  }

  Future<void> _addToCart(Product product) async {
    if (_isAddingToCart) return; // Prevent multiple rapid additions

    _isAddingToCart = true;

    try {
      // Debug: Log product variants and add-ons
      debugPrint('POS: Adding product ${product.name} to cart');
      debugPrint('POS: Product has ${product.variants.length} variants');
      debugPrint('POS: Product has ${product.addOns.length} add-ons');

      String? selectedVariantId;
      String? selectedVariantName;
      List<String> selectedAddOnIds = [];
      List<String> selectedAddOnNames = [];

      // Show variant selection dialog if product has variants
      if (product.variants.isNotEmpty) {
        debugPrint('POS: Showing variant dialog for ${product.name}');
        selectedVariantId = await ProductVariantDialog.show(
          context,
          product.variants,
        );
        if (selectedVariantId == null) {
          // User cancelled variant selection
          _isAddingToCart = false;
          return;
        }
        final selectedVariant = product.variants.firstWhere(
          (v) => v.id == selectedVariantId,
        );
        selectedVariantName = selectedVariant.name;
      }

      // Show add-on selection dialog if product has add-ons
      if (product.addOns.isNotEmpty) {
        debugPrint('POS: Showing add-on dialog for ${product.name}');
        if (!mounted) return;
        final result = await ProductAddOnDialog.show(context, product.addOns);
        if (result == null) {
          // User cancelled add-on selection
          _isAddingToCart = false;
          return;
        }
        selectedAddOnIds = result;
        // Get add-on names
        for (final addOnId in selectedAddOnIds) {
          final addOn = product.addOns.firstWhere((a) => a.id == addOnId);
          selectedAddOnNames.add(addOn.name);
        }
      }

      // Calculate final price
      final finalPrice = product.calculatePriceWithOptions(
        variantId: selectedVariantId,
        addOnIds: selectedAddOnIds,
      );

      // Build product name with variant
      String displayName = product.name;
      if (selectedVariantName != null) {
        displayName = '$displayName ($selectedVariantName)';
      }

      if (mounted) {
        setState(() {
          // Create new item with variant and add-ons
          final newItem = PosTransactionItem(
            productId: product.id,
            productName: displayName,
            quantity: 1,
            unitPrice: finalPrice,
            totalItemPrice: finalPrice,
            variantId: selectedVariantId,
            variantName: selectedVariantName,
            addOnIds: selectedAddOnIds,
            addOnNames: selectedAddOnNames,
          );

          // Check if same item (same product + variant + add-ons) already exists
          final existingItemIndex = _cart.indexWhere(
            (item) => item.isSameItem(newItem),
          );

          if (existingItemIndex != -1) {
            // Item sudah ada di cart, increment quantity
            final existingItem = _cart[existingItemIndex];
            final newQuantity = existingItem.quantity + 1;
            final newTotalItemPrice = existingItem.unitPrice * newQuantity;

            // Replace item dengan quantity baru
            _cart[existingItemIndex] = PosTransactionItem(
              productId: existingItem.productId,
              productName: existingItem.productName,
              quantity: newQuantity,
              unitPrice: existingItem.unitPrice,
              totalItemPrice: newTotalItemPrice,
              variantId: existingItem.variantId,
              variantName: existingItem.variantName,
              addOnIds: existingItem.addOnIds,
              addOnNames: existingItem.addOnNames,
            );
          } else {
            // Item belum ada, tambahkan item baru
            _cart.add(newItem);
          }
        });
      }
    } finally {
      // Reset the flag after a short delay
      Future.delayed(Duration(milliseconds: 150), () {
        if (mounted) {
          _isAddingToCart = false;
        }
      });
    }
  }

  /// Tambah item ke keranjang dari isian manual atau dari produk inventori.
  ///
  /// Item manual tidak menyentuh stok (HPP 0). Item yang diambil dari produk
  /// memakai id produk asli sehingga stok dan HPP-nya ikut dihitung saat
  /// transaksi diproses.
  Future<void> _addManualSaleItem() async {
    List<Product> products;
    try {
      products = Provider.of<PosProductProvider>(
        context,
        listen: false,
      ).importedProducts.where((product) => !product.isArchived).toList();
    } catch (_) {
      // Provider tidak tersedia (mis. mode POS mandiri): hanya isian manual.
      products = const [];
    }
    if (!mounted) return;

    final input = await ManualSaleItemDialog.show(context, products: products);
    if (input == null || !mounted) return;

    final item = PosTransactionItem(
      productId:
          input.productId ?? 'manual_${DateTime.now().microsecondsSinceEpoch}',
      productName: input.name,
      quantity: input.quantity,
      unitPrice: input.unitPrice,
      totalItemPrice: input.totalPrice,
      // Item manual diberi HPP 0; item dari produk dihitung saat transaksi.
      unitCogs: input.isLinkedToProduct ? null : 0.0,
    );

    setState(() {
      _cart.add(item);
    });
  }

  /// Catat uang kas yang keluar untuk pembelian mendadak saat melayani POS.
  ///
  /// Berbeda dari restock di menu Supplier, ini tidak menyentuh stok: hanya
  /// mencatat pengeluaran supaya uang keluar tidak tampak sebagai selisih kas.
  Future<void> _addManualExpense() async {
    final input = await ManualExpenseDialog.show(context);
    if (input == null || !mounted) return;

    try {
      final expense = Expense(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: input.description,
        amount: input.amount,
        category: input.category,
        expenseDate: DateTime.now(),
        notes:
            AppLocalizations.of(context)?.manualExpenseNotes ??
            'Dicatat dari POS',
        dateCreated: DateTime.now(),
        // Uangnya keluar dari kasir, jadi rekap shift menguranginya.
        paidFromDrawer: true,
      );
      final database = LocalDatabaseService.shared;
      final expenseService = await database.expenseService;
      await expenseService.insertExpense(expense);

      if (!mounted) return;
      ErrorHandler.showSuccessSnackBar(
        context,
        AppLocalizations.of(context)?.manualExpenseRecorded(
              CurrencyUtils.formatRupiah(expense.amount),
            ) ??
            'Pengeluaran ${CurrencyUtils.formatRupiah(expense.amount)} dicatat.',
      );
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.manualExpenseFailed ??
            'Gagal mencatat pengeluaran',
      );
    }
  }

  Future<bool> _startShift() async {
    final l10n = AppLocalizations.of(context)!;
    final openingCash = await StartShiftDialog.show(context);
    if (openingCash == null || !mounted) return false;

    final success = await ref
        .read(settingsProvider.notifier)
        .startShift(openingCash: openingCash);
    if (!mounted) return false;
    if (!success) {
      ErrorHandler.showErrorSnackBar(
        context,
        Exception(l10n.shiftStartFailed),
        customMessage: l10n.shiftStartFailed,
      );
      return false;
    }

    ErrorHandler.showSuccessSnackBar(
      context,
      l10n.shiftStartSuccess(CurrencyUtils.formatRupiah(openingCash)),
    );
    return true;
  }

  Future<bool> _promptStartShift() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldStart = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-start-shift-prompt-dialog'),
        icon: Icon(
          Icons.lock_clock_outlined,
          color: dialogContext.appColors.accent,
        ),
        title: Text(l10n.startShiftPromptTitle),
        content: Text(l10n.startShiftPromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton.icon(
            key: const Key('pos-prompt-start-shift-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.lock_open, size: 18),
            label: Text(l10n.startShiftNowAction),
          ),
        ],
      ),
    );
    if (shouldStart != true || !mounted) return false;
    return await _startShift();
  }

  /// Buka layar rekap shift tempat kasir bisa menutup shift dan melihat uang
  /// kas seharusnya, tanpa harus kembali ke menu Shift di sidebar.
  Future<void> _openCloseShift() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CashierClosingScreen()));
  }

  Future<void> _processTransaction() async {
    if (_cart.isEmpty) return;

    // Shift harus dimulai lebih dulu supaya penjualan masuk ke rekap kasir.
    if (ref.read(settingsProvider).shiftStartedAtMillis <= 0) {
      final started = await _promptStartShift();
      if (!started || !mounted) return;
      if (ref.read(settingsProvider).shiftStartedAtMillis <= 0) return;
    }

    // Show payment method selection dialog
    final payment = await _showPaymentMethodDialog();
    if (payment == null) return; // User cancelled
    final paymentMethod = payment.method;
    if (!mounted) return;

    // QRIS ditampilkan penuh sebelum pelanggan membayar.
    if (paymentMethod == PaymentMethod.eWallet ||
        paymentMethod == PaymentMethod.transfer) {
      await _showQrisIfAvailable();
      if (!mounted) return;
    }

    // Nomor referensi opsional untuk pembayaran non-tunai.
    String? paymentReference;
    if (paymentMethod != PaymentMethod.cash) {
      final reference = await _askPaymentReference();
      if (reference == null) return; // Dibatalkan
      paymentReference = reference.trim().isEmpty ? null : reference.trim();
    }

    if (!mounted) return;
    // Ambil provider inventori lebih dulu: HPP per item disalin ke transaksi
    // agar laporan historis tidak berubah saat harga bahan berubah.
    InventoryProvider? inventoryProvider;
    try {
      inventoryProvider = Provider.of<InventoryProvider>(
        context,
        listen: false,
      );
    } catch (e) {
      // InventoryProvider tidak tersedia pada mode POS mandiri.
      LoggingService.warning('POS: InventoryProvider tidak tersedia: $e');
    }

    final items = _cart.map((cartItem) {
      return cartItem.copyWith(
        unitCogs:
            cartItem.unitCogs ??
            inventoryProvider?.calculateProductCogsForItem(
              cartItem.productId,
              variantId: cartItem.variantId,
              addOnIds: cartItem.addOnIds,
            ),
      );
    }).toList();

    // Baris yang stoknya sudah terpotong, untuk dikembalikan bila penyimpanan
    // transaksi gagal di tengah jalan.
    final deductedItems = <PosTransactionItem>[];

    try {
      final posService = await _databaseService.posTransactionService;
      final now = DateTime.now();
      final orderNumber = await posService.nextOrderNumberForDate(now);
      // Process transaction - no inventory check now
      final transaction = PosTransaction.create(
        id: now.millisecondsSinceEpoch.toString(),
        orderNumber: orderNumber,
        transactionDate: now,
        // Salin list: _cart dikosongkan setelah transaksi, dan kalau
        // referensinya ikut tersimpan, struk serta data transaksi jadi tanpa
        // item.
        items: items,
        taxRate: _taxRate / 100,
        discount: _discount,
        paymentMethod: paymentMethod,
      ).copyWith(paymentReference: paymentReference);

      // Potong stok lebih dulu. Bila salah satu baris gagal, penjualan tidak
      // disimpan sehingga tidak ada transaksi tanpa potongan stok.
      if (inventoryProvider != null) {
        for (final cartItem in _cart) {
          await inventoryProvider.reduceInventoryForSale(
            cartItem.productId,
            cartItem.quantity,
            variantId: cartItem.variantId,
            addOnIds: cartItem.addOnIds,
          );
          deductedItems.add(cartItem);
        }
      }

      await posService.insertPosTransaction(transaction);
      if (!mounted) return;

      // Clear cart
      setState(() {
        _cart.clear();
        _taxRate = 0.0;
        _discount = 0.0;
      });

      // Show transaction receipt dialog
      bool shouldUndo = false;
      if (mounted) {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) =>
              TransactionReceiptDialog(transaction: transaction),
        );
        shouldUndo = result ?? false;
      }

      // Handle undo if requested
      if (shouldUndo && mounted) {
        await _undoTransaction(transaction);
        return; // Exit early, don't show success message
      }

      if (!mounted) return;
      // Show success message
      final localizations = AppLocalizations.of(context);
      if (mounted) {
        toastification.show(
          context: context,
          type: ToastificationType.success,
          style: ToastificationStyle.fillColored,
          title: Text(
            localizations?.transactionCompleted ?? 'Transaction completed!',
          ),
          description: Text(
            'Total: ${CurrencyUtils.formatRupiah(transaction.total)}',
          ),
          alignment: Alignment.topRight,
          autoCloseDuration: Duration(seconds: 3),
          showProgressBar: true,
          closeButtonShowType: CloseButtonShowType.always,
          closeOnClick: true,
          pauseOnHover: true,
          dragToClose: true,
          applyBlurEffect: true,
        );
      }
    } catch (e) {
      // Kembalikan stok yang sempat terpotong agar tidak hilang tanpa
      // transaksi yang tersimpan.
      if (inventoryProvider != null) {
        for (final item in deductedItems) {
          try {
            await inventoryProvider.restoreInventoryForCancelledTransaction(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
          } catch (restoreError) {
            LoggingService.severe(
              'POS: gagal mengembalikan stok ${item.productName}: '
              '$restoreError',
            );
          }
        }
      }

      LoggingService.severe('POS: transaksi dibatalkan: $e');
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            AppLocalizations.of(context)?.transactionStockFailed ??
            'Transaksi tidak disimpan karena stok gagal diproses. '
                'Periksa stok bahan lalu coba lagi.',
      );
    }
  }

  Future<void> _undoTransaction(PosTransaction transaction) async {
    // Stok dikembalikan saat transaksi dihapus, jadi hanya pemilik yang boleh.
    final summary = transaction.items.isEmpty
        ? 'ini'
        : '(${transaction.items.first.productName}'
              '${transaction.items.length > 1 ? ' +${transaction.items.length - 1} lainnya' : ''})';
    final confirmed = await confirmTransactionDeletion(
      context,
      transactionLabel: summary,
      totalLabel: CurrencyUtils.formatRupiah(transaction.total),
    );
    if (!confirmed) return;

    try {
      final posService = await _databaseService.posTransactionService;
      if (!mounted) return;

      // Restore inventory if InventoryProvider is available
      try {
        final inventoryProvider = Provider.of<InventoryProvider>(
          context,
          listen: false,
        );
        for (final item in transaction.items) {
          try {
            // Restore inventory for each item, including its variant/add-ons
            await inventoryProvider.restoreInventoryForCancelledTransaction(
              item.productId,
              item.quantity,
              variantId: item.variantId,
              addOnIds: item.addOnIds,
            );
          } catch (e) {
            // Product might not have inventory components or not found
            // Continue silently
          }
        }
      } catch (e) {
        // InventoryProvider not available - this is OK for standalone POS
      }

      // Delete transaction from database
      await posService.undoTransaction(transaction.id);
      if (!mounted) return;

      final localizations = AppLocalizations.of(context);
      if (mounted) {
        ErrorHandler.showWarningToast(
          context,
          localizations?.transactionCancelled ??
              'Transaction cancelled successfully',
        );
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToCancelTransaction ??
            'Failed to cancel transaction',
      );
    }
  }

  /// Tampilkan gambar QRIS layar penuh bila pemilik sudah mengunggahnya.
  Future<void> _showQrisIfAvailable() async {
    final settings = ref.read(settingsProvider);
    if (settings.qrisImagePath.isEmpty) return;
    final file = File(settings.qrisImagePath);
    if (!file.existsSync()) return;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              automaticallyImplyLeading: false,
              title: Text(AppLocalizations.of(dialogContext)!.qrisShowAction),
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.file(file, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Nomor referensi opsional. Mengembalikan null bila dialog dibatalkan.
  Future<String?> _askPaymentReference() async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('pos-payment-reference-dialog'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(l10n.paymentReferenceLabel),
        content: SizedBox(
          width: 360,
          child: TextField(
            key: const Key('payment-reference-field'),
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.paymentReferenceHint,
              helperText: l10n.paymentReferenceHelper,
              helperMaxLines: 2,
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<PaymentSelection?> _showPaymentMethodDialog() async {
    final transaction = PosTransaction.create(
      id: '',
      items: _cart,
      taxRate: _taxRate / 100,
      discount: _discount,
    );
    return PaymentDialog.show(context, total: transaction.total);
  }

  Future<void> _exportTransactions() async {
    if (_isExporting) return;

    setState(() {
      _isExporting = true;
    });

    try {
      final posService = await _databaseService.posTransactionService;
      final transactions = await posService.getAllPosTransactions();
      if (!mounted) return;

      if (transactions.isEmpty) {
        final localizations = AppLocalizations.of(context);
        ErrorHandler.showWarningToast(
          context,
          localizations?.noTransactionsToExport ?? 'No transactions to export',
        );
        return;
      }

      // Show summary before export
      final totalItems = transactions.fold(0, (sum, t) => sum + t.items.length);
      final totalValue = transactions.fold(0.0, (sum, t) => sum + t.total);

      final showSummary = await showDialog<bool>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(
              localizations?.exportTransactions ?? 'Export Transactions',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizations?.readyToExport ?? 'Ready to export:'),
                const SizedBox(height: 8),
                Text(
                  '• ${transactions.length} ${localizations?.transactions ?? 'transaction(s)'}',
                ),
                Text('• $totalItems ${localizations?.items ?? 'item(s)'}'),
                Text(
                  '• ${localizations?.totalValue ?? 'Total value'}: ${CurrencyUtils.formatRupiah(totalValue)}',
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(localizations?.cancel ?? 'Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(localizations?.continueButton ?? 'Continue'),
              ),
            ],
          );
        },
      );

      if (showSummary != true) {
        setState(() {
          _isExporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Show format selection dialog
      final format = await showDialog<String>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(localizations?.exportFormat ?? 'Export Format'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(AppIcons.csv),
                  title: const Text('CSV'),
                  subtitle: Text(
                    localizations?.commaSeparatedValues ??
                        'Comma-separated values',
                  ),
                  onTap: () => Navigator.pop(context, 'csv'),
                ),
                ListTile(
                  leading: Icon(AppIcons.json),
                  title: const Text('JSON'),
                  subtitle: Text(
                    localizations?.javascriptObjectNotation ??
                        'JavaScript Object Notation',
                  ),
                  onTap: () => Navigator.pop(context, 'json'),
                ),
              ],
            ),
          );
        },
      );

      if (format == null) {
        setState(() {
          _isExporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Ask user: Save or Share
      final action = await showDialog<String>(
        context: context,
        builder: (context) {
          final localizations = AppLocalizations.of(context);
          return AlertDialog(
            title: Text(
              localizations?.exportTransactions ?? 'Export Transactions',
            ),
            content: Text(
              localizations?.chooseExportMethod ??
                  'Choose how you want to export the file:',
            ),
            actions: [
              TextButton.icon(
                icon: Icon(Icons.save),
                label: Text(localizations?.saveFile ?? 'Save File'),
                onPressed: () => Navigator.pop(context, 'save'),
              ),
              TextButton.icon(
                icon: Icon(Icons.share),
                label: Text(localizations?.share ?? 'Share'),
                onPressed: () => Navigator.pop(context, 'share'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(localizations?.cancel ?? 'Cancel'),
              ),
            ],
          );
        },
      );

      if (action == null) {
        setState(() {
          _isExporting = false;
        });
        return;
      }

      String content;
      String filename;
      String fileExtension;

      if (format == 'csv') {
        content = await _exportService.exportTransactionsToCsv(transactions);
        filename =
            'pos_transactions_${DateTime.now().millisecondsSinceEpoch}.csv';
        fileExtension = 'csv';
      } else {
        content = await _exportService.exportTransactionsToJson(transactions);
        filename =
            'pos_transactions_${DateTime.now().millisecondsSinceEpoch}.json';
        fileExtension = 'json';
      }

      if (action == 'save') {
        if (!mounted) return;
        // Save file directly using file picker
        final savedUri = await FilePicker.saveFile(
          dialogTitle:
              AppLocalizations.of(context)?.saveTransactionsExportTitle ??
              'Save Transactions Export',
          fileName: filename,
          bytes: utf8.encode(content),
          mimeType: fileExtension == 'csv' ? 'text/csv' : 'application/json',
        );

        if (savedUri != null) {
          if (mounted) {
            final localizations = AppLocalizations.of(context);
            ErrorHandler.showSuccessSnackBar(
              context,
              '${localizations?.fileSavedTo ?? 'File saved to:'} ${savedUri.path}',
            );
          }
        }
      } else if (action == 'share') {
        // Use existing share functionality
        if (format == 'csv') {
          await _exportService.exportAndShareCsv(transactions);
        } else {
          await _exportService.exportAndShareJson(transactions);
        }

        if (mounted) {
          final localizations = AppLocalizations.of(context);
          ErrorHandler.showSuccessSnackBar(
            context,
            '${localizations?.exportedTransactionsSuccessfully ?? 'Exported'} ${transactions.length} ${localizations?.transactions ?? 'transaction(s)'} successfully',
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToExportTransactions ??
            'Failed to export transactions',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _importProducts() async {
    if (_isImporting) return;

    setState(() {
      _isImporting = true;
    });

    try {
      final localizations = AppLocalizations.of(context);
      // Pick file
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'json'],
        dialogTitle:
            localizations?.selectProductsFile ?? 'Select Products File',
      );

      if (files.isEmpty || files.single.path == null) {
        setState(() {
          _isImporting = false;
        });
        return;
      }

      final filePath = files.single.path!;
      final file = File(filePath);
      final fileContent = await file.readAsString();
      final extension = filePath.split('.').last.toLowerCase();

      List<Product> products;

      if (extension == 'json') {
        // Parse JSON
        final jsonData = jsonDecode(fileContent);
        if (jsonData is! List) {
          throw Exception(
            localizations?.invalidJsonFormat ??
                'Invalid JSON format. Expected an array of products.',
          );
        }
        products = jsonData
            .map<Product>(
              (json) => Product.fromMap(json as Map<String, dynamic>),
            )
            .toList();
      } else if (extension == 'csv') {
        // Validate and parse CSV
        if (!_backupService.validateProductCsv(fileContent)) {
          throw Exception(
            localizations?.invalidCsvFormat ?? 'Invalid CSV format',
          );
        }
        products = _backupService.importProductsFromCsv(fileContent);
      } else {
        throw Exception(
          localizations?.unsupportedFileFormat ??
              'Unsupported file format. Please use CSV or JSON.',
        );
      }

      if (products.isEmpty) {
        throw Exception(
          localizations?.noValidProductsFound ??
              'No valid products found in file',
        );
      }

      if (!mounted) return;
      // Show preview dialog
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => ProductImportPreviewDialog(products: products),
      );

      if (confirmed != true) {
        setState(() {
          _isImporting = false;
        });
        return;
      }

      if (!mounted) return;
      // Import products using PosProductProvider
      final posProvider = Provider.of<PosProductProvider>(
        context,
        listen: false,
      );
      await posProvider.importProducts(products);

      if (mounted) {
        final localizations = AppLocalizations.of(context);
        ErrorHandler.showSuccessSnackBar(
          context,
          '${localizations?.successfullyImportedProducts ?? 'Successfully imported'} ${products.length} ${localizations?.products ?? 'product(s)'}',
        );
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToImportProducts ??
            'Failed to import products',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  Future<void> _handleBarcodeScan() async {
    if (!AppFlavorConfig.hasBarcodeScanner) return;

    try {
      // Open barcode scanner
      final barcode = await Navigator.push<String>(
        context,
        MaterialPageRoute(builder: (context) => BarcodeScannerScreen()),
      );

      if (barcode == null || barcode.isEmpty) return;

      // Search for product by barcode
      final product = await _barcodeService.findProductByBarcode(barcode);
      if (!mounted) return;

      final localizations = AppLocalizations.of(context);
      if (product != null) {
        // Product found - add to cart
        _addToCart(product);
        if (mounted) {
          ErrorHandler.showSuccessSnackBar(
            context,
            '${localizations?.productAdded ?? 'Product added:'} ${product.name}',
          );
        }
      } else {
        // Product not found - show options dialog
        final action = await BarcodeNotFoundDialog.show(context, barcode);
        if (!mounted) return;

        if (action == null) return; // User cancelled

        if (action == BarcodeAction.createNew) {
          // Navigate to Add Product screen with barcode pre-filled
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddProductScreen(prefilledBarcode: barcode, fromPosApp: true),
            ),
          );

          // If product was created, refresh POS products and add to cart if possible
          if (result == true && mounted) {
            // Reload products
            final posProvider = Provider.of<PosProductProvider>(
              context,
              listen: false,
            );
            await posProvider.loadImportedProducts();

            // Try to find the newly created product and add to cart
            final newProduct = await _barcodeService.findProductByBarcode(
              barcode,
            );
            if (newProduct != null) {
              _addToCart(newProduct);
            }
          }
        } else if (action == BarcodeAction.assignExisting) {
          // Show product selection dialog
          final productsWithoutBarcode = await _barcodeService
              .getProductsWithoutBarcode();

          if (productsWithoutBarcode.isEmpty) {
            if (mounted) {
              ErrorHandler.showWarningToast(
                context,
                localizations?.noProductsWithoutBarcode ??
                    'No products without barcode found',
              );
            }
            return;
          }

          if (!mounted) return;
          final selectedProduct = await ProductAssignmentDialog.show(
            context,
            productsWithoutBarcode,
          );

          if (selectedProduct != null) {
            // Assign barcode to selected product
            try {
              await _barcodeService.assignBarcodeToProduct(
                selectedProduct.id,
                barcode,
              );

              if (!mounted) return;
              // Reload products to get updated barcode
              final posProvider = Provider.of<PosProductProvider>(
                context,
                listen: false,
              );
              await posProvider.loadImportedProducts();

              // Find the updated product and add to cart
              final updatedProduct = await _barcodeService.findProductByBarcode(
                barcode,
              );
              if (updatedProduct != null) {
                _addToCart(updatedProduct);
                if (mounted) {
                  ErrorHandler.showSuccessSnackBar(
                    context,
                    '${localizations?.barcodeAssignedAndAddedToCart ?? 'Barcode assigned to'} ${updatedProduct.name} and added to cart',
                  );
                }
              }
            } catch (e) {
              if (!mounted) return;
              ErrorHandler.showErrorSnackBar(
                context,
                e,
                customMessage:
                    localizations?.failedToAssignBarcode ??
                    'Failed to assign barcode',
              );
            }
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context);
      ErrorHandler.showErrorSnackBar(
        context,
        e,
        customMessage:
            localizations?.failedToScanBarcode ?? 'Failed to scan barcode',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final hasScanner = AppFlavorConfig.hasBarcodeScanner;
    final shiftActive = ref.watch(settingsProvider).shiftStartedAtMillis > 0;
    final width = MediaQuery.sizeOf(context).width;
    final showShiftLabel = width >= 800;
    final showActionLabels = width >= 1180;
    final compactHeader = width < 760;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _focusProductSearch,
        const SingleActivator(LogicalKeyboardKey.f2): _processTransaction,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: PageHeader(
            title: localizations.posSystem,
            subtitle: localizations.posSubtitle,
            // Toolbar lebih longgar sekarang, tapi di lebar menengah subtitle
            // tetap diberi dua baris agar tidak terpotong.
            subtitleMaxLines: width < 1100 ? 2 : 1,
            actions: [
              if (!shiftActive)
                showShiftLabel
                    ? FilledButton.icon(
                        key: const Key('pos-start-shift-button'),
                        onPressed: _startShift,
                        icon: const Icon(Icons.lock_open, size: 18),
                        label: Text(localizations.startShiftTitle),
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      )
                    : IconButton.filled(
                        key: const Key('pos-start-shift-button'),
                        onPressed: _startShift,
                        icon: const Icon(Icons.lock_open),
                        tooltip: localizations.startShiftTitle,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(44, 44),
                        ),
                      ),
              if (shiftActive)
                showShiftLabel
                    ? OutlinedButton.icon(
                        key: const Key('pos-close-shift-button'),
                        onPressed: _openCloseShift,
                        icon: const Icon(Icons.lock_outline, size: 18),
                        label: Text(localizations.shiftClose),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      )
                    : IconButton.outlined(
                        key: const Key('pos-close-shift-button'),
                        onPressed: _openCloseShift,
                        icon: const Icon(Icons.lock_outline),
                        tooltip: localizations.shiftClose,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(44, 44),
                        ),
                      ),
              if (!compactHeader) _buildActionGroup(showActionLabels),
              _buildOverflowMenu(
                localizations,
                hasScanner: hasScanner,
                compactHeader: compactHeader,
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Di layar sempit, keranjang tidak muat di samping produk.
                    // Produk ditampilkan penuh dan keranjang dibuka sebagai
                    // bottom sheet.
                    final isCompact = constraints.maxWidth < 760;
                    return Consumer<PosProductProvider>(
                      builder: (context, posProvider, child) {
                        final shiftBanner = shiftActive
                            ? null
                            : _buildShiftNotStartedBanner(context);

                        if (!isCompact) {
                          return Column(
                            children: [
                              if (shiftBanner != null) shiftBanner,
                              Expanded(
                                child: Row(
                                  children: [
                                    // Product selection section (left side)
                                    Expanded(
                                      flex: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: POSProductGrid(
                                          searchFocusNode: _searchFocusNode,
                                          onProductTap: _addToCart,
                                        ),
                                      ),
                                    ),
                                    // Cart section (right side) — fixed width so
                                    // totals and the pay button stay put on wide
                                    // desktop windows.
                                    _buildCartPanel(
                                      width: 384,
                                      checkoutEnabled: shiftActive,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            if (shiftBanner != null) shiftBanner,
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  12,
                                  12,
                                  4,
                                ),
                                child: POSProductGrid(
                                  searchFocusNode: _searchFocusNode,
                                  onProductTap: _addToCart,
                                ),
                              ),
                            ),
                            _buildMobileCartBar(context),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionGroup(bool showLabels) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeaderAction(
            key: const Key('pos-manual-sale-button'),
            icon: Icons.add_shopping_cart_outlined,
            label: l10n.posActionManualSale,
            tooltip: l10n.manualSaleTooltip,
            showLabel: showLabels,
            onPressed: _addManualSaleItem,
          ),
          const SizedBox(width: 3),
          _buildHeaderAction(
            key: const Key('pos-manual-expense-button'),
            icon: Icons.price_change_outlined,
            label: l10n.posActionExpense,
            tooltip: l10n.manualExpenseTooltip,
            showLabel: showLabels,
            onPressed: _addManualExpense,
          ),
          const SizedBox(width: 3),
          _buildHeaderAction(
            key: const Key('pos-transaction-list-button'),
            icon: Icons.receipt_long,
            label: l10n.posActionHistory,
            tooltip: l10n.transactionList,
            showLabel: showLabels,
            onPressed: _openTransactionList,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAction({
    required Key key,
    required IconData icon,
    required String label,
    required String tooltip,
    required bool showLabel,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    final iconWidget = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon, size: 18);
    if (showLabel) {
      return Tooltip(
        message: tooltip,
        child: TextButton.icon(
          key: key,
          onPressed: onPressed,
          icon: iconWidget,
          label: Text(label),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      );
    }
    return Tooltip(
      message: tooltip,
      child: IconButton(
        key: key,
        onPressed: onPressed,
        icon: iconWidget,
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
    );
  }

  void _openTransactionList() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PosTransactionListScreen()),
    );
  }

  /// Isi keranjang dari transaksi terakhir supaya pesanan rutin tidak perlu
  /// dimasukkan ulang. Kasir tetap bisa mengubah item sebelum membayar.
  Future<void> _repeatLastTransaction() async {
    final l10n = AppLocalizations.of(context)!;
    PosTransaction? last;
    try {
      final service = await _databaseService.posTransactionService;
      last = await service.getLastPosTransaction();
    } catch (e) {
      if (!mounted) return;
      ErrorHandler.showErrorSnackBar(context, e);
      return;
    }
    if (!mounted) return;
    if (last == null || last.items.isEmpty) {
      ErrorHandler.showInfoToast(context, l10n.noPreviousTransaction);
      return;
    }
    final repeated = last;

    if (_cart.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.replaceCartTitle),
          content: Text(
            l10n.replaceCartBody(
              _cart.length.toString(),
              l10n.repeatLastTransaction,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.replaceAction),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }

    setState(() {
      _cart = List<PosTransactionItem>.from(repeated.items);
      // Transaksi menyimpan nominal pajak, bukan persentasenya.
      _taxRate = repeated.subtotal > 0
          ? (repeated.tax / repeated.subtotal) * 100
          : 0.0;
      _discount = repeated.discount;
    });
    ErrorHandler.showInfoToast(
      context,
      l10n.lastTransactionRepeated(
        (repeated.orderNumber ?? repeated.id).toString(),
      ),
    );
  }

  Widget _buildOverflowMenu(
    AppLocalizations l10n, {
    required bool hasScanner,
    required bool compactHeader,
  }) {
    final colors = context.appColors;
    return PopupMenuButton<String>(
      key: const Key('pos-overflow-menu'),
      icon: const Icon(Icons.more_vert),
      tooltip: l10n.moreOptions,
      onSelected: _handleOverflowAction,
      itemBuilder: (context) => [
        if (compactHeader) ...[
          PopupMenuItem(
            value: 'manualSale',
            child: _menuRow(
              Icons.add_shopping_cart_outlined,
              l10n.manualSaleTooltip,
            ),
          ),
          PopupMenuItem(
            value: 'manualExpense',
            child: _menuRow(
              Icons.price_change_outlined,
              l10n.manualExpenseTooltip,
            ),
          ),
          PopupMenuItem(
            value: 'history',
            child: _menuRow(Icons.receipt_long, l10n.transactionList),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          key: const Key('pos-menu-repeat-last'),
          value: 'repeatLast',
          child: _menuRow(Icons.replay, l10n.repeatLastTransaction),
        ),
        if (hasScanner)
          PopupMenuItem(
            value: 'scan',
            child: _menuRow(Icons.qr_code_scanner, l10n.scanBarcode),
          ),
        // Impor dan ekspor adalah aksi sekunder: selalu di menu overflow.
        PopupMenuItem(
          key: const Key('pos-menu-import'),
          value: 'import',
          enabled: !_isImporting,
          child: _menuRow(Icons.download, l10n.importProducts),
        ),
        PopupMenuItem(
          key: const Key('pos-menu-export'),
          value: 'export',
          enabled: !_isExporting,
          child: _menuRow(AppIcons.export, l10n.exportTransactionsTooltip),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'refresh',
          child: _menuRow(Icons.refresh, l10n.refreshProducts),
        ),
        PopupMenuItem(
          value: 'sync',
          child: _menuRow(Icons.sync, l10n.syncWithInventory),
        ),
        PopupMenuItem(
          value: 'clear',
          child: _menuRow(
            Icons.delete_sweep,
            l10n.clearAllProductsMenu,
            color: colors.danger,
          ),
        ),
      ],
    );
  }

  Widget _menuRow(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(text, style: color == null ? null : TextStyle(color: color)),
      ],
    );
  }

  Future<void> _handleOverflowAction(String value) async {
    final l10n = AppLocalizations.of(context)!;
    if (value == 'manualSale') {
      await _addManualSaleItem();
      return;
    }
    if (value == 'manualExpense') {
      await _addManualExpense();
      return;
    }
    if (value == 'history') {
      _openTransactionList();
      return;
    }
    if (value == 'repeatLast') {
      await _repeatLastTransaction();
      return;
    }
    if (value == 'import') {
      if (!_isImporting) await _importProducts();
      return;
    }
    if (value == 'export') {
      if (!_isExporting) await _exportTransactions();
      return;
    }
    if (value == 'scan') {
      await _handleBarcodeScan();
      return;
    }

    final posProvider = Provider.of<PosProductProvider>(context, listen: false);

    if (value == 'refresh') {
      _refreshProducts();
      ErrorHandler.showInfoToast(context, l10n.posProductsRefreshed);
    } else if (value == 'sync') {
      try {
        await posProvider.syncWithInventory();
        if (!mounted) return;
        ErrorHandler.showSuccessSnackBar(context, l10n.posProductsSynced);
      } catch (e) {
        if (!mounted) return;
        ErrorHandler.showErrorSnackBar(
          context,
          e,
          customMessage: '${l10n.failedToSync} $e',
        );
      }
    } else if (value == 'clear') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.clearAllProducts),
          content: Text(
            '${l10n.clearAllProductsConfirmation} ${l10n.clearAllProductsDescription}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.clearAll,
                style: TextStyle(color: context.appColors.danger),
              ),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        try {
          await posProvider.clearProducts();
          if (!mounted) return;
          ErrorHandler.showSuccessSnackBar(context, l10n.allPosProductsCleared);
        } catch (e) {
          if (!mounted) return;
          ErrorHandler.showErrorSnackBar(
            context,
            e,
            customMessage: '${l10n.failedToClear} $e',
          );
        }
      }
    }
  }

  Widget _buildShiftNotStartedBanner(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background = isDark
        ? const Color(0xFF3B2F12)
        : const Color(0xFFFFF8E1);
    final borderColor = isDark
        ? const Color(0xFF8C6D1F)
        : const Color(0xFFFFD54F);
    final foreground = isDark
        ? const Color(0xFFFFE082)
        : const Color(0xFF795500);

    return Container(
      key: const Key('pos-shift-not-started-banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  l10n.shiftNotStartedBannerTitle,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.shiftNotStartedBannerBody,
                  style: theme.textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonalIcon(
            key: const Key('pos-banner-start-shift-button'),
            onPressed: _startShift,
            icon: const Icon(Icons.lock_open, size: 16),
            label: Text(l10n.startShiftNowAction),
            style: FilledButton.styleFrom(
              visualDensity: VisualDensity.compact,
              backgroundColor: isDark
                  ? const Color(0xFF5C4716)
                  : const Color(0xFFFFECB3),
              foregroundColor: foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartPanel({
    required bool checkoutEnabled,
    double? width,
    VoidCallback? onCheckout,
    StateSetter? setSheetState,
  }) {
    void refreshSheet() => setSheetState?.call(() {});
    final settings = ref.read(settingsProvider);
    final discountPresets = DiscountPreset.decode(settings.discountPresets);

    return POSCart(
      discountPresets: discountPresets,
      onDiscountPreset: (preset, amount) async {
        if (preset.requiresPin) {
          final approved = await confirmOwnerPin(
            context,
            title: AppLocalizations.of(context)!.discountPresetsTitle,
            description: preset.label,
          );
          if (!approved) return;
        }
        setState(() {
          _discount = amount;
        });
        refreshSheet();
      },
      width: width,
      checkoutEnabled: checkoutEnabled,
      onShiftRequired: onCheckout ?? _processTransaction,
      onAddManualItem: () async {
        await _addManualSaleItem();
        refreshSheet();
      },
      cart: _cart,
      taxRate: _taxRate,
      discount: _discount,
      onCartChanged: (newCart) {
        setState(() {
          _cart = newCart;
        });
        refreshSheet();
      },
      onTaxRateChanged: (newTaxRate) async {
        setState(() {
          _taxRate = newTaxRate;
        });
        refreshSheet();
        await _posPreferences.saveLastTaxRate(newTaxRate);
      },
      onDiscountChanged: (newDiscount) {
        setState(() {
          _discount = newDiscount;
        });
        refreshSheet();
      },
      onProcessTransaction: onCheckout ?? _processTransaction,
      onHoldBill: () async {
        await _holdCurrentBill();
        refreshSheet();
      },
      onOpenBills: () async {
        await _showOpenBills();
        refreshSheet();
      },
      openBillCount: _openBills.length,
    );
  }

  Widget _buildMobileCartBar(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final subtotal = _cart.fold(0.0, (sum, item) => sum + item.totalItemPrice);
    final total = subtotal + subtotal * (_taxRate / 100) - _discount;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.posItemsCount(_cart.length.toString()),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    CurrencyUtils.formatRupiah(total),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.appColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('pos-mobile-open-bills'),
              tooltip: _openBills.isEmpty
                  ? localizations.openBillsLabel
                  : localizations.billsOpenCount(_openBills.length.toString()),
              onPressed: _showOpenBills,
              icon: Badge(
                isLabelVisible: _openBills.isNotEmpty,
                label: Text('${_openBills.length}'),
                child: const Icon(Icons.receipt_long),
              ),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              onPressed: _showCartSheet,
              icon: Icon(AppIcons.cart),
              label: Text(localizations.cart),
            ),
          ],
        ),
      ),
    );
  }

  void _showCartSheet() {
    final checkoutEnabled = ref.read(settingsProvider).shiftStartedAtMillis > 0;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 0.9,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: ScaffoldMessenger(
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    resizeToAvoidBottomInset: false,
                    body: _buildCartPanel(
                      checkoutEnabled: checkoutEnabled,
                      width: double.infinity,
                      setSheetState: setSheetState,
                      onCheckout: () {
                        Navigator.of(context).pop();
                        _processTransaction();
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
