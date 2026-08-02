import 'date_summary.dart';

/// Prepared summary for a single week (Monday - Sunday), scoped to the
/// month it is displayed under.
///
/// A week that straddles a month boundary is represented by one
/// [WeekSummary] per month it touches — each holds only the days that
/// fall in that month, and its totals reflect only that scope, per the
/// "every level summarizes only its own scope" rule.
class WeekSummary {
  final DateTime startDate;
  final DateTime endDate;

  final int green;
  final int yellow;
  final int red;
  final int total;

  final List<DateSummary> days;

  const WeekSummary({
    required this.startDate,
    required this.endDate,
    required this.green,
    required this.yellow,
    required this.red,
    required this.total,
    required this.days,
  });
}
