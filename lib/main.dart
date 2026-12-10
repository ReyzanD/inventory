import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;
import 'providers/inventory_provider.dart';
import 'providers/riverpod_inventory_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/pos_product_provider.dart';
import 'providers/app_info_provider.dart';
import 'providers/riverpod_pos_product_provider.dart';
import 'models/app_settings.dart';
import 'screens/splash_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'themes/app_theme.dart';
import 'services/logging_service.dart';
import 'services/backup_service.dart';
import 'services/service_locator.dart';
import 'services/connectivity_service.dart';
import 'services/settings_service.dart';
import 'l10n/generated/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize logging service
  LoggingService.init();

  // Use the FFI SQLite implementation on desktop only. On Android/iOS the
  // native sqflite implementation must stay in place, otherwise the database
  // cannot be opened.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    LoggingService.info('SQLite FFI initialized for desktop');
  }

  // Restore and automatic backup must run before any provider opens the
  // database, so a staged restore replaces the file that will be used.
  final backupService = BackupService();
  try {
    if (await backupService.applyPendingRestore()) {
      LoggingService.info('Pending restore applied before startup');
    }
  } catch (e) {
    LoggingService.severe('Pending restore failed: $e');
  }
  try {
    await backupService.runAutoBackupIfDue();
  } catch (e) {
    LoggingService.warning('Automatic backup skipped: $e');
  }

  // Initialize dependency injection
  setupDependencies();

  // Initialize connectivity service with error handling
  try {
    final connectivityService = locator<ConnectivityService>();
    await connectivityService.initialize();
    LoggingService.info('Connectivity service initialized successfully');
  } catch (e) {
    // If connectivity service fails to initialize, app can still run
    // The service will default to online mode
    LoggingService.warning('Connectivity service initialization failed: $e');
    LoggingService.info(
      'App will continue with default connectivity status (online)',
    );
  }

  // Pre-load settings to avoid accessibility bridge errors
  try {
    final settingsService = locator<SettingsService>();
    await settingsService.loadSettings();
    LoggingService.info('Settings pre-loaded successfully');
  } catch (e) {
    LoggingService.warning('Settings pre-load failed: $e');
  }

  // Read the build version once so the UI (sidebar footer) shows the real
  // version instead of a hardcoded string.
  String appVersion = '';
  try {
    appVersion = (await PackageInfo.fromPlatform()).version;
  } catch (e) {
    LoggingService.warning('Failed to read app version: $e');
  }

  runApp(
    ProviderScope(
      overrides: [appVersionProvider.overrideWithValue(appVersion)],
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  // Use GlobalKey to maintain MaterialApp state across rebuilds
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  GlobalKey? _materialAppKey;
  Locale? _previousLocale;

  @override
  void initState() {
    super.initState();
    // Initialize material app key
    _materialAppKey = GlobalKey();
    // Initialize previous locale from current settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(inventoryProvider.notifier).init();
        ref.read(posProductProvider.notifier).loadImportedProducts();
        // Initialize previous locale
        final currentSettings = ref.read(settingsProvider);
        _previousLocale = _getLocale(currentSettings);
      }
    });
  }

  ThemeMode _getThemeMode(String themeMode) {
    switch (themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  Locale _getLocale(AppSettings settings) {
    return Locale(settings.languageCode, settings.countryCode);
  }

  @override
  Widget build(BuildContext context) {
    // Watch settingsProvider directly for reactivity
    // This will automatically rebuild when settings change
    final settings = ref.watch(settingsProvider);
    final locale = _getLocale(settings);
    final themeMode = _getThemeMode(settings.themeMode);

    // Track locale changes - if locale changed, we need to rebuild MaterialApp
    final localeChanged = _previousLocale != locale;
    if (localeChanged) {
      LoggingService.info('Locale changed from $_previousLocale to $locale');
      _previousLocale = locale;
      // Create new key when locale changes to force complete rebuild
      _materialAppKey = GlobalKey();
      LoggingService.info('MaterialApp key recreated for locale change');
    }

    // Keep Provider for backward compatibility during migration
    return provider.MultiProvider(
      providers: [
        provider.ChangeNotifierProvider(
          create: (context) => locator<InventoryProvider>()..init(),
        ),
        provider.ChangeNotifierProvider(
          create: (context) => PosProductProvider()..loadImportedProducts(),
        ),
      ],
      child: MaterialApp(
        key: _materialAppKey,
        navigatorKey: _navigatorKey,
        title: 'BonInv',
        theme: InventoryTheme.theme,
        darkTheme: InventoryTheme.darkTheme,
        themeMode: themeMode,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
