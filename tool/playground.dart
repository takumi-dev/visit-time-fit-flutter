import 'dart:convert';
import 'dart:js_interop';
import '../lib/visit.dart';

@JS('registerDemo')
external void registerDemo(JSFunction callback);
DateTime instant(int n) => DateTime.fromMillisecondsSinceEpoch(n, isUtc: true);
void main() {
  registerDemo(((JSString input) {
    final a = jsonDecode(input.toDart) as Map<String, dynamic>;
    final v = evaluateVisit(
        Venue(
            id: a['id'] as String,
            travelMinutes: a['travelMinutes'] as int,
            waitMinutes: a['waitMinutes'] as int,
            serviceMinutes: a['serviceMinutes'] as int,
            bufferMinutes: a['bufferMinutes'] as int,
            windows: [
              for (final w in (a['windows'] as List<dynamic>)
                  .cast<Map<String, dynamic>>())
                VisitWindow(
                    opens: instant(w['opens'] as int),
                    closes: instant(w['closes'] as int),
                    lastEntry: instant(w['lastEntry'] as int))
            ]),
        now: instant(a['now'] as int));
    return jsonEncode({
      'id': v.id,
      'arrival': v.arrival.millisecondsSinceEpoch,
      'canFinish': v.canFinish,
      'reason': v.reason.code,
      'finish': v.finish?.millisecondsSinceEpoch,
      'latestDeparture': v.latestDeparture?.millisecondsSinceEpoch
    }).toJS;
  }).toJS);
}
