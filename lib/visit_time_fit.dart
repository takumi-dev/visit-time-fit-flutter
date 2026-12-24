// Support Flutter 3.24 as well as newer SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'visit.dart';
export 'visit.dart';

/// A scrollable result list with optional localized tiles.
class VisitList extends StatelessWidget {
  /// Ordered results to display.
  final List<Visit> visits;

  /// Optional custom tile, useful for localized labels.
  final Widget Function(BuildContext, Visit)? itemBuilder;

  /// Callback invoked on tapping a result.
  final ValueChanged<Visit>? onSelected;

  /// Widget to show when there are no results.
  final Widget empty;

  /// Render the supplied visits in a scrolling list.
  const VisitList(
      {super.key,
      required this.visits,
      this.itemBuilder,
      this.onSelected,
      this.empty = const Center(child: Text('No visits available'))});
  @override
  Widget build(BuildContext context) {
    if (visits.isEmpty) return empty;
    return ListView.builder(
        itemCount: visits.length,
        itemBuilder: (context, i) {
          final v = visits[i];
          final custom = itemBuilder?.call(context, v);
          final select = onSelected == null ? null : () => onSelected!(v);
          if (custom != null)
            return select == null
                ? custom
                : InkWell(onTap: select, child: custom);
          final label = v.canFinish
              ? 'Leave within ${v.slackMinutes!.floor()} min'
              : switch (v.reason) {
                  VisitReason.entryClosed => 'Last entry has passed',
                  VisitReason.queueTooLong =>
                    'Queue exceeds the start deadline',
                  VisitReason.finishTooLate => 'Too late to finish',
                  _ => 'No service window'
                };
          return ListTile(
              onTap: select,
              leading: Icon(
                  v.canFinish ? Icons.check_circle_outline : Icons.schedule),
              title: Text(v.id),
              subtitle: Text(label));
        });
  }
}
