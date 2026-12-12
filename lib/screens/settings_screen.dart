import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../utils/app_icons.dart';
import '../widgets/settings/general_settings_section.dart';
import '../widgets/settings/role_settings_section.dart';
import '../widgets/settings/target_settings_section.dart';
import '../widgets/settings/appearance_settings_section.dart';
import '../widgets/settings/notification_settings_section.dart';
import '../widgets/settings/inventory_settings_section.dart';
import '../widgets/settings/other_settings_section.dart';
import '../utils/error_handler.dart';
import '../widgets/shell/shell_models.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  /// Saat true, halaman langsung bergulir ke bagian Target Keuntungan.
  final bool focusProfitTarget;

  const SettingsScreen({super.key, this.focusProfitTarget = false});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late AppSettings _tempSettings;
  bool _hasChanges = false;
  final GlobalKey _profitTargetSectionKey = GlobalKey();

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

  void _updateTempSettings(AppSettings newSettings) {
    setState(() {
      _tempSettings = newSettings;
      _hasChanges = true;
    });
  }

  Future<void> _saveSettings() async {
    final oldLanguage = ref.read(settingsProvider).languageCode;
    final success = await ref
        .read(settingsProvider.notifier)
        .saveAllSettings(_tempSettings);
    if (success && mounted) {
      setState(() {
        _hasChanges = false;
      });

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(
          context,
          AppLocalizations.of(context)!.savedSuccessfully,
        );

        // If language changed, show message
        final newLanguage = ref.read(settingsProvider).languageCode;
        if (oldLanguage != newLanguage && mounted) {
          // Language will update automatically via ref.watch()
          // Just show a message
          Future.delayed(Duration(milliseconds: 500), () {
            if (mounted) {
              ErrorHandler.showInfoToast(
                context,
                'Language changed. The app will update automatically.',
              );
            }
          });
        }
      }
    } else if (mounted) {
      ErrorHandler.showErrorSnackBar(
        context,
        'Error saving settings',
        customMessage: 'Error saving settings',
      );
    }
  }

  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.reset),
        content: Text(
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
        setState(() {
          _hasChanges = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.resetSuccessfully),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  /// Konfirmasi saat pengguna meninggalkan halaman dengan perubahan yang
  /// belum disimpan, supaya toggle tidak hilang tanpa sengaja.
  Future<bool> _confirmLeaveWithUnsavedChanges() async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Perubahan belum disimpan'),
        content: const Text(
          'Simpan perubahan pengaturan sebelum meninggalkan halaman ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: const Text('Buang'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (action == 'save') {
      await _saveSettings();
      return !_hasChanges;
    }
    return action == 'discard';
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final localizations = AppLocalizations.of(context);

    // Initialize temp settings jika belum
    if (!_hasChanges) {
      _tempSettings = settings;
    }

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final canLeave = await _confirmLeaveWithUnsavedChanges();
        if (!mounted || !canLeave) return;
        Navigator.of(this.context).pop();
      },
      child: _buildScaffold(context, localizations!),
    );
  }

  Widget _buildScaffold(BuildContext context, AppLocalizations localizations) {
    return Scaffold(
      appBar: PageHeader(
        title: localizations.settings,
        subtitle: 'Toko, peran perangkat, tampilan, dan cadangan data.',
        actions: [
          if (_hasChanges)
            FilledButton.icon(
              onPressed: _saveSettings,
              icon: Icon(AppIcons.save, size: 18),
              label: Text(localizations.save),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          // Store role Section
          _buildSectionHeader('Toko & Peran'),
          RoleSettingsSection(
            settings: _tempSettings,
            onSettingsChanged: _updateTempSettings,
          ),

          SizedBox(height: 16),

          // Profit target Section
          KeyedSubtree(
            key: _profitTargetSectionKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader('Target Keuntungan'),
                TargetSettingsSection(
                  settings: _tempSettings,
                  onSettingsChanged: _updateTempSettings,
                ),
              ],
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

          // Other Settings Section
          _buildSectionHeader(localizations.other),
          OtherSettingsSection(
            settings: _tempSettings,
            onSettingsChanged: _updateTempSettings,
          ),

          SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _hasChanges ? _saveSettings : null,
                  child: Text(localizations.save),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: _resetSettings,
                  child: Text(localizations.resetToDefault),
                ),
              ),
            ],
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
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
