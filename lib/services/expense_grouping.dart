import '../models/category.dart';
import '../models/date_summary.dart';
import '../models/expense.dart';
import '../models/month_summary.dart';
import '../models/week_summary.dart';

class ExpenseGrouping {
  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _weekStart(DateTime date) {
    return date.subtract(
      Duration(days: date.weekday - DateTime.monday),
    );
  }

  ({int green, int yellow, int red}) _categoryTotals(
    List<Expense> expenses,
  ) {
    int green = 0;
    int yellow = 0;
    int red = 0;

    for (final expense in expenses) {
      switch (expense.category) {
        case ExpenseCategory.green:
          green += expense.amount;
          break;

        case ExpenseCategory.yellow:
          yellow += expense.amount;
          break;

        case ExpenseCategory.red:
          red += expense.amount;
          break;
      }
    }

    return (green: green, yellow: yellow, red: red);
  }

  /// Builds the Month -> Week -> Day hierarchy used by the timeline.
  ///
  /// Months are sorted newest first, weeks within a month newest first,
  /// days within a week newest first. A week that spans two months
  /// contributes a separate [WeekSummary] to each month, containing only
  /// the days that fall within that month, so every level summarizes
  /// only its own scope.
  List<MonthSummary> groupByMonth(List<Expense> expenses) {
    // ---------------------------------------------------------------
    // 1. Group expenses into per-day summaries.
    // ---------------------------------------------------------------
    final Map<DateTime, List<Expense>> byDay = {};

    for (final expense in expenses) {
      final day = _dateOnly(expense.date);
      byDay.putIfAbsent(day, () => []).add(expense);
    }

    final daySummaries = byDay.entries.map((entry) {
      final sortedExpenses = List<Expense>.from(entry.value)
        ..sort((a, b) => b.date.compareTo(a.date));

      final totals = _categoryTotals(entry.value);

      return DateSummary(
        date: entry.key,
        green: totals.green,
        yellow: totals.yellow,
        red: totals.red,
        total: totals.green + totals.yellow + totals.red,
        expenses: sortedExpenses,
      );
    }).toList();

    // ---------------------------------------------------------------
    // 2. Group days by calendar month.
    // ---------------------------------------------------------------
    final Map<String, List<DateSummary>> byMonth = {};

    for (final day in daySummaries) {
      final key = "${day.date.year}-${day.date.month}";
      byMonth.putIfAbsent(key, () => []).add(day);
    }

    final months = <MonthSummary>[];

    for (final entry in byMonth.entries) {
      final days = entry.value;

      final year = days.first.date.year;
      final month = days.first.date.month;

      // The first/last day of this month, used to clip a week's
      // displayed range to the portion that falls within this month.
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 0);

      // -------------------------------------------------------------
      // 3. Within this month, group its days by week.
      // -------------------------------------------------------------
      final Map<DateTime, List<DateSummary>> byWeek = {};

      for (final day in days) {
        final weekStart = _weekStart(day.date);
        byWeek.putIfAbsent(weekStart, () => []).add(day);
      }

      final weeks = byWeek.entries.map((weekEntry) {
        final weekDays = List<DateSummary>.from(weekEntry.value)
          ..sort((a, b) => b.date.compareTo(a.date));

        int green = 0;
        int yellow = 0;
        int red = 0;

        for (final day in weekDays) {
          green += day.green;
          yellow += day.yellow;
          red += day.red;
        }

        // Clip the calendar week (Mon-Sun) to this month's bounds, so
        // a week straddling a month boundary reads e.g. "27 Jul - 31
        // Jul" here and "1 Aug - 2 Aug" under the other month, instead
        // of showing the same full week range in both places.
        final fullWeekStart = weekEntry.key;
        final fullWeekEnd = weekEntry.key.add(const Duration(days: 6));

        final clippedStart = fullWeekStart.isBefore(monthStart)
            ? monthStart
            : fullWeekStart;

        final clippedEnd =
            fullWeekEnd.isAfter(monthEnd) ? monthEnd : fullWeekEnd;

        return WeekSummary(
          startDate: clippedStart,
          endDate: clippedEnd,
          green: green,
          yellow: yellow,
          red: red,
          total: green + yellow + red,
          days: weekDays,
        );
      }).toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate));

      int monthGreen = 0;
      int monthYellow = 0;
      int monthRed = 0;

      for (final day in days) {
        monthGreen += day.green;
        monthYellow += day.yellow;
        monthRed += day.red;
      }

      months.add(
        MonthSummary(
          year: year,
          month: month,
          green: monthGreen,
          yellow: monthYellow,
          red: monthRed,
          total: monthGreen + monthYellow + monthRed,
          weeks: weeks,
        ),
      );
    }

    months.sort((a, b) {
      final aKey = a.year * 12 + a.month;
      final bKey = b.year * 12 + b.month;
      return bKey.compareTo(aKey);
    });

    return months;
  }
}