import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../services/backup_service.dart';
import '../themes/app_theme.dart';
import 'first_run_setup_screen.dart';
import 'responsive_dashboard_screen.dart';
import '../l10n/generated/app_localizations.dart';

/// Full-screen brand splash shown while providers load their local data.
///
/// Rendered in Flutter (not a stretched bitmap) so it stays sharp at any window
/// size on desktop and any DPI on Android. The logo is the branding asset.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// Kept short: the dashboard only needs to be ready, not shown for long.
  static const Duration minimumDisplay = Duration(milliseconds: 1600);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.86,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _timer = Timer(
      SplashScreen.minimumDisplay,
      () => unawaited(_openDashboard()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openDashboard() async {
    if (!mounted) return;

    final settings = ref.read(settingsProvider);
    // Restore backup bisa membawa pengaturan kosong; jangan paksa wizard.
    DateTime? lastRestore;
    try {
      lastRestore = await BackupService().lastRestoreAt();
    } catch (_) {
      lastRestore = null;
    }
    if (!mounted) return;

    final needsSetup =
        !settings.setupCompleted &&
        lastRestore == null &&
        settings.storeName.isEmpty &&
        settings.cashierName.isEmpty &&
        settings.ownerPin.isEmpty;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (context, animation, secondaryAnimation) => needsSetup
            ? const FirstRunSetupScreen()
            : const ResponsiveDashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              InventoryTheme.primaryGreenDark,
              InventoryTheme.primaryGreen,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _fade,
              child: ScaleTransition(
                scale: _scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LogoBadge(),
                    const SizedBox(height: 28),
                    const Text(
                      'BonInv',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)?.appTagline ??
                          'Inventori & Kasir Toko',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 15,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Color(0xCC34D399),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 136,
      height: 136,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: InventoryTheme.primaryGreen,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/branding/boninv_icon.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
