import '../utils/type_converter.dart';

/// Alasan limbah yang disediakan aplikasi. Teks bebas tetap boleh diisi di
/// [WasteEvent.note].
enum WasteReason {
  spilled, // Tumpah
  expired, // Kedaluwarsa
  damaged, // Rusak
  staffMeal, // Konsumsi staf
  other; // Lainnya

  static WasteReason fromName(Object? value) {
    final name = value?.toString();
    return WasteReason.values.firstWhere(
      (reason) => reason.name == name,
      orElse: () => WasteReason.other,
    );
  }
}

/// Satu kejadian barang terbuang (tumpah, kedaluwarsa, rusak, konsumsi staf).
///
/// Harga pokok disalin saat kejadian dibuat supaya laporan limbah lama tidak
/// berubah ketika harga bahan naik. [appliedAt] dipakai perangkat pemilik untuk
/// menandai bahwa limbah dari file shift sudah diterapkan satu kali.
class WasteEvent {
  final String id;
  final String inventoryItemId;
  final String itemName;
  final double quantity;
  final String unit;
  final WasteReason reason;
  final String? note;

  /// HPP per unit saat kejadian dicatat.
  final double unitCost;
  final DateTime createdAt;
  final String recordedBy;
  final DateTime? appliedAt;

  const WasteEvent({
    required this.id,
    required this.inventoryItemId,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.reason,
    this.note,
    required this.unitCost,
    required this.createdAt,
    this.recordedBy = '',
    this.appliedAt,
  });

  double get totalCost => unitCost * quantity;

  bool get isApplied => appliedAt != null;

  WasteEvent withAppliedAt(DateTime? value) => WasteEvent(
    id: id,
    inventoryItemId: inventoryItemId,
    itemName: itemName,
    quantity: quantity,
    unit: unit,
    reason: reason,
    note: note,
    unitCost: unitCost,
    createdAt: createdAt,
    recordedBy: recordedBy,
    appliedAt: value,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'inventoryItemId': inventoryItemId,
    'itemName': itemName,
    'quantity': quantity,
    'unit': unit,
    'reason': reason.name,
    'note': note,
    'unitCost': unitCost,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'recordedBy': recordedBy,
    'appliedAt': appliedAt?.millisecondsSinceEpoch,
  };

  /// Bentuk ringkas untuk file shift.
  Map<String, dynamic> toHandoffMap() => {
    'id': id,
    'inventoryItemId': inventoryItemId,
    'itemName': itemName,
    'quantity': quantity,
    'unit': unit,
    'reason': reason.name,
    'note': note,
    'unitCost': unitCost,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'recordedBy': recordedBy,
  };

  factory WasteEvent.fromMap(Map<String, dynamic> map) => WasteEvent(
    id: TypeConverter.toStringValue(map['id']),
    inventoryItemId: TypeConverter.toStringValue(map['inventoryItemId']),
    itemName: TypeConverter.toStringValue(map['itemName']),
    quantity: TypeConverter.toDouble(map['quantity']),
    unit: TypeConverter.toStringValue(map['unit']),
    reason: WasteReason.fromName(map['reason']),
    note: (map['note'] as String?)?.trim().isEmpty == true
        ? null
        : map['note']?.toString(),
    unitCost: TypeConverter.toDouble(map['unitCost']),
    createdAt: TypeConverter.toDateTime(map['createdAt']),
    recordedBy: TypeConverter.toStringValue(map['recordedBy']),
    appliedAt: map['appliedAt'] == null
        ? null
        : TypeConverter.toDateTime(map['appliedAt']),
  );
}
