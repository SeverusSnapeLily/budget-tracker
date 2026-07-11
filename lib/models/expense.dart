import 'category.dart';

class Expense {
  final DateTime date;
  final ExpenseCategory category;
  final String reason;
  final int amount;

  Expense({
    required this.date,
    required this.category,
    required this.reason,
    required this.amount,
  });
}