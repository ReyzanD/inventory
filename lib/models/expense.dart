import 'package:intl/intl.dart';

enum ExpenseCategory {
  rent, // Sewa
  utilities, // Listrik, air, internet
  salary, // Gaji karyawan
  supplies, // Bahan baku/supplies
  marketing, // Marketing & promosi
  maintenance, // Perawatan & maintenance
  transportation, // Transportasi
  other, // Lain-lain
}

class Expense {
  final String id;
  final String description;
  final double amount;
  final ExpenseCategory category;
  final DateTime expenseDate;
  final String? notes;
  final DateTime dateCreated;

  /// ID item inventori yang memicu pengeluaran ini (mis. pembelian stok awal).
  ///
  /// Sebelumnya kaitan ini hanya ditebak dari teks deskripsi/catatan, sehingga
  /// pembelian dari build lama tidak lagi dikenali setelah format teks berubah.
  final String? inventoryItemId;

  /// ID supplier yang barangnya dibeli untuk pengeluaran ini.
  ///
  /// Diisi oleh alur restock dari halaman supplier, sehingga total belanja per
  /// supplier bisa dihitung tanpa menebak dari teks deskripsi.
  final String? supplierId;

  /// True bila pengeluaran dibayar dari uang tunai di kasir (mis. dicatat
  /// kasir dari POS), sehingga harus mengurangi uang kas yang seharusnya ada
  /// saat tutup shift.
  final bool paidFromDrawer;

  /// Path file struk/bukti pembayaran yang disalin ke folder aplikasi.
  final String? receiptPath;

  /// True bila pengeluaran ini adalah template yang dicatat berulang.
  final bool isRecurring;

  /// Jarak pengulangan dalam hari (mis. 30 untuk bulanan).
  final int recurringIntervalDays;

  /// ID template untuk baris yang dihasilkan otomatis. Null pada template.
  final String? recurringSourceId;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.expenseDate,
    this.notes,
    required this.dateCreated,
    this.inventoryItemId,
    this.supplierId,
    this.paidFromDrawer = false,
    this.receiptPath,
    this.isRecurring = false,
    this.recurringIntervalDays = 30,
    this.recurringSourceId,
  });

  String get categoryName {
    switch (category) {
      case ExpenseCategory.rent:
        return 'Sewa';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.salary:
        return 'Gaji';
      case ExpenseCategory.supplies:
        return 'Supplies';
      case ExpenseCategory.marketing:
        return 'Marketing';
      case ExpenseCategory.maintenance:
        return 'Maintenance';
      case ExpenseCategory.transportation:
        return 'Transportasi';
      case ExpenseCategory.other:
        return 'Lain-lain';
    }
  }

  String get formattedDate => DateFormat('yyyy-MM-dd').format(expenseDate);
  String get formattedDateCreated =>
      DateFormat('yyyy-MM-dd HH:mm').format(dateCreated);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'category': category.index,
      'expenseDate': expenseDate.millisecondsSinceEpoch,
      'notes': notes,
      'dateCreated': dateCreated.millisecondsSinceEpoch,
      'inventoryItemId': inventoryItemId,
      'supplierId': supplierId,
      'paidFromDrawer': paidFromDrawer ? 1 : 0,
      'receiptPath': receiptPath,
      'isRecurring': isRecurring ? 1 : 0,
      'recurringIntervalDays': recurringIntervalDays,
      'recurringSourceId': recurringSourceId,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.values[map['category'] as int],
      expenseDate: DateTime.fromMillisecondsSinceEpoch(
        map['expenseDate'] as int,
      ),
      notes: map['notes'] as String?,
      dateCreated: DateTime.fromMillisecondsSinceEpoch(
        map['dateCreated'] as int,
      ),
      inventoryItemId: map['inventoryItemId'] as String?,
      supplierId: map['supplierId'] as String?,
      paidFromDrawer:
          map['paidFromDrawer'] == 1 || map['paidFromDrawer'] == true,
      receiptPath:
          map['receiptPath'] != null && map['receiptPath'].toString().isNotEmpty
          ? map['receiptPath'].toString()
          : null,
      isRecurring: map['isRecurring'] == 1 || map['isRecurring'] == true,
      recurringIntervalDays:
          (map['recurringIntervalDays'] as num?)?.toInt() ?? 30,
      recurringSourceId:
          map['recurringSourceId'] != null &&
              map['recurringSourceId'].toString().isNotEmpty
          ? map['recurringSourceId'].toString()
          : null,
    );
  }

  Expense copyWith({
    String? id,
    String? description,
    double? amount,
    ExpenseCategory? category,
    DateTime? expenseDate,
    Object? notes = _unset,
    DateTime? dateCreated,
    String? inventoryItemId,
    String? supplierId,
    bool? paidFromDrawer,
    Object? receiptPath = _unset,
    bool? isRecurring,
    int? recurringIntervalDays,
    Object? recurringSourceId = _unset,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      dateCreated: dateCreated ?? this.dateCreated,
      inventoryItemId: inventoryItemId ?? this.inventoryItemId,
      supplierId: supplierId ?? this.supplierId,
      paidFromDrawer: paidFromDrawer ?? this.paidFromDrawer,
      receiptPath: identical(receiptPath, _unset)
          ? this.receiptPath
          : receiptPath as String?,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringIntervalDays:
          recurringIntervalDays ?? this.recurringIntervalDays,
      recurringSourceId: identical(recurringSourceId, _unset)
          ? this.recurringSourceId
          : recurringSourceId as String?,
    );
  }

  static const Object _unset = Object();
}
