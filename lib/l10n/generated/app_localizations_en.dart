// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get notificationJustNow => 'Just now';

  @override
  String notificationMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String notificationHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String notificationDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get notificationViewStock => 'View Stock';

  @override
  String get notificationLowStockTitle => 'Low Stock Alert';

  @override
  String notificationLowStockMessage(
    String itemName,
    String quantity,
    String unit,
    String threshold,
  ) {
    return '$itemName is down to $quantity $unit (minimum threshold: $threshold $unit)';
  }

  @override
  String get notificationLowMarginTitle => 'Unhealthy Product Margin';

  @override
  String get notificationLowMarginZeroDifference => 'no profit per unit';

  @override
  String notificationLowMarginLossDiff(String amount) {
    return 'loses $amount per unit';
  }

  @override
  String notificationLowMarginMessage(
    String itemName,
    String sellingPrice,
    String cogs,
    String difference,
  ) {
    return '$itemName sells for $sellingPrice while COGS is $cogs: $difference.';
  }

  @override
  String get notificationExpiryTitle => 'Expiry Warning';

  @override
  String notificationExpiryMessage(String itemName, String date) {
    return '$itemName expires on $date';
  }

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
  String get cartCleared => 'Cart cleared';

  @override
  String get subtotal => 'Subtotal:';

  @override
  String get cart => 'Cart';

  @override
  String get emptyCart => 'Empty Cart';

  @override
  String get addProductsToStartTransaction =>
      'Add products to start transaction';

  @override
  String get cancelTransaction => 'Cancel Transaction?';

  @override
  String get cancelTransactionConfirmation =>
      'Are you sure you want to cancel this transaction?';

  @override
  String get cancelTransactionDescription =>
      'The transaction will be deleted and inventory will be restored.';

  @override
  String get yesCancel => 'Yes, Cancel';

  @override
  String get transactionCancelled => 'Transaction cancelled successfully';

  @override
  String get failedToCancelTransaction => 'Failed to cancel transaction';

  @override
  String get selectPaymentMethod => 'Select Payment Method';

  @override
  String get paymentMethodCash => 'Cash';

  @override
  String get paymentMethodCard => 'Card';

  @override
  String get paymentMethodTransfer => 'Transfer';

  @override
  String get paymentMethodEWallet => 'E-Wallet';

  @override
  String get paymentMethodOther => 'Other';

  @override
  String get tax => 'Tax';

  @override
  String get discount => 'Discount';

  @override
  String get taxPercent => 'Tax (%)';

  @override
  String get discountRupiah => 'Discount (Rp)';

  @override
  String get processTransactionButton => 'PROCESS TRANSACTION';

  @override
  String get items => 'item';

  @override
  String get item => 'item';

  @override
  String get remove => 'Remove';

  @override
  String get noTransactionsToExport => 'No transactions to export';

  @override
  String get exportTransactions => 'Export Transactions';

  @override
  String get readyToExport => 'Ready to export:';

  @override
  String get transactions => 'transaction(s)';

  @override
  String get continueButton => 'Continue';

  @override
  String get exportFormat => 'Export Format';

  @override
  String get commaSeparatedValues => 'Comma-separated values';

  @override
  String get javascriptObjectNotation => 'JavaScript Object Notation';

  @override
  String get chooseExportMethod => 'Choose how you want to export the file:';

  @override
  String get saveFile => 'Save File';

  @override
  String get share => 'Share';

  @override
  String get fileSavedTo => 'File saved to:';

  @override
  String get exportedTransactionsSuccessfully => 'Exported';

  @override
  String get failedToExportTransactions => 'Failed to export transactions';

  @override
  String get selectProductsFile => 'Select Products File';

  @override
  String get invalidJsonFormat =>
      'Invalid JSON format. Expected an array of products.';

  @override
  String get unsupportedFileFormat =>
      'Unsupported file format. Please use CSV or JSON.';

  @override
  String get noValidProductsFound => 'No valid products found in file';

  @override
  String get successfullyImportedProducts => 'Successfully imported';

  @override
  String get failedToImportProducts => 'Failed to import products';

  @override
  String get productAdded => 'Product added:';

  @override
  String get noProductsWithoutBarcode => 'No products without barcode found';

  @override
  String get barcodeAssignedAndAddedToCart => 'Barcode assigned to';

  @override
  String get failedToAssignBarcode => 'Failed to assign barcode';

  @override
  String get failedToScanBarcode => 'Failed to scan barcode';

  @override
  String get scanBarcode => 'Scan Barcode';

  @override
  String productAlreadyInCart(String productName) {
    return '$productName is already in cart. Delete it to add again.';
  }

  @override
  String get transactionList => 'Transaction List';

  @override
  String get repeatLastTransaction => 'Repeat Last Transaction';

  @override
  String get noPreviousTransaction => 'No previous transaction to repeat.';

  @override
  String lastTransactionRepeated(String orderNumber) {
    return 'Transaction $orderNumber repeated into the cart.';
  }

  @override
  String get importProducts => 'Import Products';

  @override
  String get exportTransactionsTooltip => 'Export Transactions';

  @override
  String get moreOptions => 'More Options';

  @override
  String get posProductsRefreshed => 'POS products refreshed';

  @override
  String get posProductsSynced => 'POS products synced with inventory';

  @override
  String get failedToSync => 'Failed to sync:';

  @override
  String get clearAllProducts => 'Clear All Products';

  @override
  String get clearAllProductsConfirmation =>
      'Are you sure you want to remove all products from POS?';

  @override
  String get clearAllProductsDescription => 'This action cannot be undone.';

  @override
  String get clearAll => 'Clear All';

  @override
  String get allPosProductsCleared => 'All POS products cleared';

  @override
  String get failedToClear => 'Failed to clear:';

  @override
  String get refreshProducts => 'Refresh Products';

  @override
  String get syncWithInventory => 'Sync with Inventory';

  @override
  String get clearAllProductsMenu => 'Clear All Products';

  @override
  String get noProductsImported => 'No Products Imported';

  @override
  String get importProductsFromInventory =>
      'Import products from the inventory app to get started';

  @override
  String get useImportButtonInAppBar =>
      'Use the import button in the app bar to import products';

  @override
  String get ok => 'OK';

  @override
  String get importProductsButton => 'Import Products';

  @override
  String get noProductsAvailable => 'No products available';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get allTransactions => 'All Transactions';

  @override
  String get additions => 'Additions';

  @override
  String get deductions => 'Deductions';

  @override
  String get transfers => 'Transfers';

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
  String noItemsExpiringInDays(int daysAhead) {
    return 'No items expiring in the next $daysAhead days';
  }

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
  String get inventoryDescriptionHint => 'Example: roasted coffee, 1 kg pack';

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
  String expiresOn(int day, int month, int year) {
    return 'Expires: $day/$month/$year';
  }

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

  @override
  String get inventoryCostSummary => 'Inventory Cost Summary';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get thisYear => 'This Year';

  @override
  String get currentInventoryValueTooltip =>
      'Current inventory value (what is currently in stock)';

  @override
  String get potentialRevenueTooltip =>
      'Value of current stock at selling price: remaining quantity x selling price per unit. Unaffected by deleting products.';

  @override
  String get potentialProfitTooltip =>
      'Potential profit = Potential Revenue - Total Inventory Cost';

  @override
  String get searchHint => 'Search...';

  @override
  String get noItemsMatchSearch => 'No items match your search';

  @override
  String get tryAdjustingSearch =>
      'Try adjusting your search or filter criteria';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get addNewCategory => 'Add New Category';

  @override
  String get addNewCategoryMenu => 'Add New Category...';

  @override
  String get categoryName => 'Category Name';

  @override
  String get enterCategoryName => 'Enter category name';

  @override
  String get sortBy => 'Sort By';

  @override
  String get backupRestore => 'Backup & Restore';

  @override
  String get backupRestoreSubtitle => 'Whole database and app settings';

  @override
  String get backupData => 'Backup Data';

  @override
  String get restoreData => 'Restore Data';

  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get importPosTransactions => 'Import POS Transactions';

  @override
  String get status => 'Status';

  @override
  String get backupDataDescription =>
      'Create one file containing the whole database (stock, products, transactions, expenses) and app settings.';

  @override
  String get restoreDataDescription =>
      'Restore from a backup file. Current data is replaced after the app is reopened.';

  @override
  String get createBackupFile => 'Create Backup File';

  @override
  String get chooseBackupFile => 'Choose Backup File';

  @override
  String get backupInProgress => 'Creating backup...';

  @override
  String get restoreInProgress => 'Preparing restore...';

  @override
  String get backupCreatedSuccessfully => 'Backup file created successfully.';

  @override
  String get failedToCreateBackup => 'Failed to create backup';

  @override
  String get failedToRestoreBackup => 'Failed to restore data';

  @override
  String get restoreConfirmTitle => 'Restore data from backup?';

  @override
  String get restoreConfirmWarning =>
      'All current data will be replaced with the backup contents. A safety copy of the database is created automatically before restoring.';

  @override
  String get backupCreatedAtLabel => 'Created';

  @override
  String get backupAppVersionLabel => 'App version';

  @override
  String get restoreNow => 'Restore';

  @override
  String get restoreReadyTitle => 'Restore ready';

  @override
  String get restoreReadyMessage =>
      'Close and reopen BonInv to apply the restore. Do not add data before the app is reopened.';

  @override
  String get understood => 'Got it';

  @override
  String get lastBackupLabel => 'Last backup';

  @override
  String get neverBackedUp => 'Never';

  @override
  String backupSavedTo(String path) {
    return 'Backup saved to $path';
  }

  @override
  String get noLocalBackupsFound => 'No backup files found';

  @override
  String get noLocalBackupsHint =>
      'Put a backup (.zip) file in the Downloads folder, then try again.';

  @override
  String get autoBackupHint =>
      'Runs automatically when the app opens. Set the interval in Settings.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get restoreDataHint =>
      'Current data will be overwritten by the backup. After restoring, close and reopen the app.';

  @override
  String get notABackupFile =>
      'The selected file is not a valid BonInv backup.';

  @override
  String get importPosTransactionsDescription =>
      'Import POS transaction files from Android POS app to update inventory.';

  @override
  String get exportingData => 'Exporting data...';

  @override
  String get exportCompletedSuccessfully => 'Export completed successfully!';

  @override
  String get exportFailed => 'Export failed:';

  @override
  String get pleaseSelectCsvFile => 'Please select a CSV file to import...';

  @override
  String get inventoryData => 'Inventory Data:';

  @override
  String get productsData => 'Products Data:';

  @override
  String get close => 'Close';

  @override
  String get stock => 'Stock';

  @override
  String get failedToExportData => 'Failed to export data';

  @override
  String get selectInventoryItem => 'Select Inventory Item';

  @override
  String get searchInventoryItem => 'Search Inventory Item';

  @override
  String get searchInventoryItemHint => 'Type an item name...';

  @override
  String get quantityNeeded => 'Quantity Needed';

  @override
  String get noInventoryItemsAvailable =>
      'No inventory items available. Please add inventory items first.';

  @override
  String get componentAlreadyAdded =>
      'This inventory item is already added as a component';

  @override
  String get barcodeOptional => 'Barcode (Optional)';

  @override
  String get productVariants => 'Product Variants';

  @override
  String get productAddOns => 'Product Add-ons';

  @override
  String get saveProduct => 'Save Product';

  @override
  String get hppLabel => 'COGS';

  @override
  String get profitMarginLabel => 'Profit Margin';

  @override
  String get stockOpnameSubtitle =>
      'Count physical stock and adjust the difference against system stock.';

  @override
  String get stockOpnameSearchLabel => 'Search ingredients';

  @override
  String get stockOpnameNoteLabel => 'Note (optional)';

  @override
  String get stockOpnameNoteHint => 'e.g. End-of-month physical count';

  @override
  String get stockOpnameCountedLabel => 'Counted';

  @override
  String stockOpnameCountedValue(int counted, int total) {
    return '$counted / $total ingredients';
  }

  @override
  String get stockOpnameChangedLabel => 'Changed';

  @override
  String stockOpnameChangedValue(int count) {
    return '$count ingredients';
  }

  @override
  String get stockOpnameDifferenceValueLabel => 'Difference value';

  @override
  String get stockOpnameInvalidInput =>
      'Some physical stock fields are invalid. Fix them before saving.';

  @override
  String get stockOpnameEmptyTitle => 'No ingredients yet';

  @override
  String get stockOpnameEmptySubtitle =>
      'Add ingredients in Inventory before doing a stock opname.';

  @override
  String get stockOpnameNoResultsTitle => 'No ingredients found';

  @override
  String get stockOpnameNoResultsSubtitle => 'Try another keyword.';

  @override
  String stockOpnameSystemStock(String quantity, String unit) {
    return 'System stock: $quantity $unit';
  }

  @override
  String get stockOpnamePhysicalStock => 'Physical stock';

  @override
  String get stockOpnameInvalidNumber => 'Invalid number';

  @override
  String get stockOpnameNotCounted => 'Not counted';

  @override
  String get stockOpnameMatches => 'Matches';

  @override
  String get stockOpnameConfirmTitle => 'Save Stock Opname?';

  @override
  String stockOpnameConfirmBody(int count, String difference) {
    return '$count ingredients will be adjusted. Difference value: $difference.';
  }

  @override
  String stockOpnameConfirmNote(String note) {
    return 'Note: $note';
  }

  @override
  String get stockOpnameConfirmHistory =>
      'This change is recorded in stock history.';

  @override
  String get stockOpnameSavedNoDifference => 'No stock difference.';

  @override
  String stockOpnameSaved(int count) {
    return 'Stock opname saved. $count ingredients adjusted.';
  }

  @override
  String get stockOpnameSaveFailed => 'Failed to save stock opname';

  @override
  String stockOpnameSaveCount(int count) {
    return 'Save ($count)';
  }

  @override
  String get stockOpnameSaveNoCountTooltip =>
      'Enter at least one physical stock to save.';

  @override
  String get stockOpnameSaveNoDifferenceTooltip =>
      'Physical stock matches system stock. Nothing to save.';

  @override
  String get stockOpnameMatch => 'Match';

  @override
  String get stockOpnameClearSearch => 'Clear search';

  @override
  String get stockOpnameColumnItem => 'Ingredient';

  @override
  String get stockOpnameColumnSystem => 'System stock';

  @override
  String get stockOpnameColumnPhysical => 'Physical stock';

  @override
  String get stockOpnameColumnDifference => 'Difference';

  @override
  String get stockOpnameColumnStatus => 'Status';

  @override
  String get stockOpnameDifferent => 'Difference';

  @override
  String get startShiftTitle => 'Start Shift';

  @override
  String get startShiftDescription =>
      'Enter the cash in the drawer when the shift starts. This amount is used to calculate expected cash at closing.';

  @override
  String get startShiftOpeningCashLabel => 'Opening cash (Rp)';

  @override
  String get startShiftOpeningCashHint => 'e.g. 150000';

  @override
  String get startShiftOpeningCashRequired => 'Enter opening cash';

  @override
  String get shiftCashierTitle => 'Cashier Shift';

  @override
  String get shiftCashierSubtitle =>
      'Start a shift with opening cash, then view the recap at closing.';

  @override
  String get shiftReloadTooltip => 'Reload';

  @override
  String get shiftBackToOwner => 'Back to Owner Mode';

  @override
  String get shiftNoActive =>
      'No active shift. Enter the cash currently in the drawer (opening cash) so end-of-shift cash can be calculated.';

  @override
  String get shiftOpeningCashHint => 'Example: 200000';

  @override
  String get shiftStartButton => 'Start Shift';

  @override
  String shiftCashierLabel(String name) {
    return 'Cashier: $name';
  }

  @override
  String shiftStartedAt(String time) {
    return 'Shift started: $time';
  }

  @override
  String get shiftTransactionsLabel => 'Transactions';

  @override
  String get shiftItemsSoldLabel => 'Items sold';

  @override
  String get shiftRevenueLabel => 'Shift revenue';

  @override
  String get shiftCogsLabel => 'COGS of items sold';

  @override
  String get shiftGrossProfitLabel => 'Gross profit';

  @override
  String get shiftCashSalesLabel => 'Cash sales';

  @override
  String get shiftDrawerExpensesLabel => 'Expenses from drawer';

  @override
  String get shiftExpectedCashLabel => 'Expected cash';

  @override
  String get shiftCountedCashLabel => 'Counted cash in drawer (Rp)';

  @override
  String get shiftVarianceLabel => 'Cash difference';

  @override
  String get shiftCountedCashInvalid =>
      'Enter a valid counted cash amount (0 or more).';

  @override
  String get shiftReportSaveFailed => 'Failed to save shift recap';

  @override
  String get shiftHistoryTitle => 'Shift History';

  @override
  String get shiftHistorySubtitle =>
      'Closed shifts and their cash differences.';

  @override
  String get shiftHistoryEmpty => 'No closed shifts yet';

  @override
  String get shiftHistoryEmptyHint =>
      'A shift appears here after the cashier closes it.';

  @override
  String get actionQueueTitle => 'Needs attention';

  @override
  String get actionQueueSubtitle =>
      'Low stock and near-expiry ingredients, ordered by urgency.';

  @override
  String get actionQueueEmpty => 'Stock and expiry dates are healthy.';

  @override
  String actionQueueLowStock(int count) {
    return '$count ingredients low on stock';
  }

  @override
  String actionQueueExpiry(int count) {
    return '$count ingredients near or past expiry';
  }

  @override
  String get actionQueueView => 'View';

  @override
  String get actionQueueRestock => 'Restock ideas';

  @override
  String get restockSuggestionsTitle => 'Restock Suggestions';

  @override
  String get restockSuggestionsSubtitle =>
      'Estimated purchases from the last 30 days of sales.';

  @override
  String get restockSuggestionsEmpty => 'Stock covers the next 30 days';

  @override
  String get restockSuggestionsEmptyHint =>
      'No ingredient needs restocking based on recent sales.';

  @override
  String get restockOpenInventory => 'Open Inventory';

  @override
  String get shiftShareReport => 'Share Shift Report';

  @override
  String get shiftEndAndRecap => 'End Shift & View Recap';

  @override
  String get shiftShareHint =>
      'Send the file to the owner (WhatsApp, email, or drive). The owner imports it in Import Cashier Transactions; their stock is reduced according to the sales.';

  @override
  String get shiftStartInvalidCash =>
      'Enter a valid opening cash amount (0 or more).';

  @override
  String get shiftStartFailed => 'Failed to start shift';

  @override
  String get shiftRequiredBeforeSale =>
      'Start a shift before completing a transaction.';

  @override
  String shiftStartSuccess(String amount) {
    return 'Shift started with opening cash $amount.';
  }

  @override
  String get shiftRecapTitle => 'Shift Recap';

  @override
  String get shiftRecapHint =>
      'Match the expected cash with the physical cash in the drawer before closing the shift.';

  @override
  String get shiftClose => 'Close Shift';

  @override
  String get shiftEndFailed => 'Failed to close shift';

  @override
  String get shiftEndSuccess =>
      'Shift closed. Start a new shift when the cashier opens again.';

  @override
  String get shiftSharedTitle => 'Shift shared';

  @override
  String get shiftSharedBody =>
      'Mark this shift as finished? The next transactions will count as a new shift.';

  @override
  String get shiftLater => 'Later';

  @override
  String get shiftSharedCloseSuccess =>
      'Shift closed. New transactions will go to the next shift.';

  @override
  String get shiftShareFailed => 'Failed to share shift report';

  @override
  String get shiftFileSavedTitle => 'Shift report saved';

  @override
  String get shiftFileSavedBody =>
      'The report is saved on this device. Share it with the owner now so the sales can be imported.';

  @override
  String get shiftShareNow => 'Share now';

  @override
  String get shiftFileSaveFailed =>
      'The shift is saved in the app, but the share file could not be created. Try Share Shift Report again.';

  @override
  String get shiftLoadFailed => 'Failed to load shift transactions';

  @override
  String get ownerPinRequiredTitle => 'Owner PIN required';

  @override
  String get ownerPinCreateTitle => 'Create Owner PIN';

  @override
  String get ownerPinChangeTitle => 'Change Owner PIN';

  @override
  String get ownerPinSetupDescription =>
      'This PIN is required before leaving cashier mode.';

  @override
  String get ownerPinExitDescription =>
      'Enter the owner PIN to leave cashier mode.';

  @override
  String get ownerPinNewLabel => 'New PIN (at least 4 digits)';

  @override
  String get ownerPinConfirmLabel => 'Confirm PIN';

  @override
  String get ownerPinMinLength => 'PIN must be at least 4 digits.';

  @override
  String get ownerPinMismatch => 'PIN confirmation does not match.';

  @override
  String get ownerPinSaveFailed => 'Failed to save PIN. Try again.';

  @override
  String get ownerPinSave => 'Save PIN';

  @override
  String get ownerPinWrong => 'Wrong PIN. Try again.';

  @override
  String get ownerPinVerifyAction => 'Log in';

  @override
  String get ownerPinNotSet => 'Owner PIN is not set';

  @override
  String get ownerPinIsSet => 'Owner PIN is set';

  @override
  String get ownerPinSetAction => 'Set PIN';

  @override
  String get ownerPinChangeAction => 'Change PIN';

  @override
  String get ownerPinRecoveryTitle => 'PIN Recovery Code';

  @override
  String get ownerPinRecoveryBody =>
      'Keep this code in a safe place. It is shown only once and is used to reset the PIN if you forget it.';

  @override
  String get ownerPinRecoveryCopied => 'Recovery code copied.';

  @override
  String get copyCode => 'Copy code';

  @override
  String get ownerPinForgot => 'Forgot PIN?';

  @override
  String get ownerPinRecoveryInputLabel => 'Recovery code';

  @override
  String get ownerPinRecoveryInvalid => 'Wrong recovery code.';

  @override
  String get ownerPinRecoveryUnavailable =>
      'This PIN was created without a recovery code. No recovery code is available.';

  @override
  String get ownerPinResetTitle => 'Reset PIN';

  @override
  String get ownerPinResetDescription =>
      'Enter the recovery code shown when the PIN was created, then set a new PIN.';

  @override
  String get ownerPinResetAction => 'Reset';

  @override
  String get setupWelcomeTitle => 'Welcome to BonInv';

  @override
  String get setupWelcomeBody =>
      'A quick setup: device role, store name, cashier name (optional), and owner PIN (optional). You can change all of this later in Settings.';

  @override
  String get setupRoleTitle => 'Who uses this device?';

  @override
  String get setupOwnerTitle => 'Owner';

  @override
  String get setupOwnerBody =>
      'Manages stock, products, reports, and expenses.';

  @override
  String get setupCashierTitle => 'Cashier';

  @override
  String get setupCashierBody =>
      'Only sells in POS and sends the shift report.';

  @override
  String get setupStoreNameLabel => 'Store name';

  @override
  String get setupStoreNameHint => 'e.g. Kopi Senja';

  @override
  String get setupCashierNameLabel => 'Cashier name (optional)';

  @override
  String get setupPinTitle => 'Owner PIN (optional)';

  @override
  String get setupPinBody =>
      'This PIN is asked before leaving cashier mode or deleting a sale. You may leave it empty.';

  @override
  String get setupPinLabel => 'PIN';

  @override
  String get setupPinConfirmLabel => 'Repeat PIN';

  @override
  String get setupNext => 'Next';

  @override
  String get setupBack => 'Back';

  @override
  String get setupFinish => 'Finish';

  @override
  String get setupSkip => 'Skip for now';

  @override
  String get setupStoreNameRequired => 'Store name is required.';

  @override
  String get shiftNoTransactions => 'No transactions in this shift.';

  @override
  String get shiftShareText => 'Cashier shift report for the owner';

  @override
  String get shiftStoreFallback => 'Store';

  @override
  String get shiftOwnerLoginTitle => 'Sign in as Owner';

  @override
  String get shiftOwnerPinLabel => 'Owner PIN';

  @override
  String get shiftLogin => 'Sign in';

  @override
  String get shiftOwnerPinWrong => 'Incorrect owner PIN';

  @override
  String get shiftBackToOwnerTitle => 'Back to Owner Mode';

  @override
  String get shiftBackToOwnerBody =>
      'This device will open full owner access. Continue?';

  @override
  String get shiftContinue => 'Continue';

  @override
  String get financialDashboardTitle => 'Financial Dashboard';

  @override
  String get financialDashboardSubtitle =>
      'Revenue, expenses, and profit for this period.';

  @override
  String get financialReportsTitle => 'Financial Reports';

  @override
  String get revenue => 'Revenue';

  @override
  String get expenses => 'Expenses';

  @override
  String get expenseSingle => 'Expense';

  @override
  String get cogsShort => 'COGS';

  @override
  String get cogsFull => 'Cost of Goods Sold (COGS)';

  @override
  String get grossProfit => 'Gross Profit';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get netProfitLower => 'Net profit';

  @override
  String get grossProfitFormula => 'Revenue − COGS';

  @override
  String get netProfitFormula => 'Gross Profit − Expenses';

  @override
  String get totalRevenue => 'Total Revenue';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get totalCogs => 'Total COGS';

  @override
  String get newValue => 'New';

  @override
  String get sameValue => 'Same';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportReport => 'Export Report';

  @override
  String get selectSingleDate => 'Select a Single Date...';

  @override
  String get selectDateRange => 'Select a Date Range...';

  @override
  String get dateRange => 'Date Range';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get allPeriods => 'All Periods';

  @override
  String get selectReportPeriod => 'Choose Report Period';

  @override
  String get applyFilter => 'Apply';

  @override
  String periodLabel(Object range) {
    return 'Period: $range';
  }

  @override
  String get revenueByPaymentMethod => 'Revenue by Payment Method';

  @override
  String get expensesByCategory => 'Expenses by Category';

  @override
  String get salesTransactions => 'Sales Transactions';

  @override
  String get noRevenueInPeriod => 'No revenue in this period.';

  @override
  String get noExpensesInPeriod => 'No expenses in this period.';

  @override
  String get noTransactionsInPeriod => 'No transactions in this period.';

  @override
  String get noItemsSoldInPeriod => 'No items sold in this period.';

  @override
  String get noSoldProductsInPeriod => 'No products sold in this period.';

  @override
  String get noFinancialData => 'No data';

  @override
  String get noFinancialDataInPeriod => 'No financial data in this period';

  @override
  String get openPosAction => '+ Open POS';

  @override
  String get recordExpenseAction => '+ Record Expense';

  @override
  String get loadFinancialFailed => 'Failed to load financial data';

  @override
  String get loadDetailsFailed => 'Failed to load details';

  @override
  String get csvExportFailed => 'Failed to export CSV';

  @override
  String get reportExportFailed => 'Failed to export report';

  @override
  String get profitLoss => 'Profit & Loss';

  @override
  String get cashFlow => 'Cash Flow';

  @override
  String get netCashFlow => 'Net Cash Flow';

  @override
  String get cashFlowOperating => 'Cash Flow from Operations';

  @override
  String get cashFlowInvesting => 'Cash Flow from Investing';

  @override
  String get cashFlowFinancing => 'Cash Flow from Financing';

  @override
  String get cashFlowChange => 'Increase / Decrease in Net Cash';

  @override
  String get profitLossReportTitle => 'PROFIT & LOSS REPORT';

  @override
  String get cashFlowReportTitle => 'CASH FLOW REPORT';

  @override
  String get grossProfitUpper => 'GROSS PROFIT';

  @override
  String get netProfitUpper => 'NET PROFIT / LOSS';

  @override
  String get comparisonTitle => 'Comparison with previous period';

  @override
  String get comparisonHint =>
      'Percentages are calculated from the previous period\'s value.';

  @override
  String get revenueTooltip =>
      'Total sales for this period before COGS and operating costs.';

  @override
  String get expensesTooltip =>
      'Operating costs for this period such as rent, salaries, utilities, and supplies.';

  @override
  String get cogsTooltip =>
      'Cost of goods sold: the value of ingredients used for products sold (recipe × ingredient price).';

  @override
  String get grossProfitTooltip =>
      'Revenue − COGS. Profit from sales before operating costs.';

  @override
  String get netProfitTooltip =>
      'Gross profit − expenses. Final profit after all costs.';

  @override
  String get profitMarginTooltip => 'Net profit ÷ revenue × 100%.';

  @override
  String get topProfitableProducts => 'Most Profitable Products';

  @override
  String get cogsDetailTitle => 'COGS of Sold Items';

  @override
  String get cogsDetailSubtitle => 'COGS per item sold in this period.';

  @override
  String get grossProfitCalcTitle => 'Gross Profit Calculation';

  @override
  String get netProfitCalcTitle => 'Net Profit Calculation';

  @override
  String get marginCalcTitle => 'Margin Calculation';

  @override
  String get revenueCalcHint => 'Revenue − COGS, before operating costs.';

  @override
  String get expensesCalcHint => 'Operating expenses in this period.';

  @override
  String get grossProfitCalcHint =>
      'Gross profit minus expenses in this period.';

  @override
  String get netProfitCalcHint => 'Revenue minus COGS minus expenses.';

  @override
  String get marginCalcHint => 'Net profit compared to revenue.';

  @override
  String get negativeMarginNote =>
      'Costs are higher than revenue. A margin below -100% means total costs exceed all sales.';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get profitTarget => 'Profit Target';

  @override
  String get noProfitTarget => 'No profit target yet.';

  @override
  String get setTarget => 'Set Target →';

  @override
  String get targetReached =>
      'Target reached — this period\'s profit has passed the target.';

  @override
  String targetRemaining(Object amount) {
    return 'Remaining $amount to reach the target.';
  }

  @override
  String targetEstimatedUnits(Object avgProfit, Object units) {
    return '≈ $units more units need to be sold ($avgProfit/unit this period).';
  }

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentCard => 'Card';

  @override
  String get paymentTransfer => 'Transfer';

  @override
  String get paymentEWallet => 'E-Wallet';

  @override
  String get paymentOther => 'Others';

  @override
  String get expenseCategoryRent => 'Rent';

  @override
  String get expenseCategoryUtilities => 'Utilities';

  @override
  String get expenseCategorySalary => 'Salary';

  @override
  String get expenseCategorySupplies => 'Supplies';

  @override
  String get expenseCategoryMarketing => 'Marketing';

  @override
  String get expenseCategoryMaintenance => 'Maintenance';

  @override
  String get expenseCategoryTransportation => 'Transportation';

  @override
  String get expenseCategoryOther => 'Others';

  @override
  String get expenseManagement => 'Expense Management';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get editExpense => 'Edit Expense';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get categoryLabel => 'Category';

  @override
  String get amountLabel => 'Amount';

  @override
  String get dateLabel => 'Date';

  @override
  String get notesOptional => 'Notes (Optional)';

  @override
  String get attachReceipt => 'Attach';

  @override
  String get noAttachment => 'No attachment yet';

  @override
  String get removeAttachment => 'Remove attachment';

  @override
  String get attachReceiptFailed => 'Failed to attach receipt';

  @override
  String get receiptFileMissing => 'Receipt file not found';

  @override
  String get deleteExpense => 'Delete Expense';

  @override
  String deleteExpenseConfirm(Object description) {
    return 'Delete expense \"$description\"?';
  }

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get expenseSaveFailed => 'Failed to save expense';

  @override
  String get expenseLoadFailed => 'Failed to load expenses';

  @override
  String get expenseDeleteFailed => 'Failed to delete expense';

  @override
  String get descriptionRequired => 'Description is required';

  @override
  String get amountRequired => 'Amount is required';

  @override
  String get amountMustBePositive => 'Amount must be greater than 0';

  @override
  String get recurringExpense => 'Recurring';

  @override
  String recurringEveryDays(Object days) {
    return 'Repeats every $days days';
  }

  @override
  String get recurringHint =>
      'Record automatically each period while this cost continues.';

  @override
  String get monthly30Days => 'Monthly (30 days)';

  @override
  String autoGeneratedExpenses(Object count) {
    return '$count recurring expenses recorded automatically';
  }

  @override
  String get filterExpenses => 'Filter Expenses';

  @override
  String get clearFilter => 'Clear Filter';

  @override
  String get importTransactionsTitle => 'Import Cashier Transactions';

  @override
  String get importTransactionsSubtitle =>
      'Receive the shift file from the cashier so sales reach the reports.';

  @override
  String get cashierReport => 'Report from cashier';

  @override
  String get cashierReportHint =>
      'At closing time the cashier shares a shift report file. Open it here; the transactions go into POS history and ingredient stock decreases automatically.';

  @override
  String get pickShiftFile => 'Choose Shift Report File';

  @override
  String get lastImport => 'Last import';

  @override
  String get reconciliation => 'Reconciliation';

  @override
  String get newTransactions => 'New transactions';

  @override
  String get alreadyPresent => 'Already present (matched)';

  @override
  String get failedDueToStock => 'Failed due to stock';

  @override
  String get expectedCash => 'Expected cash';

  @override
  String get countedCash => 'Cash counted by cashier';

  @override
  String get duplicateNote =>
      'Transactions that were imported before count as matched and are not added twice.';

  @override
  String get shiftImportFailed => 'Failed to import cashier transactions';

  @override
  String get invalidShiftFile => 'This is not a valid cashier shift report.';

  @override
  String get invalidCsvFormat => 'Invalid CSV format.';

  @override
  String get useJsonOrCsv => 'Use a JSON or CSV file.';

  @override
  String get noTransactionsInFile => 'No transactions in this file.';

  @override
  String get confirmImport => 'Confirm Import';

  @override
  String get importAction => 'Import';

  @override
  String shiftFromCashier(Object name) {
    return 'Shift from $name.';
  }

  @override
  String get cashierFallback => 'cashier';

  @override
  String get paymentMethodBreakdown => 'Payment Method Breakdown';

  @override
  String get reportedVsImported => 'Report vs imported';

  @override
  String get missingTransactions => 'Not imported';

  @override
  String get reconciledTotal => 'Total matched';

  @override
  String get storeLabel => 'Store';

  @override
  String get reportTotal => 'Report total';

  @override
  String get cashierLabel => 'Cashier';

  @override
  String get vsPreviousPeriod => 'vs previous period';

  @override
  String get periodToday => 'Today';

  @override
  String get periodThisWeek => 'This Week';

  @override
  String get periodThisMonth => 'This Month';

  @override
  String get periodThisYear => 'This Year';

  @override
  String get periodLastMonth => 'Last Month';

  @override
  String get periodAllTime => 'All Time';

  @override
  String get selectDatePlaceholder => 'Pick a date';

  @override
  String get perUnit => 'per unit';

  @override
  String get soldLabel => 'sold';

  @override
  String get transactionSingle => 'Transaction';

  @override
  String get emptyInPeriod => 'No data in this period.';

  @override
  String get addExpenseTitle => 'Add Expense';

  @override
  String get expenseUpdated => 'Expense updated successfully';

  @override
  String get expenseAdded => 'Expense added successfully';

  @override
  String get expenseDeleted => 'Expense deleted successfully';

  @override
  String get expenseDescriptionHint => 'Enter the expense description';

  @override
  String get expenseDateTitle => 'Expense Date';

  @override
  String get expenseNotesHint => 'Add a note if needed';

  @override
  String get receiptTitle => 'Receipt / Proof';

  @override
  String get repeatEvery => 'Repeat Every';

  @override
  String get weekly7Days => 'Weekly (7 days)';

  @override
  String get quarterly90Days => 'Quarterly (90 days)';

  @override
  String get autoLabel => 'Automatic';

  @override
  String get receiptLabel => 'Receipt';

  @override
  String get allCategories => 'All';

  @override
  String get filterCategories => 'Categories:';

  @override
  String get filterDateRange => 'Date Range:';

  @override
  String get pickDateRange => 'Pick a Date Range';

  @override
  String get closeAction => 'Close';

  @override
  String get noExpenses => 'No expenses';

  @override
  String get recurringExpensesTitle => 'Recurring Expenses';

  @override
  String get expenseSubtitle => 'Store operating costs by category and period.';

  @override
  String get quickExpenseHint => 'Record cash spent on unexpected purchases. ';

  @override
  String linkedStockExpense(Object name) {
    return 'Expense for stock purchase \"$name\"';
  }

  @override
  String get deletedInventoryItem => 'Related inventory item was deleted';

  @override
  String get deletedMaterial => 'deleted material';

  @override
  String get profitMarginKpi => 'Profit Margin';

  @override
  String get revenueDetailDescription => 'Sales transactions in this period.';

  @override
  String get expensesDetailTitle => 'Operating Expenses';

  @override
  String get historySubtitle =>
      'All stock changes: additions, deductions, and transfers.';

  @override
  String get transactionIdCopied => 'Transaction ID copied';

  @override
  String get historyDeleted => 'History deleted';

  @override
  String get historyDeleteFailed => 'Failed to delete history';

  @override
  String get historyLoadFailed => 'Failed to load transaction history';

  @override
  String get noMatchingHistory => 'No matching history';

  @override
  String get noHistoryYet => 'No transaction history yet';

  @override
  String get noHistoryMatchHint =>
      'Try changing the keyword, type, or date range.';

  @override
  String get historyEmptyHint => 'All stock changes will appear here.';

  @override
  String get txnSearchHint => 'Search transaction ID, material, or product...';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get typeFilterTooltip => 'Filter transaction type';

  @override
  String get allTypes => 'All Types';

  @override
  String get typeAddition => 'Stock Addition';

  @override
  String get typeDeductionSale => 'Deduction / Sale';

  @override
  String get typeTransferLabel => 'Transfer';

  @override
  String get timeColumn => 'Time';

  @override
  String get typeColumn => 'Type';

  @override
  String get itemDetailColumn => 'Item Detail';

  @override
  String get transactionIdColumn => 'Transaction ID';

  @override
  String get actionsColumn => 'Actions';

  @override
  String productLabel(Object name) {
    return 'Product: $name';
  }

  @override
  String get relatedProduct => 'Related product';

  @override
  String get copyTransactionId => 'Copy transaction ID';

  @override
  String get detailAction => 'Detail';

  @override
  String get detailDialogTitle => 'Transaction Detail';

  @override
  String get itemCountLabel => 'Item count';

  @override
  String inventoryItemsCount(Object count) {
    return '$count inventory items';
  }

  @override
  String get relatedProducts => 'Related Products';

  @override
  String get inventoryItemsUsed => 'Inventory Items Used';

  @override
  String currentQuantity(Object quantity, Object unit) {
    return 'Current: $quantity $unit';
  }

  @override
  String selectedCount(Object count) {
    return '$count selected';
  }

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get deleteHistoryTitle => 'Confirm Delete History';

  @override
  String deleteHistoryBody(Object count) {
    return 'Delete $count history entries? This cannot be undone and does not change current stock.';
  }

  @override
  String get clearDateRange => 'Clear date range';

  @override
  String get typeAdditionShort => 'Addition';

  @override
  String get typeDeductionShort => 'Deduction';

  @override
  String get inventorySubtitle =>
      'Raw materials, cost price, and remaining stock.';

  @override
  String get inventoryCsvDialogTitle => 'Choose Inventory CSV File';

  @override
  String get noValidItemsInFile => 'No valid materials found in the file';

  @override
  String get importInventoryTitle => 'Import Inventory Data';

  @override
  String importInventoryBody(Object count) {
    return 'Found $count materials in the file.\n\nMaterials with existing IDs will be updated, and new materials will be added.\n\nContinue?';
  }

  @override
  String importedItemsSuccess(Object count) {
    return 'Imported $count materials';
  }

  @override
  String get importInventoryFailed => 'Failed to import inventory data';

  @override
  String stockAdditionExpense(Object name) {
    return 'Stock Addition: $name';
  }

  @override
  String stockRestockNote(Object quantity, Object unit) {
    return 'Restock $quantity $unit';
  }

  @override
  String stockDeductionExpense(Object name, Object reason) {
    return 'Stock Deduction ($reason): $name';
  }

  @override
  String stockDeductionNote(Object quantity, Object reason, Object unit) {
    return 'Deducted $quantity $unit: $reason';
  }

  @override
  String stockAdded(Object quantity, Object unit) {
    return 'Stock added: +$quantity $unit';
  }

  @override
  String stockDeducted(Object quantity, Object reason, Object unit) {
    return 'Stock deducted: -$quantity $unit ($reason)';
  }

  @override
  String get lowStockFilterActive => 'Only showing materials with low stock';

  @override
  String get deleteItemFailed => 'Failed to delete material';

  @override
  String get itemDeletedSuccess => 'Material deleted';

  @override
  String get undoAction => 'Undo';

  @override
  String get addMaterial => 'Add Material';

  @override
  String get importLabel => 'Import';

  @override
  String get searchMaterialsHint => 'Search raw materials...';

  @override
  String get allCategoriesLabel => 'All Categories';

  @override
  String get categoryFilterTooltip => 'Filter Category';

  @override
  String get stockFilterAll => 'Stock: All';

  @override
  String stockFilterRange(Object max, Object min) {
    return 'Stock: $min–$max';
  }

  @override
  String get stockRangeTitle => 'Stock Range (0 - 10,000)';

  @override
  String get minLabel => 'Min';

  @override
  String get maxLabel => 'Max';

  @override
  String get sortTooltip => 'Sort';

  @override
  String sortByLabel(Object label) {
    return 'Sort: $label';
  }

  @override
  String get tableViewTooltip => 'Table View';

  @override
  String get gridViewTooltip => 'Grid View';

  @override
  String get materialNameColumn => 'Material Name';

  @override
  String get remainingStockColumn => 'Remaining Stock';

  @override
  String get costPriceColumn => 'Cost Price';

  @override
  String get sellPriceMarginColumn => 'Sell Price & Margin';

  @override
  String get addedColumn => 'Added';

  @override
  String supplierLabel(Object name) {
    return 'Supplier: $name';
  }

  @override
  String get unknownSupplier => 'unknown';

  @override
  String sellLabel(Object price, Object unit) {
    return 'Sell: $price/$unit';
  }

  @override
  String get addStockTooltip => 'Add Stock';

  @override
  String get deductStockTooltip => 'Deduct Stock';

  @override
  String get viaRecipe => 'Via recipe';

  @override
  String get deleteMaterialAction => 'Delete material';

  @override
  String get deleteMaterialTitle => 'Delete material?';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get toggleThemeToLight => 'Light mode';

  @override
  String get toggleThemeToDark => 'Dark mode';

  @override
  String get statusSafe => 'Safe';

  @override
  String get statusLowStock => 'Low Stock';

  @override
  String get statusOutOfStock => 'Out of Stock';

  @override
  String get categoryFood => 'Food';

  @override
  String get categoryBeverage => 'Beverage';

  @override
  String get categoryGeneral => 'General';

  @override
  String get categoryElectronics => 'Electronics';

  @override
  String get categoryClothing => 'Clothing';

  @override
  String get categoryOther => 'Others';

  @override
  String get categoryRawMaterial => 'Raw Material';

  @override
  String get sortNameAsc => 'Name A-Z';

  @override
  String get sortNameDesc => 'Name Z-A';

  @override
  String get sortQuantityHighLow => 'Quantity High-Low';

  @override
  String get sortQuantityLowHigh => 'Quantity Low-High';

  @override
  String get sortDateNewest => 'Date Added (Newest)';

  @override
  String get sortPriceHighLow => 'Price High-Low';

  @override
  String get posSubtitle =>
      'Pick products to add to the cart, then complete payment.';

  @override
  String get manualExpenseTooltip => 'Manual expense';

  @override
  String get holdBillTitle => 'Hold Bill';

  @override
  String get billNameLabel => 'Bill name';

  @override
  String get billNameHint => 'E.g. Table 3';

  @override
  String billHeldMessage(Object label) {
    return 'Bill \"$label\" held. Reopen it from the Open Bills button.';
  }

  @override
  String get billHoldFailed => 'Failed to save bill';

  @override
  String get replaceCartTitle => 'Replace cart?';

  @override
  String replaceCartBody(Object count, Object label) {
    return 'The current cart has $count items. Opening \"$label\" will replace it.';
  }

  @override
  String get replaceAction => 'Replace';

  @override
  String billOpenedMessage(Object label) {
    return 'Bill \"$label\" opened';
  }

  @override
  String get billOpenFailed => 'Failed to open bill';

  @override
  String openBillsTitle(Object count) {
    return 'Open Bills ($count)';
  }

  @override
  String get openBillsLabel => 'Open Bills';

  @override
  String get openBillsEmpty =>
      'No held bills yet. Held carts will appear here.';

  @override
  String get deleteBillTooltip => 'Delete bill';

  @override
  String billsOpenCount(Object count) {
    return '$count open bills';
  }

  @override
  String posItemsCount(Object count) {
    return '$count item';
  }

  @override
  String get manualExpenseDialogTitle => 'Manual Expense';

  @override
  String get manualExpenseDialogBody =>
      'Record cash spent on unexpected purchases. This expense goes into the financial reports.';

  @override
  String get expenseNotesLabel => 'Notes';

  @override
  String get expenseNotesRequired => 'Notes are required';

  @override
  String get expenseNominalLabel => 'Amount';

  @override
  String get expenseAmountPositive => 'Amount must be greater than 0';

  @override
  String get saveExpenseButton => 'Save Expense';

  @override
  String get manualExpenseNotes => 'Recorded from POS';

  @override
  String manualExpenseRecorded(Object amount) {
    return 'Expense $amount recorded.';
  }

  @override
  String get manualExpenseFailed => 'Failed to record expense';

  @override
  String get invalidLayoutConstraints => 'Invalid layout constraints';

  @override
  String productErrorLabel(Object name) {
    return 'Error: $name';
  }

  @override
  String get shiftNotStartedBannerTitle => 'Shift not started';

  @override
  String get shiftNotStartedBannerBody =>
      'Start a shift so sales are recorded in the cashier report.';

  @override
  String get startShiftNowAction => 'Start Now';

  @override
  String get startShiftPromptTitle => 'Start Shift First?';

  @override
  String get startShiftPromptBody =>
      'No shift is currently active. Start a shift now to continue this transaction?';

  @override
  String get manualSaleTooltip => 'Manual / custom item';

  @override
  String get manualSaleDialogTitle => 'Add Manual Item';

  @override
  String get manualSaleDialogBody =>
      'Add an item to the cart. An item picked from a product reduces stock; a typed item does not.';

  @override
  String get manualSaleNameLabel => 'Item name';

  @override
  String get manualSaleNameHint => 'e.g. Packaging fee or custom product';

  @override
  String get manualSaleNameRequired => 'Item name is required';

  @override
  String get manualSalePriceLabel => 'Unit price';

  @override
  String get manualSalePricePositive => 'Price must be greater than 0';

  @override
  String get manualSaleQuantityLabel => 'Quantity';

  @override
  String get manualSaleQuantityInvalid => 'Quantity must be at least 1';

  @override
  String get manualSaleAddButton => 'Add to Cart';

  @override
  String get manualSaleBadge => 'Manual';

  @override
  String get manualSaleSearchLabel => 'Search inventory product (optional)';

  @override
  String get manualSaleSearchEmpty => 'No product found';

  @override
  String get manualSaleChangeProduct => 'Change';

  @override
  String get manualSaleLinkedHint => 'Stock for this product will be reduced.';

  @override
  String financialTransactionCount(int count) {
    return '$count transactions';
  }

  @override
  String get financialActivePeriodSummary => 'Active period';

  @override
  String get shiftSummaryHeader => 'BonInv Daily Summary';

  @override
  String get shiftSummaryDate => 'Date';

  @override
  String get shiftSummarySales => 'Sales';

  @override
  String get shiftSummaryTransactions => 'Transactions';

  @override
  String get shiftSummaryCashDifference => 'Cash difference';

  @override
  String get shiftSummaryTopProducts => 'Top products';

  @override
  String get shiftSummaryLowStock => 'Low stock';

  @override
  String get shiftSummaryWaste => 'Waste';

  @override
  String get shiftSummaryProfit => 'Gross profit';

  @override
  String get shiftShareSummary => 'Share summary';

  @override
  String get voidAction => 'Void';

  @override
  String get refundAction => 'Refund';

  @override
  String get voidSaleTitle => 'Void this sale?';

  @override
  String get refundSaleTitle => 'Partial refund';

  @override
  String get voidReasonLabel => 'Reason';

  @override
  String get voidReasonRequired => 'A reason is required';

  @override
  String get voidConfirm => 'Void sale';

  @override
  String get refundConfirm => 'Process refund';

  @override
  String get voidSuccess => 'Sale voided';

  @override
  String get refundSuccess => 'Refund saved';

  @override
  String get voidRefundApproval => 'Owner approval needed';

  @override
  String get reasonWrongItem => 'Wrong entry';

  @override
  String get reasonCustomerCancel => 'Customer cancelled';

  @override
  String get reasonDamagedItem => 'Damaged item';

  @override
  String get reasonDuplicate => 'Duplicate sale';

  @override
  String get reasonOther => 'Other';

  @override
  String get wasteAction => 'Log Waste';

  @override
  String get wasteTitle => 'Log waste';

  @override
  String get wasteItemLabel => 'Item';

  @override
  String get wasteQuantityLabel => 'Quantity';

  @override
  String get wasteReasonLabel => 'Reason';

  @override
  String get wasteNoteLabel => 'Note (optional)';

  @override
  String get wasteReasonSpilled => 'Spilled';

  @override
  String get wasteReasonExpired => 'Expired';

  @override
  String get wasteReasonDamaged => 'Damaged';

  @override
  String get wasteReasonStaffMeal => 'Staff meal';

  @override
  String get wasteReasonOther => 'Other';

  @override
  String get wasteSaved => 'Waste logged';

  @override
  String get wasteReportTitle => 'Waste';

  @override
  String get wasteEmpty => 'No waste records yet';

  @override
  String get dataLastSynced => 'Data last synced';

  @override
  String get dataNeverSynced => 'Store data has not been imported';

  @override
  String get dataStaleWarning =>
      'Store data is old. Import a new store file from the owner.';

  @override
  String get statusVoided => 'Voided';

  @override
  String get statusRefunded => 'Partially refunded';

  @override
  String get unsentShiftsTitle => 'Unsent shift reports';

  @override
  String get unsentShareAction => 'Share';

  @override
  String get receiptPrint => 'Print receipt';

  @override
  String get receiptShare => 'Share receipt';

  @override
  String get receiptCopyCustomer => 'Customer';

  @override
  String get receiptCopyBarista => 'Barista';

  @override
  String get receiptNumberLabel => 'Transaction No.';

  @override
  String get printFailed =>
      'Could not print the receipt. The sale is still saved.';

  @override
  String get receiptBluetooth => 'Bluetooth print';

  @override
  String get bluetoothPrinterTitle => 'Bluetooth printer';

  @override
  String get bluetoothNoDevices =>
      'No printer is paired. Pair the printer in the Bluetooth settings of this device, then open this dialog again.';

  @override
  String get bluetoothNoSavedPrinter => 'Choose a printer first.';

  @override
  String get bluetoothOff =>
      'Bluetooth is off. Turn Bluetooth on, then try again.';

  @override
  String get bluetoothPermissionDenied =>
      'Bluetooth permission was denied. Allow \"Nearby devices\" for BonInv in Android Settings.';

  @override
  String get bluetoothConnectFailed =>
      'Cannot reach the printer. Check that it is on and close to this device.';

  @override
  String get bluetoothPrintFailed =>
      'The printer did not accept the data. Try again or print a PDF.';

  @override
  String get bluetoothPrintEmpty =>
      'The receipt is empty, nothing was printed.';

  @override
  String get bluetoothPrintAction => 'Print';

  @override
  String get bluetoothClose => 'Close';

  @override
  String get bluetoothPrintSuccess => 'Receipt sent to the printer.';

  @override
  String get bluetoothForget => 'Forget';

  @override
  String get bluetoothForgetDone =>
      'Printer forgotten. Bluetooth print will ask for a printer again.';

  @override
  String get productPhoto => 'Product photo';

  @override
  String get productPhotoHint =>
      'The photo stays on this phone and is not part of the store data file.';

  @override
  String get productPhotoHintDesktop =>
      'The photo stays on this device and is not part of the store data file.';

  @override
  String get recipeEmptyWarning =>
      'No recipe yet. Add at least one ingredient so the cost is calculated.';

  @override
  String get recipeZeroHppWarning =>
      'Cost is still Rp 0. Check the quantity and unit of the recipe ingredients.';

  @override
  String get productPhotoPick => 'Choose photo';

  @override
  String get productPhotoRemove => 'Remove photo';

  @override
  String get productPhotoFailed =>
      'That photo cannot be used. Try another image.';

  @override
  String get paymentReferenceLabel => 'Reference number (optional)';

  @override
  String get paymentReferenceHint =>
      'Example: transfer number or transaction ID';

  @override
  String get qrisShowAction => 'Show QRIS';

  @override
  String get qrisNotSet => 'The owner has not uploaded a QRIS image yet.';

  @override
  String get settingsReceiptSection => 'Receipt and printer';

  @override
  String get settingsReceiptHeader => 'Receipt header';

  @override
  String get settingsReceiptFooter => 'Receipt footer';

  @override
  String get settingsStoreAddress => 'Store address';

  @override
  String get settingsStorePhone => 'Store phone number';

  @override
  String get settingsReceiptLogo => 'Receipt logo';

  @override
  String get settingsReceiptLogoPick => 'Choose logo';

  @override
  String get settingsReceiptLogoClear => 'Remove logo';

  @override
  String get settingsReceiptLogoNotSet => 'No logo yet';

  @override
  String get settingsQrisOnReceipt => 'Print QRIS on receipt';

  @override
  String get receiptImageFailed =>
      'That image cannot be used. Try another image.';

  @override
  String get settingsPaperWidth => 'Paper width';

  @override
  String get settingsQrisImage => 'QRIS image';

  @override
  String get settingsQrisPick => 'Pick QRIS image';

  @override
  String get settingsQrisClear => 'Remove image';

  @override
  String get settingsCashierWaste => 'Allow cashier to log waste';

  @override
  String get settingsCashierProfit => 'Include profit in cashier summary';

  @override
  String get settingsDiscountPresets => 'Discount presets';

  @override
  String get discountPresetAdd => 'Add preset';

  @override
  String get discountPresetName => 'Preset name';

  @override
  String get discountPresetPercent => 'Percent (%)';

  @override
  String get discountPresetAmount => 'Rupiah';

  @override
  String get discountPresetPin => 'Needs owner PIN';

  @override
  String get discountPresetsTitle => 'Discount presets';

  @override
  String get discountApply => 'Use preset';

  @override
  String get discountNone => 'No preset';

  @override
  String get favoritesOnly => 'Favorites';

  @override
  String get favoriteAdd => 'Mark as favorite';

  @override
  String get favoriteRemove => 'Remove favorite';

  @override
  String get shoppingListTitle => 'Supplier Shopping List';

  @override
  String get shoppingListEmpty => 'No items need buying yet.';

  @override
  String get shoppingListViewLowStock => 'View Low Stock';

  @override
  String get stockReceivedAction => 'I received this';

  @override
  String get shareShoppingList => 'Send to supplier';

  @override
  String get analyticsTitle => 'Sales Analytics';

  @override
  String get analyticsByHour => 'Sales by hour';

  @override
  String get analyticsBest => 'Best sellers';

  @override
  String get analyticsWorst => 'Worst sellers';

  @override
  String get analyticsMargin => 'Lowest margin';

  @override
  String get analyticsMarginHint =>
      'Margin per unit and its share of revenue for this period.';

  @override
  String get analyticsHourZeroCaption =>
      'All transactions fall at 00:00. The data may store only the date without the time.';

  @override
  String get exportAccountant => 'Export for accountant';

  @override
  String get exportDone => 'Export file saved:';

  @override
  String get costTrendTitle => 'Purchase price history';

  @override
  String get reportSalesTab => 'Sales Report';

  @override
  String get reportCashierTab => 'Cashier Report';

  @override
  String get reportTodaySales => 'Today\'s Sales';

  @override
  String reportTransactionCount(int count) {
    return '$count Transactions';
  }

  @override
  String get reportSalesCost => 'Cost of Sales';

  @override
  String get reportNetIncome => 'Net Income';

  @override
  String reportVsYesterday(String amount) {
    return '$amount vs yesterday\'s sales';
  }

  @override
  String get reportLast7Days => 'Sales in the previous 7 days';

  @override
  String get reportViewFullReport => 'View Full Report';

  @override
  String get reportTransactionHistory => 'Transaction History';

  @override
  String get reportDownload => 'Download';

  @override
  String get reportTodayRecap => 'Today\'s Recap';

  @override
  String reportProductItemCount(int products, int items) {
    return '$products products, $items items';
  }

  @override
  String get reportDone => 'Done';

  @override
  String get reportCashierRole => 'Cashier';

  @override
  String get reportOpenTime => 'Cashier Open Time';

  @override
  String get reportCloseTime => 'Cashier Close Time';

  @override
  String get reportCashTransactions => 'Cash Transactions';

  @override
  String get reportNonCashTransactions => 'Non-Cash Transactions';

  @override
  String get reportTotalSales => 'Total Sales';

  @override
  String get reportPaymentMethods => 'Payment Methods';

  @override
  String get reportForCustomer => 'for customer';

  @override
  String get reportCashSummary => 'Cash Summary';

  @override
  String get reportTotalOpeningCash => 'Total Opening Cash';

  @override
  String get reportTotalCashSales => 'Total Cash Transactions';

  @override
  String get reportTotalCashExpenses => 'Total Cash Expenses';

  @override
  String get reportTotalClosingCash => 'Total Closing Cash';

  @override
  String get reportVariance => 'Difference';

  @override
  String get reportVarianceFormula =>
      'Difference = Closing cash - ((Opening Cash + Cash) - Cash Expenses)';

  @override
  String get reportPriceAdjustment => 'Price Adjustment';

  @override
  String get reportTaxReceived => 'Tax Received';

  @override
  String get reportPriceAddition => 'Price Addition';

  @override
  String get reportPriceReduction => 'Price Reduction';

  @override
  String get reportTransactionInfo => 'Transaction Info';

  @override
  String get reportCompletedTransactions => 'Completed Transactions';

  @override
  String get reportHide => 'Hide';

  @override
  String get reportShow => 'Show';

  @override
  String get reportSoldProducts => 'Products Sold';

  @override
  String reportQty(int qty) {
    return 'QTY: $qty';
  }

  @override
  String get reportNoShifts => 'No cashier reports yet';

  @override
  String get reportNoTransactions => 'No transactions yet';

  @override
  String get reportLoadFailed => 'Failed to load reports';

  @override
  String get reportVoided => 'Void';

  @override
  String get posFavoritesRecent => 'Favorites / Recent';

  @override
  String get posSearchShortcutHint => 'Press Ctrl+K to search';

  @override
  String get posDecreaseQty => 'Decrease quantity';

  @override
  String get posIncreaseQty => 'Increase quantity';

  @override
  String get posAddTaxDiscount => 'Add discount / tax';

  @override
  String get posEditTaxDiscount => 'Edit discount / tax';

  @override
  String get posCashReceived => 'Cash received';

  @override
  String get posChange => 'Change';

  @override
  String get posShortfall => 'Shortfall';

  @override
  String get posExactAmount => 'Exact amount';

  @override
  String get posConfirmPayment => 'Confirm Payment';

  @override
  String get posNonCashHint =>
      'You can enter a reference number after confirmation.';

  @override
  String posItemRemoved(Object name) {
    return '$name removed from cart';
  }

  @override
  String get posActionManualSale => 'Manual Sale';

  @override
  String get posActionExpense => 'Expense';

  @override
  String get posActionHistory => 'History';

  @override
  String get posActionImport => 'Import';

  @override
  String get posActionExport => 'Export';

  @override
  String get chatbotTitle => 'Ask BonInv';

  @override
  String get chatbotSubtitle =>
      'Answers from data on this device, no internet.';

  @override
  String get chatbotNavDescription => 'Ask about store data without internet';

  @override
  String get chatbotGreeting =>
      'Hi! I can answer questions about the store from data on this device. Pick a question below.';

  @override
  String get chatbotSuggested => 'Questions you can ask';

  @override
  String get chatbotAnswerError => 'Sorry, data could not be read. Try again.';

  @override
  String get chatQuestionSalesToday => 'Sales today';

  @override
  String get chatQuestionTopProducts => 'Best sellers today';

  @override
  String get chatQuestionPayments => 'Payments today';

  @override
  String get chatQuestionShiftSummary => 'Active shift summary';

  @override
  String get chatQuestionShiftItems => 'Items sold in this shift';

  @override
  String get chatQuestionExpectedCash => 'Expected cash';

  @override
  String get chatQuestionLowStock => 'Low stock';

  @override
  String get chatQuestionInventoryValue => 'Inventory value';

  @override
  String get chatQuestionExpensesToday => 'Expenses today';

  @override
  String get chatQuestionRecentTransactions => 'Recent transactions';

  @override
  String chatAnswerSalesToday(String revenue, int transactions, int items) {
    return 'Sales today are $revenue from $transactions transactions ($items items sold).';
  }

  @override
  String get chatAnswerNoSalesToday => 'No sales today yet.';

  @override
  String get chatAnswerNoSalesPeriod => 'No sales in this period.';

  @override
  String chatAnswerTopProducts(String lines) {
    return 'Best sellers today:\n$lines';
  }

  @override
  String chatAnswerTopProductLine(int index, String name, int qty) {
    return '$index. $name — $qty sold';
  }

  @override
  String chatAnswerPaymentsToday(String lines) {
    return 'Payments today:\n$lines';
  }

  @override
  String chatAnswerPaymentLine(String method, String total) {
    return '$method: $total';
  }

  @override
  String get chatAnswerShiftInactive => 'No active shift.';

  @override
  String chatAnswerShiftSummary(
    String time,
    String revenue,
    int transactions,
    int items,
  ) {
    return 'Active since $time. Sales are $revenue from $transactions transactions ($items items sold).';
  }

  @override
  String get chatAnswerShiftNoItems => 'No items sold in this shift yet.';

  @override
  String chatAnswerShiftItems(String lines) {
    return 'Items sold in this shift:\n$lines';
  }

  @override
  String chatAnswerExpectedCash(
    String expected,
    String opening,
    String cashSales,
    String drawerExpenses,
  ) {
    return 'Expected cash is $expected. Opening cash $opening + cash sales $cashSales − cash expenses $drawerExpenses.';
  }

  @override
  String get chatAnswerNoLowStock => 'No low-stock ingredients.';

  @override
  String chatAnswerLowStock(String lines) {
    return 'Low-stock ingredients:\n$lines';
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
    return 'Inventory value is $value from $count ingredients.';
  }

  @override
  String chatAnswerExpensesToday(String total, int count) {
    return 'Expenses today are $total from $count entries.';
  }

  @override
  String get chatAnswerNoTransactions => 'No transactions yet.';

  @override
  String chatAnswerRecentTransactions(String lines) {
    return 'Recent transactions:\n$lines';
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
  String get chatQuestionSalesLast7Days => 'Sales in the last 7 days';

  @override
  String get chatQuestionSalesThisMonth => 'Sales this month';

  @override
  String get chatQuestionTopProductsThisMonth => 'Best sellers this month';

  @override
  String get chatQuestionAverageSaleToday => 'Average per transaction';

  @override
  String get chatQuestionDiscountToday => 'Discounts today';

  @override
  String get chatQuestionGrossProfitToday => 'Gross profit today';

  @override
  String get chatQuestionExpensesThisMonth => 'Expenses this month';

  @override
  String get chatQuestionWasteThisMonth => 'Waste this month';

  @override
  String get chatQuestionExpiringSoon => 'Expiring soon';

  @override
  String chatAnswerSalesLast7Days(String revenue, int transactions, int items) {
    return 'Sales in the last 7 days are $revenue from $transactions transactions ($items items sold).';
  }

  @override
  String chatAnswerSalesThisMonth(String revenue, int transactions, int items) {
    return 'Sales this month are $revenue from $transactions transactions ($items items sold).';
  }

  @override
  String chatAnswerTopProductsThisMonth(String lines) {
    return 'Best sellers this month:\n$lines';
  }

  @override
  String chatAnswerAverageSaleToday(String average, int transactions) {
    return 'Average sale per transaction today is $average from $transactions transactions.';
  }

  @override
  String get chatAnswerNoDiscountToday => 'No discounts today.';

  @override
  String chatAnswerDiscountToday(String total, int count) {
    return 'Total discounts today are $total from $count transactions.';
  }

  @override
  String chatAnswerGrossProfitToday(
    String gross,
    String revenue,
    String cogs,
    String waste,
  ) {
    return 'Gross profit today is $gross. Sales $revenue − cost $cogs − waste $waste.';
  }

  @override
  String chatAnswerExpensesThisMonth(String total, int count) {
    return 'Expenses this month are $total from $count entries.';
  }

  @override
  String get chatAnswerNoWasteThisMonth => 'No waste this month.';

  @override
  String chatAnswerWasteThisMonth(String total, int count) {
    return 'Waste this month is $total from $count entries.';
  }

  @override
  String get chatAnswerNoExpiringSoon => 'No ingredients are near expiry.';

  @override
  String chatAnswerExpiringSoon(String lines) {
    return 'Ingredients near or past expiry:\n$lines';
  }

  @override
  String chatAnswerExpiringLine(int index, String name, String date) {
    return '$index. $name — $date';
  }

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableMessage(String version, String current) {
    return 'Version $version is available. You are using $current.';
  }

  @override
  String get updateNotesTitle => 'What is new';

  @override
  String get updateInstallNow => 'Download & Install';

  @override
  String get updateLater => 'Later';

  @override
  String updateDownloading(int percent) {
    return 'Downloading update… $percent%';
  }

  @override
  String get updateVerifying => 'Checking the downloaded file…';

  @override
  String get updateInstalling =>
      'Installing the update. The app will close and open again by itself.';

  @override
  String updateDownloadFailed(String error) {
    return 'Could not download the update: $error';
  }

  @override
  String updateInstallFailed(String error) {
    return 'Could not start the installer: $error';
  }

  @override
  String get updateClose => 'Close';

  @override
  String get updateRetry => 'Try again';

  @override
  String get updateCheckUpToDate => 'You are using the latest version.';

  @override
  String updateCheckFailed(String reason) {
    return 'Could not check for updates: $reason';
  }

  @override
  String get updateErrorOffline => 'no internet connection';

  @override
  String get updateErrorTimeout => 'the connection timed out';

  @override
  String get updateErrorTls => 'the secure connection failed (certificate/TLS)';

  @override
  String get updateErrorProxy => 'the system proxy rejected the connection';

  @override
  String get updateErrorRateLimit =>
      'GitHub is limiting update checks, try again later';

  @override
  String updateErrorServer(int code) {
    return 'the update server answered $code';
  }

  @override
  String updateErrorUnknown(String error) {
    return 'unexpected error ($error)';
  }

  @override
  String get updateCheckTooltip => 'Check for updates';

  @override
  String get readOnlyBadge => 'Read only';

  @override
  String get readOnlyReportNote => 'This page is view-only.';

  @override
  String get productSalesReportSubtitle =>
      'Ranked by units actually sold in the last 30 days.';

  @override
  String get topInventoryReportSubtitle =>
      'Ranked by highest ingredient stock.';

  @override
  String get soldColumn => 'Sold';

  @override
  String get estimatedValueColumn => 'Estimated Value';

  @override
  String get totalUnitsSoldLabel => 'Total Units Sold';

  @override
  String get totalEstimatedValueLabel => 'Total Estimated Value';

  @override
  String get topSellingProductLabel => 'Best-Selling Product';

  @override
  String get receiptCompletedTitle => 'Transaction Completed';

  @override
  String get receiptItemsTitle => 'Items';

  @override
  String receiptPayment(String method) {
    return 'Payment: $method';
  }

  @override
  String get receiptUndoTransaction => 'Undo Transaction';

  @override
  String get paymentReferenceHelper =>
      'Example: bank transfer number or transaction ID';

  @override
  String get billNameHelper => 'This name will appear in the Open Bills list.';

  @override
  String get openBillsEmptyTitle => 'No held bills yet';

  @override
  String get selectVariantTitle => 'Select Variant';

  @override
  String get noVariantsAvailable => 'No variants available';

  @override
  String get selectProductTitle => 'Select Product';

  @override
  String selectProductFor(String name) {
    return 'For: $name';
  }

  @override
  String get selectAddOnsTitle => 'Select Add-ons';

  @override
  String get noAddOnsAvailable => 'No add-ons available';

  @override
  String get applySelectionAction => 'Confirm';

  @override
  String get reviewTransactionsTitle => 'Review & Edit Transactions';

  @override
  String get noTransactionsToImport => 'No transactions to import';

  @override
  String transactionNumberLabel(String number) {
    return 'Transaction $number';
  }

  @override
  String get removeTransactionTooltip => 'Remove Transaction';

  @override
  String get editQuantityTitle => 'Edit Quantity';

  @override
  String get editQuantityTooltip => 'Edit quantity';

  @override
  String get editTaxTitle => 'Edit Tax';

  @override
  String get editDiscountTitle => 'Edit Discount';

  @override
  String get taxAmountLabel => 'Tax Amount';

  @override
  String get discountAmountLabel => 'Discount Amount';

  @override
  String get importTransactionsAction => 'Import Transactions';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get transactionsLabel => 'Transactions';

  @override
  String get noProductsAvailableHint =>
      'No products available. Please add products first.';

  @override
  String get changeProductTooltip => 'Change Product';

  @override
  String productIdLabel(String id) {
    return 'Product ID: $id';
  }

  @override
  String variantFieldLabel(String name) {
    return 'Variant: $name';
  }

  @override
  String addOnsFieldLabel(String names) {
    return 'Add-ons: $names';
  }

  @override
  String quantityPriceSummary(String quantity, String unitPrice, String total) {
    return 'Qty: $quantity × $unitPrice = $total';
  }

  @override
  String get importProductsPreviewTitle => 'Import Products Preview';

  @override
  String importProductsReady(String count) {
    return '$count product(s) ready to import';
  }

  @override
  String get importProductsSummary => 'Summary';

  @override
  String get importProductsTotalLabel => 'Total Products';

  @override
  String get importProductsCategoriesLabel => 'Categories';

  @override
  String importProductsCategoryChip(String category, String count) {
    return '$category ($count)';
  }

  @override
  String importMoreProducts(String count) {
    return '… and $count more products';
  }

  @override
  String get sidebarExpandMenu => 'Expand menu';

  @override
  String get sidebarCollapseMenu => 'Hide menu';

  @override
  String get topBarOpenStoreSettingsTooltip => 'Open store & role settings';

  @override
  String topBarTargetTooltip(String period, String profit, String target) {
    return 'Profit target $period: $profit of $target';
  }

  @override
  String get topBarTargetTooltipAction => 'Click for details';

  @override
  String get storeUnnamed => 'Store not named yet';

  @override
  String get globalSearchHint => 'Search menu, ingredients, or products…';

  @override
  String globalSearchNoResults(String query) {
    return 'No results for \"$query\".';
  }

  @override
  String get globalSearchFooterHint => '↑↓ select · Enter open · Esc close';

  @override
  String get backButtonTooltip => 'Back';

  @override
  String asyncError(String message) {
    return 'Error: $message';
  }

  @override
  String get asyncNoData => 'No data available';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get productSearchHint => 'Search menu or product...';

  @override
  String get recipeFilterTooltip => 'Filter Recipe Status';

  @override
  String get recipeFilterAll => 'All';

  @override
  String get recipeFilterComplete => 'Complete Recipe';

  @override
  String get recipeFilterMissing => 'No Recipe Yet';

  @override
  String get recipeStatusAll => 'Status: All';

  @override
  String get recipeStatusComplete => 'Status: Complete Recipe';

  @override
  String get recipeStatusMissing => 'Status: No Recipe Yet';

  @override
  String get sortPriceLowHigh => 'Price Low-High';

  @override
  String get sortMarginHighLow => 'Margin High-Low';

  @override
  String get sortTargetUnitsLowHigh => 'Target Units Low-High';

  @override
  String get sortTargetUnitsHighLow => 'Target Units High-Low';

  @override
  String get productCostColumn => 'Cost Price (COGS)';

  @override
  String get profitAndMarginColumn => 'Profit & Margin';

  @override
  String get unitsToTargetColumn => 'Units to Target';

  @override
  String recipeIngredientsCount(String count) {
    return '$count ingredients';
  }

  @override
  String get setRecipeAction => '+ Set Recipe';

  @override
  String get collapseDetailsTooltip => 'Hide details';

  @override
  String get expandDetailsTooltip => 'View recipe';

  @override
  String targetUnitsTooltip(String profit) {
    return 'Estimated units to cover the remaining profit target this month (profit $profit/unit)';
  }

  @override
  String approxUnits(String units) {
    return '≈ $units units';
  }

  @override
  String get profitShort => 'Profit';

  @override
  String get cogsTooLowTooltip => 'COGS is too low';

  @override
  String get productNoRecipeBody =>
      'This product has no recipe components yet.';

  @override
  String recipeComponentsTitle(String count) {
    return 'Recipe Components ($count)';
  }

  @override
  String totalCogsAmount(String amount) {
    return 'Total COGS: $amount';
  }

  @override
  String profitPerUnit(String amount) {
    return 'Profit/unit: $amount';
  }

  @override
  String marginPercentLabel(String percent) {
    return 'Margin: $percent%';
  }

  @override
  String approxUnitsForTarget(String units) {
    return '≈ $units units to target';
  }

  @override
  String get ingredientNotFound => 'Ingredient not found';

  @override
  String get targetNotReachableTooltip =>
      'The selling price is equal to or lower than COGS, so this product does not add profit to the profit target.';

  @override
  String get targetNotReachableBadge => 'Cannot reach target';

  @override
  String get noRecipeBadge => 'No recipe yet';

  @override
  String get productsSubtitle =>
      'Selling menu, recipe components, and profit margin.';

  @override
  String get backToProducts => 'Back to products';

  @override
  String archiveTabWithCount(String count) {
    return 'Archive ($count)';
  }

  @override
  String get exportToPos => 'Export to POS';

  @override
  String get addProductAction => 'Add Product';

  @override
  String archiveProductTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveProductBody =>
      'This product will be hidden from the product list and POS, but its recipe and sales history are kept.\n\nYou can restore it at any time from the Archive list.';

  @override
  String get archiveAction => 'Archive';

  @override
  String productArchivedBody(String name) {
    return '$name moved to Archive';
  }

  @override
  String get productArchivedTitle => 'Product archived';

  @override
  String get archiveProductFailed => 'Failed to archive product';

  @override
  String productRestoredBody(String name) {
    return '$name is back in the product list and POS';
  }

  @override
  String get productRestoredTitle => 'Product restored';

  @override
  String get restoreProductFailed => 'Failed to restore product';

  @override
  String get deletePermanentlyTitle => 'Delete permanently?';

  @override
  String deleteProductBody(String name) {
    return 'The recipe for $name will be deleted and cannot be restored. Recorded sales history is kept.';
  }

  @override
  String get deletePermanentlyAction => 'Delete Permanently';

  @override
  String productDeletedBody(String name) {
    return '$name permanently deleted';
  }

  @override
  String get deletedTitle => 'Deleted';

  @override
  String get deleteProductFailed => 'Failed to delete product';

  @override
  String get noArchivedProductsTitle => 'No archived products yet';

  @override
  String get noArchivedProductsBody =>
      'Archived products keep their recipe and sales history.';

  @override
  String archivedProductsSummary(String count) {
    return '$count products archived. Their recipes and sales history are kept.';
  }

  @override
  String archivedOnSuffix(String date) {
    return ' · archived $date';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String get deletePermanentlyTooltip => 'Delete permanently';

  @override
  String get noProductsToExport => 'No products to export';

  @override
  String get csvDescription => 'Comma-separated values';

  @override
  String get exportProductsDialogTitle => 'Export Products';

  @override
  String get saveProductExportDialogTitle => 'Save Product Export';

  @override
  String fileSavedToPath(String path) {
    return 'File saved to: $path';
  }

  @override
  String get exportProductsShareText => 'Product export for POS';

  @override
  String productsExportedSuccess(String count) {
    return 'Exported $count products';
  }

  @override
  String get exportProductsFailed => 'Failed to export products';

  @override
  String get deleteAddOnTitle => 'Delete Add-on';

  @override
  String deleteItemConfirmName(String name) {
    return 'Remove \"$name\"?';
  }

  @override
  String get productAddOnsTitle => 'Product Add-ons';

  @override
  String get addAddOnTooltip => 'Add Add-on';

  @override
  String get noAddOnsYet => 'No add-ons yet. Click + to add one.';

  @override
  String addOnPriceLabel(String price) {
    return 'Price: $price';
  }

  @override
  String get editAddOnTitle => 'Edit Add-on';

  @override
  String get addOnNameLabel => 'Add-on Name';

  @override
  String get addOnNameHint => 'e.g. Extra Shot, Whipped Cream';

  @override
  String get addOnNameRequired => 'Add-on name is required';

  @override
  String get addOnPriceFieldLabel => 'Add-on Price';

  @override
  String get addOnPriceHint => 'e.g. 5.000';

  @override
  String get addOnComponentsOptional => 'Add-on Components (Optional)';

  @override
  String get priceRequired => 'Price is required';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get updateAction => 'Update';

  @override
  String get deleteVariantTitle => 'Delete Variant';

  @override
  String get addVariantTooltip => 'Add Variant';

  @override
  String get noVariantsYet => 'No variants yet. Click + to add one.';

  @override
  String priceDifferenceLabel(String label) {
    return 'Price Difference: $label';
  }

  @override
  String get editVariantTooltip => 'Edit Variant';

  @override
  String get editVariantTitle => 'Edit Variant';

  @override
  String get variantNameLabel => 'Variant Name';

  @override
  String get variantNameHint => 'e.g. Hot, Iced';

  @override
  String get variantNameRequired => 'Variant name is required';

  @override
  String get priceDifferenceFieldLabel => 'Price Difference';

  @override
  String get priceDifferenceHint => 'e.g. 5.000 or -2.000';

  @override
  String get priceDifferenceRequired => 'Price difference is required';

  @override
  String get variantComponentsOptional => 'Variant Components (Optional)';

  @override
  String get selectedComponentsTitle => 'Selected Components';

  @override
  String get selectIngredientHint => 'Select ingredient';

  @override
  String get useIngredientAction => '+ Use';

  @override
  String get noInventoryItemsForRecipe =>
      'No inventory items yet. Add inventory items first.';

  @override
  String get enterRequiredQuantity => 'Enter the required quantity';

  @override
  String get noMatchingIngredients => 'No ingredients match your search.';

  @override
  String get itemNotFound => 'Item not found';

  @override
  String componentQuantityNeeded(String quantity, String unit) {
    return '$quantity $unit needed';
  }

  @override
  String get deleteComponentTooltip => 'Delete Component';

  @override
  String get barcodeNotFoundTitle => 'Product Not Found';

  @override
  String barcodeNumberLabel(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get barcodeNotFoundBody => 'No product found with this barcode.';

  @override
  String get barcodeNotFoundQuestion => 'What would you like to do?';

  @override
  String get createNewProductAction => 'Create New Product';

  @override
  String get assignExistingProductAction => 'Assign to Existing Product';

  @override
  String get assignBarcodeTitle => 'Assign Barcode to Product';

  @override
  String productPriceLine(String price) {
    return 'Price: $price';
  }

  @override
  String productCategoryLine(String category) {
    return 'Category: $category';
  }

  @override
  String get assignAction => 'Assign';

  @override
  String get addStockDialogTitle => 'Add Stock';

  @override
  String get deductStockDialogTitle => 'Deduct Stock';

  @override
  String currentStockLabel(String quantity, String unit) {
    return 'Current stock: $quantity $unit';
  }

  @override
  String get quantityToAddLabel => 'Quantity to add';

  @override
  String get quantityToDeductLabel => 'Quantity to deduct';

  @override
  String get enterStockQuantity => 'Enter the stock quantity';

  @override
  String get addReasonOptionalLabel => 'Reason (optional)';

  @override
  String get addReasonHint => 'e.g. Restock, New purchase, etc.';

  @override
  String stockAfterAdd(String quantity, String unit) {
    return 'Stock after adding: $quantity $unit';
  }

  @override
  String stockAfterDeduct(String quantity, String unit) {
    return 'Stock after deduction: $quantity $unit';
  }

  @override
  String get recordAsExpenseLabel => 'Record as Expense';

  @override
  String get addStockExpenseHint =>
      'Automatically create expense entry for this purchase';

  @override
  String excessStockError(String quantity, String unit) {
    return 'Exceeds current stock ($quantity $unit)';
  }

  @override
  String get quickReasonsLabel => 'Quick reasons';

  @override
  String get quickReasonDamagedSpill => 'Damaged / Spilled';

  @override
  String get quickReasonLost => 'Lost';

  @override
  String get quickReasonInternalUse => 'Internal use';

  @override
  String get deductReasonLabel => 'Deduction reason';

  @override
  String get deductReasonHint => 'e.g. Expired, damaged, spilled, etc.';

  @override
  String get deductReasonRequired => 'Enter a reason for the stock deduction';

  @override
  String get recordAsLossLabel => 'Record as loss / expense';

  @override
  String get recordAsLossHint =>
      'Create an expense entry for the cost value of the reduced stock';

  @override
  String get deductAction => 'Deduct';

  @override
  String get stockRangePopupTitle => 'Stock Range';

  @override
  String historyLoadError(String error) {
    return 'Failed to load history: $error';
  }

  @override
  String get initialStockLabel => 'Initial stock';

  @override
  String get dateFilterLabel => 'Date Filter';

  @override
  String get clearFilterShort => 'Clear filter';

  @override
  String get statsSelectedPeriod => 'Statistics (Selected Period)';

  @override
  String get statsAllTime => 'Statistics (All Time)';

  @override
  String get totalAddedLabel => 'Total Added';

  @override
  String get totalReducedLabel => 'Total Reduced';

  @override
  String get currentInventoryValueLabel => 'Current Inventory Value:';

  @override
  String get totalCostSelectedPeriod => 'Total Cost (Selected Period):';

  @override
  String get totalCostAllTime => 'Total Cost (All Time):';

  @override
  String get historyAndUsageTitle => 'Change & Usage History';

  @override
  String historyCountNotes(String count) {
    return '($count entries)';
  }

  @override
  String get noHistoryTitle => 'No change or usage history yet';

  @override
  String get noHistoryBody =>
      'This ingredient has never been used in a product or had its stock adjusted.';

  @override
  String get clearDateFilterButton => 'Clear date filter';

  @override
  String get stockAdjustmentReason => 'Stock adjustment';

  @override
  String get initialStockAddedReason => 'Initial stock added';

  @override
  String get stockUpdatedReason => 'Stock updated';

  @override
  String get itemDeletedFromInventoryReason => 'Item removed from inventory';

  @override
  String restockDialogBody(String name) {
    return 'Stock received from $name. The item will be linked to this supplier and the latest purchase price becomes the new COGS.';
  }

  @override
  String get inventoryItemLabel => 'Inventory item';

  @override
  String get selectSuppliedItemError => 'Select the supplied item';

  @override
  String get unitCostLabel => 'Purchase price / unit';

  @override
  String get invalidPriceError => 'Invalid price';

  @override
  String get noteOptionalLabel => 'Note (optional)';

  @override
  String get restockExpenseHint =>
      'Recorded in financial reports as a raw material purchase.';

  @override
  String restockTotalLabel(String total) {
    return 'Total purchase: $total';
  }

  @override
  String get saveStockAction => 'Save Stock';

  @override
  String get addSupplierTitle => 'Add Supplier';

  @override
  String get editSupplierTitle => 'Edit Supplier';

  @override
  String get supplierNameLabel => 'Supplier name';

  @override
  String get supplierNameRequired => 'Supplier name is required';

  @override
  String get contactNameLabel => 'Contact name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneHint => 'e.g. 0812-3456-7890';

  @override
  String get emailOptionalLabel => 'Email (optional)';

  @override
  String get invalidEmailError => 'Invalid email format';

  @override
  String get addressLabel => 'Address';

  @override
  String get cityLabel => 'City';

  @override
  String get cityHint => 'e.g. Bandung';

  @override
  String get supplierActiveLabel => 'Active supplier';

  @override
  String get supplierActiveHint =>
      'Inactive suppliers do not appear when choosing a supplier.';

  @override
  String saveSupplierFailed(String error) {
    return 'Failed to save supplier: $error';
  }

  @override
  String get confirmRoleChangeTitle => 'Change device role?';

  @override
  String get confirmRoleChangeCashierBody =>
      'This device will show the cashier menu only. Make sure the store data has been shared to this device.';

  @override
  String get confirmRoleChangeOwnerBody =>
      'This device will show all owner menus.';

  @override
  String get confirmRoleChangeAction => 'Change role';

  @override
  String get deviceRoleTitle => 'Device Role';

  @override
  String get deviceRoleSubtitle =>
      'The owner manages stock, products, and reports. The cashier only sells and sends transactions at closing.';

  @override
  String get roleFieldLabel => 'Role';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleCashier => 'Cashier';

  @override
  String get storeNameLabel => 'Store / Cafe Name';

  @override
  String get storeNameHint => 'e.g. Kopi Senja';

  @override
  String get cashierNameFieldLabel => 'Cashier Name';

  @override
  String get cashierNameHint => 'Name shown in shift reports';

  @override
  String get workflowOwnerShare => 'Flow: Owner shares store data';

  @override
  String get workflowCashierSell => 'Cashier sells on their device';

  @override
  String get workflowCashierShare =>
      'at closing, the cashier shares the transaction file';

  @override
  String get workflowOwnerImport =>
      'The owner imports it in the Import Cashier Transactions menu.';

  @override
  String get profitTargetSubtitle =>
      'Net profit (revenue − expenses) you want to reach in the selected period. Progress and estimated units to sell show in the Financial Dashboard and the Products table. Leave the amount empty to turn it off.';

  @override
  String get profitTargetPeriodLabel => 'Target period';

  @override
  String profitTargetFieldLabel(String period) {
    return 'Target $period';
  }

  @override
  String get profitTargetFieldHint => 'e.g. 500.000';

  @override
  String profitTargetCurrentHelper(String period, String amount) {
    return 'Target $period: $amount';
  }

  @override
  String get profitTargetEmptyHelper => 'No profit target yet';

  @override
  String get periodDaily => 'Daily';

  @override
  String get periodWeekly => 'Weekly';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String ownerPinDeleteBody(String label, String total) {
    return 'Deleting transaction $label$total will restore the sold stock and cannot be undone.';
  }

  @override
  String get ownerPinDeleteSetupHint =>
      'No owner PIN yet. Create one now so future transaction deletions are safe too.';

  @override
  String get ownerPinEntryLabel => 'Owner PIN';

  @override
  String get deleteTransactionAction => 'Delete Transaction';

  @override
  String get createPinAndDeleteAction => 'Create PIN & Delete';

  @override
  String get showPinTooltip => 'Show PIN';

  @override
  String get hidePinTooltip => 'Hide PIN';

  @override
  String get valuationAndPotentialTitle => 'Valuation & Potential';

  @override
  String get potentialFallbackTooltip =>
      'No sales history yet, using the highest margin estimate';

  @override
  String potentialEstimateTooltip(String count) {
    return 'Estimate based on active product recipes ($count products) and the last 30 days of sales';
  }

  @override
  String get todayPerformanceTitle => 'Today\'s Performance';

  @override
  String get todayCogsTitle => 'Today\'s Sales COGS';

  @override
  String get todayGrossProfitTitle => 'Today\'s Gross Profit';

  @override
  String get purchaseCostByPeriodTitle => 'Purchase Cost per Period';

  @override
  String get noInventoryItemsYet => 'No inventory items yet';

  @override
  String get noProductsYet => 'No products yet';

  @override
  String get estimatedProfitColumn => 'Estimated Profit';

  @override
  String get noProductSalesLast30Days => 'No product sales in the last 30 days';

  @override
  String get supplierTitle => 'Supplier';

  @override
  String get supplierScreenSubtitle =>
      'Raw material suppliers, purchase history, and stock restocking.';

  @override
  String get supplierSearchHint => 'Search name, contact, phone, or email';

  @override
  String deleteSupplierTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteSupplierBody =>
      'Inventory items from this supplier are not deleted, only unlinked.';

  @override
  String deleteSupplierFailed(String error) {
    return 'Failed to delete supplier: $error';
  }

  @override
  String get loadSuppliersFailed => 'Failed to load suppliers';

  @override
  String get noMatchingSuppliers => 'No matching suppliers';

  @override
  String get noSuppliersYet => 'No suppliers yet';

  @override
  String get noSuppliersSearchHint => 'Try a different search keyword.';

  @override
  String get noSuppliersEmptyHint =>
      'Add a supplier so stock can be recorded from its purchases.';

  @override
  String get supplierInactiveLabel => 'Inactive supplier';

  @override
  String get editSupplierTooltip => 'Edit supplier';

  @override
  String get contactSectionTitle => 'Contact';

  @override
  String get emailLabel => 'Email';

  @override
  String get supplierPurchasesTitle => 'Purchases from this supplier';

  @override
  String supplierPurchaseCount(String count) {
    return '$count transactions';
  }

  @override
  String get supplierTotalSpendCaption => 'Total recorded spend';

  @override
  String get supplierNoPurchasesHint =>
      'No purchase recorded with \"Record as expense\" checked yet.';

  @override
  String get supplierItemsTitle => 'Items from this supplier';

  @override
  String supplierItemCount(String count) {
    return '$count items';
  }

  @override
  String get supplierNoItemsTitle => 'No linked items yet';

  @override
  String get supplierNoItemsHint =>
      'Items are linked automatically when their stock is added from this supplier.';

  @override
  String get restockAction => 'Restock';

  @override
  String supplierStockSummary(String quantity, String unit, String cogs) {
    return 'Stock $quantity $unit · COGS $cogs';
  }

  @override
  String supplierRestockAdded(
    String name,
    String quantity,
    String unit,
    String expense,
  ) {
    return '$name increased by $quantity $unit$expense.';
  }

  @override
  String supplierRestockExpenseSuffix(String amount) {
    return ', expense $amount recorded';
  }

  @override
  String supplierRestockFailed(String error) {
    return 'Failed to add stock: $error';
  }

  @override
  String get posTransactionListTitle => 'POS Transaction List';

  @override
  String get posTransactionListSubtitle => 'Sales recorded on this device.';

  @override
  String get reloadTooltip => 'Reload';

  @override
  String get failedCancelTransaction => 'Failed to cancel transaction';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get transactionSummaryEmpty => 'No items';

  @override
  String transactionSummaryOtherItems(String count) {
    return '+$count more items';
  }

  @override
  String transactionItemsCount(String count) {
    return '$count items';
  }

  @override
  String get otherPaymentLabel => 'Other payment';

  @override
  String get transactionMenuTooltip => 'Transaction actions';

  @override
  String get deletePermanentlyMenuItem => 'Delete permanently (PIN required)';

  @override
  String transactionDetailTitle(String label) {
    return 'Transaction Detail $label';
  }

  @override
  String get transactionNoLabel => 'Transaction No.';

  @override
  String get paymentMethodLabel => 'Payment Method';

  @override
  String get productsSoldLabel => 'Products Sold:';

  @override
  String get usedFromInventoryLabel => 'Used from inventory';

  @override
  String get voidLabel => 'Void';

  @override
  String get refundLabel => 'Refund';

  @override
  String get thisTransactionLabel => 'this';

  @override
  String get navGroupOperations => 'Operations';

  @override
  String get navGroupFinance => 'Finance';

  @override
  String get navGroupHistoryData => 'History & Data';

  @override
  String get navGroupSystem => 'System';

  @override
  String get navGroupStore => 'Store';

  @override
  String get navGroupShift => 'Shift';

  @override
  String get stockOpnameLabel => 'Stock Opname';

  @override
  String get storeDataLabel => 'Data for Cashier';

  @override
  String get cashierClosingLabel => 'Close Cashier';

  @override
  String get navDescDashboard => 'Stock, products, and store value summary';

  @override
  String get navDescInventory =>
      'Raw materials, purchase cost, and expiry dates';

  @override
  String get navDescStockOpname =>
      'Count physical stock and adjust differences';

  @override
  String get navDescProducts =>
      'Sellable menu, recipe components, variants, and add-ons';

  @override
  String get navDescSuppliers => 'Raw material suppliers and stock restocking';

  @override
  String get navDescShoppingList =>
      'Shopping list per supplier from restock suggestions';

  @override
  String get navDescAnalytics =>
      'Best-selling products, busiest hours and days, margin';

  @override
  String get navDescPos => 'Serve sales and print receipts';

  @override
  String get navDescBarcode => 'Find products by barcode';

  @override
  String get navDescFinanceDashboard => 'Revenue, expenses, and margin';

  @override
  String get navDescReports => 'Sales, cashier, profit and loss, and cash flow';

  @override
  String get navDescExpenses => 'Record store operating costs';

  @override
  String get navDescTransactionHistory => 'Stock change history';

  @override
  String get navDescStoreData => 'Send products & stock to the cashier device';

  @override
  String get navDescCashierImport => 'Receive shift reports from cashier';

  @override
  String get navDescShiftHistory => 'Shift recap and cash differences';

  @override
  String get navDescNotifications => 'Low stock and expiry alerts';

  @override
  String get navDescSettings => 'Store, role, appearance, and data backup';

  @override
  String get navDescCashierPos => 'Serve sales';

  @override
  String get navDescCashierStock => 'Remaining stock (view only)';

  @override
  String get navDescCashierStoreData => 'Import products & stock from owner';

  @override
  String get navDescCashierTransactions =>
      'POS transaction list on this device';

  @override
  String get navDescCashierClosing => 'Shift summary and send report';

  @override
  String get globalSearchCategoryMenu => 'Menu';

  @override
  String get globalSearchCategoryStock => 'Materials / Stock';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get storeDataShareEmpty => 'No products or stock to share yet.';

  @override
  String get storeDataShareText => 'Store data for cashier';

  @override
  String get storeDataSharedSuccess =>
      'Store data shared. Ask the cashier to import it in the Store Data menu.';

  @override
  String get storeDataShareFailed => 'Failed to share store data';

  @override
  String get storeDataPickDialogTitle => 'Choose store data file from owner';

  @override
  String get storeDataWrongFile =>
      'This file is not store data. Ask the owner to share the file from the Data for Cashier menu.';

  @override
  String storeDataAdjustmentNote(String count) {
    return ', $count stock changes';
  }

  @override
  String storeDataReceiveSuccess(
    String inventory,
    String products,
    String adjustment,
  ) {
    return 'Store data received: $inventory materials, $products products$adjustment.';
  }

  @override
  String get storeDataReceiveFailed => 'Failed to receive store data';

  @override
  String get storeUnnamedLabel => 'Store not named yet';

  @override
  String get storeNeverShared => 'Never shared';

  @override
  String storeLastShared(String time) {
    return 'Last shared: $time';
  }

  @override
  String get storeDataCashierSubtitle =>
      'Import the data_toko file from the owner so products show in POS.';

  @override
  String get storeDataOwnerSubtitle =>
      'Share products and stock to the cashier device via a JSON file.';

  @override
  String get storeDataCashierRoleBody =>
      'This device runs as cashier. Import the file from the owner so products and stock are available in POS.';

  @override
  String get storeDataOwnerRoleBody =>
      'Share stock and products on this device to the cashier device. A cashier can only sell, not change stock or view owner reports.';

  @override
  String get storeDataStockStat => 'Materials / stock';

  @override
  String get storeDataProductsStat => 'Sellable products';

  @override
  String get storeDataShareButton => 'Share Store Data';

  @override
  String get storeDataShareHint =>
      'The file contains products, materials, and stock counts. Send it via WhatsApp or save it to drive, then open it on the cashier device.';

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
    return 'Last received: $inventory materials ($inserted new, $updated updated) and $products products.';
  }

  @override
  String get storeDataPickFromOwnerButton => 'Choose File from Owner';

  @override
  String get storeDataNoOverwriteHint =>
      'Existing stock is not overwritten, so selling does not bring back old stock when data is imported again.';

  @override
  String storeDataFileFormat(String version) {
    return 'File format: JSON · version $version';
  }

  @override
  String get storeDataCashierTitle => 'Store Data';

  @override
  String get saveBackupDialogTitle => 'Save BonInv Backup';

  @override
  String get backupShareText => 'BonInv backup';

  @override
  String get importPosSelectingFile =>
      'Please select a POS transaction file...';

  @override
  String get selectPosTransactionFile => 'Select POS Transaction File';

  @override
  String get noFileSelected => 'No file selected';

  @override
  String get posImportInvalidJson => 'Invalid JSON format';

  @override
  String get noValidTransactionsInFile => 'No valid transactions found in file';

  @override
  String get importCancelledNoTransactions =>
      'Import cancelled or no transactions to import';

  @override
  String confirmImportBody(String count) {
    return 'Ready to import $count transaction(s).\n\nThis will update inventory by reducing stock for sold products.\n\nContinue?';
  }

  @override
  String get importCancelled => 'Import cancelled';

  @override
  String importFailedStatus(String error) {
    return 'Import failed: $error';
  }

  @override
  String get failedImportPosTransactions => 'Failed to import POS transactions';

  @override
  String get inventoryCostTrackingTitle => 'Inventory Cost Tracking';

  @override
  String get inventoryCostPeriodLabel => 'Period';

  @override
  String get inventoryCostPeriodDay => 'Daily';

  @override
  String get inventoryCostPeriodWeek => 'Weekly';

  @override
  String get inventoryCostPeriodMonth => 'Monthly';

  @override
  String get inventoryCostPeriodYear => 'Yearly';

  @override
  String get inventoryCostTotalLabel => 'Total Cost';

  @override
  String get inventoryCostAverageLabel => 'Average';

  @override
  String get inventoryCostNoData => 'No cost data yet';

  @override
  String inventoryCostSubtitle(String period) {
    return '$period cost';
  }

  @override
  String get failedLoadStock => 'Failed to load stock';

  @override
  String get cashierStockTitle => 'Remaining Stock';

  @override
  String get cashierStockSubtitle =>
      'Amount of materials still available to sell (view only).';

  @override
  String get cashierStockSearchHint => 'Search materials...';

  @override
  String get cashierStockNoResults => 'Try another keyword.';

  @override
  String get cashierStockEmptyHint =>
      'Import store data from the owner in the Store Data menu.';

  @override
  String get cashierStockEmptyTitle => 'No stock data yet';

  @override
  String get notificationScreenSubtitle =>
      'Low stock alerts, unhealthy product margins, and materials nearing expiry.';

  @override
  String markAllReadTooltip(String count) {
    return 'Mark all as read ($count)';
  }

  @override
  String get noNotificationsTitle => 'No notifications';

  @override
  String get noNotificationsBody =>
      'All good! Stock and material shelf life are still safe.';

  @override
  String get settingsSaveFailed => 'Error saving settings';

  @override
  String get resetSettingsConfirmBody =>
      'Are you sure you want to reset all settings to default values?';

  @override
  String get settingsSubtitle =>
      'Store, device role, appearance, and data backup.';

  @override
  String get settingsStoreRoleSection => 'Store & Role';

  @override
  String get appTagline => 'Store Inventory & Cashier';

  @override
  String get barcodeScannerTitle => 'Scan Barcode';

  @override
  String get barcodeCameraHint => 'Point the camera at a barcode';

  @override
  String get enterBarcodeManually => 'Enter Barcode Manually';

  @override
  String get barcodeFieldLabel => 'Barcode';

  @override
  String get pleaseEnterBarcode => 'Please enter a barcode';

  @override
  String get processBarcode => 'Process Barcode';

  @override
  String get cameraNotSupportedNote =>
      'Note: Camera scanner is not supported on this platform';

  @override
  String get dashboardSubtitle =>
      'Stock, products, and store value summary for today.';

  @override
  String get dashFinanceCostTitle => 'Financial & Cost Summary';

  @override
  String get dashDetailCostLink => 'Cost Details →';

  @override
  String get dashSeeAllLink => 'View All →';

  @override
  String get dashBestSellersTitle => 'Best Sellers (30 Days)';

  @override
  String get dashSlowMovingTitle => 'Slow-Moving Products (30 Days)';

  @override
  String get dashSlowMovingEmpty => 'All products sold in the last 30 days';

  @override
  String get dashViewProductsLink => 'View Products →';

  @override
  String get restockCalcFailed => 'Failed to calculate restock suggestions';

  @override
  String restockItemNotFoundInInventory(String name) {
    return 'Item $name not found in inventory';
  }

  @override
  String get generalSupplierLabel => 'general supplier';

  @override
  String get restockPurchaseRecordFailed => 'Failed to record stock purchase';

  @override
  String get restockItemsToBuy => 'Materials to buy';

  @override
  String get restockEstimatedSpend => 'Estimated spend';

  @override
  String get restockEstimatedCost => 'Estimated cost';

  @override
  String get restockRecordPurchase => 'Record Purchase';

  @override
  String get noDataInPeriod => 'No data in this period.';

  @override
  String get dateRangeStartShort => 'Start';

  @override
  String get dateRangeEndShort => 'End';

  @override
  String get duplicateProductNameHint =>
      'This name is already used by another product. The new product is still saved as a separate entry.';

  @override
  String get hintOptional => 'Optional';

  @override
  String get barcodeEntryHint => 'Enter or scan a barcode';

  @override
  String get hppTotalRecipeLabel => 'Total COGS (Recipe Cost)';

  @override
  String get estimatedProfitLabel => 'Estimated Profit';

  @override
  String marginCaption(String margin, String markup) {
    return 'Gross margin $margin of selling price · Markup $markup of COGS';
  }

  @override
  String totalStockValueLabel(String amount) {
    return 'Total Stock Value: $amount';
  }

  @override
  String get sellAsProductLabel => 'Sell as Product';

  @override
  String get sellAsProductHint =>
      'Check if this item can be sold directly as a product';

  @override
  String get clearExpiryDateTooltip => 'Clear expiry date';

  @override
  String get recordAsExpenseTitle => 'Record as Expense';

  @override
  String get recordAsExpenseHint =>
      'Automatically create an expense record for this stock purchase';

  @override
  String get saveItem => 'Save Item';

  @override
  String get loadingSuppliers => 'Loading suppliers...';

  @override
  String get notSetLabel => 'Not set';

  @override
  String get withoutSupplierLabel => 'No supplier';

  @override
  String get formatShiftJson => 'Shift report JSON';

  @override
  String get formatTransactionJson => 'Transaction JSON';

  @override
  String get formatTransactionCsv => 'Transaction CSV';

  @override
  String importSupportedFormats(String version) {
    return 'Supported formats: shift report .json (version $version) · legacy transaction .csv/.json';
  }

  @override
  String get neverImported => 'Never imported';

  @override
  String lastImportedAt(String time) {
    return 'Last imported: $time';
  }

  @override
  String get fileValidReady => 'Valid file — ready to import';

  @override
  String importValidationSummary(String count, String total) {
    return '$count transactions · $total';
  }

  @override
  String shiftSummaryLine(String cashier, String store, String date) {
    return 'Shift $cashier · $store · $date';
  }

  @override
  String get continueImport => 'Continue Import';

  @override
  String transactionCount(String count) {
    return '$count transactions';
  }

  @override
  String get shiftHistoryLoadFailed => 'Failed to load shift history';

  @override
  String get shiftClosedCountLabel => 'Closed shifts';

  @override
  String get shiftsWithVarianceLabel => 'With variance';

  @override
  String get totalVarianceLabel => 'Total variance';

  @override
  String get shiftVarianceMatches => 'Balanced';

  @override
  String get cashOverLabel => 'Cash over';

  @override
  String get cashShortLabel => 'Cash short';

  @override
  String get shiftCashierFallbackTitle => 'Cashier shift';

  @override
  String get openingCashShort => 'Opening cash';

  @override
  String get countedCashShort => 'Counted cash';

  @override
  String get financialCsvShareText => 'Financial report (CSV)';

  @override
  String get expenseNotesHintExample => 'e.g. Buy ice cubes';

  @override
  String get activeLabel => 'Active';

  @override
  String get inactiveLabel => 'Inactive';

  @override
  String get noContactYet => 'No contact yet';

  @override
  String supplierCardMeta(String items, String purchases) {
    return '$items items · $purchases POs';
  }

  @override
  String get transactionStockFailed =>
      'Transaction was not saved because stock could not be processed. Check material stock and try again.';

  @override
  String get saveTransactionsExportTitle => 'Save Transactions Export';

  @override
  String remainingStockHint(String quantity, String unit) {
    return 'Remaining stock: $quantity $unit';
  }

  @override
  String get valueLabel => 'Value';

  @override
  String get expiredShort => 'expired';

  @override
  String get todayShort => 'today';

  @override
  String daysShort(String days) {
    return '$days days';
  }

  @override
  String moreItemsCount(String count) {
    return '+$count more';
  }

  @override
  String addedDateLabel(String date) {
    return 'Added: $date';
  }

  @override
  String cashierStockCount(String count) {
    return '$count items';
  }

  @override
  String cashierStockLowStockCount(String count) {
    return '$count low stock';
  }

  @override
  String restockUsageSummary(String used, String unit, String stock) {
    return 'Used in 30 days: $used $unit · Stock: $stock $unit';
  }

  @override
  String posImportSaved(String count) {
    return 'Import finished. Saved: $count';
  }

  @override
  String posImportSkipped(String count) {
    return 'Skipped: $count (already exist)';
  }

  @override
  String posImportFailedCount(String count) {
    return 'Failed: $count (incomplete stock)';
  }

  @override
  String posImportSkippedIds(String ids) {
    return 'Skipped IDs: $ids';
  }

  @override
  String posImportSnackSuccess(String count) {
    return 'Successfully imported $count transaction(s)';
  }

  @override
  String posImportSnackPartial(String saved, String skipped, String failed) {
    return '$saved transaction(s) imported. $skipped skipped (already exist), $failed failed (incomplete stock).';
  }

  @override
  String get inventorySellNowAction => 'Sell now';

  @override
  String get inventorySetBarcodeAction => 'Set barcode';

  @override
  String inventoryBarcodeLabel(String barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get inventoryBarcodeHint => 'Enter or scan a barcode';

  @override
  String get inventoryBarcodeSaved => 'Barcode saved';

  @override
  String inventoryBarcodeInUse(String name) {
    return 'Barcode already used by: $name';
  }

  @override
  String get backupReminderTitle => 'Backup data';

  @override
  String get backupReminderNeverBody =>
      'This device has no backup yet. Make a backup so your data is safe if the phone is lost or damaged.';

  @override
  String backupReminderStaleBody(String days) {
    return 'Last backup was $days days ago. Make a new backup so your data is safe if the phone is lost or damaged.';
  }

  @override
  String get backupReminderAction => 'Make backup';

  @override
  String get receiptHeaderPreviewTitle => 'Receipt header preview';
}
