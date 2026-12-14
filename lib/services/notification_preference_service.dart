import 'package:shared_preferences/shared_preferences.dart';

import 'logging_service.dart';

/// Batas waktu baca/tulis preferensi. Di lingkungan uji, plugin preferensi
/// tidak ada dan panggilan bisa menggantung; tanpa batas ini pemuatan
/// inventori ikut menggantung.
const Duration _prefsTimeout = Duration(milliseconds: 500);

/// Menyimpan status notifikasi yang sudah dibaca atau di-dismiss.
///
/// Notifikasi stok/kadaluarsa dihitung ulang dari kondisi inventori, jadi
/// status tidak disimpan di tabel database. Yang disimpan hanya ID notifikasi
/// (ID stabil per item + jenis peringatan) di SharedPreferences.
class NotificationPreferenceService {
  static const String _keyReadIds = 'notificationReadIds';
  static const String _keyDismissedIds = 'notificationDismissedIds';

  Future<Set<String>> loadReadIds() => _loadIds(_keyReadIds);

  Future<Set<String>> loadDismissedIds() => _loadIds(_keyDismissedIds);

  Future<void> saveReadIds(Set<String> ids) => _saveIds(_keyReadIds, ids);

  Future<void> saveDismissedIds(Set<String> ids) =>
      _saveIds(_keyDismissedIds, ids);

  /// Menghapus semua riwayat baca/dismiss (dipakai saat reset pengaturan).
  Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        _prefsTimeout,
      );
      await prefs.remove(_keyReadIds).timeout(_prefsTimeout);
      await prefs.remove(_keyDismissedIds).timeout(_prefsTimeout);
    } catch (e) {
      LoggingService.warning('Gagal menghapus status notifikasi: $e');
    }
  }

  Future<Set<String>> _loadIds(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        _prefsTimeout,
      );
      return (prefs.getStringList(key) ?? const <String>[]).toSet();
    } catch (e) {
      LoggingService.warning('Gagal memuat status notifikasi: $e');
      return <String>{};
    }
  }

  Future<void> _saveIds(String key, Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        _prefsTimeout,
      );
      await prefs.setStringList(key, ids.toList()).timeout(_prefsTimeout);
    } catch (e) {
      LoggingService.warning('Gagal menyimpan status notifikasi: $e');
    }
  }
}
