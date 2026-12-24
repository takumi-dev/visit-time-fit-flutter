// Support Flutter 3.24 as well as newer SDKs.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main() {
  final now = DateTime.utc(2027, 4, 5, 16, 20);
  final window = VisitWindow(
      opens: DateTime.utc(2027, 4, 5, 9),
      lastEntry: DateTime.utc(2027, 4, 5, 16, 45),
      closes: DateTime.utc(2027, 4, 5, 17));
  final visits = findVisits([
    for (final pair in [('Library', 10), ('Civic hall', 30)])
      Venue(
          id: pair.$1,
          travelMinutes: pair.$2,
          waitMinutes: 5,
          serviceMinutes: 15,
          windows: [window]),
  ], now: now, includeMisses: true);
  runApp(MaterialApp(
      home: Scaffold(
          appBar: AppBar(title: const Text('Nearby services')),
          body: VisitList(visits: visits))));
}
