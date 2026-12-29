import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../services/owner_pin_service.dart';
import '../themes/app_theme.dart';
import '../widgets/security/owner_pin_dialog.dart';
import 'responsive_dashboard_screen.dart';
import '../themes/app_colors.dart';

/// Wizard awal: peran perangkat, nama toko, nama kasir, dan PIN opsional.
///
/// Hanya tampil saat pengaturan masih kosong dan wizard belum pernah selesai.
class FirstRunSetupScreen extends ConsumerStatefulWidget {
  /// Dipanggil setelah pengaturan tersimpan. Default membuka dashboard.
  final VoidCallback? onFinished;

  const FirstRunSetupScreen({super.key, this.onFinished});

  @override
  ConsumerState<FirstRunSetupScreen> createState() =>
      _FirstRunSetupScreenState();
}

class _FirstRunSetupScreenState extends ConsumerState<FirstRunSetupScreen> {
  final TextEditingController _storeController = TextEditingController();
  final TextEditingController _cashierController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _pinConfirmController = TextEditingController();

  int _step = 0;
  String _role = 'owner';
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _storeController.dispose();
    _cashierController.dispose();
    _pinController.dispose();
    _pinConfirmController.dispose();
    super.dispose();
  }

  Future<void> _finish({bool skip = false}) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);

    if (!skip) {
      if (_storeController.text.trim().isEmpty) {
        setState(() {
          _step = 0;
          _error = l10n.setupStoreNameRequired;
        });
        return;
      }
      final pin = _pinController.text.trim();
      if (pin.isNotEmpty) {
        if (pin.length < 4) {
          setState(() => _error = l10n.ownerPinMinLength);
          return;
        }
        if (pin != _pinConfirmController.text.trim()) {
          setState(() => _error = l10n.ownerPinMismatch);
          return;
        }
      }
    }

    setState(() => _isSaving = true);
    final settings = ref.read(settingsProvider);
    final pin = _pinController.text.trim();
    final recoveryCode = pin.isEmpty
        ? null
        : OwnerPinService.generateRecoveryCode();

    final saved = await ref
        .read(settingsProvider.notifier)
        .saveAllSettings(
          settings.copyWith(
            setupCompleted: true,
            storeRole: skip ? settings.storeRole : _role,
            storeName: skip
                ? settings.storeName
                : _storeController.text.trim(),
            cashierName: skip
                ? settings.cashierName
                : _cashierController.text.trim(),
            ownerPin: pin.isEmpty
                ? settings.ownerPin
                : OwnerPinService.hashPin(pin),
            ownerPinRecoveryHash: recoveryCode == null
                ? settings.ownerPinRecoveryHash
                : OwnerPinService.hashPin(
                    OwnerPinService.normalizeRecoveryCode(recoveryCode),
                  ),
          ),
        );

    if (!mounted) return;
    if (!saved) {
      setState(() {
        _isSaving = false;
        _error = l10n.ownerPinSaveFailed;
      });
      return;
    }

    if (recoveryCode != null) {
      setState(() => _isSaving = false);
      await showRecoveryCodeDialog(context, recoveryCode);
      if (!mounted) return;
    }

    setState(() => _isSaving = false);
    if (widget.onFinished != null) {
      widget.onFinished!();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ResponsiveDashboardScreen()),
    );
  }

  void _next() {
    final l10n = AppLocalizations.of(context)!;
    if (_step == 0 && _storeController.text.trim().isEmpty) {
      setState(() => _error = l10n.setupStoreNameRequired);
      return;
    }
    setState(() {
      _error = null;
      _step = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final welcomeIconColor = isDark
        ? const Color(0xFF34D399)
        : InventoryTheme.primaryGreen;
    final welcomeIconBackground = isDark
        ? InventoryTheme.brandEmerald.withValues(alpha: 0.18)
        : InventoryTheme.primaryGreen.withValues(alpha: 0.12);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            key: const Key('setup-welcome-icon'),
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: welcomeIconBackground,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.coffee_outlined,
                              color: welcomeIconColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.setupWelcomeTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.setupWelcomeBody,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: _step == 0
                            ? _buildRoleStep(l10n)
                            : _buildDetailsStep(l10n),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          key: const Key('setup-error'),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          if (_step > 0)
                            TextButton(
                              onPressed: _isSaving
                                  ? null
                                  : () => setState(() {
                                      _error = null;
                                      _step = 0;
                                    }),
                              child: Text(l10n.setupBack),
                            ),
                          const Spacer(),
                          TextButton(
                            key: const Key('setup-skip'),
                            onPressed: _isSaving ? null : () => _finish(skip: true),
                            child: Text(l10n.setupSkip),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            key: const Key('setup-primary'),
                            onPressed: _isSaving
                                ? null
                                : (_step == 0 ? _next : _finish),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _step == 0
                                        ? l10n.setupNext
                                        : l10n.setupFinish,
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey('setup-role'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.setupRoleTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        _roleOption(
          value: 'owner',
          title: l10n.setupOwnerTitle,
          body: l10n.setupOwnerBody,
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 8),
        _roleOption(
          value: 'cashier',
          title: l10n.setupCashierTitle,
          body: l10n.setupCashierBody,
          icon: Icons.point_of_sale_outlined,
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('setup-store-name'),
          controller: _storeController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.setupStoreNameLabel,
            hintText: l10n.setupStoreNameHint,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.store_outlined),
          ),
        ),
      ],
    );
  }

  Widget _roleOption({
    required String value,
    required String title,
    required String body,
    required IconData icon,
  }) {
    final selected = _role == value;
    final theme = Theme.of(context);
    return InkWell(
      key: Key('setup-role-$value'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() => _role = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? context.appColors.accent
                : theme.colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? context.appColors.accentSurface
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    body,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              size: 18,
              color: selected
                  ? context.appColors.accent
                  : theme.colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsStep(AppLocalizations l10n) {
    return Column(
      key: const ValueKey('setup-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('setup-cashier-name'),
          controller: _cashierController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.setupCashierNameLabel,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.setupPinTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.setupPinBody,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('setup-pin'),
          controller: _pinController,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 8,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.setupPinLabel,
            counterText: '',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.password, size: 18),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('setup-pin-confirm'),
          controller: _pinConfirmController,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 8,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.setupPinConfirmLabel,
            counterText: '',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.password, size: 18),
          ),
        ),
      ],
    );
  }
}
