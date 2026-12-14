import '../utils/type_converter.dart';

/// Satu perubahan stok dari perangkat pemilik yang harus diterapkan kasir.
///
/// Setiap peristiwa punya [id] unik. Kasir menandai [appliedAt] setelah
/// menerapkannya sekali, sehingga impor file yang sama tidak menambah stok dua
/// kali (idempoten).
class StockAdjustment {
  final String id;
  final String inventoryItemId;
  final double quantityDelta;
  final String reason;
  final DateTime createdAt;
  final DateTime? appliedAt;

  const StockAdjustment({
    required this.id,
    required this.inventoryItemId,
    required this.quantityDelta,
    required this.reason,
    required this.createdAt,
    this.appliedAt,
  });

  bool get isApplied => appliedAt != null;

  StockAdjustment withAppliedAt(DateTime? value) {
    return StockAdjustment(
      id: id,
      inventoryItemId: inventoryItemId,
      quantityDelta: quantityDelta,
      reason: reason,
      createdAt: createdAt,
      appliedAt: value,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'inventoryItemId': inventoryItemId,
      'quantityDelta': quantityDelta,
      'reason': reason,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'appliedAt': appliedAt?.millisecondsSinceEpoch,
    };
  }

  /// Bentuk ringkas untuk file data toko.
  Map<String, dynamic> toHandoffMap() {
    return {
      'id': id,
      'inventoryItemId': inventoryItemId,
      'quantityDelta': quantityDelta,
      'reason': reason,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory StockAdjustment.fromMap(Map<String, dynamic> map) {
    return StockAdjustment(
      id: TypeConverter.toStringValue(map['id']),
      inventoryItemId: TypeConverter.toStringValue(map['inventoryItemId']),
      quantityDelta: TypeConverter.toDouble(map['quantityDelta']),
      reason: TypeConverter.toStringValue(map['reason']),
      createdAt: TypeConverter.toDateTime(map['createdAt']),
      appliedAt: map['appliedAt'] == null
          ? null
          : TypeConverter.toDateTime(map['appliedAt']),
    );
  }
}
