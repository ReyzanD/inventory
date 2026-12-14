import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import 'logging_service.dart';

/// Satu file laporan shift yang sudah disimpan di perangkat kasir.
class PendingShiftFile {
  final String path;
  final DateTime createdAt;
  final bool sent;

  const PendingShiftFile({
    required this.path,
    required this.createdAt,
    this.sent = false,
  });

  String get fileName => path.split(Platform.pathSeparator).last;

  Map<String, dynamic> toMap() => {
    'path': path,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'sent': sent,
  };

  factory PendingShiftFile.fromMap(Map<String, dynamic> map) => PendingShiftFile(
    path: map['path']?.toString() ?? '',
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      (map['createdAt'] as num?)?.toInt() ?? 0,
    ),
    sent: map['sent'] == true,
  );

  PendingShiftFile copyWith({bool? sent}) => PendingShiftFile(
    path: path,
    createdAt: createdAt,
    sent: sent ?? this.sent,
  );
}

/// Mencatat file shift yang sudah disimpan tetapi belum dikirim ke pemilik,
/// supaya kasir bisa mengirim ulang setelah aplikasi ditutup.
class PendingShiftFilesService {
  static const String _key = 'pendingShiftFiles';
  static const int _maxEntries = 30;

  Future<List<PendingShiftFile>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((map) => PendingShiftFile.fromMap(Map<String, dynamic>.from(map)))
          .where((file) => file.path.isNotEmpty)
          .toList();
    } catch (e) {
      LoggingService.warning('Gagal membaca daftar file shift: $e');
      return const [];
    }
  }

  /// File yang belum terkirim dan masih ada di disk.
  Future<List<PendingShiftFile>> loadUnsent() async {
    final files = await load();
    return files
        .where((file) => !file.sent && File(file.path).existsSync())
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> register(File file) async {
    try {
      final files = await load();
      final path = file.absolute.path;
      final without = files.where((entry) => entry.path != path).toList();
      without.insert(
        0,
        PendingShiftFile(path: path, createdAt: DateTime.now()),
      );
      await _save(without.take(_maxEntries).toList());
    } catch (e) {
      LoggingService.warning('Gagal mencatat file shift: $e');
    }
  }

  Future<void> markSent(String path) async {
    try {
      final files = await load();
      final updated = files
          .map(
            (entry) =>
                entry.path == path ? entry.copyWith(sent: true) : entry,
          )
          .toList();
      await _save(updated);
    } catch (e) {
      LoggingService.warning('Gagal menandai file shift terkirim: $e');
    }
  }

  Future<void> _save(List<PendingShiftFile> files) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(files.map((file) => file.toMap()).toList()),
    );
  }
}
