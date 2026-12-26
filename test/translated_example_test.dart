import 'package:flutter_test/flutter_test.dart';
import '../example/lib/translated.dart';

void main() {
  testWidgets('Japanese tiles show check-in cutoffs and localized labels',
      (tester) async {
    await tester.pumpWidget(const TranslatedCounters());

    expect(find.text('16:20に出発'), findsOneWidget);
    expect(find.text('受付 16:45まで・16:30までに出発'), findsOneWidget);
    expect(find.text('受付 17:10まで・16:55までに出発'), findsOneWidget);
    expect(find.text('受付 16:30まで・16:40着で受付に間に合いません'), findsOneWidget);

    // 終了見込み順に並び、間に合わない市民会館は最後になる。
    final library = tester.getTopLeft(find.text('図書館')).dy;
    final west = tester.getTopLeft(find.text('西口窓口')).dy;
    final civic = tester.getTopLeft(find.text('市民会館')).dy;
    expect(library < west && west < civic, isTrue);
  });
}
