import 'expense.dart';

class WeekSummary {
  final DateTime startDate;
  final DateTime endDate;

  final int green;
  final int yellow;
  final int red;
  final int total;

  final List<Expense> expenses;

  const WeekSummary({
    required this.startDate,
    required this.endDate,
    required this.green,
    required this.yellow,
    required this.red,
    required this.total,
    required this.expenses,
  });
}