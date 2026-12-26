// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visit_time_fit/visit_time_fit.dart';
import '../example/lib/custom.dart';

void main() {
  for (final ja in [false, true]) {
    testWidgets('custom cards show deadlines, selection and empty state ($ja)',
        (tester) async {
      tester.view.physicalSize = const Size(375, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ParkGuide(japanese: ja));
      await tester.pumpAndSettle();

      expect(find.text(ja ? '16:35までに出発' : 'Leave by 16:35'), findsOneWidget);
      expect(find.text(ja ? '16:30までに出発' : 'Leave by 16:30'), findsOneWidget);
      expect(
          find.text(ja ? '受付に間に合いません' : 'Too late for entry'), findsOneWidget);
      final tram = find.text(ja ? '空中トラム' : 'Sky tram');
      await tester.tap(tram);
      await tester.pumpAndSettle();
      expect(find.textContaining('16:25'), findsOneWidget);

      // 絞り込み後も出発時刻を変えると同じ一覧が再計算される。
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      int count() =>
          tester.widget<VisitList>(find.byType(VisitList)).visits.length;
      expect(count(), 2);
      await tester.tap(find.text('16:55'));
      await tester.pumpAndSettle();
      expect(find.text(ja ? '出発を早めてみてください' : 'Try leaving earlier.'),
          findsOneWidget);
      await tester.tap(find.text('16:05'));
      await tester.pumpAndSettle();
      expect(count(), 3);
    });
  }
}
