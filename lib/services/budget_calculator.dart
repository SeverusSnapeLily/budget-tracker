import '../models/category.dart';
import '../models/expense.dart';

class DailyBudgetSummary {
  // Daily category totals
  final int dailyGreen;
  final int dailyYellow;
  final int dailyRed;

  // Overall totals
  final int dailyTotal;
  final int weeklyTotal;
  final int monthlyTotal;

  // Monthly category totals
  final int monthlyGreen;
  final int monthlyYellow;
  final int monthlyRed;

  const DailyBudgetSummary({
    required this.dailyGreen,
    required this.dailyYellow,
    required this.dailyRed,
    required this.dailyTotal,
    required this.weeklyTotal,
    required this.monthlyTotal,
    required this.monthlyGreen,
    required this.monthlyYellow,
    required this.monthlyRed,
  });
}

class BudgetCalculator {
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
        a.month == b.month &&
        a.day == b.day;
  }

  DailyBudgetSummary calculate(
    List<Expense> expenses,
    DateTime selectedDate,
  ) {
    // Daily category totals
    int dailyGreen = 0;
    int dailyYellow = 0;
    int dailyRed = 0;

    // Overall totals
    int dailyTotal = 0;
    int weeklyTotal = 0;
    int monthlyTotal = 0;

    // Monthly category totals
    int monthlyGreen = 0;
    int monthlyYellow = 0;
    int monthlyRed = 0;

    final startOfWeek =
        selectedDate.subtract(Duration(days: selectedDate.weekday - 1));

    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    for (final expense in expenses) {
      // ---------------------------
      // Daily totals
      // ---------------------------
      if (_isSameDay(expense.date, selectedDate)) {
        dailyTotal += expense.amount;

        switch (expense.category) {
          case ExpenseCategory.green:
            dailyGreen += expense.amount;
            break;

          case ExpenseCategory.yellow:
            dailyYellow += expense.amount;
            break;

          case ExpenseCategory.red:
            dailyRed += expense.amount;
            break;
        }
      }

      // ---------------------------
      // Weekly total
      // ---------------------------
      if (!expense.date.isBefore(startOfWeek) &&
          !expense.date.isAfter(endOfWeek)) {
        weeklyTotal += expense.amount;
      }

      // ---------------------------
      // Monthly totals
      // ---------------------------
      if (expense.date.year == selectedDate.year &&
          expense.date.month == selectedDate.month) {
        monthlyTotal += expense.amount;

        switch (expense.category) {
          case ExpenseCategory.green:
            monthlyGreen += expense.amount;
            break;

          case ExpenseCategory.yellow:
            monthlyYellow += expense.amount;
            break;

          case ExpenseCategory.red:
            monthlyRed += expense.amount;
            break;
        }
      }
    }

    return DailyBudgetSummary(
      dailyGreen: dailyGreen,
      dailyYellow: dailyYellow,
      dailyRed: dailyRed,
      dailyTotal: dailyTotal,
      weeklyTotal: weeklyTotal,
      monthlyTotal: monthlyTotal,
      monthlyGreen: monthlyGreen,
      monthlyYellow: monthlyYellow,
      monthlyRed: monthlyRed,
    );
  }
}