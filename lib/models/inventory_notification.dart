import 'package:flutter/material.dart';
import '../utils/currency_utils.dart';
import '../utils/unit_format.dart';
import '../utils/type_converter.dart';
import '../themes/app_colors.dart';

enum NotificationType {
  lowStock,
  expiry,
  general,
  // Ditambahkan di akhir agar `type.index` notifikasi lama tidak bergeser.
  margin,
}

class InventoryNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? inventoryItemId; // Optional: link to specific inventory item

  // Data terstruktur untuk teks yang bisa dilokalisasi di lapisan UI. Judul dan
  // pesan di atas tetap disimpan sebagai fallback/bahasa Indonesia.
  final String? itemName;
  final double? quantity;
  final String? unit;
  final double? threshold;
  final double? sellingPrice;
  final double? cogs;
  final DateTime? expiryDate;

  InventoryNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.inventoryItemId,
    this.itemName,
    this.quantity,
    this.unit,
    this.threshold,
    this.sellingPrice,
    this.cogs,
    this.expiryDate,
  });

  InventoryNotification copyWith({bool? isRead}) {
    return InventoryNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      inventoryItemId: inventoryItemId,
      itemName: itemName,
      quantity: quantity,
      unit: unit,
      threshold: threshold,
      sellingPrice: sellingPrice,
      cogs: cogs,
      expiryDate: expiryDate,
    );
  }

  // Create a low stock notification
  static InventoryNotification lowStock({
    required String id,
    required String itemName,
    required double currentQuantity,
    required String unit,
    double threshold = 5.0,
  }) {
    final unitLabel = formatUnitLabel(unit);
    return InventoryNotification(
      id: id,
      title: 'Stok Menipis',
      message:
          '$itemName stoknya tinggal '
          '${CurrencyUtils.formatQuantity(currentQuantity)} $unitLabel '
          '(batas minimum: ${CurrencyUtils.formatQuantity(threshold)} '
          '$unitLabel)',
      type: NotificationType.lowStock,
      timestamp: DateTime.now(),
      itemName: itemName,
      quantity: currentQuantity,
      unit: unit,
      threshold: threshold,
    );
  }

  /// Produk yang harga jualnya tidak menutup HPP: setiap unit terjual tidak
  /// menambah laba, sehingga target keuntungan tak bisa ditutup olehnya.
  static InventoryNotification lowMargin({
    required String id,
    required String productName,
    required double sellingPrice,
    required double cogs,
  }) {
    final difference = sellingPrice - cogs;
    final differenceText = difference == 0
        ? 'tidak ada laba per unit'
        : 'rugi ${CurrencyUtils.formatRupiah(difference.abs())} per unit';
    return InventoryNotification(
      id: id,
      title: 'Margin Produk Tidak Sehat',
      message:
          '$productName dijual ${CurrencyUtils.formatRupiah(sellingPrice)} '
          'sementara HPP ${CurrencyUtils.formatRupiah(cogs)}: $differenceText.',
      type: NotificationType.margin,
      timestamp: DateTime.now(),
      itemName: productName,
      sellingPrice: sellingPrice,
      cogs: cogs,
    );
  }

  // Create an expiry notification
  static InventoryNotification expiry({
    required String id,
    required String itemName,
    required DateTime expiryDate,
  }) {
    String two(int n) => n.toString().padLeft(2, '0');
    return InventoryNotification(
      id: id,
      title: 'Peringatan Kedaluwarsa',
      message:
          '$itemName kedaluwarsa pada '
          '${two(expiryDate.day)}/${two(expiryDate.month)}/${expiryDate.year}',
      type: NotificationType.expiry,
      timestamp: DateTime.now(),
      itemName: itemName,
      expiryDate: expiryDate,
    );
  }

  // Convert to map for storing in database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.index,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'isRead': isRead,
      'inventoryItemId': inventoryItemId,
    };
  }

  // Create from map
  static InventoryNotification fromMap(Map<String, dynamic> map) {
    return InventoryNotification(
      id: TypeConverter.toStringValue(map['id']),
      title: TypeConverter.toStringValue(map['title']),
      message: TypeConverter.toStringValue(map['message']),
      type: NotificationType.values[TypeConverter.toInt(map['type'], 0)],
      timestamp: TypeConverter.toDateTime(map['timestamp']),
      isRead: TypeConverter.toBool(map['isRead'], false),
      inventoryItemId: TypeConverter.toStringValue(map['inventoryItemId']),
    );
  }

  // Get icon for notification type
  IconData getIcon() {
    switch (type) {
      case NotificationType.lowStock:
        return Icons.inventory_2;
      case NotificationType.expiry:
        return Icons.calendar_today;
      case NotificationType.margin:
        return Icons.trending_down;
      default:
        return Icons.notifications;
    }
  }

  // Get color for notification type
  Color getColor(BuildContext context) {
    switch (type) {
      case NotificationType.lowStock:
        return context.appColors.danger;
      case NotificationType.expiry:
        return context.appColors.warning;
      case NotificationType.margin:
        return context.appColors.warning;
      default:
        return context.appColors.accent;
    }
  }
}
