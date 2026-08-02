import 'expense.dart';

/// Prepared summary for a single day.
///
/// Holds the pre-computed category totals for the day so that widgets
/// only need to render this model, never recompute totals themselves.
class DateSummary {
  final DateTime date;

  final int green;
  final int yellow;
  final int red;
  final int total;

  final List<Expense> expenses;

  const DateSummary({
    required this.date,
    required this.green,
    required this.yellow,
    required this.red,
    required this.total,
    required this.expenses,
  });
}
