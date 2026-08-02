import '../models/expense.dart';
import '../models/week_summary.dart';
import '../models/category.dart';

class ExpenseGrouping {
  Map<DateTime, List<Expense>> groupByDate(
    List<Expense> expenses,
  ) {
    final Map<DateTime, List<Expense>> grouped = {};

    for (final expense in expenses) {
      final date = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );

      grouped.putIfAbsent(date, () => []);
      grouped[date]!.add(expense);
    }

    for (final list in grouped.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }

    return grouped;
  }


  List<WeekSummary> groupByWeek(
    List<Expense> expenses,
  ) {
    final Map<DateTime, List<Expense>> weeklyGroups = {};

    for (final expense in expenses) {
      final weekStart = _getMonday(
        DateTime(
          expense.date.year,
          expense.date.month,
          expense.date.day,
        ),
      );

      weeklyGroups.putIfAbsent(
        weekStart,
        () => [],
      );

      weeklyGroups[weekStart]!.add(expense);
    }


    final summaries = weeklyGroups.entries.map(
      (entry) {
        int green = 0;
        int yellow = 0;
        int red = 0;

        for (final expense in entry.value) {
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

        return WeekSummary(
          startDate: entry.key,
          endDate: entry.key.add(
            const Duration(days: 6),
          ),
          green: green,
          yellow: yellow,
          red: red,
          total: green + yellow + red,
          expenses: entry.value,
        );
      },
    ).toList();


    // Newest week first
    summaries.sort(
      (a, b) => b.startDate.compareTo(a.startDate),
    );

    return summaries;
  }


  DateTime _getMonday(DateTime date) {
    return date.subtract(
      Duration(
        days: date.weekday - DateTime.monday,
      ),
    );
  }
}