import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'inventory_screen.dart';
import 'product_screen.dart';
import 'pos_screen.dart';
import 'pos_transaction_list_screen.dart';
import 'dashboard_screen.dart';
import 'notification_screen.dart';
import 'barcode_scanner_screen.dart';
import 'transaction_history_screen.dart';
import 'settings_screen.dart';
import 'financial_dashboard_screen.dart';
import 'expense_management_screen.dart';
import 'store_data_screen.dart';
import 'cashier_stock_screen.dart';
import 'cashier_closing_screen.dart';
import 'cashier_transactions_import_screen.dart';
import '../providers/settings_provider.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/side_menu_bar.dart';
import '../widgets/breadcrumb.dart';
import '../widgets/audit_failure_banner.dart';
import '../l10n/generated/app_localizations.dart';
import '../config/app_flavor_config.dart';

class _NavEntry {
  final IconData icon;
  final String title;
  final Widget screen;

  const _NavEntry({
    required this.icon,
    required this.title,
    required this.screen,
  });
}

class ResponsiveDashboardScreen extends ConsumerStatefulWidget {
  const ResponsiveDashboardScreen({super.key});

  @override
  ConsumerState<ResponsiveDashboardScreen> createState() =>
      _ResponsiveDashboardScreenState();
}

class _ResponsiveDashboardScreenState
    extends ConsumerState<ResponsiveDashboardScreen> {
  int _selectedIndex = 0;
  final bool _isSidebarCollapsed = false;

  /// Menu pemilik: seluruh fitur pengelolaan toko.
  List<_NavEntry> _ownerEntries(AppLocalizations localizations) {
    return [
      _NavEntry(
        icon: Icons.dashboard,
        title: localizations.dashboard,
        screen: const AnalyticsDashboard(),
      ),
      _NavEntry(
        icon: Icons.inventory,
        title: localizations.inventory,
        screen: const InventoryScreen(),
      ),
      _NavEntry(
        icon: Icons.production_quantity_limits,
        title: localizations.products,
        screen: const ProductScreen(),
      ),
      _NavEntry(
        icon: Icons.point_of_sale,
        title: localizations.pos,
        screen: const POSScreen(),
      ),
      _NavEntry(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Dashboard Keuangan',
        screen: const FinancialDashboardScreen(),
      ),
      _NavEntry(
        icon: Icons.receipt_outlined,
        title: 'Pengeluaran',
        screen: const ExpenseManagementScreen(),
      ),
      if (AppFlavorConfig.hasBarcodeScanner)
        _NavEntry(
          icon: Icons.qr_code_scanner,
          title: localizations.scanItem,
          screen: const BarcodeScannerScreen(),
        ),
      _NavEntry(
        icon: Icons.history,
        title: localizations.transactionHistory,
        screen: const TransactionHistoryScreen(),
      ),
      _NavEntry(
        icon: Icons.storefront_outlined,
        title: 'Data untuk Kasir',
        screen: const StoreDataScreen(),
      ),
      _NavEntry(
        icon: Icons.file_download_outlined,
        title: 'Impor Transaksi Kasir',
        screen: const CashierTransactionsImportScreen(),
      ),
      _NavEntry(
        icon: Icons.notifications,
        title: localizations.notifications,
        screen: const NotificationScreen(),
      ),
      _NavEntry(
        icon: Icons.settings,
        title: localizations.settings,
        screen: const SettingsScreen(),
      ),
    ];
  }

  /// Menu kasir: jual, terima data toko, lihat transaksi, dan tutup shift.
  /// Tidak ada akses ke stok, produk, keuangan, atau pengaturan pemilik.
  List<_NavEntry> _cashierEntries() {
    return const [
      _NavEntry(icon: Icons.point_of_sale, title: 'POS', screen: POSScreen()),
      _NavEntry(
        icon: Icons.inventory_2_outlined,
        title: 'Stok',
        screen: CashierStockScreen(),
      ),
      _NavEntry(
        icon: Icons.storefront_outlined,
        title: 'Data Toko',
        screen: StoreDataScreen(),
      ),
      _NavEntry(
        icon: Icons.receipt_long_outlined,
        title: 'Riwayat Transaksi',
        screen: PosTransactionListScreen(),
      ),
      _NavEntry(
        icon: Icons.lock_clock_outlined,
        title: 'Tutup Kasir',
        screen: CashierClosingScreen(),
      ),
    ];
  }

  List<_NavEntry> _entries(AppLocalizations localizations, bool isCashier) {
    return isCashier ? _cashierEntries() : _ownerEntries(localizations);
  }

  List<SideMenuItem> _menuItems(List<_NavEntry> entries) {
    return [
      for (var i = 0; i < entries.length; i++)
        SideMenuItem(icon: entries[i].icon, title: entries[i].title, index: i),
    ];
  }

  void _select(int index, {bool closeDrawer = false}) {
    setState(() {
      _selectedIndex = index;
    });
    if (closeDrawer) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isCashier = ref.watch(settingsProvider.select((s) => s.isCashier));
    // Saat peran berganti, kembali ke halaman pertama pada menu baru.
    ref.listen<bool>(settingsProvider.select((s) => s.isCashier), (
      previous,
      next,
    ) {
      if (previous != next) {
        setState(() => _selectedIndex = 0);
      }
    });
    final entries = _entries(localizations, isCashier);

    // A role switch can shrink the menu below the current index.
    if (_selectedIndex >= entries.length) {
      _selectedIndex = 0;
    }

    final current = entries[_selectedIndex];
    final menuItems = _menuItems(entries);

    return Scaffold(
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(current, menuItems),
        tablet: _buildTabletLayout(current, menuItems),
        desktop: _buildDesktopLayout(current, menuItems),
      ),
    );
  }

  Widget _buildMobileLayout(_NavEntry current, List<SideMenuItem> menuItems) {
    return Scaffold(
      // Each screen already has its own app bar; this compact bar only hosts
      // the drawer button, so the title is not duplicated on phones.
      appBar: AppBar(
        toolbarHeight: 48,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        width: 240,
        child: SafeArea(
          bottom: false,
          child: SideMenuBar(
            currentIndex: _selectedIndex,
            items: menuItems,
            onTap: (index) => _select(index, closeDrawer: true),
            forceExpanded: true,
          ),
        ),
      ),
      // Banner diletakkan di bawah AppBar agar tidak menutupi status bar.
      body: Column(
        children: [
          const AuditFailureBanner(),
          Expanded(child: current.screen),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(_NavEntry current, List<SideMenuItem> menuItems) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        SideMenuBar(
          currentIndex: _selectedIndex,
          items: menuItems,
          onTap: _select,
        ),
        Expanded(
          child: Column(
            children: [
              Breadcrumb(
                items: [
                  BreadcrumbItem(title: localizations.home),
                  BreadcrumbItem(title: current.title),
                ],
              ),
              const AuditFailureBanner(),
              Expanded(child: current.screen),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(_NavEntry current, List<SideMenuItem> menuItems) {
    final localizations = AppLocalizations.of(context)!;
    return Row(
      children: [
        SideMenuBar(
          currentIndex: _selectedIndex,
          items: menuItems,
          onTap: _select,
          isCollapsed: _isSidebarCollapsed,
        ),
        Expanded(
          child: Column(
            children: [
              Breadcrumb(
                items: [
                  BreadcrumbItem(title: localizations.home),
                  BreadcrumbItem(title: current.title),
                ],
              ),
              const AuditFailureBanner(),
              Expanded(child: current.screen),
            ],
          ),
        ),
      ],
    );
  }
}
