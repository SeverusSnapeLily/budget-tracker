import 'package:flutter/material.dart';
import '../widgets/week_section.dart';
import '../models/expense.dart';
import '../repositories/expense_repository.dart';
import '../services/budget_calculator.dart';
import '../services/expense_grouping.dart';
import '../services/export_service.dart';
import '../widgets/date_section.dart';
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
  final BudgetCalculator _calculator = BudgetCalculator();
  final ExpenseGrouping _grouping = ExpenseGrouping();

  List<Expense> _expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final expenses =
        await ExpenseRepository.instance.getAllExpenses();

    setState(() {
      _expenses = expenses;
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
    final Expense? updatedExpense =
        await Navigator.push<Expense>(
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

  Widget _buildSummary(DailyBudgetSummary summary) {
    Widget summaryRow(
      String a,
      String b,
      String c,
    ) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            a,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            b,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            c,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    return Card(
      margin: const EdgeInsets.all(12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            summaryRow(
              "🟩 ₹${summary.dailyGreen}",
              "🟨 ₹${summary.dailyYellow}",
              "🟥 ₹${summary.dailyRed}",
            ),
            const SizedBox(height: 14),
            summaryRow(
              "🟧 ₹${summary.dailyTotal}",
              "🟦 ₹${summary.weeklyTotal}",
              "🟪 ₹${summary.monthlyTotal}",
            ),
            const Divider(height: 28),
            summaryRow(
              "M🟩 ₹${summary.monthlyGreen}",
              "M🟨 ₹${summary.monthlyYellow}",
              "M🟥 ₹${summary.monthlyRed}",
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _calculator.calculate(
      _expenses,
      DateTime.now(),
    );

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
              widget.darkMode
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummary(summary),
          Expanded(
            child: _expenses.isEmpty
                ? const Center(
                    child: Text(
                      "No expenses yet.\nTap + to add one.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20),
                    ),
                  )
                : Builder(
                    builder: (context) {
                      final weeks =
                          _grouping.groupByWeek(_expenses);               

                      final children = <Widget>[];                

                      for (final week in weeks) {
                        children.add(
                          WeekSection(
                            summary: week,
                          ),
                        );                

                        final groupedDays =
                            _grouping.groupByDate(
                              week.expenses,
                            );                

                        final dates =
                            groupedDays.keys.toList()
                              ..sort(
                                (a, b) => b.compareTo(a),
                              );                

                        for (final date in dates) {
                          children.add(
                            DateSection(
                              date: date,
                              expenses: groupedDays[date]!,
                              onEdit: _editExpense,
                              onDelete: _deleteExpense,
                            ),
                          );
                        }
                      }               

                      return ListView(
                        children: children,
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpenseScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}