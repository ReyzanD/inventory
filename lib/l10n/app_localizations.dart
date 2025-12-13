import 'package:flutter/material.dart';

/// Base class untuk lokalization
abstract class AppLocalizations {
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  // Settings Screen
  String get settings;
  String get appSettings;
  String get language;
  String get theme;
  String get notifications;
  String get inventory;
  String get display;
  String get other;

  // Language
  String get selectLanguage;
  String get bahasaIndonesia;
  String get english;

  // Theme
  String get selectTheme;
  String get lightTheme;
  String get darkTheme;
  String get systemTheme;
  String get primaryColor;

  // Notifications
  String get lowStockNotifications;
  String get expiryNotifications;
  String get transactionNotifications;

  // Inventory Settings
  String get defaultLowStockThreshold;
  String get defaultLowStockItemsThreshold;
  String get thresholdDescription;

  // Display Settings
  String get dateFormat;
  String get currencySymbol;
  String get currencyLocale;

  // Other Settings
  String get autoBackup;
  String get autoBackupInterval;
  String get soundEffects;
  String get hapticFeedback;
  String get days;

  // Actions
  String get save;
  String get cancel;
  String get reset;
  String get resetToDefault;
  String get savedSuccessfully;
  String get resetSuccessfully;

  // Common
  String get enabled;
  String get disabled;
  String get currentValue;

  // Screen Titles
  String get dashboard;
  String get products;
  String get pos;
  String get transactionHistory;
  String get reports;
  String get suppliers;
  String get scanItem;

  // Common Actions
  String get retry;
  String get delete;
  String get deleteItem;
  String get deleteProduct;
  String get edit;
  String get add;
  String get search;
  String get filter;
  String get sort;
  String get loading;
  String get error;
  String get noData;
  String get noItemsFound;
  String get noProductsFound;

  // Dashboard
  String get inventoryDistributionByCategory;
  String get inventoryStatus;
  String get totalItems;
  String get totalProducts;
  String get lowStockItems;
  String get financialSummary;
  String get totalInventoryCost;
  String get potentialRevenue;
  String get potentialProfit;
  String get topInventoryItems;
  String get topProducts;

  // Inventory
  String get loadingInventoryItems;
  String get unableToLoadInventory;
  String get itemDeleted;
  String get tapToCreateFirstItem;

  // Products
  String get loadingProducts;
  String get unableToLoadProducts;
  String get tapToCreateFirstProduct;

  // Messages
  String get areYouSure;
  String get thisActionCannotBeUndone;
  String get home;

  // POS
  String get posSystem;
  String get transactionCompleted;
  String get total;
  String get clear;
  String get processTransaction;
  String get cartCleared;
  String get subtotal;

  // Transaction History
  String get allTransactions;
  String get additions;
  String get deductions;
  String get transfers;

  // Inventory/Product Labels
  String get cost;
  String get sell;
  String get cogs;
  String get profit;
  String get components;
  String get componentsCount;

  // Common Widgets
  String get tryAgain;
  String get selectDateRange;
  String get allCategories;
  String get addComponent;
  String get pleaseSelectInventoryItem;
  String get editComponent;

  // Dashboard Stats
  String get inventoryItems;
  String get totalValue;
  String get lowStock;

  // Chart Labels
  String get inventoryDashboard;
  String get inventoryLevels;
  String get lowStockAlert;
  String get profitMarginAnalysis;
  String get sellingPrice;
  String get margin;
  String get topItemsByInventoryValue;
  String get itemsExpiringSoon;
  String get noProfitMarginDataAvailable;
  String get noInventoryValueDataAvailable;
  String noItemsExpiringInDays(int daysAhead);
  String get criticalExpiry;
  String get warningExpiry;
  String get cautionExpiry;
  String get noDataAvailableForChart;
  String get allItemsInGoodStock;
  String get lowStockThreshold;
  String get daysAbbreviation;

  // Add/Edit Inventory Item
  String get editInventoryItem;
  String get addInventoryItem;
  String get itemName;
  String get description;
  String get quantity;
  String get unit;
  String get costPerUnit;
  String get sellingPricePerUnit;
  String get lowStockThresholdLabel;
  String get lowStockThresholdHint;
  String get expiryDate;
  String get noExpiryDateSet;
  String expiresOn(int day, int month, int year);
  String get inventoryItemUpdatedSuccessfully;
  String get inventoryItemAddedSuccessfully;
  String get updateItem;
  String get addItem;
  String get failedToSaveInventoryItem;

  // Add/Edit Product
  String get editProduct;
  String get createProduct;
  String get productName;
  String get category;
  String get productComponents;
  String get selectedComponents;
  String get pleaseAddAtLeastOneComponent;
  String get productUpdatedSuccessfully;
  String get productCreatedSuccessfully;
  String get updateProduct;
  String get createProductButton;
  String get failedToSaveProduct;
}

/// Bahasa Indonesia
class AppLocalizationsId extends AppLocalizations {
  @override
  String get settings => 'Pengaturan';
  @override
  String get appSettings => 'Pengaturan Aplikasi';
  @override
  String get language => 'Bahasa';
  @override
  String get theme => 'Tema';
  @override
  String get notifications => 'Notifikasi';
  @override
  String get inventory => 'Inventori';
  @override
  String get display => 'Tampilan';
  @override
  String get other => 'Lainnya';

  @override
  String get selectLanguage => 'Pilih Bahasa';
  @override
  String get bahasaIndonesia => 'Bahasa Indonesia';
  @override
  String get english => 'English';

  @override
  String get selectTheme => 'Pilih Tema';
  @override
  String get lightTheme => 'Terang';
  @override
  String get darkTheme => 'Gelap';
  @override
  String get systemTheme => 'Sesuai Sistem';
  @override
  String get primaryColor => 'Warna Utama';

  @override
  String get lowStockNotifications => 'Notifikasi Stok Rendah';
  @override
  String get expiryNotifications => 'Notifikasi Kadaluarsa';
  @override
  String get transactionNotifications => 'Notifikasi Transaksi';

  @override
  String get defaultLowStockThreshold => 'Batas Stok Rendah Default';
  @override
  String get defaultLowStockItemsThreshold => 'Batas Item Stok Rendah Default';
  @override
  String get thresholdDescription => 'Nilai default untuk item inventori baru';

  @override
  String get dateFormat => 'Format Tanggal';
  @override
  String get currencySymbol => 'Simbol Mata Uang';
  @override
  String get currencyLocale => 'Lokalisasi Mata Uang';

  @override
  String get autoBackup => 'Backup Otomatis';
  @override
  String get autoBackupInterval => 'Interval Backup Otomatis';
  @override
  String get soundEffects => 'Efek Suara';
  @override
  String get hapticFeedback => 'Getaran';
  @override
  String get days => 'hari';

  @override
  String get save => 'Simpan';
  @override
  String get cancel => 'Batal';
  @override
  String get reset => 'Reset';
  @override
  String get resetToDefault => 'Reset ke Default';
  @override
  String get savedSuccessfully => 'Pengaturan berhasil disimpan';
  @override
  String get resetSuccessfully => 'Pengaturan berhasil direset';

  @override
  String get enabled => 'Diaktifkan';
  @override
  String get disabled => 'Dinonaktifkan';
  @override
  String get currentValue => 'Nilai saat ini';

  @override
  String get dashboard => 'Dashboard';
  @override
  String get products => 'Produk';
  @override
  String get pos => 'POS';
  @override
  String get transactionHistory => 'Riwayat Transaksi';
  @override
  String get reports => 'Laporan';
  @override
  String get suppliers => 'Supplier';
  @override
  String get scanItem => 'Pindai Item';

  @override
  String get retry => 'Coba Lagi';
  @override
  String get delete => 'Hapus';
  @override
  String get deleteItem => 'Hapus Item';
  @override
  String get deleteProduct => 'Hapus Produk';
  @override
  String get edit => 'Edit';
  @override
  String get add => 'Tambah';
  @override
  String get search => 'Cari';
  @override
  String get filter => 'Filter';
  @override
  String get sort => 'Urutkan';
  @override
  String get loading => 'Memuat...';
  @override
  String get error => 'Error';
  @override
  String get noData => 'Tidak ada data';
  @override
  String get noItemsFound => 'Tidak ada item ditemukan';
  @override
  String get noProductsFound => 'Tidak ada produk ditemukan';

  @override
  String get inventoryDistributionByCategory =>
      'Distribusi Inventori berdasarkan Kategori';
  @override
  String get inventoryStatus => 'Status Inventori';
  @override
  String get totalItems => 'Total Item';
  @override
  String get totalProducts => 'Total Produk';
  @override
  String get lowStockItems => 'Item Stok Rendah';
  @override
  String get financialSummary => 'Ringkasan Keuangan';
  @override
  String get totalInventoryCost => 'Total Biaya Inventori';
  @override
  String get potentialRevenue => 'Pendapatan Potensial';
  @override
  String get potentialProfit => 'Keuntungan Potensial';
  @override
  String get topInventoryItems => 'Item Inventori Teratas';
  @override
  String get topProducts => 'Produk Teratas';

  @override
  String get loadingInventoryItems => 'Memuat item inventori...';
  @override
  String get unableToLoadInventory => 'Tidak dapat memuat inventori.';
  @override
  String get itemDeleted => 'Item dihapus';
  @override
  String get tapToCreateFirstItem =>
      'Ketuk tombol + untuk membuat item pertama Anda';

  @override
  String get loadingProducts => 'Memuat produk...';
  @override
  String get unableToLoadProducts => 'Tidak dapat memuat produk.';
  @override
  String get tapToCreateFirstProduct =>
      'Ketuk tombol + untuk membuat produk pertama Anda';

  @override
  String get areYouSure => 'Apakah Anda yakin?';
  @override
  String get thisActionCannotBeUndone => 'Tindakan ini tidak dapat dibatalkan';
  @override
  String get home => 'Beranda';

  @override
  String get posSystem => 'Sistem POS';
  @override
  String get transactionCompleted => 'Transaksi selesai! Total:';
  @override
  String get total => 'Total';
  @override
  String get clear => 'Hapus';
  @override
  String get processTransaction => 'Proses Transaksi';

  @override
  String get allTransactions => 'Semua Transaksi';
  @override
  String get additions => 'Penambahan';
  @override
  String get deductions => 'Pengurangan';
  @override
  String get transfers => 'Transfer';

  @override
  String get cartCleared => 'Keranjang dikosongkan';
  @override
  String get subtotal => 'Subtotal:';

  @override
  String get cost => 'Biaya:';
  @override
  String get sell => 'Jual:';
  @override
  String get cogs => 'COGS:';
  @override
  String get profit => 'keuntungan';
  @override
  String get components => 'komponen';
  @override
  String get componentsCount => 'Komponen';

  @override
  String get tryAgain => 'Coba Lagi';
  @override
  String get selectDateRange => 'Pilih Rentang Tanggal';
  @override
  String get allCategories => 'Semua Kategori';
  @override
  String get addComponent => 'Tambah Komponen';
  @override
  String get pleaseSelectInventoryItem => 'Silakan pilih item inventori';
  @override
  String get editComponent => 'Edit Komponen';

  @override
  String get inventoryItems => 'Item Inventori';
  @override
  String get totalValue => 'Total Nilai';
  @override
  String get lowStock => 'Stok Rendah';

  @override
  String get inventoryDashboard => 'Dashboard Inventori';
  @override
  String get inventoryLevels => 'Tingkat Inventori';
  @override
  String get lowStockAlert => 'Peringatan Stok Rendah';
  @override
  String get profitMarginAnalysis => 'Analisis Margin Keuntungan (10 Teratas)';
  @override
  String get sellingPrice => 'Harga Jual';
  @override
  String get margin => 'Margin';
  @override
  String get topItemsByInventoryValue =>
      '10 Item Teratas berdasarkan Nilai Inventori';
  @override
  String get itemsExpiringSoon =>
      'Item yang Akan Kadaluarsa (30 Hari ke Depan)';
  @override
  String get noProfitMarginDataAvailable =>
      'Tidak ada data margin keuntungan tersedia';
  @override
  String get noInventoryValueDataAvailable =>
      'Tidak ada data nilai inventori tersedia';
  @override
  String noItemsExpiringInDays(int daysAhead) =>
      'Tidak ada item yang akan kadaluarsa dalam $daysAhead hari ke depan';
  @override
  String get criticalExpiry => 'Kritis (< 7 hari)';
  @override
  String get warningExpiry => 'Peringatan (7-14 hari)';
  @override
  String get cautionExpiry => 'Hati-hati (15-30 hari)';
  @override
  String get noDataAvailableForChart => 'Tidak ada data tersedia untuk grafik';
  @override
  String get allItemsInGoodStock => 'Semua item dalam stok yang baik!';
  @override
  String get lowStockThreshold => '< 10';
  @override
  String get daysAbbreviation => 'h';

  @override
  String get editInventoryItem => 'Edit Item Inventori';
  @override
  String get addInventoryItem => 'Tambah Item Inventori';
  @override
  String get itemName => 'Nama Item';
  @override
  String get description => 'Deskripsi';
  @override
  String get quantity => 'Jumlah';
  @override
  String get unit => 'Satuan';
  @override
  String get costPerUnit => 'Biaya per Satuan';
  @override
  String get sellingPricePerUnit => 'Harga Jual per Satuan';
  @override
  String get lowStockThresholdLabel => 'Batas Stok Rendah';
  @override
  String get lowStockThresholdHint =>
      'Masukkan jumlah minimum sebelum peringatan';
  @override
  String get expiryDate => 'Tanggal Kadaluarsa';
  @override
  String get noExpiryDateSet => 'Tidak ada tanggal kadaluarsa yang ditetapkan';
  @override
  String expiresOn(int day, int month, int year) =>
      'Kadaluarsa: $day/$month/$year';
  @override
  String get inventoryItemUpdatedSuccessfully =>
      'Item inventori berhasil diperbarui';
  @override
  String get inventoryItemAddedSuccessfully =>
      'Item inventori berhasil ditambahkan';
  @override
  String get updateItem => 'Perbarui Item';
  @override
  String get addItem => 'Tambah Item';
  @override
  String get failedToSaveInventoryItem => 'Gagal menyimpan item inventori';

  @override
  String get editProduct => 'Edit Produk';
  @override
  String get createProduct => 'Buat Produk';
  @override
  String get productName => 'Nama Produk';
  @override
  String get category => 'Kategori';
  @override
  String get productComponents => 'Komponen Produk';
  @override
  String get selectedComponents => 'Komponen yang Dipilih';
  @override
  String get pleaseAddAtLeastOneComponent =>
      'Harap tambahkan setidaknya satu komponen';
  @override
  String get productUpdatedSuccessfully => 'Produk berhasil diperbarui';
  @override
  String get productCreatedSuccessfully => 'Produk berhasil dibuat';
  @override
  String get updateProduct => 'Perbarui Produk';
  @override
  String get createProductButton => 'Buat Produk';
  @override
  String get failedToSaveProduct => 'Gagal menyimpan produk';
}

/// English
class AppLocalizationsEn extends AppLocalizations {
  @override
  String get settings => 'Settings';
  @override
  String get appSettings => 'App Settings';
  @override
  String get language => 'Language';
  @override
  String get theme => 'Theme';
  @override
  String get notifications => 'Notifications';
  @override
  String get inventory => 'Inventory';
  @override
  String get display => 'Display';
  @override
  String get other => 'Other';

  @override
  String get selectLanguage => 'Select Language';
  @override
  String get bahasaIndonesia => 'Bahasa Indonesia';
  @override
  String get english => 'English';

  @override
  String get selectTheme => 'Select Theme';
  @override
  String get lightTheme => 'Light';
  @override
  String get darkTheme => 'Dark';
  @override
  String get systemTheme => 'System';
  @override
  String get primaryColor => 'Primary Color';

  @override
  String get lowStockNotifications => 'Low Stock Notifications';
  @override
  String get expiryNotifications => 'Expiry Notifications';
  @override
  String get transactionNotifications => 'Transaction Notifications';

  @override
  String get defaultLowStockThreshold => 'Default Low Stock Threshold';
  @override
  String get defaultLowStockItemsThreshold =>
      'Default Low Stock Items Threshold';
  @override
  String get thresholdDescription => 'Default value for new inventory items';

  @override
  String get dateFormat => 'Date Format';
  @override
  String get currencySymbol => 'Currency Symbol';
  @override
  String get currencyLocale => 'Currency Locale';

  @override
  String get autoBackup => 'Auto Backup';
  @override
  String get autoBackupInterval => 'Auto Backup Interval';
  @override
  String get soundEffects => 'Sound Effects';
  @override
  String get hapticFeedback => 'Haptic Feedback';
  @override
  String get days => 'days';

  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get reset => 'Reset';
  @override
  String get resetToDefault => 'Reset to Default';
  @override
  String get savedSuccessfully => 'Settings saved successfully';
  @override
  String get resetSuccessfully => 'Settings reset successfully';

  @override
  String get enabled => 'Enabled';
  @override
  String get disabled => 'Disabled';
  @override
  String get currentValue => 'Current value';

  @override
  String get dashboard => 'Dashboard';
  @override
  String get products => 'Products';
  @override
  String get pos => 'POS';
  @override
  String get transactionHistory => 'Transaction History';
  @override
  String get reports => 'Reports';
  @override
  String get suppliers => 'Suppliers';
  @override
  String get scanItem => 'Scan Item';

  @override
  String get retry => 'Retry';
  @override
  String get delete => 'Delete';
  @override
  String get deleteItem => 'Delete Item';
  @override
  String get deleteProduct => 'Delete Product';
  @override
  String get edit => 'Edit';
  @override
  String get add => 'Add';
  @override
  String get search => 'Search';
  @override
  String get filter => 'Filter';
  @override
  String get sort => 'Sort';
  @override
  String get loading => 'Loading...';
  @override
  String get error => 'Error';
  @override
  String get noData => 'No data';
  @override
  String get noItemsFound => 'No items found';
  @override
  String get noProductsFound => 'No products found';

  @override
  String get inventoryDistributionByCategory =>
      'Inventory Distribution by Category';
  @override
  String get inventoryStatus => 'Inventory Status';
  @override
  String get totalItems => 'Total Items';
  @override
  String get totalProducts => 'Total Products';
  @override
  String get lowStockItems => 'Low Stock Items';
  @override
  String get financialSummary => 'Financial Summary';
  @override
  String get totalInventoryCost => 'Total Inventory Cost';
  @override
  String get potentialRevenue => 'Potential Revenue';
  @override
  String get potentialProfit => 'Potential Profit';
  @override
  String get topInventoryItems => 'Top Inventory Items';
  @override
  String get topProducts => 'Top Products';

  @override
  String get loadingInventoryItems => 'Loading inventory items...';
  @override
  String get unableToLoadInventory => 'Unable to load inventory.';
  @override
  String get itemDeleted => 'Item deleted';
  @override
  String get tapToCreateFirstItem =>
      'Tap the + button to create your first item';

  @override
  String get loadingProducts => 'Loading products...';
  @override
  String get unableToLoadProducts => 'Unable to load products.';
  @override
  String get tapToCreateFirstProduct =>
      'Tap the + button to create your first product';

  @override
  String get areYouSure => 'Are you sure?';
  @override
  String get thisActionCannotBeUndone => 'This action cannot be undone';
  @override
  String get home => 'Home';

  @override
  String get posSystem => 'POS System';
  @override
  String get transactionCompleted => 'Transaction completed! Total:';
  @override
  String get total => 'Total';
  @override
  String get clear => 'Clear';
  @override
  String get processTransaction => 'Process Transaction';

  @override
  String get allTransactions => 'All Transactions';
  @override
  String get additions => 'Additions';
  @override
  String get deductions => 'Deductions';
  @override
  String get transfers => 'Transfers';

  @override
  String get cartCleared => 'Cart cleared';
  @override
  String get subtotal => 'Subtotal:';

  @override
  String get cost => 'Cost:';
  @override
  String get sell => 'Sell:';
  @override
  String get cogs => 'COGS:';
  @override
  String get profit => 'profit';
  @override
  String get components => 'components';
  @override
  String get componentsCount => 'Components';

  @override
  String get tryAgain => 'Try Again';
  @override
  String get selectDateRange => 'Select Date Range';
  @override
  String get allCategories => 'All Categories';
  @override
  String get addComponent => 'Add Component';
  @override
  String get pleaseSelectInventoryItem => 'Please select an inventory item';
  @override
  String get editComponent => 'Edit Component';

  @override
  String get inventoryItems => 'Inventory Items';
  @override
  String get totalValue => 'Total Value';
  @override
  String get lowStock => 'Low Stock';

  @override
  String get inventoryDashboard => 'Inventory Dashboard';
  @override
  String get inventoryLevels => 'Inventory Levels';
  @override
  String get lowStockAlert => 'Low Stock Alert';
  @override
  String get profitMarginAnalysis => 'Profit Margin Analysis (Top 10)';
  @override
  String get sellingPrice => 'Selling Price';
  @override
  String get margin => 'Margin';
  @override
  String get topItemsByInventoryValue => 'Top 10 Items by Inventory Value';
  @override
  String get itemsExpiringSoon => 'Items Expiring Soon (Next 30 Days)';
  @override
  String get noProfitMarginDataAvailable => 'No profit margin data available';
  @override
  String get noInventoryValueDataAvailable =>
      'No inventory value data available';
  @override
  String noItemsExpiringInDays(int daysAhead) =>
      'No items expiring in the next $daysAhead days';
  @override
  String get criticalExpiry => 'Critical (< 7 days)';
  @override
  String get warningExpiry => 'Warning (7-14 days)';
  @override
  String get cautionExpiry => 'Caution (15-30 days)';
  @override
  String get noDataAvailableForChart => 'No data available for chart';
  @override
  String get allItemsInGoodStock => 'All items in good stock!';
  @override
  String get lowStockThreshold => '< 10';
  @override
  String get daysAbbreviation => 'd';

  @override
  String get editInventoryItem => 'Edit Inventory Item';
  @override
  String get addInventoryItem => 'Add Inventory Item';
  @override
  String get itemName => 'Item Name';
  @override
  String get description => 'Description';
  @override
  String get quantity => 'Quantity';
  @override
  String get unit => 'Unit';
  @override
  String get costPerUnit => 'Cost Per Unit';
  @override
  String get sellingPricePerUnit => 'Selling Price Per Unit';
  @override
  String get lowStockThresholdLabel => 'Low Stock Threshold';
  @override
  String get lowStockThresholdHint => 'Enter minimum quantity before alert';
  @override
  String get expiryDate => 'Expiry Date';
  @override
  String get noExpiryDateSet => 'No expiry date set';
  @override
  String expiresOn(int day, int month, int year) =>
      'Expires: $day/$month/$year';
  @override
  String get inventoryItemUpdatedSuccessfully =>
      'Inventory item updated successfully';
  @override
  String get inventoryItemAddedSuccessfully =>
      'Inventory item added successfully';
  @override
  String get updateItem => 'Update Item';
  @override
  String get addItem => 'Add Item';
  @override
  String get failedToSaveInventoryItem => 'Failed to save inventory item';

  @override
  String get editProduct => 'Edit Product';
  @override
  String get createProduct => 'Create Product';
  @override
  String get productName => 'Product Name';
  @override
  String get category => 'Category';
  @override
  String get productComponents => 'Product Components';
  @override
  String get selectedComponents => 'Selected Components';
  @override
  String get pleaseAddAtLeastOneComponent =>
      'Please add at least one component';
  @override
  String get productUpdatedSuccessfully => 'Product updated successfully';
  @override
  String get productCreatedSuccessfully => 'Product created successfully';
  @override
  String get updateProduct => 'Update Product';
  @override
  String get createProductButton => 'Create Product';
  @override
  String get failedToSaveProduct => 'Failed to save product';
}

/// Localizations Delegate
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['id', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    switch (locale.languageCode) {
      case 'id':
        return AppLocalizationsId();
      case 'en':
      default:
        return AppLocalizationsEn();
    }
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => true;
}
