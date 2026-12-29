import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan terakhir di POS (kategori dan tarif pajak), supaya kasir tidak
/// perlu mengisi ulang setiap kali membuka POS.
class PosPreferencesService {
  static const String _categoryKey = 'pos_last_category';
  static const String _taxRateKey = 'pos_last_tax_rate';

  Future<String?> lastCategory() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_categoryKey);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> saveLastCategory(String? category) async {
    final prefs = await SharedPreferences.getInstance();
    if (category == null || category.isEmpty) {
      await prefs.remove(_categoryKey);
    } else {
      await prefs.setString(_categoryKey, category);
    }
  }

  Future<double> lastTaxRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_taxRateKey) ?? 0.0;
  }

  Future<void> saveLastTaxRate(double rate) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_taxRateKey, rate);
  }
}
