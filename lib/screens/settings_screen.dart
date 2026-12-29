import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../widgets/settings/general_settings_section.dart';
import '../widgets/settings/role_settings_section.dart';
import '../widgets/settings/target_settings_section.dart';
import '../widgets/settings/appearance_settings_section.dart';
import '../widgets/settings/notification_settings_section.dart';
import '../widgets/settings/inventory_settings_section.dart';
import '../widgets/settings/other_settings_section.dart';
import '../widgets/settings/receipt_settings_section.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';
import '../themes/app_colors.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  /// Saat true, halaman langsung bergulir ke bagian Target Keuntungan.
  final bool focusProfitTarget;

  const SettingsScreen({super.key, this.focusProfitTarget = false});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late AppSettings _tempSettings;
  final GlobalKey _profitTargetSectionKey = GlobalKey();

  /// Pengetikan nama toko disimpan setelah jeda singkat, bukan tiap huruf.
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    // Initialize temp settings dengan current settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tempSettings = ref.read(settingsProvider);
      setState(() {});
      if (widget.focusProfitTarget) _scrollToProfitTarget();
    });
  }

  void _scrollToProfitTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sectionContext = _profitTargetSectionKey.currentContext;
      if (sectionContext == null) return;
      Scrollable.ensureVisible(
        sectionContext,
        alignment: 0.05,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    super.dispose();
  }

  /// Pengaturan sederhana langsung disimpan otomatis. Perubahan peran dan PIN
  /// tetap memakai konfirmasi di bagiannya masing-masing.
  void _updateTempSettings(AppSettings newSettings) {
    setState(() => _tempSettings = newSettings);
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      _persistSettings(newSettings);
    });
  }

  Future<void> _persistSettings(AppSettings settings) async {
    final success = await ref
        .read(settingsProvider.notifier)
        .saveAllSettings(settings);
    if (!success && mounted) {
      final message =
          AppLocalizations.of(context)?.settingsSaveFailed ??
          'Error saving settings';
      ErrorHandler.showErrorSnackBar(context, message, customMessage: message);
    }
  }

  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.reset),
        content: Text(
          AppLocalizations.of(context)?.resetSettingsConfirmBody ??
              'Are you sure you want to reset all settings to default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context)!.reset),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await ref.read(settingsProvider.notifier).resetSettings();
      if (success && mounted) {
        _tempSettings = ref.read(settingsProvider);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.resetSuccessfully),
            backgroundColor: context.appColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final localizations = AppLocalizations.of(context);

    // Ikuti nilai terbaru dari provider selama tidak sedang diedit.
    if (_saveDebounce == null || !_saveDebounce!.isActive) {
      _tempSettings = settings;
    }

    return _buildScaffold(context, localizations!);
  }

  Widget _buildScaffold(BuildContext context, AppLocalizations localizations) {
    return Scaffold(
      appBar: PageHeader(
        title: localizations.settings,
        subtitle: localizations.settingsSubtitle,
        actions: [],
      ),
      body: ListView(
        // Padding atas memberi ruang agar kartu pertama tidak terpotong
        // tepat di bawah header Pengaturan saat halaman dibuka atau digulir.
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        children: [
          // Batasi lebar kolom formulir agar tetap mudah dipindai di layar
          // desktop lebar, lalu pusatkan di tengah halaman.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                key: const Key('settings-content'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Store role Section
                  _buildSectionHeader(localizations.settingsStoreRoleSection),
                  RoleSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Profit target Section. Judul sudah tampil di dalam kartu
                  // TargetSettingsSection, jadi tidak diulang di luar kartu.
                  KeyedSubtree(
                    key: _profitTargetSectionKey,
                    child: TargetSettingsSection(
                      settings: _tempSettings,
                      onSettingsChanged: _updateTempSettings,
                    ),
                  ),

                  SizedBox(height: 16),

                  // Language Section
                  _buildSectionHeader(localizations.language),
                  GeneralSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Theme & Display Section
                  _buildSectionHeader(localizations.theme),
                  AppearanceSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Notifications Section
                  _buildSectionHeader(localizations.notifications),
                  NotificationSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Inventory Settings Section
                  _buildSectionHeader(localizations.inventory),
                  InventorySettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Receipt, QRIS and discount presets
                  ReceiptSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 16),

                  // Other Settings Section
                  _buildSectionHeader(localizations.other),
                  OtherSettingsSection(
                    settings: _tempSettings,
                    onSettingsChanged: _updateTempSettings,
                  ),

                  SizedBox(height: 24),

                  // Action Buttons. Pengaturan lain tersimpan otomatis.
                  OutlinedButton(
                    onPressed: _resetSettings,
                    child: Text(localizations.resetToDefault),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
