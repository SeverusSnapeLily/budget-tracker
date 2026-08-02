import 'package:flutter/material.dart';

import '../models/date_summary.dart';
import '../models/expense.dart';
import '../models/month_summary.dart';
import '../models/week_summary.dart';
import '../repositories/expense_repository.dart';
import '../services/export_service.dart';
import '../services/expense_grouping.dart';
import '../widgets/day_section.dart';
import '../widgets/month_header_delegate.dart';
import '../widgets/week_header.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool darkMode;
  final VoidCallback onThemeChanged;

  const HomeScreen({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseGrouping _grouping = ExpenseGrouping();

  List<Expense> _expenses = [];
  List<MonthSummary> _months = [];

  // Expand/collapse state, keyed so it survives rebuilds triggered by
  // reloading expenses (add/edit/delete) for as long as the app runs.
  final Map<String, bool> _weekExpanded = {};
  final Map<String, bool> _dayExpanded = {};

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final expenses = await ExpenseRepository.instance.getAllExpenses();

    final months = _grouping.groupByMonth(expenses);

    _syncExpandedState(months);

    setState(() {
      _expenses = expenses;
      _months = months;
    });
  }

  String _weekKey(MonthSummary month, WeekSummary week) {
    return "${month.year}-${month.month}-${week.startDate.toIso8601String()}";
  }

  String _dayKey(DateSummary day) => day.date.toIso8601String();

  /// Newest week starts expanded; every other week starts collapsed.
  /// Days start expanded. Only keys not already tracked are initialised,
  /// so a user's manual toggles are preserved across reloads.
  void _syncExpandedState(List<MonthSummary> months) {
    bool isFirstWeek = true;

    for (final month in months) {
      for (final week in month.weeks) {
        final key = _weekKey(month, week);

        if (!_weekExpanded.containsKey(key)) {
          _weekExpanded[key] = isFirstWeek;
        }

        isFirstWeek = false;

        for (final day in week.days) {
          _dayExpanded.putIfAbsent(_dayKey(day), () => true);
        }
      }
    }
  }

  void _toggleWeek(String key) {
    setState(() {
      _weekExpanded[key] = !(_weekExpanded[key] ?? false);
    });
  }

  void _toggleDay(String key) {
    setState(() {
      _dayExpanded[key] = !(_dayExpanded[key] ?? true);
    });
  }

  Future<void> _openAddExpenseScreen() async {
    final Expense? expense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddExpenseScreen(),
      ),
    );

    if (expense != null) {
      await ExpenseRepository.instance.addExpense(expense);
      await _loadExpenses();
    }
  }

  Future<void> _editExpense(Expense expense) async {
    final Expense? updatedExpense = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(
          expense: expense,
        ),
      ),
    );

    if (updatedExpense != null) {
      await ExpenseRepository.instance.updateExpense(
        expense,
        updatedExpense,
      );

      await _loadExpenses();
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Expense"),
          content: Text(
            'Are you sure you want to delete "${expense.reason}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) return;

    await ExpenseRepository.instance.deleteExpense(expense);

    await _loadExpenses();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${expense.reason} deleted"),
      ),
    );
  }

  List<Widget> _buildSlivers() {
    final slivers = <Widget>[];

    for (final month in _months) {
      slivers.add(
        SliverPersistentHeader(
          pinned: true,
          delegate: MonthHeaderDelegate(summary: month),
        ),
      );

      final items = <Widget>[];

      for (final week in month.weeks) {
        final weekKey = _weekKey(month, week);
        final weekExpanded = _weekExpanded[weekKey] ?? false;

        items.add(
          WeekHeader(
            summary: week,
            expanded: weekExpanded,
            onTap: () => _toggleWeek(weekKey),
          ),
        );

        if (weekExpanded) {
          for (final day in week.days) {
            final dayKey = _dayKey(day);
            final dayExpanded = _dayExpanded[dayKey] ?? true;

            items.add(
              DaySection(
                summary: day,
                expanded: dayExpanded,
                onToggle: () => _toggleDay(dayKey),
                onEdit: _editExpense,
                onDelete: _deleteExpense,
              ),
            );
          }
        }
      }

      slivers.add(
        SliverList(
          delegate: SliverChildListDelegate(items),
        ),
      );
    }

    return slivers;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Budget Tracker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: "Export",
            onPressed: () {
              if (_expenses.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("No expenses to export."),
                  ),
                );
                return;
              }

              showModalBottomSheet(
                context: context,
                builder: (_) {
                  return SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.table_chart),
                          title: const Text(
                            "Export as Excel (.xlsx)",
                          ),
                          onTap: () async {
                            Navigator.pop(context);

                            await ExportService.instance
                                .exportExcel(_expenses);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.picture_as_pdf),
                          title: const Text(
                            "Export as PDF",
                          ),
                          onTap: () async {
                            Navigator.pop(context);

                            await ExportService.instance
                                .exportPdf(_expenses);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          IconButton(
            onPressed: widget.onThemeChanged,
            icon: Icon(
              widget.darkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: _expenses.isEmpty
          ? const Center(
              child: Text(
                "No expenses yet.\nTap + to add one.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20),
              ),
            )
          : CustomScrollView(
              slivers: _buildSlivers(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpenseScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}
