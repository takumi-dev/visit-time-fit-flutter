import 'dart:convert';
import 'dart:io';
// Support Flutter 3.24 as well as newer SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

DateTime m(int n) =>
    DateTime.fromMillisecondsSinceEpoch(n * 60000, isUtc: true);
void main() {
  final rows =
      jsonDecode(File('test/parity.json').readAsStringSync()) as List<dynamic>;
  for (final (i, raw) in rows.indexed) {
    test('shared case $i', () {
      final r = raw as List<dynamic>;
      int val(int j) => r[j] as int;
      final v = evaluateVisit(
          Venue(
              id: 'X',
              windows: [
                VisitWindow(
                    opens: m(val(1)),
                    closes: m(val(2)),
                    lastEntry: m(val(3)),
                    lastStart: m(val(4)))
              ],
              travelMinutes: val(5),
              waitMinutes: val(6),
              serviceMinutes: val(7),
              bufferMinutes: val(8)),
          now: m(val(0)));
      expect(v.reason.code, r[9]);
      expect(v.latestDeparture, r[10] == null ? null : m(val(10)));
      expect(v.finish, m(val(11)));
    });
  }
  Venue place(String id, int travel) =>
      Venue(id: id, travelMinutes: travel, serviceMinutes: 10, windows: [
        VisitWindow(opens: m(0), closes: m(60)),
        VisitWindow(opens: m(100), closes: m(130))
      ]);
  test('split shifts, ties and validation', () {
    final results =
        findVisits([place('B', 5), place('A', 5), place('C', 120)], now: m(50));
    expect(results.map((e) => e.id), ['B', 'A']);
    expect(results.first.windowIndex, 1);
    expect(() => evaluateVisit(place('x', -1)), throwsArgumentError);
  });
  testWidgets('tap, custom label, empty state', (tester) async {
    String? id;
    final v = evaluateVisit(place('Hall', 10), now: m(0));
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        home: Scaffold(
            body: VisitList(visits: [v], onSelected: (r) => id = r.id))));
    await tester.tap(find.text('Hall'));
    expect(id, 'Hall');
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        home: Scaffold(
            body: VisitList(
                visits: [v],
                itemBuilder: (context, r) => Text('Visit ${r.id}')))));
    expect(find.text('Visit Hall'), findsOneWidget);
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData(splashFactory: NoSplash.splashFactory),
        home: Scaffold(body: VisitList(visits: []))));
    expect(find.text('No visits available'), findsOneWidget);
  });
}
