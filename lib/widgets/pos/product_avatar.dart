import 'dart:io';

import 'package:flutter/material.dart';
import '../../services/product_photo_service.dart';
import '../../themes/app_colors.dart';

/// Warna latar avatar produk. Semua cukup gelap sehingga teks terbaca.
const List<Color> _avatarPalette = [
  Color(0xFF0B6E46),
  Color(0xFF1D5FBF),
  Color(0xFF8A5200),
  Color(0xFF6D28D9),
  Color(0xFFB3261E),
  Color(0xFF0F766E),
  Color(0xFF9D174D),
  Color(0xFF3F6212),
];

/// Huruf pertama nama produk untuk tile inisial.
String productInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return trimmed[0].toUpperCase();
}

/// Warna tile yang stabil untuk satu produk (berdasarkan id/nama).
Color productAvatarColor(String seed) {
  final key = seed.trim().isEmpty ? '?' : seed.trim();
  var hash = 0;
  for (final unit in key.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return _avatarPalette[hash % _avatarPalette.length];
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
          errorBuilder: (_, _, _) => _buildInitialTile(),
        ),
      );
    }
    return _buildInitialTile();
  }

  Widget _buildInitialTile() {
    final background = productAvatarColor(seed);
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
          fontWeight: FontWeight.w800,
          height: 1,
          color: readableOn(background),
        ),
      ),
    );
  }
}
