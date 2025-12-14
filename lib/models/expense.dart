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

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.expenseDate,
    this.notes,
    required this.dateCreated,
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
  String get formattedDateCreated => DateFormat('yyyy-MM-dd HH:mm').format(dateCreated);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'category': category.index,
      'expenseDate': expenseDate.millisecondsSinceEpoch,
      'notes': notes,
      'dateCreated': dateCreated.millisecondsSinceEpoch,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: ExpenseCategory.values[map['category'] as int],
      expenseDate: DateTime.fromMillisecondsSinceEpoch(map['expenseDate'] as int),
      notes: map['notes'] as String?,
      dateCreated: DateTime.fromMillisecondsSinceEpoch(map['dateCreated'] as int),
    );
  }

  Expense copyWith({
    String? id,
    String? description,
    double? amount,
    ExpenseCategory? category,
    DateTime? expenseDate,
    String? notes,
    DateTime? dateCreated,
  }) {
    return Expense(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }
}

