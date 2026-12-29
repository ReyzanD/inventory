import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import 'logging_service.dart';
import 'owner_pin_service.dart';

/// Service untuk mengelola pengaturan aplikasi menggunakan SharedPreferences
class SettingsService {
  static const String _keyLanguageCode = 'languageCode';
  static const String _keyCountryCode = 'countryCode';
  static const String _keyThemeMode = 'themeMode';
  static const String _keyPrimaryColorValue = 'primaryColorValue';
  static const String _keyEnableLowStockNotifications =
      'enableLowStockNotifications';
  static const String _keyEnableExpiryNotifications =
      'enableExpiryNotifications';
  static const String _keyEnableTransactionNotifications =
      'enableTransactionNotifications';
  static const String _keyDefaultLowStockThreshold = 'defaultLowStockThreshold';
  static const String _keyDefaultLowStockItemsThreshold =
      'defaultLowStockItemsThreshold';
  static const String _keyDateFormat = 'dateFormat';
  static const String _keyCurrencySymbol = 'currencySymbol';
  static const String _keyCurrencyLocale = 'currencyLocale';
  static const String _keyEnableAutoBackup = 'enableAutoBackup';
  static const String _keyAutoBackupIntervalDays = 'autoBackupIntervalDays';
  static const String _keyEnableSoundEffects = 'enableSoundEffects';
  static const String _keyEnableHapticFeedback = 'enableHapticFeedback';
  static const String _keyStoreRole = 'storeRole';
  static const String _keyStoreName = 'storeName';
  static const String _keyCashierName = 'cashierName';
  static const String _keyOwnerPin = 'ownerPin';
  static const String _keyOwnerPinRecoveryHash = 'ownerPinRecoveryHash';
  static const String _keyShiftStartedAt = 'shiftStartedAtMillis';
  static const String _keyShiftOpeningCash = 'shiftOpeningCash';
  static const String _keyProfitTarget = 'profitTarget';
  static const String _keyProfitTargetPeriod = 'profitTargetPeriod';
  static const String _keySetupCompleted = 'setupCompleted';
  static const String _keyAllowCashierWaste = 'allowCashierWaste';
  static const String _keyIncludeProfitInCashierSummary =
      'includeProfitInCashierSummary';
  static const String _keyQrisImagePath = 'qrisImagePath';
  static const String _keyLastDataSyncMillis = 'lastDataSyncMillis';
  static const String _keyDataSyncWarningHours = 'dataSyncWarningHours';
  static const String _keyReceiptHeader = 'receiptHeader';
  static const String _keyReceiptFooter = 'receiptFooter';
  static const String _keyStoreAddress = 'storeAddress';
  static const String _keyStorePhone = 'storePhone';
  static const String _keyReceiptLogoPath = 'receiptLogoPath';
  static const String _keyShowQrisOnReceipt = 'showQrisOnReceipt';
  static const String _keyPrinterAddress = 'printerAddress';
  static const String _keyPrinterName = 'printerName';
  static const String _keyPaperWidthMm = 'paperWidthMm';
  static const String _keyDiscountPresets = 'discountPresets';
  static const String _keyFavoriteProductIds = 'favoriteProductIds';

  /// Memuat settings dari SharedPreferences
  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settings = AppSettings(
        languageCode: prefs.getString(_keyLanguageCode) ?? 'id',
        countryCode: prefs.getString(_keyCountryCode) ?? 'ID',
        themeMode: prefs.getString(_keyThemeMode) ?? 'system',
        primaryColorValue: prefs.getInt(_keyPrimaryColorValue) ?? 0xFF10B981,
        enableLowStockNotifications:
            prefs.getBool(_keyEnableLowStockNotifications) ?? true,
        enableExpiryNotifications:
            prefs.getBool(_keyEnableExpiryNotifications) ?? true,
        enableTransactionNotifications:
            prefs.getBool(_keyEnableTransactionNotifications) ?? true,
        defaultLowStockThreshold:
            prefs.getDouble(_keyDefaultLowStockThreshold) ?? 5.0,
        defaultLowStockItemsThreshold:
            prefs.getInt(_keyDefaultLowStockItemsThreshold) ?? 10,
        dateFormat: prefs.getString(_keyDateFormat) ?? 'MMM dd, yyyy',
        currencySymbol: prefs.getString(_keyCurrencySymbol) ?? 'Rp ',
        currencyLocale: prefs.getString(_keyCurrencyLocale) ?? 'id_ID',
        enableAutoBackup: prefs.getBool(_keyEnableAutoBackup) ?? false,
        autoBackupIntervalDays: prefs.getInt(_keyAutoBackupIntervalDays) ?? 7,
        enableSoundEffects: prefs.getBool(_keyEnableSoundEffects) ?? true,
        enableHapticFeedback: prefs.getBool(_keyEnableHapticFeedback) ?? true,
        storeRole: prefs.getString(_keyStoreRole) ?? 'owner',
        storeName: prefs.getString(_keyStoreName) ?? '',
        cashierName: prefs.getString(_keyCashierName) ?? '',
        ownerPin: prefs.getString(_keyOwnerPin) ?? '',
        ownerPinRecoveryHash: prefs.getString(_keyOwnerPinRecoveryHash) ?? '',
        shiftStartedAtMillis: prefs.getInt(_keyShiftStartedAt) ?? 0,
        shiftOpeningCash: prefs.getDouble(_keyShiftOpeningCash) ?? 0,
        profitTarget: prefs.getDouble(_keyProfitTarget) ?? 0,
        profitTargetPeriod:
            prefs.getString(_keyProfitTargetPeriod) ?? 'monthly',
        setupCompleted: prefs.getBool(_keySetupCompleted) ?? false,
        allowCashierWaste: prefs.getBool(_keyAllowCashierWaste) ?? false,
        includeProfitInCashierSummary:
            prefs.getBool(_keyIncludeProfitInCashierSummary) ?? false,
        qrisImagePath: prefs.getString(_keyQrisImagePath) ?? '',
        lastDataSyncMillis: prefs.getInt(_keyLastDataSyncMillis) ?? 0,
        dataSyncWarningHours: prefs.getInt(_keyDataSyncWarningHours) ?? 24,
        receiptHeader: prefs.getString(_keyReceiptHeader) ?? '',
        receiptFooter: prefs.getString(_keyReceiptFooter) ?? '',
        storeAddress: prefs.getString(_keyStoreAddress) ?? '',
        storePhone: prefs.getString(_keyStorePhone) ?? '',
        receiptLogoPath: prefs.getString(_keyReceiptLogoPath) ?? '',
        showQrisOnReceipt: prefs.getBool(_keyShowQrisOnReceipt) ?? false,
        printerAddress: prefs.getString(_keyPrinterAddress) ?? '',
        printerName: prefs.getString(_keyPrinterName) ?? '',
        paperWidthMm: prefs.getInt(_keyPaperWidthMm) ?? 58,
        discountPresets: prefs.getString(_keyDiscountPresets) ?? '',
        favoriteProductIds: prefs.getString(_keyFavoriteProductIds) ?? '',
      );

      if (settings.ownerPin.isNotEmpty &&
          !OwnerPinService.isHashed(settings.ownerPin)) {
        final migrated = settings.copyWith(
          ownerPin: OwnerPinService.hashPin(settings.ownerPin),
        );
        final saved = await saveSettings(migrated);
        if (!saved) {
          LoggingService.warning('Could not persist hashed owner PIN');
        }
        LoggingService.info('Owner PIN migrated to hashed storage');
        return migrated;
      }

      LoggingService.info('Settings loaded successfully');
      return settings;
    } catch (e) {
      LoggingService.severe('Error loading settings: $e');
      // Return default settings jika terjadi error
      return AppSettings();
    }
  }

  /// Menyimpan settings ke SharedPreferences
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final map = settings.toMap();

      await prefs.setString(_keyLanguageCode, map['languageCode'] as String);
      await prefs.setString(_keyCountryCode, map['countryCode'] as String);
      await prefs.setString(_keyThemeMode, map['themeMode'] as String);
      await prefs.setInt(
        _keyPrimaryColorValue,
        map['primaryColorValue'] as int,
      );
      await prefs.setBool(
        _keyEnableLowStockNotifications,
        map['enableLowStockNotifications'] as bool,
      );
      await prefs.setBool(
        _keyEnableExpiryNotifications,
        map['enableExpiryNotifications'] as bool,
      );
      await prefs.setBool(
        _keyEnableTransactionNotifications,
        map['enableTransactionNotifications'] as bool,
      );
      await prefs.setDouble(
        _keyDefaultLowStockThreshold,
        map['defaultLowStockThreshold'] as double,
      );
      await prefs.setInt(
        _keyDefaultLowStockItemsThreshold,
        map['defaultLowStockItemsThreshold'] as int,
      );
      await prefs.setString(_keyDateFormat, map['dateFormat'] as String);
      await prefs.setString(
        _keyCurrencySymbol,
        map['currencySymbol'] as String,
      );
      await prefs.setString(
        _keyCurrencyLocale,
        map['currencyLocale'] as String,
      );
      await prefs.setBool(
        _keyEnableAutoBackup,
        map['enableAutoBackup'] as bool,
      );
      await prefs.setInt(
        _keyAutoBackupIntervalDays,
        map['autoBackupIntervalDays'] as int,
      );
      await prefs.setBool(
        _keyEnableSoundEffects,
        map['enableSoundEffects'] as bool,
      );
      await prefs.setBool(
        _keyEnableHapticFeedback,
        map['enableHapticFeedback'] as bool,
      );
      await prefs.setString(_keyStoreRole, map['storeRole'] as String);
      await prefs.setString(_keyStoreName, map['storeName'] as String);
      await prefs.setString(_keyCashierName, map['cashierName'] as String);
      await prefs.setString(_keyOwnerPin, map['ownerPin'] as String);
      await prefs.setString(
        _keyOwnerPinRecoveryHash,
        map['ownerPinRecoveryHash'] as String,
      );
      await prefs.setBool(_keySetupCompleted, map['setupCompleted'] as bool);
      await prefs.setInt(
        _keyShiftStartedAt,
        map['shiftStartedAtMillis'] as int,
      );
      await prefs.setDouble(
        _keyShiftOpeningCash,
        (map['shiftOpeningCash'] as num).toDouble(),
      );
      await prefs.setDouble(
        _keyProfitTarget,
        (map['profitTarget'] as num).toDouble(),
      );
      await prefs.setString(
        _keyProfitTargetPeriod,
        map['profitTargetPeriod'] as String,
      );
      await prefs.setBool(
        _keyAllowCashierWaste,
        map['allowCashierWaste'] as bool,
      );
      await prefs.setBool(
        _keyIncludeProfitInCashierSummary,
        map['includeProfitInCashierSummary'] as bool,
      );
      await prefs.setString(_keyQrisImagePath, map['qrisImagePath'] as String);
      await prefs.setInt(
        _keyLastDataSyncMillis,
        map['lastDataSyncMillis'] as int,
      );
      await prefs.setInt(
        _keyDataSyncWarningHours,
        map['dataSyncWarningHours'] as int,
      );
      await prefs.setString(_keyReceiptHeader, map['receiptHeader'] as String);
      await prefs.setString(_keyReceiptFooter, map['receiptFooter'] as String);
      await prefs.setString(
        _keyStoreAddress,
        (map['storeAddress'] as String?) ?? '',
      );
      await prefs.setString(
        _keyStorePhone,
        (map['storePhone'] as String?) ?? '',
      );
      await prefs.setString(
        _keyReceiptLogoPath,
        map['receiptLogoPath'] as String,
      );
      await prefs.setBool(
        _keyShowQrisOnReceipt,
        map['showQrisOnReceipt'] as bool,
      );
      await prefs.setString(
        _keyPrinterAddress,
        map['printerAddress'] as String,
      );
      await prefs.setString(_keyPrinterName, map['printerName'] as String);
      await prefs.setInt(_keyPaperWidthMm, map['paperWidthMm'] as int);
      await prefs.setString(
        _keyDiscountPresets,
        map['discountPresets'] as String,
      );
      await prefs.setString(
        _keyFavoriteProductIds,
        map['favoriteProductIds'] as String,
      );

      LoggingService.info('Settings saved successfully');
      return true;
    } catch (e) {
      LoggingService.severe('Error saving settings: $e');
      return false;
    }
  }

  /// Menyimpan satu nilai setting
  Future<bool> saveSetting(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      } else if (value is bool) {
        await prefs.setBool(key, value);
      } else {
        LoggingService.warning('Unsupported value type for key: $key');
        return false;
      }
      return true;
    } catch (e) {
      LoggingService.severe('Error saving setting $key: $e');
      return false;
    }
  }

  /// Menghapus semua settings (reset ke default)
  Future<bool> resetSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      LoggingService.info('Settings reset successfully');
      return true;
    } catch (e) {
      LoggingService.severe('Error resetting settings: $e');
      return false;
    }
  }
}
