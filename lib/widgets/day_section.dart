import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/date_summary.dart';
import '../models/expense.dart';
import '../utils/currency_formatter.dart';

/// Renders a prepared [DateSummary]. Tapping the header toggles the
/// collapsed state; when collapsed, the expense list is hidden and only
/// the day's totals remain visible.
class DaySection extends StatelessWidget {
  final DateSummary summary;
  final bool expanded;
  final VoidCallback onToggle;

  final Function(Expense) onEdit;
  final Function(Expense) onDelete;

  const DaySection({
    super.key,
    required this.summary,
    required this.expanded,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  String _formatDate(DateTime date) {
    return DateFormat("dd/MM/yyyy (EEE)").format(date);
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
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            color: theme.colorScheme.surfaceContainerHighest,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      expanded ? Icons.expand_more : Icons.chevron_right,
                      size: 20,
                      color: theme.colorScheme.onSurface,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _formatDate(summary.date),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      CurrencyFormatter.rupees(summary.total),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text("🟩 ${CurrencyFormatter.rupees(summary.green)}"),
                    const SizedBox(width: 16),
                    Text("🟨 ${CurrencyFormatter.rupees(summary.yellow)}"),
                    const SizedBox(width: 16),
                    Text("🟥 ${CurrencyFormatter.rupees(summary.red)}"),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          ...summary.expenses.map(
            (expense) => Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: ListTile(
                leading: Icon(
                  Icons.circle,
                  color: _categoryColor(expense.category),
                ),
                title: Text(expense.reason),
                subtitle: Text(
                  CurrencyFormatter.rupees(expense.amount),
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
