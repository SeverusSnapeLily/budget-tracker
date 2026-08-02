import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/week_summary.dart';
import '../utils/currency_formatter.dart';

/// Renders a prepared [WeekSummary]. Tapping toggles the collapsed
/// state; the current state is passed in and rendered, never tracked
/// internally, so the caller owns persistence of expand/collapse state.
class WeekHeader extends StatelessWidget {
  final WeekSummary summary;
  final bool expanded;
  final VoidCallback onTap;

  const WeekHeader({
    super.key,
    required this.summary,
    required this.expanded,
    required this.onTap,
  });

  String _formatDate(DateTime date) => DateFormat("d MMM").format(date);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        color: theme.colorScheme.primaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  expanded ? Icons.expand_more : Icons.chevron_right,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    "${_formatDate(summary.startDate)} – "
                    "${_formatDate(summary.endDate)}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                Text(
                  CurrencyFormatter.rupees(summary.total),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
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
    );
  }
}
