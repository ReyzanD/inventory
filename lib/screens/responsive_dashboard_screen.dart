import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;

import 'inventory_screen.dart';
import 'stock_opname_screen.dart';
import 'product_screen.dart';
import 'pos_screen.dart';
import 'pos_transaction_list_screen.dart';
import 'dashboard_screen.dart';
import 'notification_screen.dart';
import 'shift_history_screen.dart';
import 'barcode_scanner_screen.dart';
import 'transaction_history_screen.dart';
import 'settings_screen.dart';
import 'financial_dashboard_screen.dart';
import 'sales_reports_screen.dart';
import 'supplier_screen.dart';
import 'expense_management_screen.dart';
import 'store_data_screen.dart';
import 'shopping_list_screen.dart';
import 'sales_analytics_screen.dart';
import 'cashier_stock_screen.dart';
import 'cashier_closing_screen.dart';
import 'cashier_transactions_import_screen.dart';
import 'chatbot_screen.dart';
import '../models/app_settings.dart';
import '../providers/app_info_provider.dart';
import '../providers/inventory_provider.dart';
import '../providers/settings_provider.dart';
import '../services/profit_target_service.dart';
import '../services/update_service.dart';
import '../widgets/update_dialog.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/shell/app_sidebar.dart';
import '../widgets/shell/app_top_bar.dart';
import '../widgets/shell/global_search_dialog.dart';
import '../widgets/shell/shell_models.dart';
import '../widgets/audit_failure_banner.dart';
import '../widgets/data_sync_banner.dart';
import '../l10n/generated/app_localizations.dart';
import '../config/app_flavor_config.dart';
import '../utils/profit_target.dart';
import '../utils/currency_utils.dart';

class ResponsiveDashboardScreen extends ConsumerStatefulWidget {
  const ResponsiveDashboardScreen({super.key});

  @override
  ConsumerState<ResponsiveDashboardScreen> createState() =>
      _ResponsiveDashboardScreenState();
}

class _ResponsiveDashboardScreenState
    extends ConsumerState<ResponsiveDashboardScreen> {
  int _selectedIndex = 0;
  bool _sidebarCollapsed = false;
  final FocusNode _shellFocus = FocusNode(debugLabel: 'shell');

  /// Progres target keuntungan untuk chip di top bar.
  ProfitTargetProgress? _targetProgress;

  /// Rentang periode target yang dipakai saat dashboard keuangan dibuka dari
  /// chip target, supaya filter periodenya langsung cocok.
  DateTime? _financialInitialStart;
  DateTime? _financialInitialEnd;

  /// Ensures the startup update check runs once per app start.
  bool _startupUpdateCheckStarted = false;

  @override
  void initState() {
    super.initState();
    _loadTargetProgress();
    if (UpdateService.isSupported) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_checkForUpdateOnStartup());
      });
    }
  }

  /// Silent check a few seconds after opening, so startup and the splash
  /// screen are not held up by the network. Offline is fine.
  Future<void> _checkForUpdateOnStartup() async {
    if (_startupUpdateCheckStarted) return;
    _startupUpdateCheckStarted = true;
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    final version = ref.read(appVersionProvider);
    if (version.isEmpty) return;
    await checkForUpdateOnStartup(context, currentVersion: version);
  }

  Future<void> _checkForUpdatesManually() async {
    final version = ref.read(appVersionProvider);
    if (version.isEmpty) return;
    await runManualUpdateCheck(context, currentVersion: version);
  }

  Future<void> _loadTargetProgress() async {
    final progress = await ProfitTargetService().load();
    if (!mounted || progress == null) return;
    setState(() => _targetProgress = progress);
  }

  @override
  void dispose() {
    _shellFocus.dispose();
    super.dispose();
  }

  /// Pemilik: fitur pengelolaan toko, dikelompokkan per pekerjaan.
  List<ShellNavGroup> _ownerGroups(AppLocalizations l10n) {
    return [
      ShellNavGroup(
        label: l10n.navGroupOperations,
        items: [
          ShellDestination(
            icon: Icons.dashboard_outlined,
            label: l10n.dashboard,
            description: l10n.navDescDashboard,
            screen: const AnalyticsDashboard(),
          ),
          ShellDestination(
            icon: Icons.inventory_2_outlined,
            label: l10n.inventory,
            description: l10n.navDescInventory,
            screen: const InventoryScreen(),
          ),
          ShellDestination(
            icon: Icons.fact_check_outlined,
            label: l10n.stockOpnameLabel,
            description: l10n.navDescStockOpname,
            screen: const StockOpnameScreen(),
          ),
          ShellDestination(
            icon: Icons.production_quantity_limits,
            label: l10n.products,
            description: l10n.navDescProducts,
            screen: const ProductScreen(),
          ),
          ShellDestination(
            icon: Icons.local_shipping_outlined,
            label: l10n.supplierTitle,
            description: l10n.navDescSuppliers,
            screen: const SupplierScreen(),
          ),
          ShellDestination(
            icon: Icons.shopping_basket_outlined,
            label: l10n.shoppingListTitle,
            description: l10n.navDescShoppingList,
            screen: const ShoppingListScreen(),
          ),
          ShellDestination(
            icon: Icons.insights_outlined,
            label: l10n.analyticsTitle,
            description: l10n.navDescAnalytics,
            screen: const SalesAnalyticsScreen(),
          ),
          ShellDestination(
            icon: Icons.point_of_sale_outlined,
            label: l10n.pos,
            description: l10n.navDescPos,
            screen: const POSScreen(),
          ),
          if (AppFlavorConfig.hasBarcodeScanner)
            ShellDestination(
              icon: Icons.qr_code_scanner,
              label: l10n.scanItem,
              description: l10n.navDescBarcode,
              screen: const BarcodeScannerScreen(),
            ),
        ],
      ),
      ShellNavGroup(
        label: l10n.navGroupFinance,
        items: [
          ShellDestination(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.financialDashboardTitle,
            description: l10n.navDescFinanceDashboard,
            screen: FinancialDashboardScreen(
              initialStart: _financialInitialStart,
              initialEnd: _financialInitialEnd,
            ),
          ),
          ShellDestination(
            icon: Icons.description_outlined,
            label: l10n.reports,
            description: l10n.navDescReports,
            screen: const SalesReportsScreen(),
          ),
          ShellDestination(
            icon: Icons.receipt_outlined,
            label: l10n.expenses,
            description: l10n.navDescExpenses,
            screen: const ExpenseManagementScreen(),
          ),
        ],
      ),
      ShellNavGroup(
        label: l10n.navGroupHistoryData,
        items: [
          ShellDestination(
            icon: Icons.history,
            label: l10n.transactionHistory,
            description: l10n.navDescTransactionHistory,
            screen: const TransactionHistoryScreen(),
          ),
          ShellDestination(
            icon: Icons.storefront_outlined,
            label: l10n.storeDataLabel,
            description: l10n.navDescStoreData,
            screen: const StoreDataScreen(),
          ),
          ShellDestination(
            icon: Icons.file_download_outlined,
            label: l10n.importTransactionsTitle,
            description: l10n.navDescCashierImport,
            screen: const CashierTransactionsImportScreen(),
          ),
          ShellDestination(
            icon: Icons.history_toggle_off,
            label: l10n.shiftHistoryTitle,
            description: l10n.navDescShiftHistory,
            screen: const ShiftHistoryScreen(),
          ),
        ],
      ),
      ShellNavGroup(
        label: l10n.navGroupSystem,
        items: [
          ShellDestination(
            icon: Icons.chat_bubble_outline,
            label: l10n.chatbotTitle,
            description: l10n.chatbotNavDescription,
            screen: const ChatbotScreen(),
          ),
          ShellDestination(
            icon: Icons.notifications_none,
            label: l10n.notifications,
            description: l10n.navDescNotifications,
            screen: const NotificationScreen(),
          ),
          ShellDestination(
            icon: Icons.settings_outlined,
            label: l10n.settings,
            description: l10n.navDescSettings,
            screen: const SettingsScreen(),
          ),
        ],
      ),
    ];
  }

  /// Kasir: menjual, melihat stok, menerima data, dan menutup shift.
  List<ShellNavGroup> _cashierGroups(AppLocalizations l10n) {
    return [
      ShellNavGroup(
        label: l10n.roleCashier,
        items: [
          ShellDestination(
            icon: Icons.point_of_sale_outlined,
            label: l10n.pos,
            description: l10n.navDescCashierPos,
            screen: const POSScreen(),
          ),
          ShellDestination(
            icon: Icons.inventory_2_outlined,
            label: l10n.stock,
            description: l10n.navDescCashierStock,
            screen: const CashierStockScreen(),
          ),
        ],
      ),
      ShellNavGroup(
        label: l10n.navGroupStore,
        items: [
          ShellDestination(
            icon: Icons.storefront_outlined,
            label: l10n.storeDataLabel,
            description: l10n.navDescCashierStoreData,
            screen: const StoreDataScreen(),
          ),
          ShellDestination(
            icon: Icons.receipt_long_outlined,
            label: l10n.transactionHistory,
            description: l10n.navDescCashierTransactions,
            screen: const PosTransactionListScreen(),
          ),
        ],
      ),
      ShellNavGroup(
        label: l10n.navGroupShift,
        items: [
          ShellDestination(
            icon: Icons.lock_clock_outlined,
            label: l10n.cashierClosingLabel,
            description: l10n.navDescCashierClosing,
            screen: const CashierClosingScreen(),
          ),
        ],
      ),
    ];
  }

  List<ShellDestination> _flatten(List<ShellNavGroup> groups) => [
    for (final group in groups) ...group.items,
  ];

  void _select(
    int index, {
    bool closeDrawer = false,
    ProfitTargetProgress? targetProgress,
  }) {
    final range = targetProgress == null
        ? null
        : profitTargetRange(targetProgress.period);

    setState(() {
      _selectedIndex = index;
      _financialInitialStart = range?.start;
      _financialInitialEnd = range?.end;
    });
    _shellFocus.requestFocus();
    if (closeDrawer) Navigator.pop(context);
  }

  void _toggleSidebar() =>
      setState(() => _sidebarCollapsed = !_sidebarCollapsed);

  Future<void> _openGlobalSearch(List<ShellNavGroup> groups) async {
    final l10n = AppLocalizations.of(context);
    final flat = _flatten(groups);
    final inventoryIndex = flat.indexWhere(
      (d) => d.screen is InventoryScreen || d.screen is CashierStockScreen,
    );
    final productsIndex = flat.indexWhere((d) => d.screen is ProductScreen);

    final entries = <GlobalSearchEntry>[
      for (var i = 0; i < flat.length; i++)
        GlobalSearchEntry(
          category: l10n?.globalSearchCategoryMenu ?? 'Menu',
          title: flat[i].label,
          subtitle: flat[i].description,
          icon: flat[i].icon,
          destinationIndex: i,
        ),
    ];

    if (inventoryIndex >= 0) {
      try {
        final inventory = provider.Provider.of<InventoryProvider>(
          context,
          listen: false,
        );
        for (final item in inventory.inventoryItems) {
          entries.add(
            GlobalSearchEntry(
              category: l10n?.globalSearchCategoryStock ?? 'Bahan / Stok',
              title: item.name,
              subtitle:
                  '${CurrencyUtils.formatQuantity(item.quantity)} ${item.unit} · ${item.category.isEmpty ? (l10n?.uncategorized ?? 'Tanpa kategori') : item.category}',
              icon: Icons.inventory_2_outlined,
              destinationIndex: inventoryIndex,
            ),
          );
        }
        if (productsIndex >= 0) {
          for (final product in inventory.products) {
            entries.add(
              GlobalSearchEntry(
                category: l10n?.products ?? 'Produk',
                title: product.name,
                subtitle: product.category.isEmpty ? null : product.category,
                icon: Icons.production_quantity_limits,
                destinationIndex: productsIndex,
              ),
            );
          }
        }
      } catch (_) {
        // Provider belum siap: hasil pencarian berisi menu saja.
      }
    }

    await showGlobalSearch(
      context,
      entries: entries,
      onSelected: (entry) => _select(entry.destinationIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isCashier = ref.watch(settingsProvider.select((s) => s.isCashier));
    final settings = ref.watch(settingsProvider);

    ref.listen<bool>(settingsProvider.select((s) => s.isCashier), (
      previous,
      next,
    ) {
      if (previous != next) {
        setState(() => _selectedIndex = 0);
      }
    });

    // Target yang diubah di Pengaturan harus memperbarui chip di top bar tanpa
    // perlu membuka ulang aplikasi.
    ref.listen<String>(
      settingsProvider.select(
        (s) => '${s.profitTarget}|${s.profitTargetPeriod}',
      ),
      (previous, next) {
        if (previous != next) _loadTargetProgress();
      },
    );

    final groups = isCashier ? _cashierGroups(l10n) : _ownerGroups(l10n);
    final flat = _flatten(groups);
    if (_selectedIndex >= flat.length) _selectedIndex = 0;
    final current = flat[_selectedIndex];

    final notificationCount = provider.Provider.of<InventoryProvider>(
      context,
    ).notifications.where((n) => !n.isRead).length;
    final roleLabel = isCashier ? l10n.roleCashier : l10n.roleOwner;
    final settingsIndex = flat.indexWhere((d) => d.screen is SettingsScreen);
    final financialIndex = flat.indexWhere(
      (d) => d.screen is FinancialDashboardScreen,
    );

    final content = Column(
      children: [
        const AuditFailureBanner(),
        const DataSyncBanner(),
        Expanded(child: current.screen),
      ],
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            _openGlobalSearch(groups),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            _openGlobalSearch(groups),
        const SingleActivator(LogicalKeyboardKey.keyB, control: true):
            _toggleSidebar,
      },
      child: Focus(
        focusNode: _shellFocus,
        autofocus: true,
        child: Scaffold(
          body: ResponsiveLayout(
            mobile: _buildMobileLayout(current, groups, roleLabel),
            tablet: _buildSideLayout(
              content: content,
              groups: groups,
              settings: settings,
              notificationCount: notificationCount,
              roleLabel: roleLabel,
              isCashier: isCashier,
              settingsIndex: settingsIndex,
              financialIndex: financialIndex,
              collapsed: _sidebarCollapsed,
            ),
            desktop: _buildSideLayout(
              content: content,
              groups: groups,
              settings: settings,
              notificationCount: notificationCount,
              roleLabel: roleLabel,
              isCashier: isCashier,
              settingsIndex: settingsIndex,
              financialIndex: financialIndex,
              collapsed: _sidebarCollapsed,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSideLayout({
    required Widget content,
    required List<ShellNavGroup> groups,
    required AppSettings settings,
    required int notificationCount,
    required String roleLabel,
    required bool isCashier,
    required int settingsIndex,
    required int financialIndex,
    required bool collapsed,
  }) {
    return Row(
      children: [
        AppSidebar(
          groups: groups,
          selectedIndex: _selectedIndex,
          onSelect: _select,
          collapsed: collapsed,
          onToggleCollapsed: _toggleSidebar,
          appVersion: ref.watch(appVersionProvider),
          onCheckUpdate: UpdateService.isSupported
              ? _checkForUpdatesManually
              : null,
        ),
        Expanded(
          child: Column(
            children: [
              AppTopBar(
                onSearch: () => _openGlobalSearch(groups),
                onToggleTheme: () {
                  final isDark =
                      Theme.of(context).brightness == Brightness.dark;
                  ref
                      .read(settingsProvider.notifier)
                      .updateThemeMode(isDark ? 'light' : 'dark');
                },
                onNotifications: () {
                  final index = _flatten(
                    groups,
                  ).indexWhere((d) => d.screen is NotificationScreen);
                  if (index >= 0) _select(index);
                },
                storeName: settings.storeName,
                roleLabel: roleLabel,
                isCashier: isCashier,
                notificationCount: isCashier ? 0 : notificationCount,
                targetProgress: _targetProgress,
                onTargetTap: financialIndex >= 0
                    ? () => _select(
                        financialIndex,
                        targetProgress: _targetProgress,
                      )
                    : null,
                onRoleTap: settingsIndex >= 0
                    ? () => _select(settingsIndex)
                    : null,
              ),
              Expanded(child: content),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(
    ShellDestination current,
    List<ShellNavGroup> groups,
    String roleLabel,
  ) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52,
        title: const Text(
          'BonInv',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                roleLabel,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        width: 248,
        child: SafeArea(
          bottom: false,
          child: Builder(
            builder: (drawerContext) => AppSidebar(
              groups: groups,
              selectedIndex: _selectedIndex,
              onSelect: (index) {
                Navigator.pop(drawerContext);
                _select(index);
              },
              collapsed: false,
              onToggleCollapsed: () => Navigator.pop(drawerContext),
              appVersion: ref.watch(appVersionProvider),
              onCheckUpdate: UpdateService.isSupported
                  ? _checkForUpdatesManually
                  : null,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          const AuditFailureBanner(),
          Expanded(child: current.screen),
        ],
      ),
    );
  }
}
