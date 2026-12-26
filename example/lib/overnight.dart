// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main() => runApp(const OvernightGuide());

/// The venues' UTC offset. Every instant below is written with it, so the
/// result does not depend on the device time zone.
const venueOffset = Duration(hours: 9);

/// Parse a venue wall-clock time such as `2027-04-06T01:00`.
DateTime venueTime(String local) => DateTime.parse('$local+09:00');

/// Format an instant in venue time, marking times on the next date.
String venueClock(DateTime instant, {required DateTime departure}) {
  final time = instant.toUtc().add(venueOffset);
  final day = departure.toUtc().add(venueOffset);
  final next = time.day != day.day ? ' (+1 day)' : '';
  return '${time.hour}:${time.minute.toString().padLeft(2, '0')}$next';
}

/// Late-night counters whose hours run past midnight.
class OvernightGuide extends StatelessWidget {
  /// Create the overnight example.
  const OvernightGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final now = venueTime('2027-04-05T23:40');
    final visits = findVisits([
      // Closes at 01:00 on the next date. Use one window for the whole night.
      Venue(
          id: 'Night clinic',
          travelMinutes: 15,
          waitMinutes: 10,
          serviceMinutes: 20,
          windows: [
            VisitWindow(
                opens: venueTime('2027-04-05T18:00'),
                lastEntry: venueTime('2027-04-06T00:30'),
                closes: venueTime('2027-04-06T01:00')),
          ]),
      Venue(
          id: 'Night pharmacy',
          travelMinutes: 20,
          serviceMinutes: 5,
          windows: [
            VisitWindow(
                opens: venueTime('2027-04-05T20:00'),
                closes: venueTime('2027-04-06T02:00')),
          ]),
      // Closes before midnight, so the visit cannot finish in time.
      Venue(
          id: 'Station desk',
          travelMinutes: 10,
          serviceMinutes: 10,
          windows: [
            VisitWindow(
                opens: venueTime('2027-04-05T07:00'),
                closes: venueTime('2027-04-05T23:50')),
          ]),
    ], now: now, includeMisses: true);

    String clock(DateTime instant) => venueClock(instant, departure: now);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: Text('Leave at ${clock(now)} (UTC+09:00)')),
        body: VisitList(
          visits: visits,
          itemBuilder: (_, visit) => ListTile(
            leading: Icon(
                visit.canFinish ? Icons.nightlight_outlined : Icons.schedule),
            title: Text(visit.id),
            subtitle: Text(visit.canFinish
                ? 'Finish ${clock(visit.finish!)} · '
                    'Leave by ${clock(visit.latestDeparture!)}'
                : switch (visit.reason) {
                    VisitReason.entryClosed => 'Too late for entry',
                    VisitReason.queueTooLong => 'Queue too long',
                    VisitReason.finishTooLate => 'Finishes after closing',
                    _ => 'No hours listed',
                  }),
          ),
        ),
      ),
    );
  }
}
