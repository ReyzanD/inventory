import 'package:uuid/uuid.dart';

import '../models/expense.dart';

/// Membuat baris pengeluaran yang jatuh tempo dari template berulang.
///
/// Template dan baris hasilnya berada di daftar [expenses] yang sama:
/// [Expense.recurringSourceId] menunjuk ke template, sedangkan template itu
/// sendiri adalah kejadian pertama. Karena tanggal terakhir diambil dari
/// seluruh grup, pemanggilan berulang tidak membuat duplikat.
class RecurringExpenseGenerator {
  static List<Expense> buildDue({
    required List<Expense> expenses,
    DateTime? today,
    int maxOccurrencesPerTemplate = 24,
    String Function()? idGenerator,
  }) {
    final reference = today ?? DateTime.now();
    final todayDate = DateTime(reference.year, reference.month, reference.day);
    final generateId = idGenerator ?? () => const Uuid().v4();
    final due = <Expense>[];

    final templates = expenses.where(
      (expense) => expense.isRecurring && expense.recurringSourceId == null,
    );

    for (final template in templates.toList()) {
      final group = expenses.where(
        (expense) =>
            expense.id == template.id ||
            expense.recurringSourceId == template.id,
      );
      if (group.isEmpty) continue;

      var lastDate = group
          .map((expense) => expense.expenseDate)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      var next = DateTime(
        lastDate.year,
        lastDate.month,
        lastDate.day,
      ).add(Duration(days: template.recurringIntervalDays.clamp(1, 3650)));

      var created = 0;
      while (!next.isAfter(todayDate) && created < maxOccurrencesPerTemplate) {
        due.add(
          Expense(
            id: generateId(),
            description: template.description,
            amount: template.amount,
            category: template.category,
            expenseDate: next,
            notes: template.notes,
            dateCreated: reference,
            inventoryItemId: template.inventoryItemId,
            supplierId: template.supplierId,
            receiptPath: template.receiptPath,
            isRecurring: false,
            recurringIntervalDays: template.recurringIntervalDays,
            recurringSourceId: template.id,
          ),
        );
        lastDate = next;
        next = next.add(
          Duration(days: template.recurringIntervalDays.clamp(1, 3650)),
        );
        created++;
      }
    }

    return due;
  }
}
