import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/month_summary.dart';
import '../utils/currency_formatter.dart';

/// Renders a prepared [MonthSummary]. Performs no calculation itself.
class MonthHeader extends StatelessWidget {
  final MonthSummary summary;

  const MonthHeader({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat("MMMM yyyy").format(summary.monthStart),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                CurrencyFormatter.rupees(summary.total),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
    );
  }
}
