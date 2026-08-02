import 'package:flutter/material.dart';

import '../models/week_summary.dart';

class WeekSection extends StatelessWidget {
  final WeekSummary summary;

  const WeekSection({
    super.key,
    required this.summary,
  });

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      color: Theme.of(context)
          .colorScheme
          .primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "${_formatDate(summary.startDate)} - "
                  "${_formatDate(summary.endDate)}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context)
                        .colorScheme
                        .onPrimaryContainer,
                  ),
                ),
              ),

              Text(
                "₹${summary.total}",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context)
                      .colorScheme
                      .onPrimaryContainer,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              Text(
                "🟩 ₹${summary.green}",
              ),

              const SizedBox(width: 16),

              Text(
                "🟨 ₹${summary.yellow}",
              ),

              const SizedBox(width: 16),

              Text(
                "🟥 ₹${summary.red}",
              ),
            ],
          ),
        ],
      ),
    );
  }
}