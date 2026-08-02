import 'package:flutter/material.dart';

import '../models/month_summary.dart';
import 'month_header.dart';

/// Pins a [MonthHeader] to the top of the viewport for the duration of
/// its month's content. Stacking one of these per month in a
/// [CustomScrollView] is what gives the "automatically switches when
/// entering a new month" behaviour: each pinned header stays put until
/// the next month's header scrolls up and takes its place.
class MonthHeaderDelegate extends SliverPersistentHeaderDelegate {
  static const double _height = 98;

  final MonthSummary summary;

  MonthHeaderDelegate({required this.summary});

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      elevation: overlapsContent ? 4 : 0,
      color: Theme.of(context).colorScheme.surface,
      child: MonthHeader(summary: summary),
    );
  }

  @override
  bool shouldRebuild(covariant MonthHeaderDelegate oldDelegate) {
    return oldDelegate.summary.year != summary.year ||
        oldDelegate.summary.month != summary.month ||
        oldDelegate.summary.total != summary.total ||
        oldDelegate.summary.green != summary.green ||
        oldDelegate.summary.yellow != summary.yellow ||
        oldDelegate.summary.red != summary.red;
  }
}
