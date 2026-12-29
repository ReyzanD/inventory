import 'dart:io';

import 'package:flutter/material.dart';
import '../../services/product_photo_service.dart';
import '../../themes/app_colors.dart';

/// Palet lembut untuk tile inisial: pastel di tema terang, tone redup di tema
/// gelap. Teks memakai readableOn agar kontras tetap terjaga.
const List<Color> _avatarPaletteLight = [
  Color(0xFFD1FAE5),
  Color(0xFFDBEAFE),
  Color(0xFFFEF3C7),
  Color(0xFFEDE9FE),
  Color(0xFFFEE2E2),
  Color(0xFFCCFBF1),
  Color(0xFFFCE7F3),
  Color(0xFFECFCCB),
];

const List<Color> _avatarPaletteDark = [
  Color(0xFF1F4D3F),
  Color(0xFF1E3A5F),
  Color(0xFF4A3A1E),
  Color(0xFF3B2A5E),
  Color(0xFF55262A),
  Color(0xFF1E4744),
  Color(0xFF4A2638),
  Color(0xFF2F3A1E),
];

/// Huruf pertama nama produk untuk tile inisial.
String productInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}

/// Warna tile yang stabil untuk satu produk (berdasarkan id/nama).
Color productAvatarColor(String seed, {Brightness? brightness}) {
  final key = seed.trim().isEmpty ? '?' : seed.trim();
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  final palette = brightness == Brightness.dark
      ? _avatarPaletteDark
      : _avatarPaletteLight;
  return palette[hash % palette.length];
}

/// Avatar produk: foto bila ada, atau tile berwarna dengan huruf awal.
class ProductAvatar extends StatelessWidget {
  final String name;
  final String seed;
  final String? photoPath;
  final double size;
  final double radius;
  final double fontSize;

  const ProductAvatar({
    super.key,
    required this.name,
    required this.seed,
    this.photoPath,
    this.size = 56,
    this.radius = 12,
    this.fontSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final path = photoPath ?? '';
    if (path.isNotEmpty && ProductPhotoService.exists(path)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          File(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildInitialTile(context),
        ),
      );
    }
    return _buildInitialTile(context);
  }

  Widget _buildInitialTile(BuildContext context) {
    final background = productAvatarColor(
      seed,
      brightness: Theme.of(context).brightness,
    );
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Text(
        productInitial(name),
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1,
          color: readableOn(background),
        ),
      ),
    );
  }
}
