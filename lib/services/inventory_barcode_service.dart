import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Barcode untuk item inventori (bahan yang dijual eceran).
///
/// Disimpan di preferensi perangkat sebagai peta `itemId → barcode`, supaya
/// tidak perlu mengubah skema tabel inventori. Barcode produk tetap disimpan
/// di kolom `barcode` tabel produk seperti sebelumnya.
class InventoryBarcodeService {
  static const String _key = 'inventory_item_barcodes';

  Future<Map<String, String>> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    } catch (_) {
      // Data rusak: abaikan supaya aplikasi tetap berjalan.
    }
    return {};
  }

  Future<void> _save(Map<String, String> map) async {
    final prefs = await SharedPreferences.getInstance();
    if (map.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, jsonEncode(map));
    }
  }

  /// Barcode item, atau null bila belum diatur.
  Future<String?> barcodeFor(String itemId) async {
    final map = await _load();
    final barcode = map[itemId];
    return (barcode == null || barcode.isEmpty) ? null : barcode;
  }

  /// Simpan barcode untuk item. Kirim null atau string kosong untuk menghapus.
  Future<void> setBarcode(String itemId, String? barcode) async {
    final map = await _load();
    final trimmed = barcode?.trim() ?? '';
    if (trimmed.isEmpty) {
      map.remove(itemId);
    } else {
      // Satu barcode hanya untuk satu item inventori.
      map.removeWhere((id, code) => code == trimmed && id != itemId);
      map[itemId] = trimmed;
    }
    await _save(map);
  }

  /// ID item inventori yang memakai barcode ini, atau null bila tidak ada.
  Future<String?> itemIdForBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;
    final map = await _load();
    for (final entry in map.entries) {
      if (entry.value == code) return entry.key;
    }
    return null;
  }
}
