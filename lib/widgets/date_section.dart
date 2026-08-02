import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/expense.dart';

class DateSection extends StatelessWidget {
  final DateTime date;
  final List<Expense> expenses;

  final Function(Expense) onEdit;
  final Function(Expense) onDelete;

  const DateSection({
    super.key,
    required this.date,
    required this.expenses,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatDate(DateTime date) {
    return DateFormat("dd/MM/yyyy (EEE)").format(date);
  }

  IconData _categoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.green:
      case ExpenseCategory.yellow:
      case ExpenseCategory.red:
        return Icons.circle;
    }
  }

  Color _categoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.green:
        return Colors.green;

      case ExpenseCategory.yellow:
        return Colors.amber;

      case ExpenseCategory.red:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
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

    final total = green + yellow + red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          color: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _formatDate(date),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface,
                      ),
                    ),
                  ),
                  Text(
                    "₹$total",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              Row(
                children: [
                  Text("🟩 ₹$green"),
                  const SizedBox(width: 16),
                  Text("🟨 ₹$yellow"),
                  const SizedBox(width: 16),
                  Text("🟥 ₹$red"),
                ],
              ),
            ],
          ),
        ),

        ...expenses.map(
          (expense) => Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            child: ListTile(
              leading: Icon(
                _categoryIcon(expense.category),
                color: _categoryColor(expense.category),
              ),
              title: Text(expense.reason),
              subtitle: Text(
                "₹${expense.amount}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: "Edit",
                    onPressed: () => onEdit(expense),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    tooltip: "Delete",
                    onPressed: () => onDelete(expense),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}