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

  /// No description provided for @stockOpnameSaveCount.
  ///
  /// In en, this message translates to:
  /// **'Save ({count})'**
  String stockOpnameSaveCount(int count);

  /// No description provided for @stockOpnameSaveNoCountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one physical stock to save.'**
  String get stockOpnameSaveNoCountTooltip;

  /// No description provided for @stockOpnameSaveNoDifferenceTooltip.
  ///
  /// In en, this message translates to:
  /// **'Physical stock matches system stock. Nothing to save.'**
  String get stockOpnameSaveNoDifferenceTooltip;

  /// No description provided for @stockOpnameMatch.
  ///
  /// In en, this message translates to:
  /// **'Match'**
  String get stockOpnameMatch;

  /// No description provided for @stockOpnameClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get stockOpnameClearSearch;

  /// No description provided for @stockOpnameColumnItem.
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get stockOpnameColumnItem;

  /// No description provided for @stockOpnameColumnSystem.
  ///
  /// In en, this message translates to:
  /// **'System stock'**
  String get stockOpnameColumnSystem;

  /// No description provided for @stockOpnameColumnPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical stock'**
  String get stockOpnameColumnPhysical;

  /// No description provided for @stockOpnameColumnDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get stockOpnameColumnDifference;

  /// No description provided for @stockOpnameColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get stockOpnameColumnStatus;

  /// No description provided for @stockOpnameDifferent.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get stockOpnameDifferent;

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

  /// No description provided for @shiftCountedCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted cash in drawer (Rp)'**
  String get shiftCountedCashLabel;

  /// No description provided for @shiftVarianceLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash difference'**
  String get shiftVarianceLabel;

  /// No description provided for @shiftCountedCashInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid counted cash amount (0 or more).'**
  String get shiftCountedCashInvalid;

  /// No description provided for @shiftReportSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save shift recap'**
  String get shiftReportSaveFailed;

  /// No description provided for @shiftHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift History'**
  String get shiftHistoryTitle;

  /// No description provided for @shiftHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Closed shifts and their cash differences.'**
  String get shiftHistorySubtitle;

  /// No description provided for @shiftHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No closed shifts yet'**
  String get shiftHistoryEmpty;

  /// No description provided for @shiftHistoryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'A shift appears here after the cashier closes it.'**
  String get shiftHistoryEmptyHint;

  /// No description provided for @actionQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get actionQueueTitle;

  /// No description provided for @actionQueueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Low stock and near-expiry ingredients, ordered by urgency.'**
  String get actionQueueSubtitle;

  /// No description provided for @actionQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock and expiry dates are healthy.'**
  String get actionQueueEmpty;

  /// No description provided for @actionQueueLowStock.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients low on stock'**
  String actionQueueLowStock(int count);

  /// No description provided for @actionQueueExpiry.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients near or past expiry'**
  String actionQueueExpiry(int count);

  /// No description provided for @actionQueueView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionQueueView;

  /// No description provided for @actionQueueRestock.
  ///
  /// In en, this message translates to:
  /// **'Restock ideas'**
  String get actionQueueRestock;

  /// No description provided for @restockSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restock Suggestions'**
  String get restockSuggestionsTitle;

  /// No description provided for @restockSuggestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Estimated purchases from the last 30 days of sales.'**
  String get restockSuggestionsSubtitle;

  /// No description provided for @restockSuggestionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Stock covers the next 30 days'**
  String get restockSuggestionsEmpty;

  /// No description provided for @restockSuggestionsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No ingredient needs restocking based on recent sales.'**
  String get restockSuggestionsEmptyHint;

  /// No description provided for @restockOpenInventory.
  ///
  /// In en, this message translates to:
  /// **'Open Inventory'**
  String get restockOpenInventory;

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

  /// No description provided for @shiftRequiredBeforeSale.
  ///
  /// In en, this message translates to:
  /// **'Start a shift before completing a transaction.'**
  String get shiftRequiredBeforeSale;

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

  /// No description provided for @shiftFileSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift report saved'**
  String get shiftFileSavedTitle;

  /// No description provided for @shiftFileSavedBody.
  ///
  /// In en, this message translates to:
  /// **'The report is saved on this device. Share it with the owner now so the sales can be imported.'**
  String get shiftFileSavedBody;

  /// No description provided for @shiftShareNow.
  ///
  /// In en, this message translates to:
  /// **'Share now'**
  String get shiftShareNow;

  /// No description provided for @shiftFileSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The shift is saved in the app, but the share file could not be created. Try Share Shift Report again.'**
  String get shiftFileSaveFailed;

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

  /// No description provided for @ownerPinRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN Recovery Code'**
  String get ownerPinRecoveryTitle;

  /// No description provided for @ownerPinRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Keep this code in a safe place. It is shown only once and is used to reset the PIN if you forget it.'**
  String get ownerPinRecoveryBody;

  /// No description provided for @ownerPinRecoveryCopied.
  ///
  /// In en, this message translates to:
  /// **'Recovery code copied.'**
  String get ownerPinRecoveryCopied;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @ownerPinForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get ownerPinForgot;

  /// No description provided for @ownerPinRecoveryInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get ownerPinRecoveryInputLabel;

  /// No description provided for @ownerPinRecoveryInvalid.
  ///
  /// In en, this message translates to:
  /// **'Wrong recovery code.'**
  String get ownerPinRecoveryInvalid;

  /// No description provided for @ownerPinRecoveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This PIN was created without a recovery code. No recovery code is available.'**
  String get ownerPinRecoveryUnavailable;

  /// No description provided for @ownerPinResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset PIN'**
  String get ownerPinResetTitle;

  /// No description provided for @ownerPinResetDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the recovery code shown when the PIN was created, then set a new PIN.'**
  String get ownerPinResetDescription;

  /// No description provided for @ownerPinResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get ownerPinResetAction;

  /// No description provided for @setupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to BonInv'**
  String get setupWelcomeTitle;

  /// No description provided for @setupWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A quick setup: device role, store name, and owner PIN. You can change all of this later in Settings.'**
  String get setupWelcomeBody;

  /// No description provided for @setupRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Who uses this device?'**
  String get setupRoleTitle;

  /// No description provided for @setupOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get setupOwnerTitle;

  /// No description provided for @setupOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Manages stock, products, reports, and expenses.'**
  String get setupOwnerBody;

  /// No description provided for @setupCashierTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get setupCashierTitle;

  /// No description provided for @setupCashierBody.
  ///
  /// In en, this message translates to:
  /// **'Only sells in POS and sends the shift report.'**
  String get setupCashierBody;

  /// No description provided for @setupStoreNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get setupStoreNameLabel;

  /// No description provided for @setupStoreNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kopi Senja'**
  String get setupStoreNameHint;

  /// No description provided for @setupCashierNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier name (optional)'**
  String get setupCashierNameLabel;

  /// No description provided for @setupPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner PIN (optional)'**
  String get setupPinTitle;

  /// No description provided for @setupPinBody.
  ///
  /// In en, this message translates to:
  /// **'This PIN is asked before leaving cashier mode or deleting a sale. You may leave it empty.'**
  String get setupPinBody;

  /// No description provided for @setupPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get setupPinLabel;

  /// No description provided for @setupPinConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat PIN'**
  String get setupPinConfirmLabel;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupNext;

  /// No description provided for @setupBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get setupBack;

  /// No description provided for @setupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get setupFinish;

  /// No description provided for @setupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get setupSkip;

  /// No description provided for @setupStoreNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Store name is required.'**
  String get setupStoreNameRequired;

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

  /// No description provided for @financialDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Dashboard'**
  String get financialDashboardTitle;

  /// No description provided for @financialDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Revenue, expenses, and profit for this period.'**
  String get financialDashboardSubtitle;

  /// No description provided for @financialReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Reports'**
  String get financialReportsTitle;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @expenseSingle.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseSingle;

  /// No description provided for @cogsShort.
  ///
  /// In en, this message translates to:
  /// **'COGS'**
  String get cogsShort;

  /// No description provided for @cogsFull.
  ///
  /// In en, this message translates to:
  /// **'Cost of Goods Sold (COGS)'**
  String get cogsFull;

  /// No description provided for @grossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit'**
  String get grossProfit;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @netProfitLower.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get netProfitLower;

  /// No description provided for @grossProfitFormula.
  ///
  /// In en, this message translates to:
  /// **'Revenue − COGS'**
  String get grossProfitFormula;

  /// No description provided for @netProfitFormula.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit − Expenses'**
  String get netProfitFormula;

  /// No description provided for @totalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get totalRevenue;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @totalCogs.
  ///
  /// In en, this message translates to:
  /// **'Total COGS'**
  String get totalCogs;

  /// No description provided for @newValue.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newValue;

  /// No description provided for @sameValue.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get sameValue;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportReport.
  ///
  /// In en, this message translates to:
  /// **'Export Report'**
  String get exportReport;

  /// No description provided for @selectSingleDate.
  ///
  /// In en, this message translates to:
  /// **'Select a Single Date...'**
  String get selectSingleDate;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select a Date Range...'**
  String get selectDateRange;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get dateRange;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @allPeriods.
  ///
  /// In en, this message translates to:
  /// **'All Periods'**
  String get allPeriods;

  /// No description provided for @selectReportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Choose Report Period'**
  String get selectReportPeriod;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilter;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period: {range}'**
  String periodLabel(Object range);

  /// No description provided for @revenueByPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Revenue by Payment Method'**
  String get revenueByPaymentMethod;

  /// No description provided for @expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by Category'**
  String get expensesByCategory;

  /// No description provided for @salesTransactions.
  ///
  /// In en, this message translates to:
  /// **'Sales Transactions'**
  String get salesTransactions;

  /// No description provided for @noRevenueInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No revenue in this period.'**
  String get noRevenueInPeriod;

  /// No description provided for @noExpensesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get noExpensesInPeriod;

  /// No description provided for @noTransactionsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period.'**
  String get noTransactionsInPeriod;

  /// No description provided for @noItemsSoldInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No items sold in this period.'**
  String get noItemsSoldInPeriod;

  /// No description provided for @noSoldProductsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No products sold in this period.'**
  String get noSoldProductsInPeriod;

  /// No description provided for @noFinancialData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noFinancialData;

  /// No description provided for @noFinancialDataInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No financial data in this period'**
  String get noFinancialDataInPeriod;

  /// No description provided for @openPosAction.
  ///
  /// In en, this message translates to:
  /// **'+ Open POS'**
  String get openPosAction;

  /// No description provided for @recordExpenseAction.
  ///
  /// In en, this message translates to:
  /// **'+ Record Expense'**
  String get recordExpenseAction;

  /// No description provided for @loadFinancialFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load financial data'**
  String get loadFinancialFailed;

  /// No description provided for @loadDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load details'**
  String get loadDetailsFailed;

  /// No description provided for @csvExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export CSV'**
  String get csvExportFailed;

  /// No description provided for @reportExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export report'**
  String get reportExportFailed;

  /// No description provided for @profitLoss.
  ///
  /// In en, this message translates to:
  /// **'Profit & Loss'**
  String get profitLoss;

  /// No description provided for @cashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get cashFlow;

  /// No description provided for @netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Flow'**
  String get netCashFlow;

  /// No description provided for @cashFlowOperating.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow from Operations'**
  String get cashFlowOperating;

  /// No description provided for @cashFlowInvesting.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow from Investing'**
  String get cashFlowInvesting;

  /// No description provided for @cashFlowFinancing.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow from Financing'**
  String get cashFlowFinancing;

  /// No description provided for @cashFlowChange.
  ///
  /// In en, this message translates to:
  /// **'Increase / Decrease in Net Cash'**
  String get cashFlowChange;

  /// No description provided for @profitLossReportTitle.
  ///
  /// In en, this message translates to:
  /// **'PROFIT & LOSS REPORT'**
  String get profitLossReportTitle;

  /// No description provided for @cashFlowReportTitle.
  ///
  /// In en, this message translates to:
  /// **'CASH FLOW REPORT'**
  String get cashFlowReportTitle;

  /// No description provided for @grossProfitUpper.
  ///
  /// In en, this message translates to:
  /// **'GROSS PROFIT'**
  String get grossProfitUpper;

  /// No description provided for @netProfitUpper.
  ///
  /// In en, this message translates to:
  /// **'NET PROFIT / LOSS'**
  String get netProfitUpper;

  /// No description provided for @comparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Comparison with previous period'**
  String get comparisonTitle;

  /// No description provided for @comparisonHint.
  ///
  /// In en, this message translates to:
  /// **'Percentages are calculated from the previous period\'s value.'**
  String get comparisonHint;

  /// No description provided for @revenueTooltip.
  ///
  /// In en, this message translates to:
  /// **'Total sales for this period before COGS and operating costs.'**
  String get revenueTooltip;

  /// No description provided for @expensesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Operating costs for this period such as rent, salaries, utilities, and supplies.'**
  String get expensesTooltip;

  /// No description provided for @cogsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cost of goods sold: the value of ingredients used for products sold (recipe × ingredient price).'**
  String get cogsTooltip;

  /// No description provided for @grossProfitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Revenue − COGS. Profit from sales before operating costs.'**
  String get grossProfitTooltip;

  /// No description provided for @netProfitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Gross profit − expenses. Final profit after all costs.'**
  String get netProfitTooltip;

  /// No description provided for @profitMarginTooltip.
  ///
  /// In en, this message translates to:
  /// **'Net profit ÷ revenue × 100%.'**
  String get profitMarginTooltip;

  /// No description provided for @topProfitableProducts.
  ///
  /// In en, this message translates to:
  /// **'Most Profitable Products'**
  String get topProfitableProducts;

  /// No description provided for @cogsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'COGS of Sold Items'**
  String get cogsDetailTitle;

  /// No description provided for @cogsDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'COGS per item sold in this period.'**
  String get cogsDetailSubtitle;

  /// No description provided for @grossProfitCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit Calculation'**
  String get grossProfitCalcTitle;

  /// No description provided for @netProfitCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Net Profit Calculation'**
  String get netProfitCalcTitle;

  /// No description provided for @marginCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'Margin Calculation'**
  String get marginCalcTitle;

  /// No description provided for @revenueCalcHint.
  ///
  /// In en, this message translates to:
  /// **'Revenue − COGS, before operating costs.'**
  String get revenueCalcHint;

  /// No description provided for @expensesCalcHint.
  ///
  /// In en, this message translates to:
  /// **'Operating expenses in this period.'**
  String get expensesCalcHint;

  /// No description provided for @grossProfitCalcHint.
  ///
  /// In en, this message translates to:
  /// **'Gross profit minus expenses in this period.'**
  String get grossProfitCalcHint;

  /// No description provided for @netProfitCalcHint.
  ///
  /// In en, this message translates to:
  /// **'Revenue minus COGS minus expenses.'**
  String get netProfitCalcHint;

  /// No description provided for @marginCalcHint.
  ///
  /// In en, this message translates to:
  /// **'Net profit compared to revenue.'**
  String get marginCalcHint;

  /// No description provided for @profitTarget.
  ///
  /// In en, this message translates to:
  /// **'Profit Target'**
  String get profitTarget;

  /// No description provided for @noProfitTarget.
  ///
  /// In en, this message translates to:
  /// **'No profit target yet.'**
  String get noProfitTarget;

  /// No description provided for @setTarget.
  ///
  /// In en, this message translates to:
  /// **'Set Target →'**
  String get setTarget;

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target reached — this period\'s profit has passed the target.'**
  String get targetReached;

  /// No description provided for @targetRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining {amount} to reach the target.'**
  String targetRemaining(Object amount);

  /// No description provided for @targetEstimatedUnits.
  ///
  /// In en, this message translates to:
  /// **'≈ {units} more units need to be sold ({avgProfit}/unit this period).'**
  String targetEstimatedUnits(Object avgProfit, Object units);

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentCard;

  /// No description provided for @paymentTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get paymentTransfer;

  /// No description provided for @paymentEWallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet'**
  String get paymentEWallet;

  /// No description provided for @paymentOther.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get paymentOther;

  /// No description provided for @expenseCategoryRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get expenseCategoryRent;

  /// No description provided for @expenseCategoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get expenseCategoryUtilities;

  /// No description provided for @expenseCategorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get expenseCategorySalary;

  /// No description provided for @expenseCategorySupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get expenseCategorySupplies;

  /// No description provided for @expenseCategoryMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get expenseCategoryMarketing;

  /// No description provided for @expenseCategoryMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseCategoryMaintenance;

  /// No description provided for @expenseCategoryTransportation.
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get expenseCategoryTransportation;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get expenseCategoryOther;

  /// No description provided for @expenseManagement.
  ///
  /// In en, this message translates to:
  /// **'Expense Management'**
  String get expenseManagement;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notesOptional;

  /// No description provided for @attachReceipt.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attachReceipt;

  /// No description provided for @noAttachment.
  ///
  /// In en, this message translates to:
  /// **'No attachment yet'**
  String get noAttachment;

  /// No description provided for @removeAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get removeAttachment;

  /// No description provided for @attachReceiptFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to attach receipt'**
  String get attachReceiptFailed;

  /// No description provided for @receiptFileMissing.
  ///
  /// In en, this message translates to:
  /// **'Receipt file not found'**
  String get receiptFileMissing;

  /// No description provided for @deleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Delete Expense'**
  String get deleteExpense;

  /// No description provided for @deleteExpenseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete expense \"{description}\"?'**
  String deleteExpenseConfirm(Object description);

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @expenseSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save expense'**
  String get expenseSaveFailed;

  /// No description provided for @expenseLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load expenses'**
  String get expenseLoadFailed;

  /// No description provided for @expenseDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete expense'**
  String get expenseDeleteFailed;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionRequired;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount is required'**
  String get amountRequired;

  /// No description provided for @amountMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than 0'**
  String get amountMustBePositive;

  /// No description provided for @recurringExpense.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringExpense;

  /// No description provided for @recurringEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Repeats every {days} days'**
  String recurringEveryDays(Object days);

  /// No description provided for @recurringHint.
  ///
  /// In en, this message translates to:
  /// **'Record automatically each period while this cost continues.'**
  String get recurringHint;

  /// No description provided for @monthly30Days.
  ///
  /// In en, this message translates to:
  /// **'Monthly (30 days)'**
  String get monthly30Days;

  /// No description provided for @autoGeneratedExpenses.
  ///
  /// In en, this message translates to:
  /// **'{count} recurring expenses recorded automatically'**
  String autoGeneratedExpenses(Object count);

  /// No description provided for @filterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Filter Expenses'**
  String get filterExpenses;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Filter'**
  String get clearFilter;

  /// No description provided for @importTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Cashier Transactions'**
  String get importTransactionsTitle;

  /// No description provided for @importTransactionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive the shift file from the cashier so sales reach the reports.'**
  String get importTransactionsSubtitle;

  /// No description provided for @cashierReport.
  ///
  /// In en, this message translates to:
  /// **'Report from cashier'**
  String get cashierReport;

  /// No description provided for @cashierReportHint.
  ///
  /// In en, this message translates to:
  /// **'At closing time the cashier shares a shift report file. Open it here; the transactions go into POS history and ingredient stock decreases automatically.'**
  String get cashierReportHint;

  /// No description provided for @pickShiftFile.
  ///
  /// In en, this message translates to:
  /// **'Choose Shift Report File'**
  String get pickShiftFile;

  /// No description provided for @lastImport.
  ///
  /// In en, this message translates to:
  /// **'Last import'**
  String get lastImport;

  /// No description provided for @reconciliation.
  ///
  /// In en, this message translates to:
  /// **'Reconciliation'**
  String get reconciliation;

  /// No description provided for @newTransactions.
  ///
  /// In en, this message translates to:
  /// **'New transactions'**
  String get newTransactions;

  /// No description provided for @alreadyPresent.
  ///
  /// In en, this message translates to:
  /// **'Already present (matched)'**
  String get alreadyPresent;

  /// No description provided for @failedDueToStock.
  ///
  /// In en, this message translates to:
  /// **'Failed due to stock'**
  String get failedDueToStock;

  /// No description provided for @expectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get expectedCash;

  /// No description provided for @countedCash.
  ///
  /// In en, this message translates to:
  /// **'Cash counted by cashier'**
  String get countedCash;

  /// No description provided for @duplicateNote.
  ///
  /// In en, this message translates to:
  /// **'Transactions that were imported before count as matched and are not added twice.'**
  String get duplicateNote;

  /// No description provided for @shiftImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import cashier transactions'**
  String get shiftImportFailed;

  /// No description provided for @invalidShiftFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid cashier shift report.'**
  String get invalidShiftFile;

  /// No description provided for @invalidCsvFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid CSV format.'**
  String get invalidCsvFormat;

  /// No description provided for @useJsonOrCsv.
  ///
  /// In en, this message translates to:
  /// **'Use a JSON or CSV file.'**
  String get useJsonOrCsv;

  /// No description provided for @noTransactionsInFile.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this file.'**
  String get noTransactionsInFile;

  /// No description provided for @confirmImport.
  ///
  /// In en, this message translates to:
  /// **'Confirm Import'**
  String get confirmImport;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @shiftFromCashier.
  ///
  /// In en, this message translates to:
  /// **'Shift from {name}.'**
  String shiftFromCashier(Object name);

  /// No description provided for @cashierFallback.
  ///
  /// In en, this message translates to:
  /// **'cashier'**
  String get cashierFallback;

  /// No description provided for @paymentMethodBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Payment Method Breakdown'**
  String get paymentMethodBreakdown;

  /// No description provided for @reportedVsImported.
  ///
  /// In en, this message translates to:
  /// **'Report vs imported'**
  String get reportedVsImported;

  /// No description provided for @missingTransactions.
  ///
  /// In en, this message translates to:
  /// **'Not imported'**
  String get missingTransactions;

  /// No description provided for @reconciledTotal.
  ///
  /// In en, this message translates to:
  /// **'Total matched'**
  String get reconciledTotal;

  /// No description provided for @storeLabel.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeLabel;

  /// No description provided for @reportTotal.
  ///
  /// In en, this message translates to:
  /// **'Report total'**
  String get reportTotal;

  /// No description provided for @cashierLabel.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashierLabel;

  /// No description provided for @vsPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'vs previous period'**
  String get vsPreviousPeriod;

  /// No description provided for @periodToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get periodToday;

  /// No description provided for @periodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get periodThisWeek;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get periodThisMonth;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get periodThisYear;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last Month'**
  String get periodLastMonth;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get periodAllTime;

  /// No description provided for @selectDatePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get selectDatePlaceholder;

  /// No description provided for @perUnit.
  ///
  /// In en, this message translates to:
  /// **'per unit'**
  String get perUnit;

  /// No description provided for @soldLabel.
  ///
  /// In en, this message translates to:
  /// **'sold'**
  String get soldLabel;

  /// No description provided for @transactionSingle.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get transactionSingle;

  /// No description provided for @emptyInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data in this period.'**
  String get emptyInPeriod;

  /// No description provided for @addExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpenseTitle;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated successfully'**
  String get expenseUpdated;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added successfully'**
  String get expenseAdded;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted successfully'**
  String get expenseDeleted;

  /// No description provided for @expenseDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the expense description'**
  String get expenseDescriptionHint;

  /// No description provided for @expenseDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense Date'**
  String get expenseDateTitle;

  /// No description provided for @expenseNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note if needed'**
  String get expenseNotesHint;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt / Proof'**
  String get receiptTitle;

  /// No description provided for @repeatEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeat Every'**
  String get repeatEvery;

  /// No description provided for @weekly7Days.
  ///
  /// In en, this message translates to:
  /// **'Weekly (7 days)'**
  String get weekly7Days;

  /// No description provided for @quarterly90Days.
  ///
  /// In en, this message translates to:
  /// **'Quarterly (90 days)'**
  String get quarterly90Days;

  /// No description provided for @autoLabel.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get autoLabel;

  /// No description provided for @receiptLabel.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptLabel;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @filterCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories:'**
  String get filterCategories;

  /// No description provided for @filterDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range:'**
  String get filterDateRange;

  /// No description provided for @pickDateRange.
  ///
  /// In en, this message translates to:
  /// **'Pick a Date Range'**
  String get pickDateRange;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses'**
  String get noExpenses;

  /// No description provided for @recurringExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recurring Expenses'**
  String get recurringExpensesTitle;

  /// No description provided for @expenseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Store operating costs by category and period.'**
  String get expenseSubtitle;

  /// No description provided for @quickExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Record cash spent on unexpected purchases. '**
  String get quickExpenseHint;

  /// No description provided for @linkedStockExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense for stock purchase \"{name}\"'**
  String linkedStockExpense(Object name);

  /// No description provided for @deletedInventoryItem.
  ///
  /// In en, this message translates to:
  /// **'Related inventory item was deleted'**
  String get deletedInventoryItem;

  /// No description provided for @deletedMaterial.
  ///
  /// In en, this message translates to:
  /// **'deleted material'**
  String get deletedMaterial;

  /// No description provided for @profitMarginKpi.
  ///
  /// In en, this message translates to:
  /// **'Profit Margin'**
  String get profitMarginKpi;

  /// No description provided for @revenueDetailDescription.
  ///
  /// In en, this message translates to:
  /// **'Sales transactions in this period.'**
  String get revenueDetailDescription;

  /// No description provided for @expensesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Operating Expenses'**
  String get expensesDetailTitle;

  /// No description provided for @historySubtitle.
  ///
  /// In en, this message translates to:
  /// **'All stock changes: additions, deductions, and transfers.'**
  String get historySubtitle;

  /// No description provided for @transactionIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID copied'**
  String get transactionIdCopied;

  /// No description provided for @historyDeleted.
  ///
  /// In en, this message translates to:
  /// **'History deleted'**
  String get historyDeleted;

  /// No description provided for @historyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete history'**
  String get historyDeleteFailed;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load transaction history'**
  String get historyLoadFailed;

  /// No description provided for @noMatchingHistory.
  ///
  /// In en, this message translates to:
  /// **'No matching history'**
  String get noMatchingHistory;

  /// No description provided for @noHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No transaction history yet'**
  String get noHistoryYet;

  /// No description provided for @noHistoryMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Try changing the keyword, type, or date range.'**
  String get noHistoryMatchHint;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'All stock changes will appear here.'**
  String get historyEmptyHint;

  /// No description provided for @txnSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search transaction ID, material, or product...'**
  String get txnSearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @typeFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter transaction type'**
  String get typeFilterTooltip;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// No description provided for @typeAddition.
  ///
  /// In en, this message translates to:
  /// **'Stock Addition'**
  String get typeAddition;

  /// No description provided for @typeDeductionSale.
  ///
  /// In en, this message translates to:
  /// **'Deduction / Sale'**
  String get typeDeductionSale;

  /// No description provided for @typeTransferLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get typeTransferLabel;

  /// No description provided for @timeColumn.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeColumn;

  /// No description provided for @typeColumn.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get typeColumn;

  /// No description provided for @itemDetailColumn.
  ///
  /// In en, this message translates to:
  /// **'Item Detail'**
  String get itemDetailColumn;

  /// No description provided for @transactionIdColumn.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get transactionIdColumn;

  /// No description provided for @actionsColumn.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actionsColumn;

  /// No description provided for @productLabel.
  ///
  /// In en, this message translates to:
  /// **'Product: {name}'**
  String productLabel(Object name);

  /// No description provided for @relatedProduct.
  ///
  /// In en, this message translates to:
  /// **'Related product'**
  String get relatedProduct;

  /// No description provided for @copyTransactionId.
  ///
  /// In en, this message translates to:
  /// **'Copy transaction ID'**
  String get copyTransactionId;

  /// No description provided for @detailAction.
  ///
  /// In en, this message translates to:
  /// **'Detail'**
  String get detailAction;

  /// No description provided for @detailDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction Detail'**
  String get detailDialogTitle;

  /// No description provided for @itemCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Item count'**
  String get itemCountLabel;

  /// No description provided for @inventoryItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} inventory items'**
  String inventoryItemsCount(Object count);

  /// No description provided for @relatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Related Products'**
  String get relatedProducts;

  /// No description provided for @inventoryItemsUsed.
  ///
  /// In en, this message translates to:
  /// **'Inventory Items Used'**
  String get inventoryItemsUsed;

  /// No description provided for @currentQuantity.
  ///
  /// In en, this message translates to:
  /// **'Current: {quantity} {unit}'**
  String currentQuantity(Object quantity, Object unit);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(Object count);

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get deleteSelected;

  /// No description provided for @deleteHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete History'**
  String get deleteHistoryTitle;

  /// No description provided for @deleteHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} history entries? This cannot be undone and does not change current stock.'**
  String deleteHistoryBody(Object count);

  /// No description provided for @clearDateRange.
  ///
  /// In en, this message translates to:
  /// **'Clear date range'**
  String get clearDateRange;

  /// No description provided for @typeAdditionShort.
  ///
  /// In en, this message translates to:
  /// **'Addition'**
  String get typeAdditionShort;

  /// No description provided for @typeDeductionShort.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get typeDeductionShort;

  /// No description provided for @inventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Raw materials, cost price, and remaining stock.'**
  String get inventorySubtitle;

  /// No description provided for @inventoryCsvDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Inventory CSV File'**
  String get inventoryCsvDialogTitle;

  /// No description provided for @noValidItemsInFile.
  ///
  /// In en, this message translates to:
  /// **'No valid materials found in the file'**
  String get noValidItemsInFile;

  /// No description provided for @importInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Inventory Data'**
  String get importInventoryTitle;

  /// No description provided for @importInventoryBody.
  ///
  /// In en, this message translates to:
  /// **'Found {count} materials in the file.\n\nMaterials with existing IDs will be updated, and new materials will be added.\n\nContinue?'**
  String importInventoryBody(Object count);

  /// No description provided for @importedItemsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} materials'**
  String importedItemsSuccess(Object count);

  /// No description provided for @importInventoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import inventory data'**
  String get importInventoryFailed;

  /// No description provided for @stockAdditionExpense.
  ///
  /// In en, this message translates to:
  /// **'Stock Addition: {name}'**
  String stockAdditionExpense(Object name);

  /// No description provided for @stockRestockNote.
  ///
  /// In en, this message translates to:
  /// **'Restock {quantity} {unit}'**
  String stockRestockNote(Object quantity, Object unit);

  /// No description provided for @stockDeductionExpense.
  ///
  /// In en, this message translates to:
  /// **'Stock Deduction ({reason}): {name}'**
  String stockDeductionExpense(Object name, Object reason);

  /// No description provided for @stockDeductionNote.
  ///
  /// In en, this message translates to:
  /// **'Deducted {quantity} {unit}: {reason}'**
  String stockDeductionNote(Object quantity, Object reason, Object unit);

  /// No description provided for @stockAdded.
  ///
  /// In en, this message translates to:
  /// **'Stock added: +{quantity} {unit}'**
  String stockAdded(Object quantity, Object unit);

  /// No description provided for @stockDeducted.
  ///
  /// In en, this message translates to:
  /// **'Stock deducted: -{quantity} {unit} ({reason})'**
  String stockDeducted(Object quantity, Object reason, Object unit);

  /// No description provided for @lowStockFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Only showing materials with low stock'**
  String get lowStockFilterActive;

  /// No description provided for @deleteItemFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete material'**
  String get deleteItemFailed;

  /// No description provided for @itemDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Material deleted'**
  String get itemDeletedSuccess;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @addMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add Material'**
  String get addMaterial;

  /// No description provided for @importLabel.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importLabel;

  /// No description provided for @searchMaterialsHint.
  ///
  /// In en, this message translates to:
  /// **'Search raw materials...'**
  String get searchMaterialsHint;

  /// No description provided for @allCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategoriesLabel;

  /// No description provided for @categoryFilterTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter Category'**
  String get categoryFilterTooltip;

  /// No description provided for @stockFilterAll.
  ///
  /// In en, this message translates to:
  /// **'Stock: All'**
  String get stockFilterAll;

  /// No description provided for @stockFilterRange.
  ///
  /// In en, this message translates to:
  /// **'Stock: {min}–{max}'**
  String stockFilterRange(Object max, Object min);

  /// No description provided for @stockRangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Stock Range (0 - 10,000)'**
  String get stockRangeTitle;

  /// No description provided for @minLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get minLabel;

  /// No description provided for @maxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get maxLabel;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @sortByLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort: {label}'**
  String sortByLabel(Object label);

  /// No description provided for @tableViewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Table View'**
  String get tableViewTooltip;

  /// No description provided for @gridViewTooltip.
  ///
  /// In en, this message translates to:
  /// **'Grid View'**
  String get gridViewTooltip;

  /// No description provided for @materialNameColumn.
  ///
  /// In en, this message translates to:
  /// **'Material Name'**
  String get materialNameColumn;

  /// No description provided for @remainingStockColumn.
  ///
  /// In en, this message translates to:
  /// **'Remaining Stock'**
  String get remainingStockColumn;

  /// No description provided for @costPriceColumn.
  ///
  /// In en, this message translates to:
  /// **'Cost Price'**
  String get costPriceColumn;

  /// No description provided for @sellPriceMarginColumn.
  ///
  /// In en, this message translates to:
  /// **'Sell Price & Margin'**
  String get sellPriceMarginColumn;

  /// No description provided for @addedColumn.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get addedColumn;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {name}'**
  String supplierLabel(Object name);

  /// No description provided for @unknownSupplier.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get unknownSupplier;

  /// No description provided for @sellLabel.
  ///
  /// In en, this message translates to:
  /// **'Sell: {price}/{unit}'**
  String sellLabel(Object price, Object unit);

  /// No description provided for @addStockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add Stock'**
  String get addStockTooltip;

  /// No description provided for @deductStockTooltip.
  ///
  /// In en, this message translates to:
  /// **'Deduct Stock'**
  String get deductStockTooltip;

  /// No description provided for @viaRecipe.
  ///
  /// In en, this message translates to:
  /// **'Via recipe'**
  String get viaRecipe;

  /// No description provided for @deleteMaterialAction.
  ///
  /// In en, this message translates to:
  /// **'Delete material'**
  String get deleteMaterialAction;

  /// No description provided for @deleteMaterialTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete material?'**
  String get deleteMaterialTitle;

  /// No description provided for @moreActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActionsTooltip;

  /// No description provided for @toggleThemeToLight.
  ///
  /// In en, this message translates to:
  /// **'Light mode'**
  String get toggleThemeToLight;

  /// No description provided for @toggleThemeToDark.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get toggleThemeToDark;

  /// No description provided for @statusSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get statusSafe;

  /// No description provided for @statusLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get statusLowStock;

  /// No description provided for @statusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get statusOutOfStock;

  /// No description provided for @categoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryFood;

  /// No description provided for @categoryBeverage.
  ///
  /// In en, this message translates to:
  /// **'Beverage'**
  String get categoryBeverage;

  /// No description provided for @categoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get categoryGeneral;

  /// No description provided for @categoryElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get categoryElectronics;

  /// No description provided for @categoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryClothing;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get categoryOther;

  /// No description provided for @categoryRawMaterial.
  ///
  /// In en, this message translates to:
  /// **'Raw Material'**
  String get categoryRawMaterial;

  /// No description provided for @sortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name A-Z'**
  String get sortNameAsc;

  /// No description provided for @sortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name Z-A'**
  String get sortNameDesc;

  /// No description provided for @sortQuantityHighLow.
  ///
  /// In en, this message translates to:
  /// **'Quantity High-Low'**
  String get sortQuantityHighLow;

  /// No description provided for @sortQuantityLowHigh.
  ///
  /// In en, this message translates to:
  /// **'Quantity Low-High'**
  String get sortQuantityLowHigh;

  /// No description provided for @sortDateNewest.
  ///
  /// In en, this message translates to:
  /// **'Date Added (Newest)'**
  String get sortDateNewest;

  /// No description provided for @sortPriceHighLow.
  ///
  /// In en, this message translates to:
  /// **'Price High-Low'**
  String get sortPriceHighLow;

  /// No description provided for @posSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick products to add to the cart, then complete payment.'**
  String get posSubtitle;

  /// No description provided for @manualExpenseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manual expense'**
  String get manualExpenseTooltip;

  /// No description provided for @holdBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold Bill'**
  String get holdBillTitle;

  /// No description provided for @billNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bill name'**
  String get billNameLabel;

  /// No description provided for @billNameHint.
  ///
  /// In en, this message translates to:
  /// **'E.g. Table 3'**
  String get billNameHint;

  /// No description provided for @billHeldMessage.
  ///
  /// In en, this message translates to:
  /// **'Bill \"{label}\" held. Reopen it from the Open Bills button.'**
  String billHeldMessage(Object label);

  /// No description provided for @billHoldFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save bill'**
  String get billHoldFailed;

  /// No description provided for @replaceCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace cart?'**
  String get replaceCartTitle;

  /// No description provided for @replaceCartBody.
  ///
  /// In en, this message translates to:
  /// **'The current cart has {count} items. Opening \"{label}\" will replace it.'**
  String replaceCartBody(Object count, Object label);

  /// No description provided for @replaceAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceAction;

  /// No description provided for @billOpenedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bill \"{label}\" opened'**
  String billOpenedMessage(Object label);

  /// No description provided for @billOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open bill'**
  String get billOpenFailed;

  /// No description provided for @openBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Bills ({count})'**
  String openBillsTitle(Object count);

  /// No description provided for @openBillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Open Bills'**
  String get openBillsLabel;

  /// No description provided for @openBillsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No held bills yet. Held carts will appear here.'**
  String get openBillsEmpty;

  /// No description provided for @deleteBillTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete bill'**
  String get deleteBillTooltip;

  /// No description provided for @billsOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} open bills'**
  String billsOpenCount(Object count);

  /// No description provided for @posItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} item'**
  String posItemsCount(Object count);

  /// No description provided for @manualExpenseDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Manual Expense'**
  String get manualExpenseDialogTitle;

  /// No description provided for @manualExpenseDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Record cash spent on unexpected purchases. This expense goes into the financial reports.'**
  String get manualExpenseDialogBody;

  /// No description provided for @expenseNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get expenseNotesLabel;

  /// No description provided for @expenseNotesRequired.
  ///
  /// In en, this message translates to:
  /// **'Notes are required'**
  String get expenseNotesRequired;

  /// No description provided for @expenseNominalLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseNominalLabel;

  /// No description provided for @expenseAmountPositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than 0'**
  String get expenseAmountPositive;

  /// No description provided for @saveExpenseButton.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpenseButton;

  /// No description provided for @manualExpenseNotes.
  ///
  /// In en, this message translates to:
  /// **'Recorded from POS'**
  String get manualExpenseNotes;

  /// No description provided for @manualExpenseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Expense {amount} recorded.'**
  String manualExpenseRecorded(Object amount);

  /// No description provided for @manualExpenseFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to record expense'**
  String get manualExpenseFailed;

  /// No description provided for @invalidLayoutConstraints.
  ///
  /// In en, this message translates to:
  /// **'Invalid layout constraints'**
  String get invalidLayoutConstraints;

  /// No description provided for @productErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Error: {name}'**
  String productErrorLabel(Object name);

  /// No description provided for @shiftNotStartedBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Shift not started'**
  String get shiftNotStartedBannerTitle;

  /// No description provided for @shiftNotStartedBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Start a shift so sales are recorded in the cashier report.'**
  String get shiftNotStartedBannerBody;

  /// No description provided for @startShiftNowAction.
  ///
  /// In en, this message translates to:
  /// **'Start Now'**
  String get startShiftNowAction;

  /// No description provided for @startShiftPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Start Shift First?'**
  String get startShiftPromptTitle;

  /// No description provided for @startShiftPromptBody.
  ///
  /// In en, this message translates to:
  /// **'No shift is currently active. Start a shift now to continue this transaction?'**
  String get startShiftPromptBody;

  /// No description provided for @manualSaleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manual / custom item'**
  String get manualSaleTooltip;

  /// No description provided for @manualSaleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Manual Item'**
  String get manualSaleDialogTitle;

  /// No description provided for @manualSaleDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Add an item to the cart. An item picked from a product reduces stock; a typed item does not.'**
  String get manualSaleDialogBody;

  /// No description provided for @manualSaleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get manualSaleNameLabel;

  /// No description provided for @manualSaleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Packaging fee or custom product'**
  String get manualSaleNameHint;

  /// No description provided for @manualSaleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Item name is required'**
  String get manualSaleNameRequired;

  /// No description provided for @manualSalePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get manualSalePriceLabel;

  /// No description provided for @manualSalePricePositive.
  ///
  /// In en, this message translates to:
  /// **'Price must be greater than 0'**
  String get manualSalePricePositive;

  /// No description provided for @manualSaleQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get manualSaleQuantityLabel;

  /// No description provided for @manualSaleQuantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be at least 1'**
  String get manualSaleQuantityInvalid;

  /// No description provided for @manualSaleAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get manualSaleAddButton;

  /// No description provided for @manualSaleBadge.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get manualSaleBadge;

  /// No description provided for @manualSaleSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search inventory product (optional)'**
  String get manualSaleSearchLabel;

  /// No description provided for @manualSaleSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No product found'**
  String get manualSaleSearchEmpty;

  /// No description provided for @manualSaleChangeProduct.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get manualSaleChangeProduct;

  /// No description provided for @manualSaleLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Stock for this product will be reduced.'**
  String get manualSaleLinkedHint;

  /// No description provided for @financialTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String financialTransactionCount(int count);

  /// No description provided for @financialActivePeriodSummary.
  ///
  /// In en, this message translates to:
  /// **'Active period'**
  String get financialActivePeriodSummary;

  /// No description provided for @shiftSummaryHeader.
  ///
  /// In en, this message translates to:
  /// **'BonInv Daily Summary'**
  String get shiftSummaryHeader;

  /// No description provided for @shiftSummaryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get shiftSummaryDate;

  /// No description provided for @shiftSummarySales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get shiftSummarySales;

  /// No description provided for @shiftSummaryTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get shiftSummaryTransactions;

  /// No description provided for @shiftSummaryCashDifference.
  ///
  /// In en, this message translates to:
  /// **'Cash difference'**
  String get shiftSummaryCashDifference;

  /// No description provided for @shiftSummaryTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products'**
  String get shiftSummaryTopProducts;

  /// No description provided for @shiftSummaryLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get shiftSummaryLowStock;

  /// No description provided for @shiftSummaryWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get shiftSummaryWaste;

  /// No description provided for @shiftSummaryProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross profit'**
  String get shiftSummaryProfit;

  /// No description provided for @shiftShareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get shiftShareSummary;

  /// No description provided for @voidAction.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidAction;

  /// No description provided for @refundAction.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundAction;

  /// No description provided for @voidSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Void this sale?'**
  String get voidSaleTitle;

  /// No description provided for @refundSaleTitle.
  ///
  /// In en, this message translates to:
  /// **'Partial refund'**
  String get refundSaleTitle;

  /// No description provided for @voidReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get voidReasonLabel;

  /// No description provided for @voidReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'A reason is required'**
  String get voidReasonRequired;

  /// No description provided for @voidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Void sale'**
  String get voidConfirm;

  /// No description provided for @refundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Process refund'**
  String get refundConfirm;

  /// No description provided for @voidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Sale voided'**
  String get voidSuccess;

  /// No description provided for @refundSuccess.
  ///
  /// In en, this message translates to:
  /// **'Refund saved'**
  String get refundSuccess;

  /// No description provided for @voidRefundApproval.
  ///
  /// In en, this message translates to:
  /// **'Owner approval needed'**
  String get voidRefundApproval;

  /// No description provided for @reasonWrongItem.
  ///
  /// In en, this message translates to:
  /// **'Wrong entry'**
  String get reasonWrongItem;

  /// No description provided for @reasonCustomerCancel.
  ///
  /// In en, this message translates to:
  /// **'Customer cancelled'**
  String get reasonCustomerCancel;

  /// No description provided for @reasonDamagedItem.
  ///
  /// In en, this message translates to:
  /// **'Damaged item'**
  String get reasonDamagedItem;

  /// No description provided for @reasonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate sale'**
  String get reasonDuplicate;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @wasteAction.
  ///
  /// In en, this message translates to:
  /// **'Log Waste'**
  String get wasteAction;

  /// No description provided for @wasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Log waste'**
  String get wasteTitle;

  /// No description provided for @wasteItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get wasteItemLabel;

  /// No description provided for @wasteQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get wasteQuantityLabel;

  /// No description provided for @wasteReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get wasteReasonLabel;

  /// No description provided for @wasteNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get wasteNoteLabel;

  /// No description provided for @wasteReasonSpilled.
  ///
  /// In en, this message translates to:
  /// **'Spilled'**
  String get wasteReasonSpilled;

  /// No description provided for @wasteReasonExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get wasteReasonExpired;

  /// No description provided for @wasteReasonDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get wasteReasonDamaged;

  /// No description provided for @wasteReasonStaffMeal.
  ///
  /// In en, this message translates to:
  /// **'Staff meal'**
  String get wasteReasonStaffMeal;

  /// No description provided for @wasteReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get wasteReasonOther;

  /// No description provided for @wasteSaved.
  ///
  /// In en, this message translates to:
  /// **'Waste logged'**
  String get wasteSaved;

  /// No description provided for @wasteReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get wasteReportTitle;

  /// No description provided for @wasteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No waste records yet'**
  String get wasteEmpty;

  /// No description provided for @dataLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Data last synced'**
  String get dataLastSynced;

  /// No description provided for @dataNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Store data has not been imported'**
  String get dataNeverSynced;

  /// No description provided for @dataStaleWarning.
  ///
  /// In en, this message translates to:
  /// **'Store data is old. Import a new store file from the owner.'**
  String get dataStaleWarning;

  /// No description provided for @statusVoided.
  ///
  /// In en, this message translates to:
  /// **'Voided'**
  String get statusVoided;

  /// No description provided for @statusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Partially refunded'**
  String get statusRefunded;

  /// No description provided for @unsentShiftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsent shift reports'**
  String get unsentShiftsTitle;

  /// No description provided for @unsentShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get unsentShareAction;

  /// No description provided for @receiptPrint.
  ///
  /// In en, this message translates to:
  /// **'Print receipt'**
  String get receiptPrint;

  /// No description provided for @receiptShare.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get receiptShare;

  /// No description provided for @receiptCopyCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get receiptCopyCustomer;

  /// No description provided for @receiptCopyBarista.
  ///
  /// In en, this message translates to:
  /// **'Barista'**
  String get receiptCopyBarista;

  /// No description provided for @receiptNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction No.'**
  String get receiptNumberLabel;

  /// No description provided for @printFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not print the receipt. The sale is still saved.'**
  String get printFailed;

  /// No description provided for @receiptBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth print'**
  String get receiptBluetooth;

  /// No description provided for @bluetoothPrinterTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth printer'**
  String get bluetoothPrinterTitle;

  /// No description provided for @bluetoothNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No printer is paired. Pair the printer in the Bluetooth settings of this device, then open this dialog again.'**
  String get bluetoothNoDevices;

  /// No description provided for @bluetoothNoSavedPrinter.
  ///
  /// In en, this message translates to:
  /// **'Choose a printer first.'**
  String get bluetoothNoSavedPrinter;

  /// No description provided for @bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn Bluetooth on, then try again.'**
  String get bluetoothOff;

  /// No description provided for @bluetoothPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission was denied. Allow \"Nearby devices\" for BonInv in Android Settings.'**
  String get bluetoothPermissionDenied;

  /// No description provided for @bluetoothConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the printer. Check that it is on and close to this device.'**
  String get bluetoothConnectFailed;

  /// No description provided for @bluetoothPrintFailed.
  ///
  /// In en, this message translates to:
  /// **'The printer did not accept the data. Try again or print a PDF.'**
  String get bluetoothPrintFailed;

  /// No description provided for @bluetoothPrintEmpty.
  ///
  /// In en, this message translates to:
  /// **'The receipt is empty, nothing was printed.'**
  String get bluetoothPrintEmpty;

  /// No description provided for @bluetoothPrintAction.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get bluetoothPrintAction;

  /// No description provided for @bluetoothClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get bluetoothClose;

  /// No description provided for @bluetoothPrintSuccess.
  ///
  /// In en, this message translates to:
  /// **'Receipt sent to the printer.'**
  String get bluetoothPrintSuccess;

  /// No description provided for @bluetoothForget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get bluetoothForget;

  /// No description provided for @bluetoothForgetDone.
  ///
  /// In en, this message translates to:
  /// **'Printer forgotten. Bluetooth print will ask for a printer again.'**
  String get bluetoothForgetDone;

  /// No description provided for @productPhoto.
  ///
  /// In en, this message translates to:
  /// **'Product photo'**
  String get productPhoto;

  /// No description provided for @productPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this phone and is not part of the store data file.'**
  String get productPhotoHint;

  /// No description provided for @productPhotoHintDesktop.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this device and is not part of the store data file.'**
  String get productPhotoHintDesktop;

  /// No description provided for @recipeEmptyWarning.
  ///
  /// In en, this message translates to:
  /// **'No recipe yet. Add at least one ingredient so the cost is calculated.'**
  String get recipeEmptyWarning;

  /// No description provided for @recipeZeroHppWarning.
  ///
  /// In en, this message translates to:
  /// **'Cost is still Rp 0. Check the quantity and unit of the recipe ingredients.'**
  String get recipeZeroHppWarning;

  /// No description provided for @productPhotoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get productPhotoPick;

  /// No description provided for @productPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get productPhotoRemove;

  /// No description provided for @productPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'That photo cannot be used. Try another image.'**
  String get productPhotoFailed;

  /// No description provided for @paymentReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference number (optional)'**
  String get paymentReferenceLabel;

  /// No description provided for @paymentReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'Example: transfer number or transaction ID'**
  String get paymentReferenceHint;

  /// No description provided for @qrisShowAction.
  ///
  /// In en, this message translates to:
  /// **'Show QRIS'**
  String get qrisShowAction;

  /// No description provided for @qrisNotSet.
  ///
  /// In en, this message translates to:
  /// **'The owner has not uploaded a QRIS image yet.'**
  String get qrisNotSet;

  /// No description provided for @settingsReceiptSection.
  ///
  /// In en, this message translates to:
  /// **'Receipt and printer'**
  String get settingsReceiptSection;

  /// No description provided for @settingsReceiptHeader.
  ///
  /// In en, this message translates to:
  /// **'Receipt header'**
  String get settingsReceiptHeader;

  /// No description provided for @settingsReceiptFooter.
  ///
  /// In en, this message translates to:
  /// **'Receipt footer'**
  String get settingsReceiptFooter;

  /// No description provided for @settingsReceiptLogo.
  ///
  /// In en, this message translates to:
  /// **'Receipt logo'**
  String get settingsReceiptLogo;

  /// No description provided for @settingsReceiptLogoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose logo'**
  String get settingsReceiptLogoPick;

  /// No description provided for @settingsReceiptLogoClear.
  ///
  /// In en, this message translates to:
  /// **'Remove logo'**
  String get settingsReceiptLogoClear;

  /// No description provided for @settingsReceiptLogoNotSet.
  ///
  /// In en, this message translates to:
  /// **'No logo yet'**
  String get settingsReceiptLogoNotSet;

  /// No description provided for @settingsQrisOnReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print QRIS on receipt'**
  String get settingsQrisOnReceipt;

  /// No description provided for @receiptImageFailed.
  ///
  /// In en, this message translates to:
  /// **'That image cannot be used. Try another image.'**
  String get receiptImageFailed;

  /// No description provided for @settingsPaperWidth.
  ///
  /// In en, this message translates to:
  /// **'Paper width'**
  String get settingsPaperWidth;

  /// No description provided for @settingsQrisImage.
  ///
  /// In en, this message translates to:
  /// **'QRIS image'**
  String get settingsQrisImage;

  /// No description provided for @settingsQrisPick.
  ///
  /// In en, this message translates to:
  /// **'Pick QRIS image'**
  String get settingsQrisPick;

  /// No description provided for @settingsQrisClear.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get settingsQrisClear;

  /// No description provided for @settingsCashierWaste.
  ///
  /// In en, this message translates to:
  /// **'Allow cashier to log waste'**
  String get settingsCashierWaste;

  /// No description provided for @settingsCashierProfit.
  ///
  /// In en, this message translates to:
  /// **'Include profit in cashier summary'**
  String get settingsCashierProfit;

  /// No description provided for @settingsDiscountPresets.
  ///
  /// In en, this message translates to:
  /// **'Discount presets'**
  String get settingsDiscountPresets;

  /// No description provided for @discountPresetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add preset'**
  String get discountPresetAdd;

  /// No description provided for @discountPresetName.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get discountPresetName;

  /// No description provided for @discountPresetPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent (%)'**
  String get discountPresetPercent;

  /// No description provided for @discountPresetAmount.
  ///
  /// In en, this message translates to:
  /// **'Rupiah'**
  String get discountPresetAmount;

  /// No description provided for @discountPresetPin.
  ///
  /// In en, this message translates to:
  /// **'Needs owner PIN'**
  String get discountPresetPin;

  /// No description provided for @discountPresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Discount presets'**
  String get discountPresetsTitle;

  /// No description provided for @discountApply.
  ///
  /// In en, this message translates to:
  /// **'Use preset'**
  String get discountApply;

  /// No description provided for @discountNone.
  ///
  /// In en, this message translates to:
  /// **'No preset'**
  String get discountNone;

  /// No description provided for @favoritesOnly.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesOnly;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Mark as favorite'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get favoriteRemove;

  /// No description provided for @shoppingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplier Shopping List'**
  String get shoppingListTitle;

  /// No description provided for @shoppingListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items need buying yet.'**
  String get shoppingListEmpty;

  /// No description provided for @stockReceivedAction.
  ///
  /// In en, this message translates to:
  /// **'I received this'**
  String get stockReceivedAction;

  /// No description provided for @shareShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Send to supplier'**
  String get shareShoppingList;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsByHour.
  ///
  /// In en, this message translates to:
  /// **'Sales by hour'**
  String get analyticsByHour;

  /// No description provided for @analyticsBest.
  ///
  /// In en, this message translates to:
  /// **'Best sellers'**
  String get analyticsBest;

  /// No description provided for @analyticsWorst.
  ///
  /// In en, this message translates to:
  /// **'Worst sellers'**
  String get analyticsWorst;

  /// No description provided for @analyticsMargin.
  ///
  /// In en, this message translates to:
  /// **'Lowest margin'**
  String get analyticsMargin;

  /// No description provided for @exportAccountant.
  ///
  /// In en, this message translates to:
  /// **'Export for accountant'**
  String get exportAccountant;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Export file saved:'**
  String get exportDone;

  /// No description provided for @costTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase price history'**
  String get costTrendTitle;

  /// No description provided for @reportSalesTab.
  ///
  /// In en, this message translates to:
  /// **'Sales Report'**
  String get reportSalesTab;

  /// No description provided for @reportCashierTab.
  ///
  /// In en, this message translates to:
  /// **'Cashier Report'**
  String get reportCashierTab;

  /// No description provided for @reportTodaySales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get reportTodaySales;

  /// No description provided for @reportTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Transactions'**
  String reportTransactionCount(int count);

  /// No description provided for @reportSalesCost.
  ///
  /// In en, this message translates to:
  /// **'Cost of Sales'**
  String get reportSalesCost;

  /// No description provided for @reportNetIncome.
  ///
  /// In en, this message translates to:
  /// **'Net Income'**
  String get reportNetIncome;

  /// No description provided for @reportVsYesterday.
  ///
  /// In en, this message translates to:
  /// **'{amount} vs yesterday\'s sales'**
  String reportVsYesterday(String amount);

  /// No description provided for @reportLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Sales in the previous 7 days'**
  String get reportLast7Days;

  /// No description provided for @reportViewFullReport.
  ///
  /// In en, this message translates to:
  /// **'View Full Report'**
  String get reportViewFullReport;

  /// No description provided for @reportTransactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Transaction History'**
  String get reportTransactionHistory;

  /// No description provided for @reportDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get reportDownload;

  /// No description provided for @reportTodayRecap.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Recap'**
  String get reportTodayRecap;

  /// No description provided for @reportProductItemCount.
  ///
  /// In en, this message translates to:
  /// **'{products} products, {items} items'**
  String reportProductItemCount(int products, int items);

  /// No description provided for @reportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reportDone;

  /// No description provided for @reportCashierRole.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get reportCashierRole;

  /// No description provided for @reportOpenTime.
  ///
  /// In en, this message translates to:
  /// **'Cashier Open Time'**
  String get reportOpenTime;

  /// No description provided for @reportCloseTime.
  ///
  /// In en, this message translates to:
  /// **'Cashier Close Time'**
  String get reportCloseTime;

  /// No description provided for @reportCashTransactions.
  ///
  /// In en, this message translates to:
  /// **'Cash Transactions'**
  String get reportCashTransactions;

  /// No description provided for @reportNonCashTransactions.
  ///
  /// In en, this message translates to:
  /// **'Non-Cash Transactions'**
  String get reportNonCashTransactions;

  /// No description provided for @reportTotalSales.
  ///
  /// In en, this message translates to:
  /// **'Total Sales'**
  String get reportTotalSales;

  /// No description provided for @reportPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get reportPaymentMethods;

  /// No description provided for @reportForCustomer.
  ///
  /// In en, this message translates to:
  /// **'for customer'**
  String get reportForCustomer;

  /// No description provided for @reportTotalOpeningCash.
  ///
  /// In en, this message translates to:
  /// **'Total Opening Cash'**
  String get reportTotalOpeningCash;

  /// No description provided for @reportTotalCashSales.
  ///
  /// In en, this message translates to:
  /// **'Total Cash Transactions'**
  String get reportTotalCashSales;

  /// No description provided for @reportTotalCashExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Cash Expenses'**
  String get reportTotalCashExpenses;

  /// No description provided for @reportTotalClosingCash.
  ///
  /// In en, this message translates to:
  /// **'Total Closing Cash'**
  String get reportTotalClosingCash;

  /// No description provided for @reportVariance.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get reportVariance;

  /// No description provided for @reportVarianceFormula.
  ///
  /// In en, this message translates to:
  /// **'Difference = Closing cash - ((Opening Cash + Cash) - Cash Expenses)'**
  String get reportVarianceFormula;

  /// No description provided for @reportPriceAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Price Adjustment'**
  String get reportPriceAdjustment;

  /// No description provided for @reportTaxReceived.
  ///
  /// In en, this message translates to:
  /// **'Tax Received'**
  String get reportTaxReceived;

  /// No description provided for @reportPriceAddition.
  ///
  /// In en, this message translates to:
  /// **'Price Addition'**
  String get reportPriceAddition;

  /// No description provided for @reportPriceReduction.
  ///
  /// In en, this message translates to:
  /// **'Price Reduction'**
  String get reportPriceReduction;

  /// No description provided for @reportTransactionInfo.
  ///
  /// In en, this message translates to:
  /// **'Transaction Info'**
  String get reportTransactionInfo;

  /// No description provided for @reportCompletedTransactions.
  ///
  /// In en, this message translates to:
  /// **'Completed Transactions'**
  String get reportCompletedTransactions;

  /// No description provided for @reportHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get reportHide;

  /// No description provided for @reportShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get reportShow;

  /// No description provided for @reportSoldProducts.
  ///
  /// In en, this message translates to:
  /// **'Products Sold'**
  String get reportSoldProducts;

  /// No description provided for @reportQty.
  ///
  /// In en, this message translates to:
  /// **'QTY: {qty}'**
  String reportQty(int qty);

  /// No description provided for @reportNoShifts.
  ///
  /// In en, this message translates to:
  /// **'No cashier reports yet'**
  String get reportNoShifts;

  /// No description provided for @reportNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get reportNoTransactions;

  /// No description provided for @reportLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reports'**
  String get reportLoadFailed;

  /// No description provided for @reportVoided.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get reportVoided;

  /// No description provided for @posFavoritesRecent.
  ///
  /// In en, this message translates to:
  /// **'Favorites / Recent'**
  String get posFavoritesRecent;

  /// No description provided for @posSearchShortcutHint.
  ///
  /// In en, this message translates to:
  /// **'Press Ctrl+K to search'**
  String get posSearchShortcutHint;

  /// No description provided for @posDecreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get posDecreaseQty;

  /// No description provided for @posIncreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get posIncreaseQty;

  /// No description provided for @posAddTaxDiscount.
  ///
  /// In en, this message translates to:
  /// **'Add discount / tax'**
  String get posAddTaxDiscount;

  /// No description provided for @posEditTaxDiscount.
  ///
  /// In en, this message translates to:
  /// **'Edit discount / tax'**
  String get posEditTaxDiscount;

  /// No description provided for @posCashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get posCashReceived;

  /// No description provided for @posChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get posChange;

  /// No description provided for @posShortfall.
  ///
  /// In en, this message translates to:
  /// **'Shortfall'**
  String get posShortfall;

  /// No description provided for @posExactAmount.
  ///
  /// In en, this message translates to:
  /// **'Exact amount'**
  String get posExactAmount;

  /// No description provided for @posConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get posConfirmPayment;

  /// No description provided for @posNonCashHint.
  ///
  /// In en, this message translates to:
  /// **'You can enter a reference number after confirmation.'**
  String get posNonCashHint;

  /// No description provided for @posItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed from cart'**
  String posItemRemoved(Object name);

  /// No description provided for @posActionManualSale.
  ///
  /// In en, this message translates to:
  /// **'Manual Sale'**
  String get posActionManualSale;

  /// No description provided for @posActionExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get posActionExpense;

  /// No description provided for @posActionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get posActionHistory;

  /// No description provided for @posActionImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get posActionImport;

  /// No description provided for @posActionExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get posActionExport;

  /// No description provided for @chatbotTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask BonInv'**
  String get chatbotTitle;

  /// No description provided for @chatbotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers from data on this device, no internet.'**
  String get chatbotSubtitle;

  /// No description provided for @chatbotNavDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask about store data without internet'**
  String get chatbotNavDescription;

  /// No description provided for @chatbotGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi! I can answer questions about the store from data on this device. Pick a question below.'**
  String get chatbotGreeting;

  /// No description provided for @chatbotSuggested.
  ///
  /// In en, this message translates to:
  /// **'Questions you can ask'**
  String get chatbotSuggested;

  /// No description provided for @chatbotAnswerError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, data could not be read. Try again.'**
  String get chatbotAnswerError;

  /// No description provided for @chatQuestionSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales today'**
  String get chatQuestionSalesToday;

  /// No description provided for @chatQuestionTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Best sellers today'**
  String get chatQuestionTopProducts;

  /// No description provided for @chatQuestionPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments today'**
  String get chatQuestionPayments;

  /// No description provided for @chatQuestionShiftSummary.
  ///
  /// In en, this message translates to:
  /// **'Active shift summary'**
  String get chatQuestionShiftSummary;

  /// No description provided for @chatQuestionShiftItems.
  ///
  /// In en, this message translates to:
  /// **'Items sold in this shift'**
  String get chatQuestionShiftItems;

  /// No description provided for @chatQuestionExpectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected cash'**
  String get chatQuestionExpectedCash;

  /// No description provided for @chatQuestionLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get chatQuestionLowStock;

  /// No description provided for @chatQuestionInventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Inventory value'**
  String get chatQuestionInventoryValue;

  /// No description provided for @chatQuestionExpensesToday.
  ///
  /// In en, this message translates to:
  /// **'Expenses today'**
  String get chatQuestionExpensesToday;

  /// No description provided for @chatQuestionRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get chatQuestionRecentTransactions;

  /// No description provided for @chatAnswerSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales today are {revenue} from {transactions} transactions ({items} items sold).'**
  String chatAnswerSalesToday(String revenue, int transactions, int items);

  /// No description provided for @chatAnswerNoSalesToday.
  ///
  /// In en, this message translates to:
  /// **'No sales today yet.'**
  String get chatAnswerNoSalesToday;

  /// No description provided for @chatAnswerNoSalesPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales in this period.'**
  String get chatAnswerNoSalesPeriod;

  /// No description provided for @chatAnswerTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Best sellers today:\n{lines}'**
  String chatAnswerTopProducts(String lines);

  /// No description provided for @chatAnswerTopProductLine.
  ///
  /// In en, this message translates to:
  /// **'{index}. {name} — {qty} sold'**
  String chatAnswerTopProductLine(int index, String name, int qty);

  /// No description provided for @chatAnswerPaymentsToday.
  ///
  /// In en, this message translates to:
  /// **'Payments today:\n{lines}'**
  String chatAnswerPaymentsToday(String lines);

  /// No description provided for @chatAnswerPaymentLine.
  ///
  /// In en, this message translates to:
  /// **'{method}: {total}'**
  String chatAnswerPaymentLine(String method, String total);

  /// No description provided for @chatAnswerShiftInactive.
  ///
  /// In en, this message translates to:
  /// **'No active shift.'**
  String get chatAnswerShiftInactive;

  /// No description provided for @chatAnswerShiftSummary.
  ///
  /// In en, this message translates to:
  /// **'Active since {time}. Sales are {revenue} from {transactions} transactions ({items} items sold).'**
  String chatAnswerShiftSummary(
    String time,
    String revenue,
    int transactions,
    int items,
  );

  /// No description provided for @chatAnswerShiftNoItems.
  ///
  /// In en, this message translates to:
  /// **'No items sold in this shift yet.'**
  String get chatAnswerShiftNoItems;

  /// No description provided for @chatAnswerShiftItems.
  ///
  /// In en, this message translates to:
  /// **'Items sold in this shift:\n{lines}'**
  String chatAnswerShiftItems(String lines);

  /// No description provided for @chatAnswerExpectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected cash is {expected}. Opening cash {opening} + cash sales {cashSales} − cash expenses {drawerExpenses}.'**
  String chatAnswerExpectedCash(
    String expected,
    String opening,
    String cashSales,
    String drawerExpenses,
  );

  /// No description provided for @chatAnswerNoLowStock.
  ///
  /// In en, this message translates to:
  /// **'No low-stock ingredients.'**
  String get chatAnswerNoLowStock;

  /// No description provided for @chatAnswerLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low-stock ingredients:\n{lines}'**
  String chatAnswerLowStock(String lines);

  /// No description provided for @chatAnswerLowStockLine.
  ///
  /// In en, this message translates to:
  /// **'{index}. {name} — {qty} {unit}'**
  String chatAnswerLowStockLine(
    int index,
    String name,
    String qty,
    String unit,
  );

  /// No description provided for @chatAnswerInventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Inventory value is {value} from {count} ingredients.'**
  String chatAnswerInventoryValue(String value, int count);

  /// No description provided for @chatAnswerExpensesToday.
  ///
  /// In en, this message translates to:
  /// **'Expenses today are {total} from {count} entries.'**
  String chatAnswerExpensesToday(String total, int count);

  /// No description provided for @chatAnswerNoTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get chatAnswerNoTransactions;

  /// No description provided for @chatAnswerRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions:\n{lines}'**
  String chatAnswerRecentTransactions(String lines);

  /// No description provided for @chatAnswerTransactionLine.
  ///
  /// In en, this message translates to:
  /// **'{time} · {method} · {total} — {items}'**
  String chatAnswerTransactionLine(
    String time,
    String method,
    String total,
    String items,
  );

  /// No description provided for @chatQuestionSalesLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Sales in the last 7 days'**
  String get chatQuestionSalesLast7Days;

  /// No description provided for @chatQuestionSalesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales this month'**
  String get chatQuestionSalesThisMonth;

  /// No description provided for @chatQuestionTopProductsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Best sellers this month'**
  String get chatQuestionTopProductsThisMonth;

  /// No description provided for @chatQuestionAverageSaleToday.
  ///
  /// In en, this message translates to:
  /// **'Average per transaction'**
  String get chatQuestionAverageSaleToday;

  /// No description provided for @chatQuestionDiscountToday.
  ///
  /// In en, this message translates to:
  /// **'Discounts today'**
  String get chatQuestionDiscountToday;

  /// No description provided for @chatQuestionGrossProfitToday.
  ///
  /// In en, this message translates to:
  /// **'Gross profit today'**
  String get chatQuestionGrossProfitToday;

  /// No description provided for @chatQuestionExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Expenses this month'**
  String get chatQuestionExpensesThisMonth;

  /// No description provided for @chatQuestionWasteThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Waste this month'**
  String get chatQuestionWasteThisMonth;

  /// No description provided for @chatQuestionExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get chatQuestionExpiringSoon;

  /// No description provided for @chatAnswerSalesLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Sales in the last 7 days are {revenue} from {transactions} transactions ({items} items sold).'**
  String chatAnswerSalesLast7Days(String revenue, int transactions, int items);

  /// No description provided for @chatAnswerSalesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales this month are {revenue} from {transactions} transactions ({items} items sold).'**
  String chatAnswerSalesThisMonth(String revenue, int transactions, int items);

  /// No description provided for @chatAnswerTopProductsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Best sellers this month:\n{lines}'**
  String chatAnswerTopProductsThisMonth(String lines);

  /// No description provided for @chatAnswerAverageSaleToday.
  ///
  /// In en, this message translates to:
  /// **'Average sale per transaction today is {average} from {transactions} transactions.'**
  String chatAnswerAverageSaleToday(String average, int transactions);

  /// No description provided for @chatAnswerNoDiscountToday.
  ///
  /// In en, this message translates to:
  /// **'No discounts today.'**
  String get chatAnswerNoDiscountToday;

  /// No description provided for @chatAnswerDiscountToday.
  ///
  /// In en, this message translates to:
  /// **'Total discounts today are {total} from {count} transactions.'**
  String chatAnswerDiscountToday(String total, int count);

  /// No description provided for @chatAnswerGrossProfitToday.
  ///
  /// In en, this message translates to:
  /// **'Gross profit today is {gross}. Sales {revenue} − cost {cogs} − waste {waste}.'**
  String chatAnswerGrossProfitToday(
    String gross,
    String revenue,
    String cogs,
    String waste,
  );

  /// No description provided for @chatAnswerExpensesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Expenses this month are {total} from {count} entries.'**
  String chatAnswerExpensesThisMonth(String total, int count);

  /// No description provided for @chatAnswerNoWasteThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No waste this month.'**
  String get chatAnswerNoWasteThisMonth;

  /// No description provided for @chatAnswerWasteThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Waste this month is {total} from {count} entries.'**
  String chatAnswerWasteThisMonth(String total, int count);

  /// No description provided for @chatAnswerNoExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'No ingredients are near expiry.'**
  String get chatAnswerNoExpiringSoon;

  /// No description provided for @chatAnswerExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Ingredients near or past expiry:\n{lines}'**
  String chatAnswerExpiringSoon(String lines);

  /// No description provided for @chatAnswerExpiringLine.
  ///
  /// In en, this message translates to:
  /// **'{index}. {name} — {date}'**
  String chatAnswerExpiringLine(int index, String name, String date);

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available. You are using {current}.'**
  String updateAvailableMessage(String version, String current);

  /// No description provided for @updateNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'What is new'**
  String get updateNotesTitle;

  /// No description provided for @updateInstallNow.
  ///
  /// In en, this message translates to:
  /// **'Download & Install'**
  String get updateInstallNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update… {percent}%'**
  String updateDownloading(int percent);

  /// No description provided for @updateVerifying.
  ///
  /// In en, this message translates to:
  /// **'Checking the downloaded file…'**
  String get updateVerifying;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing the update. The app will close and open again by itself.'**
  String get updateInstalling;

  /// No description provided for @updateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the update: {error}'**
  String updateDownloadFailed(String error);

  /// No description provided for @updateInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the installer: {error}'**
  String updateInstallFailed(String error);

  /// No description provided for @updateClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get updateClose;

  /// No description provided for @updateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get updateRetry;

  /// No description provided for @updateCheckUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are using the latest version.'**
  String get updateCheckUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check for updates. Check the internet connection.'**
  String get updateCheckFailed;

  /// No description provided for @updateCheckTooltip.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updateCheckTooltip;

  /// No description provided for @readOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get readOnlyBadge;

  /// No description provided for @readOnlyReportNote.
  ///
  /// In en, this message translates to:
  /// **'This page is view-only.'**
  String get readOnlyReportNote;

  /// No description provided for @productSalesReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranked by units actually sold in the last 30 days.'**
  String get productSalesReportSubtitle;

  /// No description provided for @topInventoryReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ranked by highest ingredient stock.'**
  String get topInventoryReportSubtitle;

  /// No description provided for @soldColumn.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get soldColumn;

  /// No description provided for @estimatedValueColumn.
  ///
  /// In en, this message translates to:
  /// **'Estimated Value'**
  String get estimatedValueColumn;

  /// No description provided for @totalUnitsSoldLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Units Sold'**
  String get totalUnitsSoldLabel;

  /// No description provided for @totalEstimatedValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Estimated Value'**
  String get totalEstimatedValueLabel;

  /// No description provided for @topSellingProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Best-Selling Product'**
  String get topSellingProductLabel;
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
