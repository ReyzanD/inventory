import '../l10n/generated/app_localizations.dart';
import '../models/inventory_transaction.dart';

/// A single audit row in the stock history table.
///
/// Product usage (a recipe deducting several materials at once) is recorded as
/// several [InventoryTransaction]s that share a timestamp second and a product
/// reason. They are grouped into one audit entry so the table shows one
/// human-readable stock event instead of a list of raw transaction IDs.
class TransactionHistoryEntry {
  final String? productName;
  final String? productId;
  final TransactionType type;
  final DateTime timestamp;
  final List<InventoryTransaction> transactions;

  const TransactionHistoryEntry({
    this.productName,
    this.productId,
    required this.type,
    required this.timestamp,
    required this.transactions,
  });

  int get itemCount => transactions.length;

  InventoryTransaction get primary => transactions.first;

  String get referenceId => transactionReference(timestamp, type);

  String get shortReference => shortTransactionReference(timestamp);

  String get signedQuantity =>
      formatSignedQuantity(type, primary.quantity, primary.unit);

  String get detailLabel => '${primary.itemName} ($signedQuantity)';

  int get additionalItemCount => itemCount - 1;

  String? get additionalItemsLabel {
    if (additionalItemCount <= 0) return null;
    return '+$additionalItemCount item lainnya';
  }
}

const List<String> _indonesianMonthAbbreviations = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Formats a timestamp as `8 Des 2026, 21:23` in local time.
String formatTransactionTimestamp(DateTime timestamp) {
  final local = timestamp.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  final month = _indonesianMonthAbbreviations[local.month - 1];
  return '${local.day} $month ${local.year}, $hour:$minute';
}

/// Stable audit reference for an entry (also used as the selection key).
String transactionReference(DateTime timestamp, TransactionType type) {
  return 'TXN-${timestamp.millisecondsSinceEpoch}-${type.name}';
}

/// Short monospace-friendly reference, e.g. `#TXN-...6143`.
String shortTransactionReference(DateTime timestamp) {
  final millis = timestamp.millisecondsSinceEpoch.toString();
  final suffix = millis.length <= 4
      ? millis.padLeft(4, '0')
      : millis.substring(millis.length - 4);
  return '#TXN-...$suffix';
}

/// Formats a quantity for the table without unnecessary trailing zeros.
String formatTransactionQuantity(double quantity) {
  final value = quantity.abs();
  if ((value - value.roundToDouble()).abs() < 0.000001) {
    return value.toStringAsFixed(0);
  }
  // Nilai sangat kecil tidak boleh dibulatkan menjadi 0.00.
  if (value < 0.005) {
    return value
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
  return value.toStringAsFixed(2);
}

/// Formats a signed quantity change, e.g. `-0.50 kg`, `+12 kg`, `↔ 2.50 kg`.
String formatSignedQuantity(
  TransactionType type,
  double quantity,
  String unit,
) {
  final formatted = formatTransactionQuantity(quantity);
  if (double.tryParse(formatted) == 0) {
    return '$formatted $unit';
  }
  final prefix = switch (type) {
    TransactionType.addition => '+',
    TransactionType.deduction => '-',
    TransactionType.transfer => '↔ ',
  };
  return '$prefix$formatted $unit';
}

/// Short label used inside a type badge.
String transactionTypeLabel(
  TransactionType type, [
  AppLocalizations? l10n,
]) {
  return switch (type) {
    TransactionType.addition => l10n?.typeAdditionShort ?? 'Penambahan',
    TransactionType.deduction => l10n?.typeDeductionShort ?? 'Pengurangan',
    TransactionType.transfer => l10n?.typeTransferLabel ?? 'Transfer',
  };
}

/// Longer label used by the type filter.
String transactionTypeFilterLabel(
  TransactionType type, [
  AppLocalizations? l10n,
]) {
  return switch (type) {
    TransactionType.addition => l10n?.typeAddition ?? 'Penambahan Stok',
    TransactionType.deduction =>
      l10n?.typeDeductionSale ?? 'Pengurangan / Penjualan',
    TransactionType.transfer => l10n?.typeTransferLabel ?? 'Transfer',
  };
}

/// Filters the audit trail by free text, type, and an optional date range.
List<InventoryTransaction> filterInventoryTransactions({
  required List<InventoryTransaction> transactions,
  String searchQuery = '',
  TransactionType? type,
  DateTime? startDate,
  DateTime? endDate,
}) {
  final query = searchQuery.trim().toLowerCase();
  final lowerBound = startDate == null
      ? null
      : DateTime(startDate.year, startDate.month, startDate.day);
  final upperBound = endDate == null
      ? null
      : DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59, 999);

  return transactions.where((transaction) {
    if (type != null && transaction.type != type) {
      return false;
    }

    if (lowerBound != null && transaction.timestamp.isBefore(lowerBound)) {
      return false;
    }
    if (upperBound != null && transaction.timestamp.isAfter(upperBound)) {
      return false;
    }

    if (query.isEmpty) return true;

    final reference = transactionReference(
      transaction.timestamp,
      transaction.type,
    );
    return transaction.itemName.toLowerCase().contains(query) ||
        (transaction.reason?.toLowerCase().contains(query) ?? false) ||
        transaction.id.toLowerCase().contains(query) ||
        reference.toLowerCase().contains(query) ||
        shortTransactionReference(
          transaction.timestamp,
        ).toLowerCase().contains(query);
  }).toList();
}

/// Groups raw stock movements into human-readable audit entries.
List<TransactionHistoryEntry> groupInventoryTransactions(
  List<InventoryTransaction> transactions,
) {
  final Map<String, List<InventoryTransaction>> productGroups = {};
  final List<InventoryTransaction> standalone = [];

  for (final transaction in transactions) {
    final productName = _productNameFromReason(transaction.reason);
    final productId = _cancelledProductIdFromReason(transaction.reason);

    if (productName == null && productId == null) {
      standalone.add(transaction);
      continue;
    }

    final key =
        '${productId ?? productName}_${transaction.type.name}_'
        '${transaction.timestamp.millisecondsSinceEpoch ~/ 1000}';
    productGroups.putIfAbsent(key, () => []).add(transaction);
  }

  final entries = <TransactionHistoryEntry>[];

  for (final group in productGroups.values) {
    final first = group.first;
    entries.add(
      TransactionHistoryEntry(
        productName: _productNameFromReason(first.reason),
        productId: _cancelledProductIdFromReason(first.reason),
        type: first.type,
        timestamp: first.timestamp,
        transactions: List.unmodifiable(group),
      ),
    );
  }

  for (final transaction in standalone) {
    entries.add(
      TransactionHistoryEntry(
        type: transaction.type,
        timestamp: transaction.timestamp,
        transactions: [transaction],
      ),
    );
  }

  entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return entries;
}

String? _productNameFromReason(String? reason) {
  if (reason == null || !reason.contains('Used in product:')) return null;
  final parts = reason.split('Used in product:');
  if (parts.length < 2) return null;
  final name = parts[1].trim();
  return name.isEmpty ? null : name;
}

String? _cancelledProductIdFromReason(String? reason) {
  if (reason == null || !reason.contains('Transaction cancelled:')) return null;
  final parts = reason.split('Transaction cancelled:');
  if (parts.length < 2) return null;
  final id = parts[1].trim();
  return id.isEmpty ? null : id;
}
