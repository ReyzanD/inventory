// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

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
  String get notificationJustNow => 'Baru saja';

  @override
  String notificationMinutesAgo(int count) {
    return '$count menit lalu';
  }

  @override
  String notificationHoursAgo(int count) {
    return '$count jam lalu';
  }

  @override
  String notificationDaysAgo(int count) {
    return '$count hari lalu';
  }

  @override
  String get notificationViewStock => 'Lihat Bahan';

  @override
  String get notificationLowStockTitle => 'Stok Menipis';

  @override
  String notificationLowStockMessage(
    String itemName,
    String quantity,
    String unit,
    String threshold,
  ) {
    return '$itemName stoknya tinggal $quantity $unit (batas minimum: $threshold $unit)';
  }

  @override
  String get notificationLowMarginTitle => 'Margin Produk Tidak Sehat';

  @override
  String get notificationLowMarginZeroDifference => 'tidak ada laba per unit';

  @override
  String notificationLowMarginLossDiff(String amount) {
    return 'rugi $amount per unit';
  }

  @override
  String notificationLowMarginMessage(
    String itemName,
    String sellingPrice,
    String cogs,
    String difference,
  ) {
    return '$itemName dijual $sellingPrice sementara HPP $cogs: $difference.';
  }

  @override
  String get notificationExpiryTitle => 'Peringatan Kedaluwarsa';

  @override
  String notificationExpiryMessage(String itemName, String date) {
    return '$itemName kedaluwarsa pada $date';
  }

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
  String get cartCleared => 'Keranjang dikosongkan';

  @override
  String get subtotal => 'Subtotal:';

  @override
  String get cart => 'Keranjang';

  @override
  String get emptyCart => 'Keranjang Kosong';

  @override
  String get addProductsToStartTransaction =>
      'Tambahkan produk untuk memulai transaksi';

  @override
  String get cancelTransaction => 'Batalkan Transaksi?';

  @override
  String get cancelTransactionConfirmation =>
      'Apakah Anda yakin ingin membatalkan transaksi ini?';

  @override
  String get cancelTransactionDescription =>
      'Transaksi akan dihapus dan inventory akan dikembalikan.';

  @override
  String get yesCancel => 'Ya, Batalkan';

  @override
  String get transactionCancelled => 'Transaksi berhasil dibatalkan';

  @override
  String get failedToCancelTransaction => 'Gagal membatalkan transaksi';

  @override
  String get selectPaymentMethod => 'Pilih Metode Pembayaran';

  @override
  String get paymentMethodCash => 'Tunai';

  @override
  String get paymentMethodCard => 'Kartu';

  @override
  String get paymentMethodTransfer => 'Transfer';

  @override
  String get paymentMethodEWallet => 'E-Wallet';

  @override
  String get paymentMethodOther => 'Lain-lain';

  @override
  String get tax => 'Pajak';

  @override
  String get discount => 'Diskon';

  @override
  String get taxPercent => 'Pajak (%)';

  @override
  String get discountRupiah => 'Diskon (Rp)';

  @override
  String get processTransactionButton => 'PROSES TRANSAKSI';

  @override
  String get items => 'item';

  @override
  String get item => 'item';

  @override
  String get remove => 'Hapus';

  @override
  String get noTransactionsToExport => 'Tidak ada transaksi untuk diekspor';

  @override
  String get exportTransactions => 'Ekspor Transaksi';

  @override
  String get readyToExport => 'Siap untuk diekspor:';

  @override
  String get transactions => 'transaksi';

  @override
  String get continueButton => 'Lanjutkan';

  @override
  String get exportFormat => 'Format Ekspor';

  @override
  String get commaSeparatedValues => 'Nilai yang dipisahkan koma';

  @override
  String get javascriptObjectNotation => 'Notasi Objek JavaScript';

  @override
  String get chooseExportMethod => 'Pilih cara Anda ingin mengekspor file:';

  @override
  String get saveFile => 'Simpan File';

  @override
  String get share => 'Bagikan';

  @override
  String get fileSavedTo => 'File disimpan ke:';

  @override
  String get exportedTransactionsSuccessfully => 'Berhasil mengekspor';

  @override
  String get failedToExportTransactions => 'Gagal mengekspor transaksi';

  @override
  String get selectProductsFile => 'Pilih File Produk';

  @override
  String get invalidJsonFormat =>
      'Format JSON tidak valid. Diharapkan array produk.';

  @override
  String get unsupportedFileFormat =>
      'Format file tidak didukung. Silakan gunakan CSV atau JSON.';

  @override
  String get noValidProductsFound =>
      'Tidak ada produk valid yang ditemukan dalam file';

  @override
  String get successfullyImportedProducts => 'Berhasil mengimpor';

  @override
  String get failedToImportProducts => 'Gagal mengimpor produk';

  @override
  String get productAdded => 'Produk ditambahkan:';

  @override
  String get noProductsWithoutBarcode =>
      'Tidak ada produk tanpa barcode ditemukan';

  @override
  String get barcodeAssignedAndAddedToCart => 'Barcode ditetapkan ke';

  @override
  String get failedToAssignBarcode => 'Gagal menetapkan barcode';

  @override
  String get failedToScanBarcode => 'Gagal memindai barcode';

  @override
  String get scanBarcode => 'Pindai Barcode';

  @override
  String productAlreadyInCart(String productName) {
    return '$productName sudah ada di keranjang. Hapus untuk menambahkan lagi.';
  }

  @override
  String get transactionList => 'Daftar Transaksi';

  @override
  String get repeatLastTransaction => 'Ulangi Transaksi Terakhir';

  @override
  String get noPreviousTransaction => 'Belum ada transaksi untuk diulang.';

  @override
  String lastTransactionRepeated(String orderNumber) {
    return 'Transaksi $orderNumber diulang ke keranjang.';
  }

  @override
  String get importProducts => 'Impor Produk';

  @override
  String get exportTransactionsTooltip => 'Ekspor Transaksi';

  @override
  String get moreOptions => 'Opsi Lainnya';

  @override
  String get posProductsRefreshed => 'Produk POS diperbarui';

  @override
  String get posProductsSynced => 'Produk POS disinkronkan dengan inventori';

  @override
  String get failedToSync => 'Gagal menyinkronkan:';

  @override
  String get clearAllProducts => 'Hapus Semua Produk';

  @override
  String get clearAllProductsConfirmation =>
      'Apakah Anda yakin ingin menghapus semua produk dari POS?';

  @override
  String get clearAllProductsDescription =>
      'Tindakan ini tidak dapat dibatalkan.';

  @override
  String get clearAll => 'Hapus Semua';

  @override
  String get allPosProductsCleared => 'Semua produk POS dihapus';

  @override
  String get failedToClear => 'Gagal menghapus:';

  @override
  String get refreshProducts => 'Perbarui Produk';

  @override
  String get syncWithInventory => 'Sinkronkan dengan Inventori';

  @override
  String get clearAllProductsMenu => 'Hapus Semua Produk';

  @override
  String get noProductsImported => 'Tidak Ada Produk yang Diimpor';

  @override
  String get importProductsFromInventory =>
      'Impor produk dari aplikasi inventori untuk memulai';

  @override
  String get useImportButtonInAppBar =>
      'Gunakan tombol impor di bilah aplikasi untuk mengimpor produk';

  @override
  String get ok => 'OK';

  @override
  String get importProductsButton => 'Impor Produk';

  @override
  String get noProductsAvailable => 'Tidak ada produk tersedia';

  @override
  String get searchProducts => 'Cari produk...';

  @override
  String get allTransactions => 'Semua Transaksi';

  @override
  String get additions => 'Penambahan';

  @override
  String get deductions => 'Pengurangan';

  @override
  String get transfers => 'Transfer';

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
  String noItemsExpiringInDays(int daysAhead) {
    return 'Tidak ada item yang akan kadaluarsa dalam $daysAhead hari ke depan';
  }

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
  String get inventoryDescriptionHint => 'Contoh: kopi sangrai kemasan 1 kg';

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
  String expiresOn(int day, int month, int year) {
    return 'Kadaluarsa: $day/$month/$year';
  }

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

  @override
  String get inventoryCostSummary => 'Ringkasan Biaya Inventori';

  @override
  String get today => 'Hari Ini';

  @override
  String get thisWeek => 'Minggu Ini';

  @override
  String get thisMonth => 'Bulan Ini';

  @override
  String get thisYear => 'Tahun Ini';

  @override
  String get currentInventoryValueTooltip =>
      'Nilai inventori saat ini (apa yang saat ini ada di stok)';

  @override
  String get potentialRevenueTooltip =>
      'Nilai jual stok saat ini: jumlah tersisa x harga jual per satuan. Tidak terpengaruh menghapus produk.';

  @override
  String get potentialProfitTooltip =>
      'Keuntungan potensial = Pendapatan Potensial - Total Biaya Inventori';

  @override
  String get searchHint => 'Cari...';

  @override
  String get noItemsMatchSearch =>
      'Tidak ada item yang cocok dengan pencarian Anda';

  @override
  String get tryAdjustingSearch =>
      'Coba sesuaikan pencarian atau kriteria filter Anda';

  @override
  String get selectCategory => 'Pilih Kategori';

  @override
  String get addNewCategory => 'Tambah Kategori Baru';

  @override
  String get addNewCategoryMenu => 'Tambah Kategori Baru...';

  @override
  String get categoryName => 'Nama Kategori';

  @override
  String get enterCategoryName => 'Masukkan nama kategori';

  @override
  String get sortBy => 'Urutkan Berdasarkan';

  @override
  String get backupRestore => 'Backup & Restore';

  @override
  String get backupRestoreSubtitle =>
      'Seluruh database dan pengaturan aplikasi';

  @override
  String get backupData => 'Backup Data';

  @override
  String get restoreData => 'Restore Data';

  @override
  String get exportData => 'Ekspor Data';

  @override
  String get importData => 'Impor Data';

  @override
  String get importPosTransactions => 'Impor Transaksi POS';

  @override
  String get status => 'Status';

  @override
  String get backupDataDescription =>
      'Buat satu file berisi seluruh database (stok, produk, transaksi, pengeluaran) dan pengaturan aplikasi.';

  @override
  String get restoreDataDescription =>
      'Pulihkan data dari file backup. Data saat ini baru diganti setelah aplikasi dibuka ulang.';

  @override
  String get createBackupFile => 'Buat File Backup';

  @override
  String get chooseBackupFile => 'Pilih File Backup';

  @override
  String get backupInProgress => 'Membuat backup...';

  @override
  String get restoreInProgress => 'Menyiapkan restore...';

  @override
  String get backupCreatedSuccessfully => 'File backup berhasil dibuat.';

  @override
  String get failedToCreateBackup => 'Gagal membuat backup';

  @override
  String get failedToRestoreBackup => 'Gagal memulihkan data';

  @override
  String get restoreConfirmTitle => 'Pulihkan data dari backup?';

  @override
  String get restoreConfirmWarning =>
      'Semua data saat ini akan diganti dengan isi backup. Salinan pengaman database dibuat otomatis sebelum restore.';

  @override
  String get backupCreatedAtLabel => 'Dibuat';

  @override
  String get backupAppVersionLabel => 'Versi aplikasi';

  @override
  String get restoreNow => 'Restore';

  @override
  String get restoreReadyTitle => 'Restore siap';

  @override
  String get restoreReadyMessage =>
      'Tutup lalu buka kembali BonInv untuk menerapkan restore. Jangan menambah data sebelum aplikasi dibuka ulang.';

  @override
  String get understood => 'Mengerti';

  @override
  String get lastBackupLabel => 'Backup terakhir';

  @override
  String get neverBackedUp => 'Belum pernah';

  @override
  String backupSavedTo(String path) {
    return 'Backup disimpan di $path';
  }

  @override
  String get noLocalBackupsFound => 'Belum ada file backup ditemukan';

  @override
  String get noLocalBackupsHint =>
      'Letakkan file backup (.zip) di folder Download, lalu coba lagi.';

  @override
  String get autoBackupHint =>
      'Berjalan otomatis saat aplikasi dibuka. Atur interval di Pengaturan.';

  @override
  String get openSettings => 'Buka Pengaturan';

  @override
  String get restoreDataHint =>
      'Data saat ini akan ditimpa isi backup. Setelah restore, tutup lalu buka kembali aplikasi.';

  @override
  String get notABackupFile =>
      'File yang dipilih bukan backup BonInv yang valid.';

  @override
  String get importPosTransactionsDescription =>
      'Impor file transaksi POS dari aplikasi POS Android untuk memperbarui inventori.';

  @override
  String get exportingData => 'Mengekspor data...';

  @override
  String get exportCompletedSuccessfully => 'Ekspor berhasil diselesaikan!';

  @override
  String get exportFailed => 'Ekspor gagal:';

  @override
  String get pleaseSelectCsvFile => 'Silakan pilih file CSV untuk diimpor...';

  @override
  String get inventoryData => 'Data Inventori:';

  @override
  String get productsData => 'Data Produk:';

  @override
  String get close => 'Tutup';

  @override
  String get stock => 'Stok';

  @override
  String get failedToExportData => 'Gagal mengekspor data';

  @override
  String get selectInventoryItem => 'Pilih Bahan Inventori';

  @override
  String get searchInventoryItem => 'Cari Bahan Inventori';

  @override
  String get searchInventoryItemHint => 'Ketik nama bahan...';

  @override
  String get quantityNeeded => 'Jumlah Dibutuhkan';

  @override
  String get noInventoryItemsAvailable =>
      'Tidak ada bahan inventori. Tambahkan bahan terlebih dahulu.';

  @override
  String get componentAlreadyAdded =>
      'Bahan inventori ini sudah ditambahkan sebagai komponen';

  @override
  String get barcodeOptional => 'Barcode (Opsional)';

  @override
  String get productVariants => 'Varian Produk';

  @override
  String get productAddOns => 'Tambahan Produk';

  @override
  String get saveProduct => 'Simpan Produk';

  @override
  String get hppLabel => 'HPP';

  @override
  String get profitMarginLabel => 'Margin Keuntungan';

  @override
  String get stockOpnameSubtitle =>
      'Hitung stok fisik dan sesuaikan selisih dengan stok sistem.';

  @override
  String get stockOpnameSearchLabel => 'Cari bahan';

  @override
  String get stockOpnameNoteLabel => 'Catatan (opsional)';

  @override
  String get stockOpnameNoteHint => 'mis. Hitung fisik akhir bulan';

  @override
  String get stockOpnameCountedLabel => 'Dihitung';

  @override
  String stockOpnameCountedValue(int counted, int total) {
    return '$counted / $total bahan';
  }

  @override
  String get stockOpnameChangedLabel => 'Berbeda';

  @override
  String stockOpnameChangedValue(int count) {
    return '$count bahan';
  }

  @override
  String get stockOpnameDifferenceValueLabel => 'Nilai selisih';

  @override
  String get stockOpnameInvalidInput =>
      'Ada kolom stok fisik yang tidak valid. Perbaiki dulu sebelum menyimpan.';

  @override
  String get stockOpnameEmptyTitle => 'Belum ada bahan';

  @override
  String get stockOpnameEmptySubtitle =>
      'Tambahkan bahan di menu Inventori sebelum melakukan stock opname.';

  @override
  String get stockOpnameNoResultsTitle => 'Bahan tidak ditemukan';

  @override
  String get stockOpnameNoResultsSubtitle => 'Coba kata kunci lain.';

  @override
  String stockOpnameSystemStock(String quantity, String unit) {
    return 'Stok sistem: $quantity $unit';
  }

  @override
  String get stockOpnamePhysicalStock => 'Stok fisik';

  @override
  String get stockOpnameInvalidNumber => 'Angka tidak valid';

  @override
  String get stockOpnameNotCounted => 'Belum dihitung';

  @override
  String get stockOpnameMatches => 'Sesuai';

  @override
  String get stockOpnameConfirmTitle => 'Simpan Stock Opname?';

  @override
  String stockOpnameConfirmBody(int count, String difference) {
    return '$count bahan akan disesuaikan. Selisih nilai: $difference.';
  }

  @override
  String stockOpnameConfirmNote(String note) {
    return 'Catatan: $note';
  }

  @override
  String get stockOpnameConfirmHistory =>
      'Perubahan ini tercatat di riwayat stok.';

  @override
  String get stockOpnameSavedNoDifference => 'Tidak ada selisih stok.';

  @override
  String stockOpnameSaved(int count) {
    return 'Stock opname disimpan. $count bahan disesuaikan.';
  }

  @override
  String get stockOpnameSaveFailed => 'Gagal menyimpan stock opname';

  @override
  String stockOpnameSaveCount(int count) {
    return 'Simpan ($count)';
  }

  @override
  String get stockOpnameSaveNoCountTooltip =>
      'Isi minimal satu stok fisik untuk menyimpan.';

  @override
  String get stockOpnameSaveNoDifferenceTooltip =>
      'Stok fisik sama dengan stok sistem. Tidak ada selisih untuk disimpan.';

  @override
  String get stockOpnameMatch => 'Samakan';

  @override
  String get stockOpnameClearSearch => 'Hapus pencarian';

  @override
  String get stockOpnameColumnItem => 'Bahan';

  @override
  String get stockOpnameColumnSystem => 'Stok sistem';

  @override
  String get stockOpnameColumnPhysical => 'Stok fisik';

  @override
  String get stockOpnameColumnDifference => 'Selisih';

  @override
  String get stockOpnameColumnStatus => 'Status';

  @override
  String get stockOpnameDifferent => 'Selisih';

  @override
  String get startShiftTitle => 'Mulai Shift';

  @override
  String get startShiftDescription =>
      'Masukkan jumlah uang tunai di kasir saat shift dimulai. Angka ini dipakai untuk menghitung uang kas seharusnya saat tutup shift.';

  @override
  String get startShiftOpeningCashLabel => 'Modal awal (Rp)';

  @override
  String get startShiftOpeningCashHint => 'mis. 150000';

  @override
  String get startShiftOpeningCashRequired => 'Masukkan modal awal';

  @override
  String get shiftCashierTitle => 'Shift Kasir';

  @override
  String get shiftCashierSubtitle =>
      'Mulai shift dengan modal awal, lalu lihat rekap saat tutup.';

  @override
  String get shiftReloadTooltip => 'Muat ulang';

  @override
  String get shiftBackToOwner => 'Kembali ke Mode Pemilik';

  @override
  String get shiftNoActive =>
      'Belum ada shift aktif. Masukkan uang tunai yang ada di kasir saat ini (modal awal) supaya uang akhir shift bisa dihitung.';

  @override
  String get shiftOpeningCashHint => 'Contoh: 200000';

  @override
  String get shiftStartButton => 'Mulai Shift';

  @override
  String shiftCashierLabel(String name) {
    return 'Kasir: $name';
  }

  @override
  String shiftStartedAt(String time) {
    return 'Shift mulai: $time';
  }

  @override
  String get shiftTransactionsLabel => 'Transaksi';

  @override
  String get shiftItemsSoldLabel => 'Item terjual';

  @override
  String get shiftRevenueLabel => 'Pendapatan shift';

  @override
  String get shiftCogsLabel => 'HPP barang terjual';

  @override
  String get shiftGrossProfitLabel => 'Laba kotor';

  @override
  String get shiftCashSalesLabel => 'Penjualan tunai';

  @override
  String get shiftDrawerExpensesLabel => 'Pengeluaran dari kas';

  @override
  String get shiftExpectedCashLabel => 'Uang kas seharusnya';

  @override
  String get shiftCountedCashLabel => 'Uang fisik dihitung (Rp)';

  @override
  String get shiftVarianceLabel => 'Selisih kas';

  @override
  String get shiftCountedCashInvalid =>
      'Masukkan uang fisik yang valid (0 atau lebih).';

  @override
  String get shiftReportSaveFailed => 'Gagal menyimpan rekap shift';

  @override
  String get shiftHistoryTitle => 'Riwayat Shift';

  @override
  String get shiftHistorySubtitle =>
      'Shift yang sudah ditutup beserta selisih kasnya.';

  @override
  String get shiftHistoryEmpty => 'Belum ada shift yang ditutup';

  @override
  String get shiftHistoryEmptyHint =>
      'Shift muncul di sini setelah kasir menutupnya.';

  @override
  String get actionQueueTitle => 'Perlu tindakan';

  @override
  String get actionQueueSubtitle =>
      'Bahan stok menipis dan mendekati kedaluwarsa, diurutkan dari yang paling mendesak.';

  @override
  String get actionQueueEmpty => 'Stok dan tanggal kedaluwarsa aman.';

  @override
  String actionQueueLowStock(int count) {
    return '$count bahan stok menipis';
  }

  @override
  String actionQueueExpiry(int count) {
    return '$count bahan mendekati/lewat kedaluwarsa';
  }

  @override
  String get actionQueueView => 'Lihat';

  @override
  String get actionQueueRestock => 'Saran restock';

  @override
  String get restockSuggestionsTitle => 'Saran Restock';

  @override
  String get restockSuggestionsSubtitle =>
      'Perkiraan belanja dari penjualan 30 hari terakhir.';

  @override
  String get restockSuggestionsEmpty => 'Stok cukup untuk 30 hari ke depan';

  @override
  String get restockSuggestionsEmptyHint =>
      'Tidak ada bahan yang perlu dibeli berdasarkan penjualan terakhir.';

  @override
  String get restockOpenInventory => 'Buka Inventori';

  @override
  String get shiftShareReport => 'Bagikan Laporan Shift';

  @override
  String get shiftEndAndRecap => 'Akhiri Shift & Lihat Rekap';

  @override
  String get shiftShareHint =>
      'Kirim file ke pemilik (WhatsApp, email, atau drive). Pemilik mengimpornya di menu Impor Transaksi Kasir; stok pemilik ikut berkurang sesuai penjualan.';

  @override
  String get shiftStartInvalidCash =>
      'Masukkan modal awal yang valid (0 atau lebih).';

  @override
  String get shiftStartFailed => 'Gagal memulai shift';

  @override
  String get shiftRequiredBeforeSale =>
      'Mulai shift terlebih dahulu sebelum menyelesaikan transaksi.';

  @override
  String shiftStartSuccess(String amount) {
    return 'Shift dimulai dengan modal $amount.';
  }

  @override
  String get shiftRecapTitle => 'Rekap Shift';

  @override
  String get shiftRecapHint =>
      'Cocokkan uang kas seharusnya dengan uang fisik di kasir sebelum menutup shift.';

  @override
  String get shiftClose => 'Tutup Shift';

  @override
  String get shiftEndFailed => 'Gagal menutup shift';

  @override
  String get shiftEndSuccess =>
      'Shift ditutup. Mulai shift baru saat kasir kembali buka.';

  @override
  String get shiftSharedTitle => 'Shift sudah dibagikan';

  @override
  String get shiftSharedBody =>
      'Tandai shift ini selesai? Transaksi berikutnya akan dihitung sebagai shift baru.';

  @override
  String get shiftLater => 'Nanti';

  @override
  String get shiftSharedCloseSuccess =>
      'Shift ditutup. Transaksi baru akan masuk ke shift berikutnya.';

  @override
  String get shiftShareFailed => 'Gagal membagikan laporan shift';

  @override
  String get shiftFileSavedTitle => 'Laporan shift tersimpan';

  @override
  String get shiftFileSavedBody =>
      'Laporan sudah disimpan di perangkat ini. Bagikan sekarang ke pemilik supaya transaksi bisa diimpor.';

  @override
  String get shiftShareNow => 'Bagikan sekarang';

  @override
  String get shiftFileSaveFailed =>
      'Laporan shift tersimpan di aplikasi, tetapi file untuk dibagikan gagal dibuat. Coba tekan Bagikan Laporan Shift.';

  @override
  String get shiftLoadFailed => 'Gagal memuat transaksi shift';

  @override
  String get ownerPinRequiredTitle => 'PIN Pemilik diperlukan';

  @override
  String get ownerPinCreateTitle => 'Buat PIN Pemilik';

  @override
  String get ownerPinChangeTitle => 'Ganti PIN Pemilik';

  @override
  String get ownerPinSetupDescription =>
      'PIN ini diminta sebelum keluar dari mode kasir.';

  @override
  String get ownerPinExitDescription =>
      'Masukkan PIN pemilik untuk keluar dari mode kasir.';

  @override
  String get ownerPinNewLabel => 'PIN baru (minimal 4 angka)';

  @override
  String get ownerPinConfirmLabel => 'Ulangi PIN';

  @override
  String get ownerPinMinLength => 'PIN minimal 4 angka.';

  @override
  String get ownerPinMismatch => 'Ulangi PIN tidak sama.';

  @override
  String get ownerPinSaveFailed => 'Gagal menyimpan PIN. Coba lagi.';

  @override
  String get ownerPinSave => 'Simpan PIN';

  @override
  String get ownerPinWrong => 'PIN salah. Coba lagi.';

  @override
  String get ownerPinVerifyAction => 'Masuk';

  @override
  String get ownerPinNotSet => 'PIN Pemilik belum diatur';

  @override
  String get ownerPinIsSet => 'PIN Pemilik sudah diatur';

  @override
  String get ownerPinSetAction => 'Atur PIN';

  @override
  String get ownerPinChangeAction => 'Ganti PIN';

  @override
  String get ownerPinRecoveryTitle => 'Kode Pemulihan PIN';

  @override
  String get ownerPinRecoveryBody =>
      'Simpan kode ini di tempat aman. Kode hanya ditampilkan sekali dan dipakai untuk mengatur ulang PIN bila lupa.';

  @override
  String get ownerPinRecoveryCopied => 'Kode pemulihan disalin.';

  @override
  String get copyCode => 'Salin kode';

  @override
  String get ownerPinForgot => 'Lupa PIN?';

  @override
  String get ownerPinRecoveryInputLabel => 'Kode pemulihan';

  @override
  String get ownerPinRecoveryInvalid => 'Kode pemulihan salah.';

  @override
  String get ownerPinRecoveryUnavailable =>
      'PIN ini dibuat tanpa kode pemulihan. Kode pemulihan tidak tersedia.';

  @override
  String get ownerPinResetTitle => 'Atur Ulang PIN';

  @override
  String get ownerPinResetDescription =>
      'Masukkan kode pemulihan yang ditampilkan saat PIN dibuat, lalu buat PIN baru.';

  @override
  String get ownerPinResetAction => 'Atur ulang';

  @override
  String get setupWelcomeTitle => 'Selamat datang di BonInv';

  @override
  String get setupWelcomeBody =>
      'Atur sebentar saja: peran perangkat, nama toko, nama kasir (opsional), dan PIN pemilik (opsional). Semua bisa diubah nanti di Pengaturan.';

  @override
  String get setupRoleTitle => 'Perangkat ini untuk siapa?';

  @override
  String get setupOwnerTitle => 'Pemilik';

  @override
  String get setupOwnerBody => 'Kelola stok, produk, laporan, dan pengeluaran.';

  @override
  String get setupCashierTitle => 'Kasir';

  @override
  String get setupCashierBody =>
      'Hanya menjual di POS dan mengirim laporan shift.';

  @override
  String get setupStoreNameLabel => 'Nama toko';

  @override
  String get setupStoreNameHint => 'Contoh: Kopi Senja';

  @override
  String get setupCashierNameLabel => 'Nama kasir (opsional)';

  @override
  String get setupPinTitle => 'PIN pemilik (opsional)';

  @override
  String get setupPinBody =>
      'PIN ini diminta sebelum keluar dari mode kasir atau menghapus transaksi. Boleh dikosongkan.';

  @override
  String get setupPinLabel => 'PIN';

  @override
  String get setupPinConfirmLabel => 'Ulangi PIN';

  @override
  String get setupNext => 'Lanjut';

  @override
  String get setupBack => 'Kembali';

  @override
  String get setupFinish => 'Selesai';

  @override
  String get setupSkip => 'Lewati dulu';

  @override
  String get setupStoreNameRequired => 'Nama toko wajib diisi.';

  @override
  String get shiftNoTransactions => 'Belum ada transaksi pada shift ini.';

  @override
  String get shiftShareText => 'Laporan shift kasir untuk pemilik';

  @override
  String get shiftStoreFallback => 'Toko';

  @override
  String get shiftOwnerLoginTitle => 'Masuk sebagai Pemilik';

  @override
  String get shiftOwnerPinLabel => 'PIN Pemilik';

  @override
  String get shiftLogin => 'Masuk';

  @override
  String get shiftOwnerPinWrong => 'PIN pemilik salah';

  @override
  String get shiftBackToOwnerTitle => 'Kembali ke Mode Pemilik';

  @override
  String get shiftBackToOwnerBody =>
      'Perangkat ini akan membuka akses penuh pemilik. Lanjutkan?';

  @override
  String get shiftContinue => 'Lanjutkan';

  @override
  String get financialDashboardTitle => 'Dashboard Keuangan';

  @override
  String get financialDashboardSubtitle =>
      'Pendapatan, pengeluaran, dan profit pada periode ini.';

  @override
  String get financialReportsTitle => 'Laporan Keuangan';

  @override
  String get revenue => 'Pendapatan';

  @override
  String get expenses => 'Pengeluaran';

  @override
  String get expenseSingle => 'Pengeluaran';

  @override
  String get cogsShort => 'HPP';

  @override
  String get cogsFull => 'Harga Pokok Penjualan (HPP)';

  @override
  String get grossProfit => 'Laba Kotor';

  @override
  String get netProfit => 'Laba Bersih';

  @override
  String get netProfitLower => 'Laba bersih';

  @override
  String get grossProfitFormula => 'Pendapatan − HPP';

  @override
  String get netProfitFormula => 'Laba Kotor − Pengeluaran';

  @override
  String get totalRevenue => 'Total Pendapatan';

  @override
  String get totalExpenses => 'Total Pengeluaran';

  @override
  String get totalCogs => 'Total HPP';

  @override
  String get newValue => 'Baru';

  @override
  String get sameValue => 'Sama';

  @override
  String get exportCsv => 'Ekspor CSV';

  @override
  String get exportReport => 'Ekspor Laporan';

  @override
  String get selectSingleDate => 'Pilih Satu Tanggal...';

  @override
  String get selectDateRange => 'Pilih Rentang Tanggal...';

  @override
  String get dateRange => 'Rentang Tanggal';

  @override
  String get startDate => 'Tanggal Mulai';

  @override
  String get endDate => 'Tanggal Akhir';

  @override
  String get allPeriods => 'Semua Periode';

  @override
  String get selectReportPeriod => 'Pilih Periode Laporan';

  @override
  String get applyFilter => 'Terapkan';

  @override
  String periodLabel(Object range) {
    return 'Periode: $range';
  }

  @override
  String get revenueByPaymentMethod => 'Pendapatan per Metode Pembayaran';

  @override
  String get expensesByCategory => 'Pengeluaran per Kategori';

  @override
  String get salesTransactions => 'Transaksi Penjualan';

  @override
  String get noRevenueInPeriod => 'Belum ada pendapatan pada periode ini.';

  @override
  String get noExpensesInPeriod => 'Belum ada pengeluaran pada periode ini.';

  @override
  String get noTransactionsInPeriod => 'Belum ada transaksi pada periode ini.';

  @override
  String get noItemsSoldInPeriod => 'Belum ada item terjual pada periode ini.';

  @override
  String get noSoldProductsInPeriod =>
      'Belum ada produk terjual pada periode ini.';

  @override
  String get noFinancialData => 'Tidak ada data';

  @override
  String get noFinancialDataInPeriod =>
      'Tidak ada data keuangan pada periode ini';

  @override
  String get openPosAction => '+ Buka POS';

  @override
  String get recordExpenseAction => '+ Catat Pengeluaran';

  @override
  String get loadFinancialFailed => 'Gagal memuat data keuangan';

  @override
  String get loadDetailsFailed => 'Gagal memuat rincian';

  @override
  String get csvExportFailed => 'Gagal mengekspor CSV';

  @override
  String get reportExportFailed => 'Gagal mengekspor laporan';

  @override
  String get profitLoss => 'Laba Rugi';

  @override
  String get cashFlow => 'Arus Kas';

  @override
  String get netCashFlow => 'Arus Kas Bersih';

  @override
  String get cashFlowOperating => 'Arus Kas dari Operasi';

  @override
  String get cashFlowInvesting => 'Arus Kas dari Investasi';

  @override
  String get cashFlowFinancing => 'Arus Kas dari Pendanaan';

  @override
  String get cashFlowChange => 'Kenaikan / Penurunan Kas Bersih';

  @override
  String get profitLossReportTitle => 'LAPORAN LABA RUGI';

  @override
  String get cashFlowReportTitle => 'LAPORAN ARUS KAS';

  @override
  String get grossProfitUpper => 'LABA KOTOR';

  @override
  String get netProfitUpper => 'LABA / RUGI BERSIH';

  @override
  String get comparisonTitle => 'Perbandingan dengan periode sebelumnya';

  @override
  String get comparisonHint =>
      'Persentase dihitung dari nilai periode sebelumnya.';

  @override
  String get revenueTooltip =>
      'Total penjualan periode ini, belum dikurangi HPP dan biaya operasional.';

  @override
  String get expensesTooltip =>
      'Biaya operasional periode ini, seperti sewa, gaji, listrik, dan perlengkapan.';

  @override
  String get cogsTooltip =>
      'Harga Pokok Penjualan: nilai bahan yang terpakai untuk produk terjual (resep × harga bahan).';

  @override
  String get grossProfitTooltip =>
      'Pendapatan − HPP. Untung dari penjualan sebelum biaya operasional.';

  @override
  String get netProfitTooltip =>
      'Laba kotor − pengeluaran. Untung akhir setelah semua biaya.';

  @override
  String get profitMarginTooltip => 'Laba bersih ÷ pendapatan × 100%.';

  @override
  String get topProfitableProducts => 'Produk Paling Menguntungkan';

  @override
  String get cogsDetailTitle => 'HPP Item Terjual';

  @override
  String get cogsDetailSubtitle =>
      'HPP per item yang terjual pada periode ini.';

  @override
  String get grossProfitCalcTitle => 'Perhitungan Laba Kotor';

  @override
  String get netProfitCalcTitle => 'Perhitungan Laba Bersih';

  @override
  String get marginCalcTitle => 'Perhitungan Margin';

  @override
  String get revenueCalcHint =>
      'Pendapatan dikurangi HPP, sebelum biaya operasional.';

  @override
  String get expensesCalcHint => 'Pengeluaran operasional pada periode ini.';

  @override
  String get grossProfitCalcHint =>
      'Laba kotor dikurangi pengeluaran pada periode ini.';

  @override
  String get netProfitCalcHint => 'Pendapatan − HPP − pengeluaran.';

  @override
  String get marginCalcHint => 'Perbandingan laba bersih terhadap pendapatan.';

  @override
  String get negativeMarginNote =>
      'Biaya lebih besar daripada pendapatan. Margin di bawah -100% berarti total biaya melebihi seluruh penjualan.';

  @override
  String get exportPdf => 'Ekspor PDF';

  @override
  String get profitTarget => 'Target Keuntungan';

  @override
  String get noProfitTarget => 'Belum ada target keuntungan.';

  @override
  String get setTarget => 'Atur Target →';

  @override
  String get targetReached =>
      'Target tercapai — laba periode ini sudah melewati target.';

  @override
  String targetRemaining(Object amount) {
    return 'Kurang $amount lagi untuk mencapai target.';
  }

  @override
  String targetEstimatedUnits(Object avgProfit, Object units) {
    return 'Perkiraan ≈ $units unit lagi perlu terjual ($avgProfit/unit periode ini).';
  }

  @override
  String get paymentCash => 'Tunai';

  @override
  String get paymentCard => 'Kartu';

  @override
  String get paymentTransfer => 'Transfer';

  @override
  String get paymentEWallet => 'E-Wallet';

  @override
  String get paymentOther => 'Lain-lain';

  @override
  String get expenseCategoryRent => 'Sewa';

  @override
  String get expenseCategoryUtilities => 'Utilitas';

  @override
  String get expenseCategorySalary => 'Gaji';

  @override
  String get expenseCategorySupplies => 'Perlengkapan';

  @override
  String get expenseCategoryMarketing => 'Pemasaran';

  @override
  String get expenseCategoryMaintenance => 'Pemeliharaan';

  @override
  String get expenseCategoryTransportation => 'Transportasi';

  @override
  String get expenseCategoryOther => 'Lain-lain';

  @override
  String get expenseManagement => 'Manajemen Pengeluaran';

  @override
  String get addExpense => 'Catat Pengeluaran';

  @override
  String get editExpense => 'Edit Pengeluaran';

  @override
  String get descriptionLabel => 'Deskripsi';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get amountLabel => 'Jumlah';

  @override
  String get dateLabel => 'Tanggal';

  @override
  String get notesOptional => 'Catatan (Opsional)';

  @override
  String get attachReceipt => 'Lampirkan';

  @override
  String get noAttachment => 'Belum ada lampiran';

  @override
  String get removeAttachment => 'Hapus lampiran';

  @override
  String get attachReceiptFailed => 'Gagal melampirkan struk';

  @override
  String get receiptFileMissing => 'File struk tidak ditemukan';

  @override
  String get deleteExpense => 'Hapus Pengeluaran';

  @override
  String deleteExpenseConfirm(Object description) {
    return 'Apakah Anda yakin ingin menghapus pengeluaran \"$description\"?';
  }

  @override
  String get expenseSaved => 'Pengeluaran disimpan';

  @override
  String get expenseSaveFailed => 'Gagal menyimpan pengeluaran';

  @override
  String get expenseLoadFailed => 'Gagal memuat pengeluaran';

  @override
  String get expenseDeleteFailed => 'Gagal menghapus pengeluaran';

  @override
  String get descriptionRequired => 'Keterangan wajib diisi';

  @override
  String get amountRequired => 'Jumlah harus diisi';

  @override
  String get amountMustBePositive => 'Jumlah harus lebih dari 0';

  @override
  String get recurringExpense => 'Berulang';

  @override
  String recurringEveryDays(Object days) {
    return 'Berulang tiap $days hari';
  }

  @override
  String get recurringHint =>
      'Catat otomatis setiap periode selama biaya ini berjalan.';

  @override
  String get monthly30Days => 'Bulanan (30 hari)';

  @override
  String autoGeneratedExpenses(Object count) {
    return '$count pengeluaran berulang dicatat otomatis';
  }

  @override
  String get filterExpenses => 'Filter Pengeluaran';

  @override
  String get clearFilter => 'Hapus Filter';

  @override
  String get importTransactionsTitle => 'Impor Transaksi Kasir';

  @override
  String get importTransactionsSubtitle =>
      'Terima file shift dari kasir agar penjualan masuk ke laporan.';

  @override
  String get cashierReport => 'Laporan dari kasir';

  @override
  String get cashierReportHint =>
      'Saat tutup toko, kasir membagikan file laporan shift. Buka file itu di sini; transaksi masuk ke riwayat POS dan stok bahan berkurang otomatis.';

  @override
  String get pickShiftFile => 'Pilih File Laporan Shift';

  @override
  String get lastImport => 'Impor terakhir';

  @override
  String get reconciliation => 'Rekonsiliasi';

  @override
  String get newTransactions => 'Transaksi baru';

  @override
  String get alreadyPresent => 'Sudah ada (cocok)';

  @override
  String get failedDueToStock => 'Gagal karena stok';

  @override
  String get expectedCash => 'Kas seharusnya';

  @override
  String get countedCash => 'Kas dihitung kasir';

  @override
  String get duplicateNote =>
      'Transaksi yang sudah pernah diimpor dianggap cocok dan tidak ditambahkan dua kali.';

  @override
  String get shiftImportFailed => 'Gagal mengimpor transaksi kasir';

  @override
  String get invalidShiftFile => 'File bukan laporan shift kasir yang valid.';

  @override
  String get invalidCsvFormat => 'Format CSV tidak valid.';

  @override
  String get useJsonOrCsv => 'Gunakan file JSON atau CSV.';

  @override
  String get noTransactionsInFile => 'Tidak ada transaksi di dalam file.';

  @override
  String get confirmImport => 'Konfirmasi Impor';

  @override
  String get importAction => 'Impor';

  @override
  String shiftFromCashier(Object name) {
    return 'Shift dari $name.';
  }

  @override
  String get cashierFallback => 'kasir';

  @override
  String get paymentMethodBreakdown => 'Rincian per Metode Pembayaran';

  @override
  String get reportedVsImported => 'Laporan vs diimpor';

  @override
  String get missingTransactions => 'Belum masuk';

  @override
  String get reconciledTotal => 'Total cocok';

  @override
  String get storeLabel => 'Toko';

  @override
  String get reportTotal => 'Total laporan';

  @override
  String get cashierLabel => 'Kasir';

  @override
  String get vsPreviousPeriod => 'vs periode lalu';

  @override
  String get periodToday => 'Hari Ini';

  @override
  String get periodThisWeek => 'Minggu Ini';

  @override
  String get periodThisMonth => 'Bulan Ini';

  @override
  String get periodThisYear => 'Tahun Ini';

  @override
  String get periodLastMonth => 'Bulan Lalu';

  @override
  String get periodAllTime => 'Semua Waktu';

  @override
  String get selectDatePlaceholder => 'Pilih tanggal';

  @override
  String get perUnit => 'per unit';

  @override
  String get soldLabel => 'terjual';

  @override
  String get transactionSingle => 'Transaksi';

  @override
  String get emptyInPeriod => 'Tidak ada data pada periode ini.';

  @override
  String get addExpenseTitle => 'Tambah Pengeluaran';

  @override
  String get expenseUpdated => 'Pengeluaran berhasil diperbarui';

  @override
  String get expenseAdded => 'Pengeluaran berhasil ditambahkan';

  @override
  String get expenseDeleted => 'Pengeluaran berhasil dihapus';

  @override
  String get expenseDescriptionHint => 'Masukkan deskripsi pengeluaran';

  @override
  String get expenseDateTitle => 'Tanggal Pengeluaran';

  @override
  String get expenseNotesHint => 'Tambahkan catatan jika diperlukan';

  @override
  String get receiptTitle => 'Struk / Bukti';

  @override
  String get repeatEvery => 'Ulangi Setiap';

  @override
  String get weekly7Days => 'Mingguan (7 hari)';

  @override
  String get quarterly90Days => 'Triwulan (90 hari)';

  @override
  String get autoLabel => 'Otomatis';

  @override
  String get receiptLabel => 'Struk';

  @override
  String get allCategories => 'Semua';

  @override
  String get filterCategories => 'Kategori:';

  @override
  String get filterDateRange => 'Rentang Tanggal:';

  @override
  String get pickDateRange => 'Pilih Rentang Tanggal';

  @override
  String get closeAction => 'Tutup';

  @override
  String get noExpenses => 'Tidak ada pengeluaran';

  @override
  String get recurringExpensesTitle => 'Pengeluaran Berulang';

  @override
  String get expenseSubtitle =>
      'Biaya operasional toko per kategori dan periode.';

  @override
  String get quickExpenseHint =>
      'Catat uang kas yang keluar untuk pembelian mendadak. ';

  @override
  String linkedStockExpense(Object name) {
    return 'Pengeluaran untuk pembelian stok \"$name\"';
  }

  @override
  String get deletedInventoryItem => 'Item inventori terkait sudah dihapus';

  @override
  String get deletedMaterial => 'bahan dihapus';

  @override
  String get profitMarginKpi => 'Margin Laba';

  @override
  String get revenueDetailDescription =>
      'Daftar transaksi penjualan pada periode ini.';

  @override
  String get expensesDetailTitle => 'Pengeluaran Operasional';

  @override
  String get historySubtitle =>
      'Semua perubahan stok: penambahan, pengurangan, dan transfer.';

  @override
  String get transactionIdCopied => 'ID transaksi disalin';

  @override
  String get historyDeleted => 'Riwayat dihapus';

  @override
  String get historyDeleteFailed => 'Gagal menghapus riwayat';

  @override
  String get historyLoadFailed => 'Gagal memuat riwayat transaksi';

  @override
  String get noMatchingHistory => 'Tidak ada riwayat yang cocok';

  @override
  String get noHistoryYet => 'Belum ada riwayat transaksi';

  @override
  String get noHistoryMatchHint =>
      'Coba ubah kata kunci, tipe, atau rentang tanggal.';

  @override
  String get historyEmptyHint => 'Semua perubahan stok akan muncul di sini.';

  @override
  String get txnSearchHint => 'Cari ID transaksi, nama bahan, atau produk...';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get typeFilterTooltip => 'Filter tipe transaksi';

  @override
  String get allTypes => 'Semua Tipe';

  @override
  String get typeAddition => 'Penambahan Stok';

  @override
  String get typeDeductionSale => 'Pengurangan / Penjualan';

  @override
  String get typeTransferLabel => 'Transfer';

  @override
  String get timeColumn => 'Waktu';

  @override
  String get typeColumn => 'Tipe';

  @override
  String get itemDetailColumn => 'Detail Item';

  @override
  String get transactionIdColumn => 'ID Transaksi';

  @override
  String get actionsColumn => 'Aksi';

  @override
  String productLabel(Object name) {
    return 'Produk: $name';
  }

  @override
  String get relatedProduct => 'Produk terkait';

  @override
  String get copyTransactionId => 'Salin ID transaksi';

  @override
  String get detailAction => 'Detail';

  @override
  String get detailDialogTitle => 'Detail Transaksi';

  @override
  String get itemCountLabel => 'Jumlah Item';

  @override
  String inventoryItemsCount(Object count) {
    return '$count item inventory';
  }

  @override
  String get relatedProducts => 'Produk Terkait';

  @override
  String get inventoryItemsUsed => 'Item Inventory yang Digunakan';

  @override
  String currentQuantity(Object quantity, Object unit) {
    return 'Saat ini: $quantity $unit';
  }

  @override
  String selectedCount(Object count) {
    return '$count dipilih';
  }

  @override
  String get deleteSelected => 'Hapus terpilih';

  @override
  String get deleteHistoryTitle => 'Konfirmasi Hapus Riwayat';

  @override
  String deleteHistoryBody(Object count) {
    return 'Hapus $count entri riwayat? Tindakan ini tidak dapat dibatalkan dan tidak mengubah stok saat ini.';
  }

  @override
  String get clearDateRange => 'Hapus rentang tanggal';

  @override
  String get typeAdditionShort => 'Penambahan';

  @override
  String get typeDeductionShort => 'Pengurangan';

  @override
  String get inventorySubtitle => 'Bahan baku, harga modal, dan stok tersisa.';

  @override
  String get inventoryCsvDialogTitle => 'Pilih File CSV Inventori';

  @override
  String get noValidItemsInFile =>
      'Tidak ada bahan valid yang ditemukan dalam file';

  @override
  String get importInventoryTitle => 'Impor Data Inventori';

  @override
  String importInventoryBody(Object count) {
    return 'Ditemukan $count bahan dalam file.\n\nBahan dengan ID yang sudah ada akan diperbarui, dan bahan baru akan ditambahkan.\n\nLanjutkan?';
  }

  @override
  String importedItemsSuccess(Object count) {
    return 'Berhasil mengimpor $count bahan';
  }

  @override
  String get importInventoryFailed => 'Gagal mengimpor data inventori';

  @override
  String stockAdditionExpense(Object name) {
    return 'Penambahan Stok: $name';
  }

  @override
  String stockRestockNote(Object quantity, Object unit) {
    return 'Restok $quantity $unit';
  }

  @override
  String stockDeductionExpense(Object name, Object reason) {
    return 'Pengurangan Stok ($reason): $name';
  }

  @override
  String stockDeductionNote(Object quantity, Object reason, Object unit) {
    return 'Pengurangan $quantity $unit: $reason';
  }

  @override
  String stockAdded(Object quantity, Object unit) {
    return 'Stok berhasil ditambahkan: +$quantity $unit';
  }

  @override
  String stockDeducted(Object quantity, Object reason, Object unit) {
    return 'Stok berhasil dikurangi: -$quantity $unit ($reason)';
  }

  @override
  String get lowStockFilterActive =>
      'Hanya menampilkan bahan dengan stok menipis';

  @override
  String get deleteItemFailed => 'Gagal menghapus bahan';

  @override
  String get itemDeletedSuccess => 'Bahan berhasil dihapus';

  @override
  String get undoAction => 'Urungkan';

  @override
  String get addMaterial => 'Tambah Bahan';

  @override
  String get importLabel => 'Impor';

  @override
  String get searchMaterialsHint => 'Cari bahan baku...';

  @override
  String get allCategoriesLabel => 'Semua Kategori';

  @override
  String get categoryFilterTooltip => 'Filter Kategori';

  @override
  String get stockFilterAll => 'Stok: Semua';

  @override
  String stockFilterRange(Object max, Object min) {
    return 'Stok: $min–$max';
  }

  @override
  String get stockRangeTitle => 'Rentang Stok (0 - 10.000)';

  @override
  String get minLabel => 'Min';

  @override
  String get maxLabel => 'Max';

  @override
  String get sortTooltip => 'Urutkan';

  @override
  String sortByLabel(Object label) {
    return 'Urutkan: $label';
  }

  @override
  String get tableViewTooltip => 'Tampilan Tabel';

  @override
  String get gridViewTooltip => 'Tampilan Grid';

  @override
  String get materialNameColumn => 'Nama Bahan';

  @override
  String get remainingStockColumn => 'Stok Tersisa';

  @override
  String get costPriceColumn => 'Harga Modal';

  @override
  String get sellPriceMarginColumn => 'Harga Jual & Margin';

  @override
  String get addedColumn => 'Ditambahkan';

  @override
  String supplierLabel(Object name) {
    return 'Supplier: $name';
  }

  @override
  String get unknownSupplier => 'tidak dikenal';

  @override
  String sellLabel(Object price, Object unit) {
    return 'Jual: $price/$unit';
  }

  @override
  String get addStockTooltip => 'Tambah Stok';

  @override
  String get deductStockTooltip => 'Kurangi Stok';

  @override
  String get viaRecipe => 'Via resep';

  @override
  String get deleteMaterialAction => 'Hapus bahan';

  @override
  String get deleteMaterialTitle => 'Hapus bahan?';

  @override
  String get moreActionsTooltip => 'Aksi lainnya';

  @override
  String get toggleThemeToLight => 'Mode terang';

  @override
  String get toggleThemeToDark => 'Mode gelap';

  @override
  String get statusSafe => 'Aman';

  @override
  String get statusLowStock => 'Stok Menipis';

  @override
  String get statusOutOfStock => 'Habis';

  @override
  String get categoryFood => 'Makanan';

  @override
  String get categoryBeverage => 'Minuman';

  @override
  String get categoryGeneral => 'Umum';

  @override
  String get categoryElectronics => 'Elektronik';

  @override
  String get categoryClothing => 'Pakaian';

  @override
  String get categoryOther => 'Lainnya';

  @override
  String get categoryRawMaterial => 'Bahan Baku';

  @override
  String get sortNameAsc => 'Nama A-Z';

  @override
  String get sortNameDesc => 'Nama Z-A';

  @override
  String get sortQuantityHighLow => 'Stok Tertinggi';

  @override
  String get sortQuantityLowHigh => 'Stok Terendah';

  @override
  String get sortDateNewest => 'Terbaru Ditambahkan';

  @override
  String get sortPriceHighLow => 'Harga Tertinggi';

  @override
  String get posSubtitle =>
      'Pilih produk untuk menambah ke keranjang, lalu selesaikan pembayaran.';

  @override
  String get manualExpenseTooltip => 'Pengeluaran manual';

  @override
  String get holdBillTitle => 'Tahan Bill';

  @override
  String get billNameLabel => 'Nama bill';

  @override
  String get billNameHint => 'Mis. Meja 3';

  @override
  String billHeldMessage(Object label) {
    return 'Bill \"$label\" ditahan. Buka lagi dari tombol Bill Terbuka.';
  }

  @override
  String get billHoldFailed => 'Gagal menyimpan bill';

  @override
  String get replaceCartTitle => 'Ganti keranjang?';

  @override
  String replaceCartBody(Object count, Object label) {
    return 'Keranjang saat ini berisi $count item. Membuka \"$label\" akan menggantinya.';
  }

  @override
  String get replaceAction => 'Ganti';

  @override
  String billOpenedMessage(Object label) {
    return 'Bill \"$label\" dibuka';
  }

  @override
  String get billOpenFailed => 'Gagal membuka bill';

  @override
  String openBillsTitle(Object count) {
    return 'Bill Terbuka ($count)';
  }

  @override
  String get openBillsLabel => 'Bill Terbuka';

  @override
  String get openBillsEmpty =>
      'Belum ada bill yang ditahan. Keranjang yang ditahan akan muncul di sini.';

  @override
  String get deleteBillTooltip => 'Hapus bill';

  @override
  String billsOpenCount(Object count) {
    return '$count bill terbuka';
  }

  @override
  String posItemsCount(Object count) {
    return '$count item';
  }

  @override
  String get manualExpenseDialogTitle => 'Pengeluaran Manual';

  @override
  String get manualExpenseDialogBody =>
      'Catat uang kas yang keluar untuk pembelian mendadak. Pengeluaran ini masuk ke laporan keuangan.';

  @override
  String get expenseNotesLabel => 'Keterangan';

  @override
  String get expenseNotesRequired => 'Keterangan wajib diisi';

  @override
  String get expenseNominalLabel => 'Nominal';

  @override
  String get expenseAmountPositive => 'Nominal harus lebih dari 0';

  @override
  String get saveExpenseButton => 'Simpan Pengeluaran';

  @override
  String get manualExpenseNotes => 'Dicatat dari POS';

  @override
  String manualExpenseRecorded(Object amount) {
    return 'Pengeluaran $amount dicatat.';
  }

  @override
  String get manualExpenseFailed => 'Gagal mencatat pengeluaran';

  @override
  String get invalidLayoutConstraints => 'Batasan tata letak tidak valid';

  @override
  String productErrorLabel(Object name) {
    return 'Error: $name';
  }

  @override
  String get shiftNotStartedBannerTitle => 'Shift belum dimulai';

  @override
  String get shiftNotStartedBannerBody =>
      'Mulai shift agar penjualan tercatat pada rekap kasir.';

  @override
  String get startShiftNowAction => 'Mulai Sekarang';

  @override
  String get startShiftPromptTitle => 'Mulai Shift Dulu?';

  @override
  String get startShiftPromptBody =>
      'Shift belum aktif. Mulai shift sekarang untuk melanjutkan transaksi ini?';

  @override
  String get manualSaleTooltip => 'Item manual / kustom';

  @override
  String get manualSaleDialogTitle => 'Tambah Item Manual';

  @override
  String get manualSaleDialogBody =>
      'Tambahkan item ke keranjang. Item dari produk mengurangi stok; item yang diketik tidak.';

  @override
  String get manualSaleNameLabel => 'Nama item';

  @override
  String get manualSaleNameHint => 'mis. Jasa bungkus atau produk kustom';

  @override
  String get manualSaleNameRequired => 'Nama item wajib diisi';

  @override
  String get manualSalePriceLabel => 'Harga satuan';

  @override
  String get manualSalePricePositive => 'Harga harus lebih dari 0';

  @override
  String get manualSaleQuantityLabel => 'Jumlah';

  @override
  String get manualSaleQuantityInvalid => 'Jumlah minimal 1';

  @override
  String get manualSaleAddButton => 'Tambah ke Keranjang';

  @override
  String get manualSaleBadge => 'Manual';

  @override
  String get manualSaleSearchLabel => 'Cari produk di inventori (opsional)';

  @override
  String get manualSaleSearchEmpty => 'Produk tidak ditemukan';

  @override
  String get manualSaleChangeProduct => 'Ganti';

  @override
  String get manualSaleLinkedHint => 'Stok produk ini akan dikurangi.';

  @override
  String financialTransactionCount(int count) {
    return '$count transaksi';
  }

  @override
  String get financialActivePeriodSummary => 'Periode aktif';

  @override
  String get shiftSummaryHeader => 'Ringkasan Harian BonInv';

  @override
  String get shiftSummaryDate => 'Tanggal';

  @override
  String get shiftSummarySales => 'Penjualan';

  @override
  String get shiftSummaryTransactions => 'Transaksi';

  @override
  String get shiftSummaryCashDifference => 'Selisih kas';

  @override
  String get shiftSummaryTopProducts => 'Produk terlaris';

  @override
  String get shiftSummaryLowStock => 'Stok menipis';

  @override
  String get shiftSummaryWaste => 'Limbah';

  @override
  String get shiftSummaryProfit => 'Laba kotor';

  @override
  String get shiftShareSummary => 'Bagikan ringkasan';

  @override
  String get voidAction => 'Void';

  @override
  String get refundAction => 'Refund';

  @override
  String get voidSaleTitle => 'Void transaksi ini?';

  @override
  String get refundSaleTitle => 'Refund sebagian barang';

  @override
  String get voidReasonLabel => 'Alasan';

  @override
  String get voidReasonRequired => 'Alasan wajib diisi';

  @override
  String get voidConfirm => 'Void transaksi';

  @override
  String get refundConfirm => 'Proses refund';

  @override
  String get voidSuccess => 'Transaksi di-void';

  @override
  String get refundSuccess => 'Refund disimpan';

  @override
  String get voidRefundApproval => 'Butuh persetujuan pemilik';

  @override
  String get reasonWrongItem => 'Salah input';

  @override
  String get reasonCustomerCancel => 'Pembeli batal';

  @override
  String get reasonDamagedItem => 'Barang rusak';

  @override
  String get reasonDuplicate => 'Transaksi ganda';

  @override
  String get reasonOther => 'Lainnya';

  @override
  String get wasteAction => 'Catat Limbah';

  @override
  String get wasteTitle => 'Catat limbah';

  @override
  String get wasteItemLabel => 'Barang';

  @override
  String get wasteQuantityLabel => 'Jumlah';

  @override
  String get wasteReasonLabel => 'Alasan';

  @override
  String get wasteNoteLabel => 'Catatan (opsional)';

  @override
  String get wasteReasonSpilled => 'Tumpah';

  @override
  String get wasteReasonExpired => 'Kedaluwarsa';

  @override
  String get wasteReasonDamaged => 'Rusak';

  @override
  String get wasteReasonStaffMeal => 'Konsumsi staf';

  @override
  String get wasteReasonOther => 'Lainnya';

  @override
  String get wasteSaved => 'Limbah dicatat';

  @override
  String get wasteReportTitle => 'Limbah';

  @override
  String get wasteEmpty => 'Belum ada catatan limbah';

  @override
  String get dataLastSynced => 'Data terakhir disinkronkan';

  @override
  String get dataNeverSynced => 'Data toko belum pernah diimpor';

  @override
  String get dataStaleWarning =>
      'Data toko sudah lama. Impor file data baru dari pemilik.';

  @override
  String get statusVoided => 'Dibatalkan';

  @override
  String get statusRefunded => 'Refund sebagian';

  @override
  String get unsentShiftsTitle => 'Laporan shift belum terkirim';

  @override
  String get unsentShareAction => 'Bagikan';

  @override
  String get receiptPrint => 'Cetak struk';

  @override
  String get receiptShare => 'Bagikan struk';

  @override
  String get receiptCopyCustomer => 'Pelanggan';

  @override
  String get receiptCopyBarista => 'Barista';

  @override
  String get receiptNumberLabel => 'No. Transaksi';

  @override
  String get printFailed => 'Gagal mencetak struk. Penjualan tetap tersimpan.';

  @override
  String get receiptBluetooth => 'Cetak Bluetooth';

  @override
  String get bluetoothPrinterTitle => 'Printer Bluetooth';

  @override
  String get bluetoothNoDevices =>
      'Belum ada printer yang dipasangkan. Pasangkan printer di pengaturan Bluetooth perangkat, lalu buka dialog ini lagi.';

  @override
  String get bluetoothNoSavedPrinter => 'Pilih printer lebih dulu.';

  @override
  String get bluetoothOff =>
      'Bluetooth mati. Nyalakan Bluetooth, lalu coba lagi.';

  @override
  String get bluetoothPermissionDenied =>
      'Izin Bluetooth ditolak. Izinkan \"Perangkat di sekitar\" untuk BonInv di Pengaturan Android.';

  @override
  String get bluetoothConnectFailed =>
      'Tidak bisa terhubung ke printer. Pastikan printer menyala dan dekat dengan perangkat.';

  @override
  String get bluetoothPrintFailed =>
      'Printer tidak menerima data. Coba lagi atau cetak lewat PDF.';

  @override
  String get bluetoothPrintEmpty => 'Struk kosong, tidak ada yang dicetak.';

  @override
  String get bluetoothPrintAction => 'Cetak';

  @override
  String get bluetoothClose => 'Tutup';

  @override
  String get bluetoothPrintSuccess => 'Struk terkirim ke printer.';

  @override
  String get bluetoothForget => 'Lupakan';

  @override
  String get bluetoothForgetDone =>
      'Printer dilupakan. Cetak Bluetooth akan menanyakan printer lagi.';

  @override
  String get productPhoto => 'Foto produk';

  @override
  String get productPhotoHint =>
      'Foto disimpan di HP ini saja, tidak ikut file data toko.';

  @override
  String get productPhotoHintDesktop =>
      'Foto disimpan di perangkat ini saja, tidak ikut file data toko.';

  @override
  String get recipeEmptyWarning =>
      'Resep belum diisi. Tambahkan minimal satu bahan agar HPP terhitung.';

  @override
  String get recipeZeroHppWarning =>
      'HPP masih Rp 0. Periksa jumlah dan satuan bahan pada resep.';

  @override
  String get productPhotoPick => 'Pilih foto';

  @override
  String get productPhotoRemove => 'Hapus foto';

  @override
  String get productPhotoFailed => 'Foto tidak bisa dipakai. Coba gambar lain.';

  @override
  String get paymentReferenceLabel => 'Nomor referensi (opsional)';

  @override
  String get paymentReferenceHint => 'Contoh: nomor transfer atau ID transaksi';

  @override
  String get qrisShowAction => 'Tampilkan QRIS';

  @override
  String get qrisNotSet => 'Gambar QRIS belum diunggah pemilik.';

  @override
  String get settingsReceiptSection => 'Struk dan Printer';

  @override
  String get settingsReceiptHeader => 'Header struk';

  @override
  String get settingsReceiptFooter => 'Footer struk';

  @override
  String get settingsStoreAddress => 'Alamat toko';

  @override
  String get settingsStorePhone => 'Nomor telepon toko';

  @override
  String get settingsReceiptLogo => 'Logo struk';

  @override
  String get settingsReceiptLogoPick => 'Pilih logo';

  @override
  String get settingsReceiptLogoClear => 'Hapus logo';

  @override
  String get settingsReceiptLogoNotSet => 'Belum ada logo';

  @override
  String get settingsQrisOnReceipt => 'Cetak QRIS di struk';

  @override
  String get receiptImageFailed =>
      'Gambar tidak bisa dipakai. Coba gambar lain.';

  @override
  String get settingsPaperWidth => 'Lebar kertas';

  @override
  String get settingsQrisImage => 'Gambar QRIS';

  @override
  String get settingsQrisPick => 'Pilih gambar QRIS';

  @override
  String get settingsQrisClear => 'Hapus gambar';

  @override
  String get settingsCashierWaste => 'Izinkan kasir mencatat limbah';

  @override
  String get settingsCashierProfit => 'Sertakan laba di ringkasan kasir';

  @override
  String get settingsDiscountPresets => 'Preset diskon';

  @override
  String get discountPresetAdd => 'Tambah preset';

  @override
  String get discountPresetName => 'Nama preset';

  @override
  String get discountPresetPercent => 'Persen (%)';

  @override
  String get discountPresetAmount => 'Rupiah';

  @override
  String get discountPresetPin => 'Perlu PIN pemilik';

  @override
  String get discountPresetsTitle => 'Preset diskon';

  @override
  String get discountApply => 'Pakai preset';

  @override
  String get discountNone => 'Tanpa preset';

  @override
  String get favoritesOnly => 'Favorit';

  @override
  String get favoriteAdd => 'Tandai favorit';

  @override
  String get favoriteRemove => 'Hapus favorit';

  @override
  String get shoppingListTitle => 'Daftar Belanja Supplier';

  @override
  String get shoppingListEmpty => 'Belum ada bahan yang perlu dibeli.';

  @override
  String get shoppingListViewLowStock => 'Lihat Stok Menipis';

  @override
  String get stockReceivedAction => 'Saya terima ini';

  @override
  String get shareShoppingList => 'Kirim ke supplier';

  @override
  String get analyticsTitle => 'Analisis Penjualan';

  @override
  String get analyticsByHour => 'Penjualan per jam';

  @override
  String get analyticsBest => 'Produk terlaris';

  @override
  String get analyticsWorst => 'Produk paling sedikit terjual';

  @override
  String get analyticsMargin => 'Margin terendah';

  @override
  String get analyticsMarginHint =>
      'Margin per unit dan persentase dari penjualan periode ini.';

  @override
  String get analyticsHourZeroCaption =>
      'Semua transaksi tercatat pada pukul 00.00. Data mungkin hanya menyimpan tanggal tanpa jam.';

  @override
  String get exportAccountant => 'Ekspor untuk akuntan';

  @override
  String get exportDone => 'File ekspor disimpan:';

  @override
  String get costTrendTitle => 'Riwayat harga beli';

  @override
  String get reportSalesTab => 'Laporan Penjualan';

  @override
  String get reportCashierTab => 'Laporan Kasir';

  @override
  String get reportTodaySales => 'Nilai Penjualan Hari Ini';

  @override
  String reportTransactionCount(int count) {
    return '$count Transaksi';
  }

  @override
  String get reportSalesCost => 'Modal Penjualan';

  @override
  String get reportNetIncome => 'Pendapatan Bersih';

  @override
  String reportVsYesterday(String amount) {
    return '$amount vs penjualan kemarin';
  }

  @override
  String get reportLast7Days => 'Penjualan 7 hari sebelumnya';

  @override
  String get reportViewFullReport => 'Lihat Laporan Lengkap';

  @override
  String get reportTransactionHistory => 'Riwayat Transaksi';

  @override
  String get reportDownload => 'Download';

  @override
  String get reportTodayRecap => 'Rekap Hari Ini';

  @override
  String reportProductItemCount(int products, int items) {
    return '$products produk, $items item';
  }

  @override
  String get reportDone => 'Selesai';

  @override
  String get reportCashierRole => 'Kasir';

  @override
  String get reportOpenTime => 'Waktu Buka Kasir';

  @override
  String get reportCloseTime => 'Waktu Tutup Kasir';

  @override
  String get reportCashTransactions => 'Transaksi Tunai';

  @override
  String get reportNonCashTransactions => 'Transaksi Non-Tunai';

  @override
  String get reportTotalSales => 'Total Penjualan';

  @override
  String get reportPaymentMethods => 'Metode Penjualan';

  @override
  String get reportForCustomer => 'untuk customer';

  @override
  String get reportCashSummary => 'Ringkasan Kas';

  @override
  String get reportTotalOpeningCash => 'Total Kas Awal';

  @override
  String get reportTotalCashSales => 'Total Transaksi Tunai';

  @override
  String get reportTotalCashExpenses => 'Total Pengeluaran Kas';

  @override
  String get reportTotalClosingCash => 'Total Kas Akhir';

  @override
  String get reportVariance => 'Selisih';

  @override
  String get reportVarianceFormula =>
      'Selisih = Kas akhir - ((Kas Awal + Tunai) - Pengeluaran Kas)';

  @override
  String get reportPriceAdjustment => 'Penyesuaian Harga';

  @override
  String get reportTaxReceived => 'Penerimaan Pajak';

  @override
  String get reportPriceAddition => 'Penambahan Harga';

  @override
  String get reportPriceReduction => 'Pengurangan Harga';

  @override
  String get reportTransactionInfo => 'Info Transaksi';

  @override
  String get reportCompletedTransactions => 'Transaksi Selesai';

  @override
  String get reportHide => 'Tidak';

  @override
  String get reportShow => 'Tampil';

  @override
  String get reportSoldProducts => 'Produk Terjual';

  @override
  String reportQty(int qty) {
    return 'QTY: $qty';
  }

  @override
  String get reportNoShifts => 'Belum ada laporan kasir';

  @override
  String get reportNoTransactions => 'Belum ada transaksi';

  @override
  String get reportLoadFailed => 'Gagal memuat laporan';

  @override
  String get reportVoided => 'Void';

  @override
  String get posFavoritesRecent => 'Favorit / Terbaru';

  @override
  String get posSearchShortcutHint => 'Tekan Ctrl+K untuk mencari';

  @override
  String get posDecreaseQty => 'Kurangi jumlah';

  @override
  String get posIncreaseQty => 'Tambah jumlah';

  @override
  String get posAddTaxDiscount => 'Tambah diskon / pajak';

  @override
  String get posEditTaxDiscount => 'Ubah diskon / pajak';

  @override
  String get posCashReceived => 'Uang diterima';

  @override
  String get posChange => 'Kembalian';

  @override
  String get posShortfall => 'Kurang';

  @override
  String get posExactAmount => 'Uang pas';

  @override
  String get posConfirmPayment => 'Konfirmasi Pembayaran';

  @override
  String get posNonCashHint =>
      'Nomor referensi dapat diisi setelah konfirmasi.';

  @override
  String posItemRemoved(Object name) {
    return '$name dihapus dari keranjang';
  }

  @override
  String get posActionManualSale => 'Jual Manual';

  @override
  String get posActionExpense => 'Pengeluaran';

  @override
  String get posActionHistory => 'Riwayat';

  @override
  String get posActionImport => 'Impor';

  @override
  String get posActionExport => 'Ekspor';

  @override
  String get chatbotTitle => 'Tanya BonInv';

  @override
  String get chatbotSubtitle =>
      'Jawaban dari data di perangkat ini, tanpa internet.';

  @override
  String get chatbotNavDescription => 'Tanya jawab data toko tanpa internet';

  @override
  String get chatbotGreeting =>
      'Halo! Saya bisa menjawab pertanyaan tentang toko dari data di perangkat ini. Pilih pertanyaan di bawah.';

  @override
  String get chatbotSuggested => 'Pertanyaan yang bisa dijawab';

  @override
  String get chatbotAnswerError => 'Maaf, data gagal dibaca. Coba lagi.';

  @override
  String get chatQuestionSalesToday => 'Penjualan hari ini';

  @override
  String get chatQuestionTopProducts => 'Produk terlaris hari ini';

  @override
  String get chatQuestionPayments => 'Pembayaran hari ini';

  @override
  String get chatQuestionShiftSummary => 'Ringkasan shift aktif';

  @override
  String get chatQuestionShiftItems => 'Barang terjual di shift ini';

  @override
  String get chatQuestionExpectedCash => 'Uang kas seharusnya';

  @override
  String get chatQuestionLowStock => 'Stok menipis';

  @override
  String get chatQuestionInventoryValue => 'Nilai inventori';

  @override
  String get chatQuestionExpensesToday => 'Pengeluaran hari ini';

  @override
  String get chatQuestionRecentTransactions => 'Transaksi terakhir';

  @override
  String chatAnswerSalesToday(String revenue, int transactions, int items) {
    return 'Penjualan hari ini $revenue dari $transactions transaksi ($items item terjual).';
  }

  @override
  String get chatAnswerNoSalesToday => 'Belum ada penjualan hari ini.';

  @override
  String get chatAnswerNoSalesPeriod => 'Belum ada penjualan pada periode ini.';

  @override
  String chatAnswerTopProducts(String lines) {
    return 'Produk terlaris hari ini:\n$lines';
  }

  @override
  String chatAnswerTopProductLine(int index, String name, int qty) {
    return '$index. $name — $qty terjual';
  }

  @override
  String chatAnswerPaymentsToday(String lines) {
    return 'Pembayaran hari ini:\n$lines';
  }

  @override
  String chatAnswerPaymentLine(String method, String total) {
    return '$method: $total';
  }

  @override
  String get chatAnswerShiftInactive => 'Belum ada shift aktif.';

  @override
  String chatAnswerShiftSummary(
    String time,
    String revenue,
    int transactions,
    int items,
  ) {
    return 'Shift aktif sejak $time. Penjualan $revenue dari $transactions transaksi ($items item terjual).';
  }

  @override
  String get chatAnswerShiftNoItems => 'Belum ada barang terjual di shift ini.';

  @override
  String chatAnswerShiftItems(String lines) {
    return 'Barang terjual di shift ini:\n$lines';
  }

  @override
  String chatAnswerExpectedCash(
    String expected,
    String opening,
    String cashSales,
    String drawerExpenses,
  ) {
    return 'Uang kas seharusnya $expected. Modal awal $opening + penjualan tunai $cashSales − pengeluaran kas $drawerExpenses.';
  }

  @override
  String get chatAnswerNoLowStock => 'Tidak ada bahan yang stoknya menipis.';

  @override
  String chatAnswerLowStock(String lines) {
    return 'Bahan yang stoknya menipis:\n$lines';
  }

  @override
  String chatAnswerLowStockLine(
    int index,
    String name,
    String qty,
    String unit,
  ) {
    return '$index. $name — $qty $unit';
  }

  @override
  String chatAnswerInventoryValue(String value, int count) {
    return 'Nilai inventori $value dari $count bahan.';
  }

  @override
  String chatAnswerExpensesToday(String total, int count) {
    return 'Pengeluaran hari ini $total dari $count catatan.';
  }

  @override
  String get chatAnswerNoTransactions => 'Belum ada transaksi.';

  @override
  String chatAnswerRecentTransactions(String lines) {
    return 'Transaksi terakhir:\n$lines';
  }

  @override
  String chatAnswerTransactionLine(
    String time,
    String method,
    String total,
    String items,
  ) {
    return '$time · $method · $total — $items';
  }

  @override
  String get chatQuestionSalesLast7Days => 'Penjualan 7 hari terakhir';

  @override
  String get chatQuestionSalesThisMonth => 'Penjualan bulan ini';

  @override
  String get chatQuestionTopProductsThisMonth => 'Produk terlaris bulan ini';

  @override
  String get chatQuestionAverageSaleToday => 'Rata-rata per transaksi';

  @override
  String get chatQuestionDiscountToday => 'Diskon hari ini';

  @override
  String get chatQuestionGrossProfitToday => 'Laba kotor hari ini';

  @override
  String get chatQuestionExpensesThisMonth => 'Pengeluaran bulan ini';

  @override
  String get chatQuestionWasteThisMonth => 'Limbah bulan ini';

  @override
  String get chatQuestionExpiringSoon => 'Bahan mendekati kedaluwarsa';

  @override
  String chatAnswerSalesLast7Days(String revenue, int transactions, int items) {
    return 'Penjualan 7 hari terakhir $revenue dari $transactions transaksi ($items item terjual).';
  }

  @override
  String chatAnswerSalesThisMonth(String revenue, int transactions, int items) {
    return 'Penjualan bulan ini $revenue dari $transactions transaksi ($items item terjual).';
  }

  @override
  String chatAnswerTopProductsThisMonth(String lines) {
    return 'Produk terlaris bulan ini:\n$lines';
  }

  @override
  String chatAnswerAverageSaleToday(String average, int transactions) {
    return 'Rata-rata penjualan per transaksi hari ini $average dari $transactions transaksi.';
  }

  @override
  String get chatAnswerNoDiscountToday => 'Tidak ada diskon hari ini.';

  @override
  String chatAnswerDiscountToday(String total, int count) {
    return 'Total diskon hari ini $total dari $count transaksi.';
  }

  @override
  String chatAnswerGrossProfitToday(
    String gross,
    String revenue,
    String cogs,
    String waste,
  ) {
    return 'Laba kotor hari ini $gross. Penjualan $revenue − HPP $cogs − limbah $waste.';
  }

  @override
  String chatAnswerExpensesThisMonth(String total, int count) {
    return 'Pengeluaran bulan ini $total dari $count catatan.';
  }

  @override
  String get chatAnswerNoWasteThisMonth => 'Tidak ada limbah bulan ini.';

  @override
  String chatAnswerWasteThisMonth(String total, int count) {
    return 'Limbah bulan ini $total dari $count catatan.';
  }

  @override
  String get chatAnswerNoExpiringSoon =>
      'Tidak ada bahan yang mendekati kedaluwarsa.';

  @override
  String chatAnswerExpiringSoon(String lines) {
    return 'Bahan yang mendekati atau lewat kedaluwarsa:\n$lines';
  }

  @override
  String chatAnswerExpiringLine(int index, String name, String date) {
    return '$index. $name — $date';
  }

  @override
  String get updateAvailableTitle => 'Pembaruan tersedia';

  @override
  String updateAvailableMessage(String version, String current) {
    return 'Versi $version tersedia. Anda memakai $current.';
  }

  @override
  String get updateNotesTitle => 'Yang baru';

  @override
  String get updateInstallNow => 'Unduh & Pasang';

  @override
  String get updateLater => 'Nanti';

  @override
  String updateDownloading(int percent) {
    return 'Mengunduh pembaruan… $percent%';
  }

  @override
  String get updateVerifying => 'Memeriksa file yang diunduh…';

  @override
  String get updateInstalling =>
      'Memasang pembaruan. Aplikasi akan tertutup dan terbuka lagi sendiri.';

  @override
  String updateDownloadFailed(String error) {
    return 'Gagal mengunduh pembaruan: $error';
  }

  @override
  String updateInstallFailed(String error) {
    return 'Gagal menjalankan installer: $error';
  }

  @override
  String get updateClose => 'Tutup';

  @override
  String get updateRetry => 'Coba lagi';

  @override
  String get updateCheckUpToDate => 'Anda memakai versi terbaru.';

  @override
  String updateCheckFailed(String reason) {
    return 'Gagal memeriksa pembaruan: $reason';
  }

  @override
  String get updateErrorOffline => 'tidak ada koneksi internet';

  @override
  String get updateErrorTimeout => 'koneksi habis waktu';

  @override
  String get updateErrorTls => 'koneksi aman gagal (sertifikat/TLS)';

  @override
  String get updateErrorProxy => 'proksi sistem menolak koneksi';

  @override
  String get updateErrorRateLimit =>
      'GitHub membatasi pemeriksaan pembaruan, coba lagi nanti';

  @override
  String updateErrorServer(int code) {
    return 'server pembaruan menjawab $code';
  }

  @override
  String updateErrorUnknown(String error) {
    return 'kesalahan tak terduga ($error)';
  }

  @override
  String get updateCheckTooltip => 'Periksa pembaruan';

  @override
  String get readOnlyBadge => 'Hanya baca';

  @override
  String get readOnlyReportNote => 'Halaman ini hanya untuk melihat data.';

  @override
  String get productSalesReportSubtitle =>
      'Diurutkan dari unit yang benar-benar terjual dalam 30 hari terakhir.';

  @override
  String get topInventoryReportSubtitle =>
      'Diurutkan dari stok bahan terbanyak.';

  @override
  String get soldColumn => 'Terjual';

  @override
  String get estimatedValueColumn => 'Estimasi Nilai';

  @override
  String get totalUnitsSoldLabel => 'Total Unit Terjual';

  @override
  String get totalEstimatedValueLabel => 'Total Estimasi Nilai';

  @override
  String get topSellingProductLabel => 'Produk Paling Laku';

  @override
  String get receiptCompletedTitle => 'Transaksi Selesai';

  @override
  String get receiptItemsTitle => 'Daftar Item';

  @override
  String receiptPayment(String method) {
    return 'Pembayaran: $method';
  }

  @override
  String get receiptUndoTransaction => 'Batalkan Transaksi';

  @override
  String get paymentReferenceHelper =>
      'Contoh: nomor transfer bank atau ID transaksi';

  @override
  String get billNameHelper => 'Nama ini akan tampil di daftar Bill Terbuka.';

  @override
  String get openBillsEmptyTitle => 'Belum ada bill ditahan';

  @override
  String get selectVariantTitle => 'Pilih Varian';

  @override
  String get noVariantsAvailable => 'Belum ada varian';

  @override
  String get selectProductTitle => 'Pilih Produk';

  @override
  String selectProductFor(String name) {
    return 'Untuk: $name';
  }

  @override
  String get selectAddOnsTitle => 'Pilih Tambahan';

  @override
  String get noAddOnsAvailable => 'Belum ada tambahan';

  @override
  String get applySelectionAction => 'Pilih';

  @override
  String get reviewTransactionsTitle => 'Tinjau & Edit Transaksi';

  @override
  String get noTransactionsToImport => 'Tidak ada transaksi untuk diimpor';

  @override
  String transactionNumberLabel(String number) {
    return 'Transaksi $number';
  }

  @override
  String get removeTransactionTooltip => 'Hapus transaksi';

  @override
  String get editQuantityTitle => 'Ubah Jumlah';

  @override
  String get editQuantityTooltip => 'Ubah jumlah';

  @override
  String get editTaxTitle => 'Ubah Pajak';

  @override
  String get editDiscountTitle => 'Ubah Diskon';

  @override
  String get taxAmountLabel => 'Nominal pajak';

  @override
  String get discountAmountLabel => 'Nominal diskon';

  @override
  String get importTransactionsAction => 'Impor Transaksi';

  @override
  String get summaryTitle => 'Ringkasan';

  @override
  String get transactionsLabel => 'Transaksi';

  @override
  String get noProductsAvailableHint =>
      'Belum ada produk. Tambahkan produk terlebih dahulu.';

  @override
  String get changeProductTooltip => 'Ganti produk';

  @override
  String productIdLabel(String id) {
    return 'ID Produk: $id';
  }

  @override
  String variantFieldLabel(String name) {
    return 'Varian: $name';
  }

  @override
  String addOnsFieldLabel(String names) {
    return 'Tambahan: $names';
  }

  @override
  String quantityPriceSummary(String quantity, String unitPrice, String total) {
    return 'Jml: $quantity × $unitPrice = $total';
  }

  @override
  String get importProductsPreviewTitle => 'Pratinjau Impor Produk';

  @override
  String importProductsReady(String count) {
    return '$count produk siap diimpor';
  }

  @override
  String get importProductsSummary => 'Ringkasan';

  @override
  String get importProductsTotalLabel => 'Total Produk';

  @override
  String get importProductsCategoriesLabel => 'Kategori';

  @override
  String importProductsCategoryChip(String category, String count) {
    return '$category ($count)';
  }

  @override
  String importMoreProducts(String count) {
    return '… dan $count produk lainnya';
  }

  @override
  String get sidebarExpandMenu => 'Perluas menu';

  @override
  String get sidebarCollapseMenu => 'Sembunyikan menu';

  @override
  String get topBarOpenStoreSettingsTooltip => 'Buka pengaturan toko & peran';

  @override
  String topBarTargetTooltip(String period, String profit, String target) {
    return 'Target keuntungan $period: $profit dari $target';
  }

  @override
  String get topBarTargetTooltipAction => 'Klik untuk rincian';

  @override
  String get storeUnnamed => 'Toko belum diberi nama';

  @override
  String get globalSearchHint => 'Cari menu, bahan, atau produk…';

  @override
  String globalSearchNoResults(String query) {
    return 'Tidak ada hasil untuk \"$query\".';
  }

  @override
  String get globalSearchFooterHint => '↑↓ pilih · Enter buka · Esc tutup';

  @override
  String get backButtonTooltip => 'Kembali';

  @override
  String asyncError(String message) {
    return 'Gagal memuat: $message';
  }

  @override
  String get asyncNoData => 'Belum ada data';

  @override
  String get somethingWentWrong => 'Terjadi kesalahan';

  @override
  String get productSearchHint => 'Cari menu atau produk...';

  @override
  String get recipeFilterTooltip => 'Filter Status Resep';

  @override
  String get recipeFilterAll => 'Semua';

  @override
  String get recipeFilterComplete => 'Resep Lengkap';

  @override
  String get recipeFilterMissing => 'Belum Ada Resep';

  @override
  String get recipeStatusAll => 'Status: Semua';

  @override
  String get recipeStatusComplete => 'Status: Resep Lengkap';

  @override
  String get recipeStatusMissing => 'Status: Belum Ada Resep';

  @override
  String get sortPriceLowHigh => 'Harga Terendah';

  @override
  String get sortMarginHighLow => 'Margin Tertinggi';

  @override
  String get sortTargetUnitsLowHigh => 'Unit Target Terendah';

  @override
  String get sortTargetUnitsHighLow => 'Unit Target Tertinggi';

  @override
  String get productCostColumn => 'Harga Modal (HPP)';

  @override
  String get profitAndMarginColumn => 'Laba & Margin';

  @override
  String get unitsToTargetColumn => 'Unit ke Target';

  @override
  String recipeIngredientsCount(String count) {
    return '$count komponen';
  }

  @override
  String get setRecipeAction => '+ Atur Resep';

  @override
  String get collapseDetailsTooltip => 'Tutup rincian';

  @override
  String get expandDetailsTooltip => 'Lihat resep';

  @override
  String targetUnitsTooltip(String profit) {
    return 'Perkiraan unit untuk menutup sisa target keuntungan bulan ini (laba $profit/unit)';
  }

  @override
  String approxUnits(String units) {
    return '≈ $units unit';
  }

  @override
  String get profitShort => 'Laba';

  @override
  String get cogsTooLowTooltip => 'HPP terlalu rendah';

  @override
  String get productNoRecipeBody => 'Produk ini belum memiliki komponen resep.';

  @override
  String recipeComponentsTitle(String count) {
    return 'Komponen Resep ($count)';
  }

  @override
  String totalCogsAmount(String amount) {
    return 'Total HPP: $amount';
  }

  @override
  String profitPerUnit(String amount) {
    return 'Laba/unit: $amount';
  }

  @override
  String marginPercentLabel(String percent) {
    return 'Margin: $percent%';
  }

  @override
  String approxUnitsForTarget(String units) {
    return '≈ $units unit untuk target';
  }

  @override
  String get ingredientNotFound => 'Bahan tidak ditemukan';

  @override
  String get targetNotReachableTooltip =>
      'Harga jual sama atau lebih rendah dari HPP, jadi produk ini tidak menambah laba untuk target keuntungan.';

  @override
  String get targetNotReachableBadge => 'Tak capai target';

  @override
  String get noRecipeBadge => 'Belum ada resep';

  @override
  String get productsSubtitle =>
      'Menu jual, komponen resep, dan margin keuntungan.';

  @override
  String get backToProducts => 'Kembali ke produk';

  @override
  String archiveTabWithCount(String count) {
    return 'Arsip ($count)';
  }

  @override
  String get exportToPos => 'Ekspor ke POS';

  @override
  String get addProductAction => 'Tambah Produk';

  @override
  String archiveProductTitle(String name) {
    return 'Arsipkan $name?';
  }

  @override
  String get archiveProductBody =>
      'Produk ini akan disembunyikan dari daftar produk dan POS, tetapi resep dan riwayat penjualannya tetap tersimpan.\n\nAnda bisa memulihkannya kapan saja dari daftar Arsip.';

  @override
  String get archiveAction => 'Arsipkan';

  @override
  String productArchivedBody(String name) {
    return '$name dipindahkan ke Arsip';
  }

  @override
  String get productArchivedTitle => 'Produk diarsipkan';

  @override
  String get archiveProductFailed => 'Gagal mengarsipkan produk';

  @override
  String productRestoredBody(String name) {
    return '$name kembali ke daftar produk dan POS';
  }

  @override
  String get productRestoredTitle => 'Produk dipulihkan';

  @override
  String get restoreProductFailed => 'Gagal memulihkan produk';

  @override
  String get deletePermanentlyTitle => 'Hapus permanen?';

  @override
  String deleteProductBody(String name) {
    return 'Resep $name akan dihapus dan tidak bisa dipulihkan. Riwayat penjualan yang sudah tercatat tetap tersimpan.';
  }

  @override
  String get deletePermanentlyAction => 'Hapus Permanen';

  @override
  String productDeletedBody(String name) {
    return '$name dihapus permanen';
  }

  @override
  String get deletedTitle => 'Dihapus';

  @override
  String get deleteProductFailed => 'Gagal menghapus produk';

  @override
  String get noArchivedProductsTitle => 'Belum ada produk diarsipkan';

  @override
  String get noArchivedProductsBody =>
      'Produk yang diarsipkan menyimpan resep dan riwayat penjualannya.';

  @override
  String archivedProductsSummary(String count) {
    return '$count produk diarsipkan. Resep dan riwayat penjualannya tetap tersimpan.';
  }

  @override
  String archivedOnSuffix(String date) {
    return ' · diarsipkan $date';
  }

  @override
  String get restoreAction => 'Pulihkan';

  @override
  String get deletePermanentlyTooltip => 'Hapus permanen';

  @override
  String get noProductsToExport => 'Tidak ada produk untuk diekspor';

  @override
  String get csvDescription => 'Nilai dipisahkan koma';

  @override
  String get exportProductsDialogTitle => 'Ekspor Produk';

  @override
  String get saveProductExportDialogTitle => 'Simpan Ekspor Produk';

  @override
  String fileSavedToPath(String path) {
    return 'File disimpan di: $path';
  }

  @override
  String get exportProductsShareText => 'Ekspor Produk untuk POS';

  @override
  String productsExportedSuccess(String count) {
    return 'Berhasil mengekspor $count produk';
  }

  @override
  String get exportProductsFailed => 'Gagal mengekspor produk';

  @override
  String get deleteAddOnTitle => 'Hapus Tambahan';

  @override
  String deleteItemConfirmName(String name) {
    return 'Yakin ingin menghapus \"$name\"?';
  }

  @override
  String get productAddOnsTitle => 'Tambahan (Add-on) Produk';

  @override
  String get addAddOnTooltip => 'Tambah Tambahan';

  @override
  String get noAddOnsYet =>
      'Belum ada tambahan. Klik + untuk menambahkan item.';

  @override
  String addOnPriceLabel(String price) {
    return 'Harga: $price';
  }

  @override
  String get editAddOnTitle => 'Edit Tambahan';

  @override
  String get addOnNameLabel => 'Nama Tambahan';

  @override
  String get addOnNameHint => 'mis. Extra Shot, Whipped Cream';

  @override
  String get addOnNameRequired => 'Nama tambahan wajib diisi';

  @override
  String get addOnPriceFieldLabel => 'Harga Tambahan';

  @override
  String get addOnPriceHint => 'Contoh: 5.000';

  @override
  String get addOnComponentsOptional => 'Komponen Tambahan (Opsional)';

  @override
  String get priceRequired => 'Harga wajib diisi';

  @override
  String get enterValidNumber => 'Masukkan angka yang valid';

  @override
  String get updateAction => 'Perbarui';

  @override
  String get deleteVariantTitle => 'Hapus Varian';

  @override
  String get addVariantTooltip => 'Tambah Varian';

  @override
  String get noVariantsYet =>
      'Belum ada varian. Klik + untuk menambahkan varian.';

  @override
  String priceDifferenceLabel(String label) {
    return 'Selisih Harga: $label';
  }

  @override
  String get editVariantTooltip => 'Edit Varian';

  @override
  String get editVariantTitle => 'Edit Varian';

  @override
  String get variantNameLabel => 'Nama Varian';

  @override
  String get variantNameHint => 'mis. Panas, Dingin, Es';

  @override
  String get variantNameRequired => 'Nama varian wajib diisi';

  @override
  String get priceDifferenceFieldLabel => 'Selisih Harga';

  @override
  String get priceDifferenceHint => 'Contoh: 5.000 atau -2.000';

  @override
  String get priceDifferenceRequired => 'Selisih harga wajib diisi';

  @override
  String get variantComponentsOptional => 'Komponen Varian (Opsional)';

  @override
  String get selectedComponentsTitle => 'Komponen Terpilih';

  @override
  String get selectIngredientHint => 'Pilih bahan';

  @override
  String get useIngredientAction => '+ Pakai';

  @override
  String get noInventoryItemsForRecipe =>
      'Belum ada item inventori. Tambahkan item inventori terlebih dahulu.';

  @override
  String get enterRequiredQuantity => 'Masukkan jumlah yang dibutuhkan';

  @override
  String get noMatchingIngredients =>
      'Tidak ada bahan yang cocok dengan pencarian.';

  @override
  String get itemNotFound => 'Item tidak ditemukan';

  @override
  String componentQuantityNeeded(String quantity, String unit) {
    return '$quantity $unit dibutuhkan';
  }

  @override
  String get deleteComponentTooltip => 'Hapus Komponen';

  @override
  String get barcodeNotFoundTitle => 'Produk Tidak Ditemukan';

  @override
  String barcodeNumberLabel(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get barcodeNotFoundBody => 'Tidak ada produk dengan barcode ini.';

  @override
  String get barcodeNotFoundQuestion => 'Apa yang ingin Anda lakukan?';

  @override
  String get createNewProductAction => 'Buat Produk Baru';

  @override
  String get assignExistingProductAction => 'Kaitkan ke Produk yang Ada';

  @override
  String get assignBarcodeTitle => 'Kaitkan Barcode ke Produk';

  @override
  String productPriceLine(String price) {
    return 'Harga: $price';
  }

  @override
  String productCategoryLine(String category) {
    return 'Kategori: $category';
  }

  @override
  String get assignAction => 'Kaitkan';

  @override
  String get addStockDialogTitle => 'Tambah Stok';

  @override
  String get deductStockDialogTitle => 'Kurangi Stok';

  @override
  String currentStockLabel(String quantity, String unit) {
    return 'Stok saat ini: $quantity $unit';
  }

  @override
  String get quantityToAddLabel => 'Jumlah yang ditambahkan';

  @override
  String get quantityToDeductLabel => 'Jumlah yang dikurangi';

  @override
  String get enterStockQuantity => 'Masukkan jumlah stok';

  @override
  String get addReasonOptionalLabel => 'Alasan (opsional)';

  @override
  String get addReasonHint => 'Contoh: Restock, Pembelian baru, dll';

  @override
  String stockAfterAdd(String quantity, String unit) {
    return 'Stok setelah penambahan: $quantity $unit';
  }

  @override
  String stockAfterDeduct(String quantity, String unit) {
    return 'Stok setelah pengurangan: $quantity $unit';
  }

  @override
  String get recordAsExpenseLabel => 'Catat sebagai pengeluaran';

  @override
  String get addStockExpenseHint =>
      'Otomatis buat catatan pengeluaran untuk pembelian stok ini';

  @override
  String excessStockError(String quantity, String unit) {
    return 'Melebihi stok saat ini ($quantity $unit)';
  }

  @override
  String get quickReasonsLabel => 'Alasan cepat';

  @override
  String get quickReasonDamagedSpill => 'Rusak / Tumpah';

  @override
  String get quickReasonLost => 'Hilang';

  @override
  String get quickReasonInternalUse => 'Pemakaian Internal';

  @override
  String get deductReasonLabel => 'Alasan pengurangan';

  @override
  String get deductReasonHint => 'Contoh: Kedaluwarsa, rusak, tumpah, dll';

  @override
  String get deductReasonRequired => 'Masukkan alasan pengurangan stok';

  @override
  String get recordAsLossLabel => 'Catat sebagai kerugian / pengeluaran';

  @override
  String get recordAsLossHint =>
      'Buat catatan pengeluaran senilai harga pokok stok yang berkurang';

  @override
  String get deductAction => 'Kurangi';

  @override
  String get stockRangePopupTitle => 'Rentang Stok';

  @override
  String historyLoadError(String error) {
    return 'Gagal memuat riwayat: $error';
  }

  @override
  String get initialStockLabel => 'Stok awal';

  @override
  String get dateFilterLabel => 'Filter Tanggal';

  @override
  String get clearFilterShort => 'Hapus filter';

  @override
  String get statsSelectedPeriod => 'Statistik (Periode Terpilih)';

  @override
  String get statsAllTime => 'Statistik (Semua Waktu)';

  @override
  String get totalAddedLabel => 'Total Ditambahkan';

  @override
  String get totalReducedLabel => 'Total Dikurangi';

  @override
  String get currentInventoryValueLabel => 'Nilai Inventori Saat Ini:';

  @override
  String get totalCostSelectedPeriod => 'Total Biaya (Periode Terpilih):';

  @override
  String get totalCostAllTime => 'Total Biaya Sepanjang Waktu:';

  @override
  String get historyAndUsageTitle => 'Riwayat Perubahan & Pemakaian';

  @override
  String historyCountNotes(String count) {
    return '($count catatan)';
  }

  @override
  String get noHistoryTitle => 'Belum ada riwayat perubahan atau pemakaian';

  @override
  String get noHistoryBody =>
      'Bahan ini belum pernah digunakan dalam produk atau disesuaikan stoknya.';

  @override
  String get clearDateFilterButton => 'Hapus filter tanggal';

  @override
  String get stockAdjustmentReason => 'Penyesuaian stok';

  @override
  String get initialStockAddedReason => 'Stok awal ditambahkan';

  @override
  String get stockUpdatedReason => 'Stok diperbarui';

  @override
  String get itemDeletedFromInventoryReason => 'Bahan dihapus';

  @override
  String restockDialogBody(String name) {
    return 'Stok masuk dari $name. Item akan dikaitkan ke supplier ini dan harga beli terakhir menjadi HPP baru.';
  }

  @override
  String get inventoryItemLabel => 'Item inventori';

  @override
  String get selectSuppliedItemError => 'Pilih item yang dipasok';

  @override
  String get unitCostLabel => 'Harga beli / satuan';

  @override
  String get invalidPriceError => 'Harga tidak valid';

  @override
  String get noteOptionalLabel => 'Catatan (opsional)';

  @override
  String get restockExpenseHint =>
      'Masuk ke laporan keuangan sebagai pembelian bahan baku.';

  @override
  String restockTotalLabel(String total) {
    return 'Total belanja: $total';
  }

  @override
  String get saveStockAction => 'Simpan Stok';

  @override
  String get addSupplierTitle => 'Tambah Supplier';

  @override
  String get editSupplierTitle => 'Ubah Supplier';

  @override
  String get supplierNameLabel => 'Nama supplier';

  @override
  String get supplierNameRequired => 'Nama supplier wajib diisi';

  @override
  String get contactNameLabel => 'Nama kontak';

  @override
  String get phoneLabel => 'Telepon';

  @override
  String get phoneHint => 'mis. 0812-3456-7890';

  @override
  String get emailOptionalLabel => 'Email (opsional)';

  @override
  String get invalidEmailError => 'Format email tidak valid';

  @override
  String get addressLabel => 'Alamat';

  @override
  String get cityLabel => 'Kota';

  @override
  String get cityHint => 'mis. Bandung';

  @override
  String get supplierActiveLabel => 'Supplier aktif';

  @override
  String get supplierActiveHint =>
      'Supplier nonaktif tidak muncul saat memilih supplier.';

  @override
  String saveSupplierFailed(String error) {
    return 'Gagal menyimpan supplier: $error';
  }

  @override
  String get confirmRoleChangeTitle => 'Ganti peran perangkat?';

  @override
  String get confirmRoleChangeCashierBody =>
      'Perangkat ini akan menampilkan menu kasir saja. Pastikan data toko sudah dibagikan ke perangkat ini.';

  @override
  String get confirmRoleChangeOwnerBody =>
      'Perangkat ini akan menampilkan semua menu pemilik.';

  @override
  String get confirmRoleChangeAction => 'Ganti peran';

  @override
  String get deviceRoleTitle => 'Peran Perangkat';

  @override
  String get deviceRoleSubtitle =>
      'Pemilik mengelola stok, produk, dan laporan. Kasir hanya menjual dan mengirim transaksi saat tutup toko.';

  @override
  String get roleFieldLabel => 'Peran';

  @override
  String get roleOwner => 'Pemilik';

  @override
  String get roleCashier => 'Kasir';

  @override
  String get storeNameLabel => 'Nama Toko / Kafe';

  @override
  String get storeNameHint => 'Contoh: Kopi Senja';

  @override
  String get cashierNameFieldLabel => 'Nama Kasir';

  @override
  String get cashierNameHint => 'Nama yang tampil di laporan shift';

  @override
  String get workflowOwnerShare => 'Alur: Pemilik membagikan data toko';

  @override
  String get workflowCashierSell => 'Kasir menjual di perangkatnya';

  @override
  String get workflowCashierShare =>
      'saat tutup toko kasir membagikan file transaksi';

  @override
  String get workflowOwnerImport =>
      'Pemilik mengimpornya di menu Impor Transaksi Kasir.';

  @override
  String get profitTargetSubtitle =>
      'Laba bersih (pendapatan − pengeluaran) yang ingin dicapai pada periode terpilih. Progres dan perkiraan jumlah produk yang perlu terjual tampil di Dashboard Keuangan dan tabel Produk. Kosongkan nominalnya untuk menonaktifkan.';

  @override
  String get profitTargetPeriodLabel => 'Periode target';

  @override
  String profitTargetFieldLabel(String period) {
    return 'Target $period';
  }

  @override
  String get profitTargetFieldHint => 'Contoh: 500.000';

  @override
  String profitTargetCurrentHelper(String period, String amount) {
    return 'Target $period: $amount';
  }

  @override
  String get profitTargetEmptyHelper => 'Belum ada target keuntungan';

  @override
  String get periodDaily => 'Harian';

  @override
  String get periodWeekly => 'Mingguan';

  @override
  String get periodMonthly => 'Bulanan';

  @override
  String ownerPinDeleteBody(String label, String total) {
    return 'Menghapus transaksi $label$total akan mengembalikan stok yang terjual dan tidak bisa dibatalkan.';
  }

  @override
  String get ownerPinDeleteSetupHint =>
      'Belum ada PIN pemilik. Buat PIN sekarang supaya penghapusan transaksi berikutnya juga aman.';

  @override
  String get ownerPinEntryLabel => 'PIN Pemilik';

  @override
  String get deleteTransactionAction => 'Hapus Transaksi';

  @override
  String get createPinAndDeleteAction => 'Buat PIN & Hapus';

  @override
  String get showPinTooltip => 'Tampilkan PIN';

  @override
  String get hidePinTooltip => 'Sembunyikan PIN';

  @override
  String get valuationAndPotentialTitle => 'Valuasi & Potensi';

  @override
  String get potentialFallbackTooltip =>
      'Belum ada riwayat penjualan, memakai estimasi margin tertinggi';

  @override
  String potentialEstimateTooltip(String count) {
    return 'Estimasi berdasarkan resep produk aktif ($count produk) dan penjualan 30 hari terakhir';
  }

  @override
  String get todayPerformanceTitle => 'Performa Hari Ini';

  @override
  String get todayCogsTitle => 'HPP Penjualan Hari Ini';

  @override
  String get todayGrossProfitTitle => 'Laba Kotor Hari Ini';

  @override
  String get purchaseCostByPeriodTitle => 'Biaya Pembelian per Periode';

  @override
  String get noInventoryItemsYet => 'Belum ada item inventori';

  @override
  String get noProductsYet => 'Belum ada produk';

  @override
  String get estimatedProfitColumn => 'Estimasi Laba';

  @override
  String get noProductSalesLast30Days =>
      'Belum ada penjualan produk dalam 30 hari terakhir';

  @override
  String get supplierTitle => 'Supplier';

  @override
  String get supplierScreenSubtitle =>
      'Supplier bahan baku, riwayat pembelian, dan restock stok.';

  @override
  String get supplierSearchHint => 'Cari nama, kontak, telepon, atau email';

  @override
  String deleteSupplierTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get deleteSupplierBody =>
      'Item inventori dari supplier ini tidak dihapus, hanya kaitannya yang dilepas.';

  @override
  String deleteSupplierFailed(String error) {
    return 'Gagal menghapus supplier: $error';
  }

  @override
  String get loadSuppliersFailed => 'Gagal memuat supplier';

  @override
  String get noMatchingSuppliers => 'Tidak ada supplier yang cocok';

  @override
  String get noSuppliersYet => 'Belum ada supplier';

  @override
  String get noSuppliersSearchHint => 'Ubah kata kunci pencarian.';

  @override
  String get noSuppliersEmptyHint =>
      'Tambahkan supplier agar stok bisa dicatat dari pembeliannya.';

  @override
  String get supplierInactiveLabel => 'Supplier nonaktif';

  @override
  String get editSupplierTooltip => 'Ubah supplier';

  @override
  String get contactSectionTitle => 'Kontak';

  @override
  String get emailLabel => 'Email';

  @override
  String get supplierPurchasesTitle => 'Pembelian dari supplier ini';

  @override
  String supplierPurchaseCount(String count) {
    return '$count transaksi';
  }

  @override
  String get supplierTotalSpendCaption => 'Total belanja tercatat';

  @override
  String get supplierNoPurchasesHint =>
      'Belum ada pembelian yang dicatat dengan centang \"Catat sebagai pengeluaran\".';

  @override
  String get supplierItemsTitle => 'Item dari supplier ini';

  @override
  String supplierItemCount(String count) {
    return '$count item';
  }

  @override
  String get supplierNoItemsTitle => 'Belum ada item yang dikaitkan';

  @override
  String get supplierNoItemsHint =>
      'Item otomatis terkait saat stoknya ditambah dari supplier ini.';

  @override
  String get restockAction => 'Restock';

  @override
  String supplierStockSummary(String quantity, String unit, String cogs) {
    return 'Stok $quantity $unit · HPP $cogs';
  }

  @override
  String supplierRestockAdded(
    String name,
    String quantity,
    String unit,
    String expense,
  ) {
    return '$name bertambah $quantity $unit$expense.';
  }

  @override
  String supplierRestockExpenseSuffix(String amount) {
    return ', pengeluaran $amount dicatat';
  }

  @override
  String supplierRestockFailed(String error) {
    return 'Gagal menambah stok: $error';
  }

  @override
  String get posTransactionListTitle => 'Daftar Transaksi POS';

  @override
  String get posTransactionListSubtitle =>
      'Penjualan yang tercatat di perangkat ini.';

  @override
  String get reloadTooltip => 'Muat ulang';

  @override
  String get failedCancelTransaction => 'Gagal membatalkan transaksi';

  @override
  String get noTransactionsYet => 'Belum ada transaksi';

  @override
  String get transactionSummaryEmpty => 'Tanpa barang';

  @override
  String transactionSummaryOtherItems(String count) {
    return '+$count barang lain';
  }

  @override
  String transactionItemsCount(String count) {
    return '$count barang';
  }

  @override
  String get otherPaymentLabel => 'Pembayaran lain';

  @override
  String get transactionMenuTooltip => 'Aksi transaksi';

  @override
  String get deletePermanentlyMenuItem => 'Hapus permanen (perlu PIN)';

  @override
  String transactionDetailTitle(String label) {
    return 'Detail Transaksi $label';
  }

  @override
  String get transactionNoLabel => 'No. Transaksi';

  @override
  String get paymentMethodLabel => 'Metode Pembayaran';

  @override
  String get productsSoldLabel => 'Produk yang Dijual:';

  @override
  String get usedFromInventoryLabel => 'Digunakan dari inventory';

  @override
  String get voidLabel => 'Void';

  @override
  String get refundLabel => 'Refund';

  @override
  String get thisTransactionLabel => 'ini';

  @override
  String get navGroupOperations => 'Operasional';

  @override
  String get navGroupFinance => 'Keuangan';

  @override
  String get navGroupHistoryData => 'Riwayat & Data';

  @override
  String get navGroupSystem => 'Sistem';

  @override
  String get navGroupStore => 'Toko';

  @override
  String get navGroupShift => 'Shift';

  @override
  String get stockOpnameLabel => 'Stock Opname';

  @override
  String get storeDataLabel => 'Data untuk Kasir';

  @override
  String get cashierClosingLabel => 'Tutup Kasir';

  @override
  String get navDescDashboard => 'Ringkasan stok, produk, dan nilai toko';

  @override
  String get navDescInventory =>
      'Bahan baku, harga beli, dan tanggal kedaluwarsa';

  @override
  String get navDescStockOpname => 'Hitung stok fisik dan sesuaikan selisih';

  @override
  String get navDescProducts =>
      'Menu jual, komponen resep, varian, dan tambahan';

  @override
  String get navDescSuppliers => 'Supplier bahan baku dan restock stok';

  @override
  String get navDescShoppingList =>
      'Daftar belanja per supplier dari saran restock';

  @override
  String get navDescAnalytics =>
      'Produk terlaris, jam dan hari tersibuk, margin';

  @override
  String get navDescPos => 'Layani penjualan dan cetak struk';

  @override
  String get navDescBarcode => 'Cari produk lewat barcode';

  @override
  String get navDescFinanceDashboard => 'Pendapatan, pengeluaran, dan margin';

  @override
  String get navDescReports => 'Penjualan, kasir, laba rugi, dan arus kas';

  @override
  String get navDescExpenses => 'Catat biaya operasional toko';

  @override
  String get navDescTransactionHistory => 'Riwayat perubahan stok';

  @override
  String get navDescStoreData => 'Kirim produk & stok ke perangkat kasir';

  @override
  String get navDescCashierImport => 'Terima laporan shift dari kasir';

  @override
  String get navDescShiftHistory => 'Rekap shift dan selisih kas';

  @override
  String get navDescNotifications => 'Peringatan stok menipis dan kedaluwarsa';

  @override
  String get navDescSettings => 'Toko, peran, tampilan, dan cadangan data';

  @override
  String get navDescCashierPos => 'Layani penjualan';

  @override
  String get navDescCashierStock => 'Sisa bahan (hanya lihat)';

  @override
  String get navDescCashierStoreData => 'Impor produk & stok dari pemilik';

  @override
  String get navDescCashierTransactions =>
      'Daftar transaksi POS di perangkat ini';

  @override
  String get navDescCashierClosing => 'Ringkasan shift dan kirim laporan';

  @override
  String get globalSearchCategoryMenu => 'Menu';

  @override
  String get globalSearchCategoryStock => 'Bahan / Stok';

  @override
  String get uncategorized => 'Tanpa kategori';

  @override
  String get storeDataShareEmpty =>
      'Belum ada produk atau stok untuk dibagikan.';

  @override
  String get storeDataShareText => 'Data toko untuk kasir';

  @override
  String get storeDataSharedSuccess =>
      'Data toko dibagikan. Minta kasir mengimpornya di menu Data Toko.';

  @override
  String get storeDataShareFailed => 'Gagal membagikan data toko';

  @override
  String get storeDataPickDialogTitle => 'Pilih file data toko dari pemilik';

  @override
  String get storeDataWrongFile =>
      'File bukan data toko. Minta pemilik membagikan file dari menu Data untuk Kasir.';

  @override
  String storeDataAdjustmentNote(String count) {
    return ', $count perubahan stok';
  }

  @override
  String storeDataReceiveSuccess(
    String inventory,
    String products,
    String adjustment,
  ) {
    return 'Data toko diterima: $inventory bahan, $products produk$adjustment.';
  }

  @override
  String get storeDataReceiveFailed => 'Gagal menerima data toko';

  @override
  String get storeUnnamedLabel => 'Toko belum diberi nama';

  @override
  String get storeNeverShared => 'Belum pernah dibagikan';

  @override
  String storeLastShared(String time) {
    return 'Terakhir dibagikan: $time';
  }

  @override
  String get storeDataCashierSubtitle =>
      'Impor file data_toko dari pemilik agar produk muncul di POS.';

  @override
  String get storeDataOwnerSubtitle =>
      'Bagikan produk dan stok ke perangkat kasir lewat file JSON.';

  @override
  String get storeDataCashierRoleBody =>
      'Perangkat ini berjalan sebagai kasir. Impor file dari pemilik supaya daftar produk dan stok tersedia di POS.';

  @override
  String get storeDataOwnerRoleBody =>
      'Bagikan stok dan produk di perangkat ini ke perangkat kasir. Kasir hanya bisa menjual, tidak mengubah stok atau melihat laporan pemilik.';

  @override
  String get storeDataStockStat => 'Bahan / stok';

  @override
  String get storeDataProductsStat => 'Produk jual';

  @override
  String get storeDataShareButton => 'Bagikan Data Toko';

  @override
  String get storeDataShareHint =>
      'File berisi produk, bahan, dan jumlah stok. Kirim lewat WhatsApp atau simpan ke drive, lalu buka di perangkat kasir.';

  @override
  String storeDataShareMeta(String meta, String version) {
    return '$meta · JSON · format v$version';
  }

  @override
  String storeDataLastReceived(
    String inventory,
    String inserted,
    String updated,
    String products,
  ) {
    return 'Terakhir diterima: $inventory bahan ($inserted baru, $updated diperbarui) dan $products produk.';
  }

  @override
  String get storeDataPickFromOwnerButton => 'Pilih File dari Pemilik';

  @override
  String get storeDataNoOverwriteHint =>
      'Stok yang sudah ada tidak ditimpa, jadi menjual tidak mengembalikan stok lama saat data diimpor ulang.';

  @override
  String storeDataFileFormat(String version) {
    return 'Format file: JSON · versi $version';
  }

  @override
  String get storeDataCashierTitle => 'Data Toko';

  @override
  String get saveBackupDialogTitle => 'Simpan Backup BonInv';

  @override
  String get backupShareText => 'BonInv backup';

  @override
  String get importPosSelectingFile => 'Pilih file transaksi POS...';

  @override
  String get selectPosTransactionFile => 'Pilih File Transaksi POS';

  @override
  String get noFileSelected => 'Tidak ada file dipilih';

  @override
  String get posImportInvalidJson => 'Format JSON tidak valid';

  @override
  String get noValidTransactionsInFile => 'Tidak ada transaksi valid di file';

  @override
  String get importCancelledNoTransactions =>
      'Impor dibatalkan atau tidak ada transaksi untuk diimpor';

  @override
  String confirmImportBody(String count) {
    return 'Siap mengimpor $count transaksi.\n\nIni akan memperbarui inventori dengan mengurangi stok produk yang terjual.\n\nLanjutkan?';
  }

  @override
  String get importCancelled => 'Impor dibatalkan';

  @override
  String importFailedStatus(String error) {
    return 'Impor gagal: $error';
  }

  @override
  String get failedImportPosTransactions => 'Gagal mengimpor transaksi POS';

  @override
  String get inventoryCostTrackingTitle => 'Pelacakan Biaya Inventori';

  @override
  String get inventoryCostPeriodLabel => 'Periode';

  @override
  String get inventoryCostPeriodDay => 'Harian';

  @override
  String get inventoryCostPeriodWeek => 'Mingguan';

  @override
  String get inventoryCostPeriodMonth => 'Bulanan';

  @override
  String get inventoryCostPeriodYear => 'Tahunan';

  @override
  String get inventoryCostTotalLabel => 'Total Biaya';

  @override
  String get inventoryCostAverageLabel => 'Rata-rata';

  @override
  String get inventoryCostNoData => 'Belum ada data biaya';

  @override
  String inventoryCostSubtitle(String period) {
    return 'Biaya $period';
  }

  @override
  String get failedLoadStock => 'Gagal memuat stok';

  @override
  String get cashierStockTitle => 'Stok Tersisa';

  @override
  String get cashierStockSubtitle =>
      'Jumlah bahan yang masih bisa dijual (hanya lihat).';

  @override
  String get cashierStockSearchHint => 'Cari bahan...';

  @override
  String get cashierStockNoResults => 'Coba kata kunci lain.';

  @override
  String get cashierStockEmptyHint =>
      'Impor data toko dari pemilik di menu Data Toko.';

  @override
  String get cashierStockEmptyTitle => 'Belum ada data stok';

  @override
  String get notificationScreenSubtitle =>
      'Peringatan stok menipis, margin produk tidak sehat, dan bahan yang mendekati kedaluwarsa.';

  @override
  String markAllReadTooltip(String count) {
    return 'Tandai semua dibaca ($count)';
  }

  @override
  String get noNotificationsTitle => 'Tidak ada notifikasi';

  @override
  String get noNotificationsBody =>
      'Semua beres! Stok dan masa simpan bahan masih aman.';

  @override
  String get settingsSaveFailed => 'Gagal menyimpan pengaturan';

  @override
  String get resetSettingsConfirmBody =>
      'Yakin ingin mereset semua pengaturan ke nilai bawaan?';

  @override
  String get settingsSubtitle =>
      'Toko, peran perangkat, tampilan, dan cadangan data.';

  @override
  String get settingsStoreRoleSection => 'Toko & Peran';

  @override
  String get appTagline => 'Inventori & Kasir Toko';

  @override
  String get barcodeScannerTitle => 'Scan Barcode';

  @override
  String get barcodeCameraHint => 'Arahkan kamera ke barcode';

  @override
  String get enterBarcodeManually => 'Masukkan Barcode Manual';

  @override
  String get barcodeFieldLabel => 'Barcode';

  @override
  String get pleaseEnterBarcode => 'Masukkan barcode terlebih dahulu';

  @override
  String get processBarcode => 'Proses Barcode';

  @override
  String get cameraNotSupportedNote =>
      'Catatan: pemindai kamera tidak didukung di platform ini';

  @override
  String get dashboardSubtitle =>
      'Ringkasan stok, produk, dan nilai toko hari ini.';

  @override
  String get dashFinanceCostTitle => 'Ringkasan Keuangan & Biaya';

  @override
  String get dashDetailCostLink => 'Detail Biaya →';

  @override
  String get dashSeeAllLink => 'Lihat Semua →';

  @override
  String get dashBestSellersTitle => 'Produk Terlaris (30 Hari)';

  @override
  String get dashSlowMovingTitle => 'Produk Lambat Laku (30 Hari)';

  @override
  String get dashSlowMovingEmpty =>
      'Semua produk terjual dalam 30 hari terakhir';

  @override
  String get dashViewProductsLink => 'Lihat Produk →';

  @override
  String get restockCalcFailed => 'Gagal menghitung saran restock';

  @override
  String restockItemNotFoundInInventory(String name) {
    return 'Item $name tidak ditemukan di inventori';
  }

  @override
  String get generalSupplierLabel => 'supplier umum';

  @override
  String get restockPurchaseRecordFailed => 'Gagal mencatat pembelian stok';

  @override
  String get restockItemsToBuy => 'Bahan perlu dibeli';

  @override
  String get restockEstimatedSpend => 'Perkiraan belanja';

  @override
  String get restockEstimatedCost => 'Perkiraan biaya';

  @override
  String get restockRecordPurchase => 'Catat Pembelian';

  @override
  String get noDataInPeriod => 'Tidak ada data pada periode ini.';

  @override
  String get dateRangeStartShort => 'Awal';

  @override
  String get dateRangeEndShort => 'Akhir';

  @override
  String get duplicateProductNameHint =>
      'Nama ini sudah dipakai produk lain. Produk baru tetap disimpan sebagai entri terpisah.';

  @override
  String get hintOptional => 'Opsional';

  @override
  String get barcodeEntryHint => 'Masukkan atau pindai barcode';

  @override
  String get hppTotalRecipeLabel => 'Total HPP (Modal Resep)';

  @override
  String get estimatedProfitLabel => 'Estimasi Keuntungan';

  @override
  String marginCaption(String margin, String markup) {
    return 'Margin kotor $margin dari harga jual · Markup $markup dari HPP';
  }

  @override
  String totalStockValueLabel(String amount) {
    return 'Total Nilai Stok: $amount';
  }

  @override
  String get sellAsProductLabel => 'Jual sebagai Produk';

  @override
  String get sellAsProductHint =>
      'Centang jika item ini dapat dijual langsung sebagai produk';

  @override
  String get clearExpiryDateTooltip => 'Hapus tanggal kadaluarsa';

  @override
  String get recordAsExpenseTitle => 'Catat sebagai Pengeluaran';

  @override
  String get recordAsExpenseHint =>
      'Otomatis buat catatan pengeluaran untuk pembelian stok ini';

  @override
  String get saveItem => 'Simpan Item';

  @override
  String get loadingSuppliers => 'Memuat supplier...';

  @override
  String get notSetLabel => 'Belum diatur';

  @override
  String get withoutSupplierLabel => 'Tanpa supplier';

  @override
  String get formatShiftJson => 'JSON laporan shift';

  @override
  String get formatTransactionJson => 'JSON transaksi';

  @override
  String get formatTransactionCsv => 'CSV transaksi';

  @override
  String importSupportedFormats(String version) {
    return 'Format didukung: .json laporan shift (versi $version) · .csv/.json transaksi lama';
  }

  @override
  String get neverImported => 'Belum pernah impor';

  @override
  String lastImportedAt(String time) {
    return 'Terakhir diimpor: $time';
  }

  @override
  String get fileValidReady => 'File valid — siap diimpor';

  @override
  String importValidationSummary(String count, String total) {
    return '$count transaksi · $total';
  }

  @override
  String shiftSummaryLine(String cashier, String store, String date) {
    return 'Shift $cashier · $store · $date';
  }

  @override
  String get continueImport => 'Lanjut Impor';

  @override
  String transactionCount(String count) {
    return '$count transaksi';
  }

  @override
  String get shiftHistoryLoadFailed => 'Gagal memuat riwayat shift';

  @override
  String get shiftClosedCountLabel => 'Shift ditutup';

  @override
  String get shiftsWithVarianceLabel => 'Ada selisih';

  @override
  String get totalVarianceLabel => 'Total selisih';

  @override
  String get shiftVarianceMatches => 'Sesuai';

  @override
  String get cashOverLabel => 'Kas lebih';

  @override
  String get cashShortLabel => 'Kas kurang';

  @override
  String get shiftCashierFallbackTitle => 'Shift kasir';

  @override
  String get openingCashShort => 'Modal awal';

  @override
  String get countedCashShort => 'Uang fisik dihitung';

  @override
  String get financialCsvShareText => 'Laporan keuangan (CSV)';

  @override
  String get expenseNotesHintExample => 'mis. Beli es batu';

  @override
  String get activeLabel => 'Aktif';

  @override
  String get inactiveLabel => 'Nonaktif';

  @override
  String get noContactYet => 'Belum ada kontak';

  @override
  String supplierCardMeta(String items, String purchases) {
    return '$items item · $purchases PO';
  }

  @override
  String get transactionStockFailed =>
      'Transaksi tidak disimpan karena stok gagal diproses. Periksa stok bahan lalu coba lagi.';

  @override
  String get saveTransactionsExportTitle => 'Simpan Ekspor Transaksi';

  @override
  String remainingStockHint(String quantity, String unit) {
    return 'Sisa stok: $quantity $unit';
  }

  @override
  String get valueLabel => 'Nilai';

  @override
  String get expiredShort => 'kedaluwarsa';

  @override
  String get todayShort => 'hari ini';

  @override
  String daysShort(String days) {
    return '$days hari';
  }

  @override
  String moreItemsCount(String count) {
    return '+$count lainnya';
  }

  @override
  String addedDateLabel(String date) {
    return 'Ditambahkan: $date';
  }

  @override
  String cashierStockCount(String count) {
    return '$count bahan';
  }

  @override
  String cashierStockLowStockCount(String count) {
    return '$count stok menipis';
  }

  @override
  String restockUsageSummary(String used, String unit, String stock) {
    return 'Terpakai 30 hari: $used $unit · Stok: $stock $unit';
  }

  @override
  String posImportSaved(String count) {
    return 'Impor selesai. Tersimpan: $count';
  }

  @override
  String posImportSkipped(String count) {
    return 'Dilewati: $count (sudah ada)';
  }

  @override
  String posImportFailedCount(String count) {
    return 'Gagal: $count (stok tidak cukup)';
  }

  @override
  String posImportSkippedIds(String ids) {
    return 'ID dilewati: $ids';
  }

  @override
  String posImportSnackSuccess(String count) {
    return 'Berhasil mengimpor $count transaksi';
  }

  @override
  String posImportSnackPartial(String saved, String skipped, String failed) {
    return '$saved transaksi diimpor. $skipped dilewati (sudah ada), $failed gagal (stok tidak cukup).';
  }

  @override
  String get inventorySellNowAction => 'Jual sekarang';

  @override
  String get inventorySetBarcodeAction => 'Atur barcode';

  @override
  String inventoryBarcodeLabel(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get inventoryBarcodeHint => 'Masukkan atau pindai barcode';

  @override
  String get inventoryBarcodeSaved => 'Barcode disimpan';

  @override
  String inventoryBarcodeInUse(String name) {
    return 'Barcode sudah dipakai: $name';
  }

  @override
  String get backupReminderTitle => 'Backup data';

  @override
  String get backupReminderNeverBody =>
      'Data di perangkat ini belum punya backup. Buat backup supaya data aman bila HP hilang atau rusak.';

  @override
  String backupReminderStaleBody(String days) {
    return 'Backup terakhir $days hari lalu. Buat backup baru supaya data aman bila HP hilang atau rusak.';
  }

  @override
  String get backupReminderAction => 'Buat backup';

  @override
  String get receiptHeaderPreviewTitle => 'Pratinjau kepala struk';
}
