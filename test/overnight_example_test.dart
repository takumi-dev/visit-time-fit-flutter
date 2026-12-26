import 'package:flutter_test/flutter_test.dart';
import 'package:visit_time_fit/visit_time_fit.dart';
import '../example/lib/overnight.dart';

void main() {
  testWidgets('overnight window closes after midnight with an explicit offset',
      (tester) async {
    await tester.pumpWidget(const OvernightGuide());
    await tester.pumpAndSettle();

    expect(find.text('Leave at 23:40 (UTC+09:00)'), findsOneWidget);
    expect(find.text('Finish 0:05 (+1 day) · Leave by 1:35 (+1 day)'),
        findsOneWidget);
    expect(find.text('Finish 0:25 (+1 day) · Leave by 0:15 (+1 day)'),
        findsOneWidget);
    expect(find.text('Finishes after closing'), findsOneWidget);

    // Results are UTC instants: 00:05 at +09:00 is 15:05 UTC on April 5.
    final visits = tester.widget<VisitList>(find.byType(VisitList)).visits;
    expect(visits.map((v) => v.id),
        ['Night pharmacy', 'Night clinic', 'Station desk']);
    expect(visits.first.finish, DateTime.utc(2027, 4, 5, 15, 5));
    expect(visits[1].latestDeparture, DateTime.utc(2027, 4, 5, 15, 15));
    expect(visits.last.reason, VisitReason.finishTooLate);
  });
}
