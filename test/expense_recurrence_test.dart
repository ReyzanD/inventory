import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/models/expense.dart';
import 'package:inventory/utils/expense_recurrence.dart';

Expense _expense({
  required String id,
  required DateTime date,
  bool recurring = false,
  String? sourceId,
  int interval = 30,
}) {
  return Expense(
    id: id,
    description: 'Sewa',
    amount: 1500000,
    category: ExpenseCategory.rent,
    expenseDate: date,
    dateCreated: date,
    isRecurring: recurring,
    recurringIntervalDays: interval,
    recurringSourceId: sourceId,
  );
}

void main() {
  test('generates each due monthly occurrence exactly once', () {
    final template = _expense(
      id: 'template',
      date: DateTime(2026, 10, 1),
      recurring: true,
    );
    var counter = 0;
    final due = RecurringExpenseGenerator.buildDue(
      expenses: [template],
      today: DateTime(2026, 12, 12),
      idGenerator: () => 'due-${counter++}',
    );

    expect(due.map((expense) => expense.expenseDate), [
      DateTime(2026, 10, 31),
      DateTime(2026, 11, 30),
    ]);
    expect(
      due.every((expense) => expense.recurringSourceId == 'template'),
      isTrue,
    );
    expect(due.every((expense) => !expense.isRecurring), isTrue);
  });

  test('does not duplicate already generated occurrences', () {
    final template = _expense(
      id: 'template',
      date: DateTime(2026, 10, 1),
      recurring: true,
    );
    final existing = _expense(
      id: 'due-1',
      date: DateTime(2026, 10, 31),
      sourceId: 'template',
    );

    final due = RecurringExpenseGenerator.buildDue(
      expenses: [template, existing],
      today: DateTime(2026, 12, 12),
    );

    expect(due, hasLength(1));
    expect(due.single.expenseDate, DateTime(2026, 11, 30));
  });

  test('ignores future occurrences', () {
    final template = _expense(
      id: 'template',
      date: DateTime(2026, 12, 1),
      recurring: true,
    );
    final due = RecurringExpenseGenerator.buildDue(
      expenses: [template],
      today: DateTime(2026, 12, 12),
    );
    expect(due, isEmpty);
  });
}
