import 'week_summary.dart';

/// Prepared summary for a single calendar month.
///
/// Holds the month's own category totals plus the [WeekSummary]s that
/// belong to it, so widgets render this model directly instead of
/// performing any calculation.
class MonthSummary {
  final int year;
  final int month; // 1-12

  final int green;
  final int yellow;
  final int red;
  final int total;

  final List<WeekSummary> weeks;

  const MonthSummary({
    required this.year,
    required this.month,
    required this.green,
    required this.yellow,
    required this.red,
    required this.total,
    required this.weeks,
  });

  DateTime get monthStart => DateTime(year, month, 1);
}
