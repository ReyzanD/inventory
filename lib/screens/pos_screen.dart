import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Consumer, Provider;
import 'package:provider/provider.dart';
import '../models/pos_transaction.dart';
import '../models/open_bill.dart';
import '../models/expense.dart';
import '../models/product.dart';
import '../models/inventory_item.dart';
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
import '../services/inventory_barcode_service.dart';
import '../widgets/barcode/barcode_not_found_dialog.dart';
import '../widgets/barcode/product_assignment_dialog.dart';
import '../models/barcode_action.dart';
import 'add_product_screen.dart';
import '../widgets/pos/product_variant_dialog.dart';
import '../widgets/pos/product_addon_dialog.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

part 'pos_screen_open_bills.dart';
part 'pos_screen_cart.dart';
part 'pos_screen_shift.dart';
part 'pos_screen_payment.dart';
part 'pos_screen_io.dart';
part 'pos_screen_menu.dart';
part 'pos_screen_view.dart';

class POSScreen extends ConsumerStatefulWidget {
  /// Item inventori yang langsung dimasukkan ke keranjang, dari aksi
  /// "Jual sekarang" di layar inventori.
  final InventoryItem? initialInventoryItem;

  const POSScreen({super.key, this.initialInventoryItem});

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
        _seedInitialInventoryItem(widget.initialInventoryItem);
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

  void _updateState(VoidCallback fn) => setState(fn);

  void _focusProductSearch() {
    if (!_searchFocusNode.hasFocus) {
      _searchFocusNode.requestFocus();
    }
  }

  void _refreshProducts() {
    final posProvider = Provider.of<PosProductProvider>(context, listen: false);
    posProvider.loadImportedProducts(forceRefresh: true);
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
}
