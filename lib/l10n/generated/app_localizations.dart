import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @display.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get display;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @bahasaIndonesia.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get bahasaIndonesia;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @selectTheme.
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @primaryColor.
  ///
  /// In en, this message translates to:
  /// **'Primary Color'**
  String get primaryColor;

  /// No description provided for @lowStockNotifications.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Notifications'**
  String get lowStockNotifications;

  /// No description provided for @expiryNotifications.
  ///
  /// In en, this message translates to:
  /// **'Expiry Notifications'**
  String get expiryNotifications;

  /// No description provided for @transactionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Transaction Notifications'**
  String get transactionNotifications;

  /// No description provided for @defaultLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Default Low Stock Threshold'**
  String get defaultLowStockThreshold;

  /// No description provided for @defaultLowStockItemsThreshold.
  ///
  /// In en, this message translates to:
  /// **'Default Low Stock Items Threshold'**
  String get defaultLowStockItemsThreshold;

  /// No description provided for @thresholdDescription.
  ///
  /// In en, this message translates to:
  /// **'Default value for new inventory items'**
  String get thresholdDescription;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormat;

  /// No description provided for @currencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency Symbol'**
  String get currencySymbol;

  /// No description provided for @currencyLocale.
  ///
  /// In en, this message translates to:
  /// **'Currency Locale'**
  String get currencyLocale;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup'**
  String get autoBackup;

  /// No description provided for @autoBackupInterval.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup Interval'**
  String get autoBackupInterval;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get soundEffects;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get resetToDefault;

  /// No description provided for @savedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get savedSuccessfully;

  /// No description provided for @resetSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Settings reset successfully'**
  String get resetSuccessfully;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @currentValue.
  ///
  /// In en, this message translates to:
  /// **'Current value'**
  String get currentValue;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @pos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get pos;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get transactionHistory;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers;

  /// No description provided for @scanItem.
  ///
  /// In en, this message translates to:
  /// **'Scan Item'**
  String get scanItem;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get deleteItem;

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProduct;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noItemsFound.
  ///
  /// In en, this message translates to:
  /// **'No items found'**
  String get noItemsFound;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @inventoryDistributionByCategory.
  ///
  /// In en, this message translates to:
  /// **'Inventory Distribution by Category'**
  String get inventoryDistributionByCategory;

  /// No description provided for @inventoryStatus.
  ///
  /// In en, this message translates to:
  /// **'Inventory Status'**
  String get inventoryStatus;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total Products'**
  String get totalProducts;

  /// No description provided for @lowStockItems.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Items'**
  String get lowStockItems;

  /// No description provided for @financialSummary.
  ///
  /// In en, this message translates to:
  /// **'Financial Summary'**
  String get financialSummary;

  /// No description provided for @totalInventoryCost.
  ///
  /// In en, this message translates to:
  /// **'Total Inventory Cost'**
  String get totalInventoryCost;

  /// No description provided for @potentialRevenue.
  ///
  /// In en, this message translates to:
  /// **'Potential Revenue'**
  String get potentialRevenue;

  /// No description provided for @potentialProfit.
  ///
  /// In en, this message translates to:
  /// **'Potential Profit'**
  String get potentialProfit;

  /// No description provided for @topInventoryItems.
  ///
  /// In en, this message translates to:
  /// **'Top Inventory Items'**
  String get topInventoryItems;

  /// No description provided for @topProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Products'**
  String get topProducts;

  /// No description provided for @loadingInventoryItems.
  ///
  /// In en, this message translates to:
  /// **'Loading inventory items...'**
  String get loadingInventoryItems;

  /// No description provided for @unableToLoadInventory.
  ///
  /// In en, this message translates to:
  /// **'Unable to load inventory.'**
  String get unableToLoadInventory;

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Item deleted'**
  String get itemDeleted;

  /// No description provided for @tapToCreateFirstItem.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to create your first item'**
  String get tapToCreateFirstItem;

  /// No description provided for @loadingProducts.
  ///
  /// In en, this message translates to:
  /// **'Loading products...'**
  String get loadingProducts;

  /// No description provided for @unableToLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Unable to load products.'**
  String get unableToLoadProducts;

  /// No description provided for @tapToCreateFirstProduct.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button to create your first product'**
  String get tapToCreateFirstProduct;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @thisActionCannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone'**
  String get thisActionCannotBeUndone;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @posSystem.
  ///
  /// In en, this message translates to:
  /// **'POS System'**
  String get posSystem;

  /// No description provided for @transactionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction completed! Total:'**
  String get transactionCompleted;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @processTransaction.
  ///
  /// In en, this message translates to:
  /// **'Process Transaction'**
  String get processTransaction;

  /// No description provided for @cartCleared.
  ///
  /// In en, this message translates to:
  /// **'Cart cleared'**
  String get cartCleared;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal:'**
  String get subtotal;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'Empty Cart'**
  String get emptyCart;

  /// No description provided for @addProductsToStartTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add products to start transaction'**
  String get addProductsToStartTransaction;

  /// No description provided for @cancelTransaction.
  ///
  /// In en, this message translates to:
  /// **'Cancel Transaction?'**
  String get cancelTransaction;

  /// No description provided for @cancelTransactionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this transaction?'**
  String get cancelTransactionConfirmation;

  /// No description provided for @cancelTransactionDescription.
  ///
  /// In en, this message translates to:
  /// **'The transaction will be deleted and inventory will be restored.'**
  String get cancelTransactionDescription;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, Cancel'**
  String get yesCancel;

  /// No description provided for @transactionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Transaction cancelled successfully'**
  String get transactionCancelled;

  /// No description provided for @failedToCancelTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to cancel transaction'**
  String get failedToCancelTransaction;

  /// No description provided for @selectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Payment Method'**
  String get selectPaymentMethod;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get paymentMethodTransfer;

  /// No description provided for @paymentMethodEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get paymentMethodEWallet;

  /// No description provided for @paymentMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get paymentMethodOther;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @taxPercent.
  ///
  /// In en, this message translates to:
  /// **'Tax (%)'**
  String get taxPercent;

  /// No description provided for @discountRupiah.
  ///
  /// In en, this message translates to:
  /// **'Discount (Rp)'**
  String get discountRupiah;

  /// No description provided for @processTransactionButton.
  ///
  /// In en, this message translates to:
  /// **'PROCESS TRANSACTION'**
  String get processTransactionButton;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get items;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'item'**
  String get item;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noTransactionsToExport.
  ///
  /// In en, this message translates to:
  /// **'No transactions to export'**
  String get noTransactionsToExport;

  /// No description provided for @exportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get exportTransactions;

  /// No description provided for @readyToExport.
  ///
  /// In en, this message translates to:
  /// **'Ready to export:'**
  String get readyToExport;

  /// No description provided for @transactions.
  ///
  /// In en, this message translates to:
  /// **'transaction(s)'**
  String get transactions;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Export Format'**
  String get exportFormat;

  /// No description provided for @commaSeparatedValues.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated values'**
  String get commaSeparatedValues;

  /// No description provided for @javascriptObjectNotation.
  ///
  /// In en, this message translates to:
  /// **'JavaScript Object Notation'**
  String get javascriptObjectNotation;

  /// No description provided for @chooseExportMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to export the file:'**
  String get chooseExportMethod;

  /// No description provided for @saveFile.
  ///
  /// In en, this message translates to:
  /// **'Save File'**
  String get saveFile;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @fileSavedTo.
  ///
  /// In en, this message translates to:
  /// **'File saved to:'**
  String get fileSavedTo;

  /// No description provided for @exportedTransactionsSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Exported'**
  String get exportedTransactionsSuccessfully;

  /// No description provided for @failedToExportTransactions.
  ///
  /// In en, this message translates to:
  /// **'Failed to export transactions'**
  String get failedToExportTransactions;

  /// No description provided for @selectProductsFile.
  ///
  /// In en, this message translates to:
  /// **'Select Products File'**
  String get selectProductsFile;

  /// No description provided for @invalidJsonFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON format. Expected an array of products.'**
  String get invalidJsonFormat;

  /// No description provided for @invalidCsvFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid CSV format'**
  String get invalidCsvFormat;

  /// No description provided for @unsupportedFileFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file format. Please use CSV or JSON.'**
  String get unsupportedFileFormat;

  /// No description provided for @noValidProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No valid products found in file'**
  String get noValidProductsFound;

  /// No description provided for @successfullyImportedProducts.
  ///
  /// In en, this message translates to:
  /// **'Successfully imported'**
  String get successfullyImportedProducts;

  /// No description provided for @failedToImportProducts.
  ///
  /// In en, this message translates to:
  /// **'Failed to import products'**
  String get failedToImportProducts;

  /// No description provided for @productAdded.
  ///
  /// In en, this message translates to:
  /// **'Product added:'**
  String get productAdded;

  /// No description provided for @noProductsWithoutBarcode.
  ///
  /// In en, this message translates to:
  /// **'No products without barcode found'**
  String get noProductsWithoutBarcode;

  /// No description provided for @barcodeAssignedAndAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Barcode assigned to'**
  String get barcodeAssignedAndAddedToCart;

  /// No description provided for @failedToAssignBarcode.
  ///
  /// In en, this message translates to:
  /// **'Failed to assign barcode'**
  String get failedToAssignBarcode;

  /// No description provided for @failedToScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan barcode'**
  String get failedToScanBarcode;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @productAlreadyInCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} is already in cart. Delete it to add again.'**
  String productAlreadyInCart(String productName);

  /// No description provided for @transactionList.
  ///
  /// In en, this message translates to:
  /// **'Transaction List'**
  String get transactionList;

  /// No description provided for @importProducts.
  ///
  /// In en, this message translates to:
  /// **'Import Products'**
  String get importProducts;

  /// No description provided for @exportTransactionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export Transactions'**
  String get exportTransactionsTooltip;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More Options'**
  String get moreOptions;

  /// No description provided for @posProductsRefreshed.
  ///
  /// In en, this message translates to:
  /// **'POS products refreshed'**
  String get posProductsRefreshed;

  /// No description provided for @posProductsSynced.
  ///
  /// In en, this message translates to:
  /// **'POS products synced with inventory'**
  String get posProductsSynced;

  /// No description provided for @failedToSync.
  ///
  /// In en, this message translates to:
  /// **'Failed to sync:'**
  String get failedToSync;

  /// No description provided for @clearAllProducts.
  ///
  /// In en, this message translates to:
  /// **'Clear All Products'**
  String get clearAllProducts;

  /// No description provided for @clearAllProductsConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove all products from POS?'**
  String get clearAllProductsConfirmation;

  /// No description provided for @clearAllProductsDescription.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get clearAllProductsDescription;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @allPosProductsCleared.
  ///
  /// In en, this message translates to:
  /// **'All POS products cleared'**
  String get allPosProductsCleared;

  /// No description provided for @failedToClear.
  ///
  /// In en, this message translates to:
  /// **'Failed to clear:'**
  String get failedToClear;

  /// No description provided for @refreshProducts.
  ///
  /// In en, this message translates to:
  /// **'Refresh Products'**
  String get refreshProducts;

  /// No description provided for @syncWithInventory.
  ///
  /// In en, this message translates to:
  /// **'Sync with Inventory'**
  String get syncWithInventory;

  /// No description provided for @clearAllProductsMenu.
  ///
  /// In en, this message translates to:
  /// **'Clear All Products'**
  String get clearAllProductsMenu;

  /// No description provided for @noProductsImported.
  ///
  /// In en, this message translates to:
  /// **'No Products Imported'**
  String get noProductsImported;

  /// No description provided for @importProductsFromInventory.
  ///
  /// In en, this message translates to:
  /// **'Import products from the inventory app to get started'**
  String get importProductsFromInventory;

  /// No description provided for @useImportButtonInAppBar.
  ///
  /// In en, this message translates to:
  /// **'Use the import button in the app bar to import products'**
  String get useImportButtonInAppBar;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @importProductsButton.
  ///
  /// In en, this message translates to:
  /// **'Import Products'**
  String get importProductsButton;

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get noProductsAvailable;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All Transactions'**
  String get allTransactions;

  /// No description provided for @additions.
  ///
  /// In en, this message translates to:
  /// **'Additions'**
  String get additions;

  /// No description provided for @deductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get deductions;

  /// No description provided for @transfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get transfers;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost:'**
  String get cost;

  /// No description provided for @sell.
  ///
  /// In en, this message translates to:
  /// **'Sell:'**
  String get sell;

  /// No description provided for @cogs.
  ///
  /// In en, this message translates to:
  /// **'COGS:'**
  String get cogs;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'profit'**
  String get profit;

  /// No description provided for @components.
  ///
  /// In en, this message translates to:
  /// **'components'**
  String get components;

  /// No description provided for @componentsCount.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get componentsCount;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @addComponent.
  ///
  /// In en, this message translates to:
  /// **'Add Component'**
  String get addComponent;

  /// No description provided for @pleaseSelectInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Please select an inventory item'**
  String get pleaseSelectInventoryItem;

  /// No description provided for @editComponent.
  ///
  /// In en, this message translates to:
  /// **'Edit Component'**
  String get editComponent;

  /// No description provided for @inventoryItems.
  ///
  /// In en, this message translates to:
  /// **'Inventory Items'**
  String get inventoryItems;

  /// No description provided for @totalValue.
  ///
  /// In en, this message translates to:
  /// **'Total Value'**
  String get totalValue;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStock;

  /// No description provided for @inventoryDashboard.
  ///
  /// In en, this message translates to:
  /// **'Inventory Dashboard'**
  String get inventoryDashboard;

  /// No description provided for @inventoryLevels.
  ///
  /// In en, this message translates to:
  /// **'Inventory Levels'**
  String get inventoryLevels;

  /// No description provided for @lowStockAlert.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alert'**
  String get lowStockAlert;

  /// No description provided for @profitMarginAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Profit Margin Analysis (Top 10)'**
  String get profitMarginAnalysis;

  /// No description provided for @sellingPrice.
  ///
  /// In en, this message translates to:
  /// **'Selling Price'**
  String get sellingPrice;

  /// No description provided for @margin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get margin;

  /// No description provided for @topItemsByInventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Top 10 Items by Inventory Value'**
  String get topItemsByInventoryValue;

  /// No description provided for @itemsExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Items Expiring Soon (Next 30 Days)'**
  String get itemsExpiringSoon;

  /// No description provided for @noProfitMarginDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No profit margin data available'**
  String get noProfitMarginDataAvailable;

  /// No description provided for @noInventoryValueDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No inventory value data available'**
  String get noInventoryValueDataAvailable;

  /// No description provided for @noItemsExpiringInDays.
  ///
  /// In en, this message translates to:
  /// **'No items expiring in the next {daysAhead} days'**
  String noItemsExpiringInDays(int daysAhead);

  /// No description provided for @criticalExpiry.
  ///
  /// In en, this message translates to:
  /// **'Critical (< 7 days)'**
  String get criticalExpiry;

  /// No description provided for @warningExpiry.
  ///
  /// In en, this message translates to:
  /// **'Warning (7-14 days)'**
  String get warningExpiry;

  /// No description provided for @cautionExpiry.
  ///
  /// In en, this message translates to:
  /// **'Caution (15-30 days)'**
  String get cautionExpiry;

  /// No description provided for @noDataAvailableForChart.
  ///
  /// In en, this message translates to:
  /// **'No data available for chart'**
  String get noDataAvailableForChart;

  /// No description provided for @allItemsInGoodStock.
  ///
  /// In en, this message translates to:
  /// **'All items in good stock!'**
  String get allItemsInGoodStock;

  /// No description provided for @lowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'< 10'**
  String get lowStockThreshold;

  /// No description provided for @daysAbbreviation.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get daysAbbreviation;

  /// No description provided for @editInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Inventory Item'**
  String get editInventoryItem;

  /// No description provided for @addInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Add Inventory Item'**
  String get addInventoryItem;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @costPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Cost Per Unit'**
  String get costPerUnit;

  /// No description provided for @sellingPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Selling Price Per Unit'**
  String get sellingPricePerUnit;

  /// No description provided for @lowStockThresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Threshold'**
  String get lowStockThresholdLabel;

  /// No description provided for @lowStockThresholdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter minimum quantity before alert'**
  String get lowStockThresholdHint;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @noExpiryDateSet.
  ///
  /// In en, this message translates to:
  /// **'No expiry date set'**
  String get noExpiryDateSet;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expires: {day}/{month}/{year}'**
  String expiresOn(int day, int month, int year);

  /// No description provided for @inventoryItemUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Inventory item updated successfully'**
  String get inventoryItemUpdatedSuccessfully;

  /// No description provided for @inventoryItemAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Inventory item added successfully'**
  String get inventoryItemAddedSuccessfully;

  /// No description provided for @updateItem.
  ///
  /// In en, this message translates to:
  /// **'Update Item'**
  String get updateItem;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get addItem;

  /// No description provided for @failedToSaveInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Failed to save inventory item'**
  String get failedToSaveInventoryItem;

  /// No description provided for @editProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProduct;

  /// No description provided for @createProduct.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @productComponents.
  ///
  /// In en, this message translates to:
  /// **'Product Components'**
  String get productComponents;

  /// No description provided for @selectedComponents.
  ///
  /// In en, this message translates to:
  /// **'Selected Components'**
  String get selectedComponents;

  /// No description provided for @pleaseAddAtLeastOneComponent.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one component'**
  String get pleaseAddAtLeastOneComponent;

  /// No description provided for @productUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product updated successfully'**
  String get productUpdatedSuccessfully;

  /// No description provided for @productCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Product created successfully'**
  String get productCreatedSuccessfully;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @createProductButton.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get createProductButton;

  /// No description provided for @failedToSaveProduct.
  ///
  /// In en, this message translates to:
  /// **'Failed to save product'**
  String get failedToSaveProduct;

  /// No description provided for @inventoryCostSummary.
  ///
  /// In en, this message translates to:
  /// **'Inventory Cost Summary'**
  String get inventoryCostSummary;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @currentInventoryValueTooltip.
  ///
  /// In en, this message translates to:
  /// **'Current inventory value (what is currently in stock)'**
  String get currentInventoryValueTooltip;

  /// No description provided for @potentialRevenueTooltip.
  ///
  /// In en, this message translates to:
  /// **'Value of current stock at selling price: remaining quantity x selling price per unit. Unaffected by deleting products.'**
  String get potentialRevenueTooltip;

  /// No description provided for @potentialProfitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Potential profit = Potential Revenue - Total Inventory Cost'**
  String get potentialProfitTooltip;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get searchHint;

  /// No description provided for @noItemsMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No items match your search'**
  String get noItemsMatchSearch;

  /// No description provided for @tryAdjustingSearch.
  ///
  /// In en, this message translates to:
  /// **'Try adjusting your search or filter criteria'**
  String get tryAdjustingSearch;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @addNewCategory.
  ///
  /// In en, this message translates to:
  /// **'Add New Category'**
  String get addNewCategory;

  /// No description provided for @addNewCategoryMenu.
  ///
  /// In en, this message translates to:
  /// **'Add New Category...'**
  String get addNewCategoryMenu;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @enterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get enterCategoryName;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort By'**
  String get sortBy;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupRestore;

  /// No description provided for @backupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Whole database and app settings'**
  String get backupRestoreSubtitle;

  /// No description provided for @backupData.
  ///
  /// In en, this message translates to:
  /// **'Backup Data'**
  String get backupData;

  /// No description provided for @restoreData.
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreData;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @importPosTransactions.
  ///
  /// In en, this message translates to:
  /// **'Import POS Transactions'**
  String get importPosTransactions;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @backupDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Create one file containing the whole database (stock, products, transactions, expenses) and app settings.'**
  String get backupDataDescription;

  /// No description provided for @restoreDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup file. Current data is replaced after the app is reopened.'**
  String get restoreDataDescription;

  /// No description provided for @createBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Create Backup File'**
  String get createBackupFile;

  /// No description provided for @chooseBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Backup File'**
  String get chooseBackupFile;

  /// No description provided for @backupInProgress.
  ///
  /// In en, this message translates to:
  /// **'Creating backup...'**
  String get backupInProgress;

  /// No description provided for @restoreInProgress.
  ///
  /// In en, this message translates to:
  /// **'Preparing restore...'**
  String get restoreInProgress;

  /// No description provided for @backupCreatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Backup file created successfully.'**
  String get backupCreatedSuccessfully;

  /// No description provided for @failedToCreateBackup.
  ///
  /// In en, this message translates to:
  /// **'Failed to create backup'**
  String get failedToCreateBackup;

  /// No description provided for @failedToRestoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore data'**
  String get failedToRestoreBackup;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore data from backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmWarning.
  ///
  /// In en, this message translates to:
  /// **'All current data will be replaced with the backup contents. A safety copy of the database is created automatically before restoring.'**
  String get restoreConfirmWarning;

  /// No description provided for @backupCreatedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get backupCreatedAtLabel;

  /// No description provided for @backupAppVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get backupAppVersionLabel;

  /// No description provided for @restoreNow.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreNow;

  /// No description provided for @restoreReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore ready'**
  String get restoreReadyTitle;

  /// No description provided for @restoreReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Close and reopen BonInv to apply the restore. Do not add data before the app is reopened.'**
  String get restoreReadyMessage;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get understood;

  /// No description provided for @lastBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get lastBackupLabel;

  /// No description provided for @neverBackedUp.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get neverBackedUp;

  /// No description provided for @backupSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to {path}'**
  String backupSavedTo(String path);

  /// No description provided for @noLocalBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backup files found'**
  String get noLocalBackupsFound;

  /// No description provided for @noLocalBackupsHint.
  ///
  /// In en, this message translates to:
  /// **'Put a backup (.zip) file in the Downloads folder, then try again.'**
  String get noLocalBackupsHint;

  /// No description provided for @autoBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Runs automatically when the app opens. Set the interval in Settings.'**
  String get autoBackupHint;

  /// No description provided for @notABackupFile.
  ///
  /// In en, this message translates to:
  /// **'The selected file is not a valid BonInv backup.'**
  String get notABackupFile;

  /// No description provided for @importPosTransactionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Import POS transaction files from Android POS app to update inventory.'**
  String get importPosTransactionsDescription;

  /// No description provided for @exportingData.
  ///
  /// In en, this message translates to:
  /// **'Exporting data...'**
  String get exportingData;

  /// No description provided for @exportCompletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Export completed successfully!'**
  String get exportCompletedSuccessfully;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed:'**
  String get exportFailed;

  /// No description provided for @pleaseSelectCsvFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a CSV file to import...'**
  String get pleaseSelectCsvFile;

  /// No description provided for @inventoryData.
  ///
  /// In en, this message translates to:
  /// **'Inventory Data:'**
  String get inventoryData;

  /// No description provided for @productsData.
  ///
  /// In en, this message translates to:
  /// **'Products Data:'**
  String get productsData;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @stock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @failedToExportData.
  ///
  /// In en, this message translates to:
  /// **'Failed to export data'**
  String get failedToExportData;

  /// No description provided for @selectInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Select Inventory Item'**
  String get selectInventoryItem;

  /// No description provided for @searchInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Search Inventory Item'**
  String get searchInventoryItem;

  /// No description provided for @searchInventoryItemHint.
  ///
  /// In en, this message translates to:
  /// **'Type an item name...'**
  String get searchInventoryItemHint;

  /// No description provided for @quantityNeeded.
  ///
  /// In en, this message translates to:
  /// **'Quantity Needed'**
  String get quantityNeeded;

  /// No description provided for @noInventoryItemsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No inventory items available. Please add inventory items first.'**
  String get noInventoryItemsAvailable;

  /// No description provided for @componentAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This inventory item is already added as a component'**
  String get componentAlreadyAdded;

  /// No description provided for @barcodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Barcode (Optional)'**
  String get barcodeOptional;

  /// No description provided for @productVariants.
  ///
  /// In en, this message translates to:
  /// **'Product Variants'**
  String get productVariants;

  /// No description provided for @productAddOns.
  ///
  /// In en, this message translates to:
  /// **'Product Add-ons'**
  String get productAddOns;

  /// No description provided for @saveProduct.
  ///
  /// In en, this message translates to:
  /// **'Save Product'**
  String get saveProduct;

  /// No description provided for @hppLabel.
  ///
  /// In en, this message translates to:
  /// **'COGS'**
  String get hppLabel;

  /// No description provided for @profitMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Profit Margin'**
  String get profitMarginLabel;

  /// No description provided for @stockOpnameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Count physical stock and adjust the difference against system stock.'**
  String get stockOpnameSubtitle;

  /// No description provided for @stockOpnameSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search ingredients'**
  String get stockOpnameSearchLabel;

  /// No description provided for @stockOpnameNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get stockOpnameNoteLabel;

  /// No description provided for @stockOpnameNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. End-of-month physical count'**
  String get stockOpnameNoteHint;

  /// No description provided for @stockOpnameCountedLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get stockOpnameCountedLabel;

  /// No description provided for @stockOpnameCountedValue.
  ///
  /// In en, this message translates to:
  /// **'{counted} / {total} ingredients'**
  String stockOpnameCountedValue(int counted, int total);

  /// No description provided for @stockOpnameChangedLabel.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get stockOpnameChangedLabel;

  /// No description provided for @stockOpnameChangedValue.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients'**
  String stockOpnameChangedValue(int count);

  /// No description provided for @stockOpnameDifferenceValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Difference value'**
  String get stockOpnameDifferenceValueLabel;

  /// No description provided for @stockOpnameInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Some physical stock fields are invalid. Fix them before saving.'**
  String get stockOpnameInvalidInput;

  /// No description provided for @stockOpnameEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No ingredients yet'**
  String get stockOpnameEmptyTitle;

  /// No description provided for @stockOpnameEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add ingredients in Inventory before doing a stock opname.'**
  String get stockOpnameEmptySubtitle;

  /// No description provided for @stockOpnameNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found'**
  String get stockOpnameNoResultsTitle;

  /// No description provided for @stockOpnameNoResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword.'**
  String get stockOpnameNoResultsSubtitle;

  /// No description provided for @stockOpnameSystemStock.
  ///
  /// In en, this message translates to:
  /// **'System stock: {quantity} {unit}'**
  String stockOpnameSystemStock(String quantity, String unit);

  /// No description provided for @stockOpnamePhysicalStock.
  ///
  /// In en, this message translates to:
  /// **'Physical stock'**
  String get stockOpnamePhysicalStock;

  /// No description provided for @stockOpnameInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get stockOpnameInvalidNumber;

  /// No description provided for @stockOpnameNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get stockOpnameNotCounted;

  /// No description provided for @stockOpnameMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get stockOpnameMatches;

  /// No description provided for @stockOpnameConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Stock Opname?'**
  String get stockOpnameConfirmTitle;

  /// No description provided for @stockOpnameConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients will be adjusted. Difference value: {difference}.'**
  String stockOpnameConfirmBody(int count, String difference);

  /// No description provided for @stockOpnameConfirmNote.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String stockOpnameConfirmNote(String note);

  /// No description provided for @stockOpnameConfirmHistory.
  ///
  /// In en, this message translates to:
  /// **'This change is recorded in stock history.'**
  String get stockOpnameConfirmHistory;

  /// No description provided for @stockOpnameSavedNoDifference.
  ///
  /// In en, this message translates to:
  /// **'No stock difference.'**
  String get stockOpnameSavedNoDifference;

  /// No description provided for @stockOpnameSaved.
  ///
  /// In en, this message translates to:
  /// **'Stock opname saved. {count} ingredients adjusted.'**
  String stockOpnameSaved(int count);

  /// No description provided for @stockOpnameSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save stock opname'**
  String get stockOpnameSaveFailed;

  /// No description provided for @startShiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Start Shift'**
  String get startShiftTitle;

  /// No description provided for @startShiftDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the cash in the drawer when the shift starts. This amount is used to calculate expected cash at closing.'**
  String get startShiftDescription;

  /// No description provided for @startShiftOpeningCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening cash (Rp)'**
  String get startShiftOpeningCashLabel;

  /// No description provided for @startShiftOpeningCashHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 150000'**
  String get startShiftOpeningCashHint;

  /// No description provided for @startShiftOpeningCashRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter opening cash'**
  String get startShiftOpeningCashRequired;

  /// No description provided for @shiftCashierTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier Shift'**
  String get shiftCashierTitle;

  /// No description provided for @shiftCashierSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start a shift with opening cash, then view the recap at closing.'**
  String get shiftCashierSubtitle;

  /// No description provided for @shiftReloadTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get shiftReloadTooltip;

  /// No description provided for @shiftBackToOwner.
  ///
  /// In en, this message translates to:
  /// **'Back to Owner Mode'**
  String get shiftBackToOwner;

  /// No description provided for @shiftNoActive.
  ///
  /// In en, this message translates to:
  /// **'No active shift. Enter the cash currently in the drawer (opening cash) so end-of-shift cash can be calculated.'**
  String get shiftNoActive;

  /// No description provided for @shiftOpeningCashHint.
  ///
  /// In en, this message translates to:
  /// **'Example: 200000'**
  String get shiftOpeningCashHint;

  /// No description provided for @shiftStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start Shift'**
  String get shiftStartButton;

  /// No description provided for @shiftCashierLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier: {name}'**
  String shiftCashierLabel(String name);

  /// No description provided for @shiftStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Shift started: {time}'**
  String shiftStartedAt(String time);

  /// No description provided for @shiftTransactionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get shiftTransactionsLabel;

  /// No description provided for @shiftItemsSoldLabel.
  ///
  /// In en, this message translates to:
  /// **'Items sold'**
  String get shiftItemsSoldLabel;

  /// No description provided for @shiftRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Shift revenue'**
  String get shiftRevenueLabel;

  /// No description provided for @shiftCogsLabel.
  ///
  /// In en, this message translates to:
  /// **'COGS of items sold'**
  String get shiftCogsLabel;

  /// No description provided for @shiftGrossProfitLabel.
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get shiftGrossProfitLabel;

  /// No description provided for @shiftCashSalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash sales'**
  String get shiftCashSalesLabel;

  /// No description provided for @shiftDrawerExpensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses from drawer'**
  String get shiftDrawerExpensesLabel;

  /// No description provided for @shiftExpectedCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get shiftExpectedCashLabel;

  /// No description provided for @shiftShareReport.
  ///
  /// In en, this message translates to:
  /// **'Share Shift Report'**
  String get shiftShareReport;

  /// No description provided for @shiftEndAndRecap.
  ///
  /// In en, this message translates to:
  /// **'End Shift & View Recap'**
  String get shiftEndAndRecap;

  /// No description provided for @shiftShareHint.
  ///
  /// In en, this message translates to:
  /// **'Send the file to the owner (WhatsApp, email, or drive). The owner imports it in Import Cashier Transactions; their stock is reduced according to the sales.'**
  String get shiftShareHint;

  /// No description provided for @shiftStartInvalidCash.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid opening cash amount (0 or more).'**
  String get shiftStartInvalidCash;

  /// No description provided for @shiftStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to start shift'**
  String get shiftStartFailed;

  /// No description provided for @shiftStartSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shift started with opening cash {amount}.'**
  String shiftStartSuccess(String amount);

  /// No description provided for @shiftRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift Recap'**
  String get shiftRecapTitle;

  /// No description provided for @shiftRecapHint.
  ///
  /// In en, this message translates to:
  /// **'Match the expected cash with the physical cash in the drawer before closing the shift.'**
  String get shiftRecapHint;

  /// No description provided for @shiftClose.
  ///
  /// In en, this message translates to:
  /// **'Close Shift'**
  String get shiftClose;

  /// No description provided for @shiftEndFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to close shift'**
  String get shiftEndFailed;

  /// No description provided for @shiftEndSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shift closed. Start a new shift when the cashier opens again.'**
  String get shiftEndSuccess;

  /// No description provided for @shiftSharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift shared'**
  String get shiftSharedTitle;

  /// No description provided for @shiftSharedBody.
  ///
  /// In en, this message translates to:
  /// **'Mark this shift as finished? The next transactions will count as a new shift.'**
  String get shiftSharedBody;

  /// No description provided for @shiftLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get shiftLater;

  /// No description provided for @shiftSharedCloseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shift closed. New transactions will go to the next shift.'**
  String get shiftSharedCloseSuccess;

  /// No description provided for @shiftShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share shift report'**
  String get shiftShareFailed;

  /// No description provided for @shiftLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load shift transactions'**
  String get shiftLoadFailed;

  /// No description provided for @ownerPinRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN required'**
  String get ownerPinRequiredTitle;

  /// No description provided for @ownerPinCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Owner PIN'**
  String get ownerPinCreateTitle;

  /// No description provided for @ownerPinChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Owner PIN'**
  String get ownerPinChangeTitle;

  /// No description provided for @ownerPinSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'This PIN is required before leaving cashier mode.'**
  String get ownerPinSetupDescription;

  /// No description provided for @ownerPinExitDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the owner PIN to leave cashier mode.'**
  String get ownerPinExitDescription;

  /// No description provided for @ownerPinNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New PIN (at least 4 digits)'**
  String get ownerPinNewLabel;

  /// No description provided for @ownerPinConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get ownerPinConfirmLabel;

  /// No description provided for @ownerPinMinLength.
  ///
  /// In en, this message translates to:
  /// **'PIN must be at least 4 digits.'**
  String get ownerPinMinLength;

  /// No description provided for @ownerPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PIN confirmation does not match.'**
  String get ownerPinMismatch;

  /// No description provided for @ownerPinSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save PIN. Try again.'**
  String get ownerPinSaveFailed;

  /// No description provided for @ownerPinSave.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get ownerPinSave;

  /// No description provided for @ownerPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get ownerPinWrong;

  /// No description provided for @ownerPinVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get ownerPinVerifyAction;

  /// No description provided for @ownerPinNotSet.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN is not set'**
  String get ownerPinNotSet;

  /// No description provided for @ownerPinIsSet.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN is set'**
  String get ownerPinIsSet;

  /// No description provided for @ownerPinSetAction.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get ownerPinSetAction;

  /// No description provided for @ownerPinChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get ownerPinChangeAction;

  /// No description provided for @shiftNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this shift.'**
  String get shiftNoTransactions;

  /// No description provided for @shiftShareText.
  ///
  /// In en, this message translates to:
  /// **'Cashier shift report for the owner'**
  String get shiftShareText;

  /// No description provided for @shiftStoreFallback.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get shiftStoreFallback;

  /// No description provided for @shiftOwnerLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in as Owner'**
  String get shiftOwnerLoginTitle;

  /// No description provided for @shiftOwnerPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN'**
  String get shiftOwnerPinLabel;

  /// No description provided for @shiftLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get shiftLogin;

  /// No description provided for @shiftOwnerPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Incorrect owner PIN'**
  String get shiftOwnerPinWrong;

  /// No description provided for @shiftBackToOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Back to Owner Mode'**
  String get shiftBackToOwnerTitle;

  /// No description provided for @shiftBackToOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'This device will open full owner access. Continue?'**
  String get shiftBackToOwnerBody;

  /// No description provided for @shiftContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get shiftContinue;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
