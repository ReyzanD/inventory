import '../expense.dart';
import '../../utils/currency_utils.dart';

extension ExpenseExtensions on Expense {
  /// Get formatted amount as currency string
  String get formattedAmount => CurrencyUtils.formatRupiah(amount);

  /// Check if expense has notes
  bool get hasNotes => notes != null && notes!.isNotEmpty;

  /// Get formatted date created
  String get formattedDateCreated {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dateCreated.month - 1]} ${dateCreated.day}, ${dateCreated.year}';
  }
}
