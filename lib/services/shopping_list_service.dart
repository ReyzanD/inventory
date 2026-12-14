import '../models/inventory_item.dart';
import '../models/supplier.dart';
import 'restock_suggestion_service.dart';

class ShoppingListLine {
  final String name;
  final double quantity;
  final String unit;
  final double estimatedCost;

  const ShoppingListLine({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.estimatedCost,
  });
}

class ShoppingListGroup {
  final String? supplierId;
  final String supplierName;
  final List<ShoppingListLine> lines;

  const ShoppingListGroup({
    required this.supplierId,
    required this.supplierName,
    required this.lines,
  });

  double get estimatedTotal =>
      lines.fold(0.0, (sum, line) => sum + line.estimatedCost);
}

/// Daftar belanja per supplier dari saran restock.
///
/// Barang tanpa supplier masuk ke kelompok "Tanpa supplier". Jumlah boleh
/// diubah pemilik sebelum teks dikirim.
class ShoppingListService {
  final RestockSuggestionService suggestions;
  final Future<List<Supplier>> Function() supplierLoader;

  ShoppingListService({
    required this.suggestions,
    required this.supplierLoader,
  });

  Future<List<ShoppingListGroup>> build({int days = 30}) async {
    final items = await suggestions.load(days: days);
    final suppliers = await supplierLoader();
    final byId = {for (final supplier in suppliers) supplier.id: supplier};

    final groups = <String, List<ShoppingListLine>>{};
    final names = <String, String>{};
    for (final suggestion in items) {
      final supplier = suggestion.supplierId == null
          ? null
          : byId[suggestion.supplierId];
      final key = supplier?.id ?? '';
      names[key] = supplier?.name ?? 'Tanpa supplier';
      (groups[key] ??= []).add(
        ShoppingListLine(
          name: suggestion.name,
          quantity: suggestion.suggestedQuantity,
          unit: suggestion.unit,
          estimatedCost: suggestion.estimatedCost,
        ),
      );
    }

    final result = <ShoppingListGroup>[];
    for (final entry in groups.entries) {
      result.add(
        ShoppingListGroup(
          supplierId: entry.key.isEmpty ? null : entry.key,
          supplierName: names[entry.key] ?? 'Tanpa supplier',
          lines: entry.value
            ..sort((a, b) => a.name.compareTo(b.name)),
        ),
      );
    }
    result.sort((a, b) {
      // "Tanpa supplier" di akhir.
      if (a.supplierId == null) return 1;
      if (b.supplierId == null) return -1;
      return a.supplierName.compareTo(b.supplierName);
    });
    return result;
  }

  /// Teks siap WhatsApp untuk satu supplier.
  String buildText(ShoppingListGroup group) {
    final buffer = StringBuffer()
      ..writeln('Daftar belanja - ${group.supplierName}')
      ..writeln();
    for (final line in group.lines) {
      final quantity = line.quantity == line.quantity.roundToDouble()
          ? line.quantity.toStringAsFixed(0)
          : line.quantity.toStringAsFixed(1);
      buffer.writeln('- ${line.name}: $quantity ${line.unit}');
    }
    buffer
      ..writeln()
      ..writeln('Terima kasih.');
    return buffer.toString().trimRight();
  }

  /// Jumlah yang dipakai saat "Saya terima ini" membuka Tambah Stok.
  static double receivedQuantity(ShoppingListLine line) => line.quantity;

  /// Cari item inventori yang cocok dengan baris daftar belanja.
  static InventoryItem? findItem(
    List<InventoryItem> items,
    ShoppingListLine line,
  ) {
    for (final item in items) {
      if (item.name == line.name) return item;
    }
    return null;
  }
}
