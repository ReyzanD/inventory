import 'package:flutter/material.dart';

/// Warna semantik yang sama artinya di tema terang dan gelap.
///
/// Semua pasangan teks/latar di sini memenuhi kontras WCAG AA (minimal 4,5:1
/// untuk teks biasa). Pakai token ini dan jangan tulis warna langsung.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surface,
    required this.onSurface,
    required this.muted,
    required this.accent,
    required this.accentSurface,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.danger,
    required this.dangerSurface,
    required this.info,
    required this.infoSurface,
    required this.disabledSurface,
    required this.disabledForeground,
    required this.border,
    required this.inputBorder,
  });

  /// Latar kartu atau panel.
  final Color surface;

  /// Teks utama di atas [surface].
  final Color onSurface;

  /// Teks keterangan dan label kecil di atas [surface].
  final Color muted;

  /// Aksen hijau untuk teks, ikon, dan garis tombol.
  final Color accent;

  /// Latar tipis bernuansa [accent] untuk chip dan lencana.
  final Color accentSurface;

  /// Warna status dan latar tipisnya.
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color danger;
  final Color dangerSurface;
  final Color info;
  final Color infoSurface;

  /// Tombol nonaktif harus jelas beda dari tombol aktif.
  final Color disabledSurface;
  final Color disabledForeground;

  /// Garis pemisah tipis.
  final Color border;

  /// Garis luar kolom isian. Kontras minimal 3:1 terhadap latar isian
  /// (WCAG 1.4.11) agar batas kolom tetap terlihat.
  final Color inputBorder;

  static const light = AppColors(
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1A1C1B),
    muted: Color(0xFF55635E),
    accent: Color(0xFF014D2F),
    accentSurface: Color(0xFFE6F2EC),
    success: Color(0xFF1B7A43),
    successSurface: Color(0xFFE7F6EC),
    warning: Color(0xFF8A5200),
    warningSurface: Color(0xFFFFF4E0),
    danger: Color(0xFFB3261E),
    dangerSurface: Color(0xFFFDECEA),
    info: Color(0xFF1D5FBF),
    infoSurface: Color(0xFFE8F1FC),
    disabledSurface: Color(0xFFE4EAE7),
    // #55635E on #E4EAE7 ≈ 5.1:1, so disabled button text still passes AA.
    disabledForeground: Color(0xFF55635E),
    border: Color(0xFFD8E0DC),
    inputBorder: Color(0xFF7A8782),
  );

  static const dark = AppColors(
    surface: Color(0xFF162622),
    onSurface: Color(0xFFE6ECEA),
    muted: Color(0xFFA8B8B3),
    accent: Color(0xFF10B981),
    accentSurface: Color(0xFF12382C),
    success: Color(0xFF4ADE80),
    successSurface: Color(0xFF173D2C),
    warning: Color(0xFFFBBF24),
    warningSurface: Color(0xFF3B2F12),
    danger: Color(0xFFFCA5A5),
    dangerSurface: Color(0xFF3D2120),
    info: Color(0xFF93C5FD),
    infoSurface: Color(0xFF1B2E45),
    disabledSurface: Color(0xFF223331),
    disabledForeground: Color(0xFF8A9A95),
    border: Color(0xFF3D5450),
    inputBorder: Color(0xFF789893),
  );

  @override
  AppColors copyWith({
    Color? surface,
    Color? onSurface,
    Color? muted,
    Color? accent,
    Color? accentSurface,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? danger,
    Color? dangerSurface,
    Color? info,
    Color? infoSurface,
    Color? disabledSurface,
    Color? disabledForeground,
    Color? border,
    Color? inputBorder,
  }) {
    return AppColors(
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSurface: accentSurface ?? this.accentSurface,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      info: info ?? this.info,
      infoSurface: infoSurface ?? this.infoSurface,
      disabledSurface: disabledSurface ?? this.disabledSurface,
      disabledForeground: disabledForeground ?? this.disabledForeground,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSurface: Color.lerp(accentSurface, other.accentSurface, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSurface: Color.lerp(infoSurface, other.infoSurface, t)!,
      disabledSurface: Color.lerp(disabledSurface, other.disabledSurface, t)!,
      disabledForeground: Color.lerp(
        disabledForeground,
        other.disabledForeground,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
    );
  }
}

/// Pilih teks gelap atau terang agar tetap terbaca di atas [background].
Color readableOn(Color background) =>
    ThemeData.estimateBrightnessForColor(background) == Brightness.dark
    ? Colors.white
    : const Color(0xFF1A1C1B);

extension AppColorsContext on BuildContext {
  AppColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark
            ? AppColors.dark
            : AppColors.light);
  }
}
