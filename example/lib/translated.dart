// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main() => runApp(const TranslatedCounters());

// この例では施設と端末のタイムゾーンが同じと仮定する。
String _clock(DateTime instant) {
  final time = instant.toLocal();
  return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
}

DateTime _today(int hour, int minute) => DateTime(2027, 4, 5, hour, minute);

Venue _counter(String name, int travel, DateTime lastEntry, DateTime closes) =>
    Venue(
        id: name,
        travelMinutes: travel,
        waitMinutes: 5,
        serviceMinutes: 15,
        windows: [
          VisitWindow(
              opens: _today(9, 0), lastEntry: lastEntry, closes: closes),
        ]);

/// Municipal counters with Japanese tiles that show each check-in cutoff.
class TranslatedCounters extends StatelessWidget {
  /// Show the counters for a 16:20 departure.
  const TranslatedCounters({super.key});

  @override
  Widget build(BuildContext context) {
    final now = _today(16, 20);
    final counters = [
      _counter('市民会館', 20, _today(16, 30), _today(17, 0)),
      _counter('図書館', 10, _today(16, 45), _today(17, 0)),
      _counter('西口窓口', 15, _today(17, 10), _today(17, 30)),
    ];
    final visits = findVisits(counters, now: now, includeMisses: true);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: Text('${_clock(now)}に出発')),
        body: VisitList(
          visits: visits,
          empty: const Center(child: Text('行ける窓口がありません')),
          itemBuilder: (_, visit) => _tile(
              visit, counters.firstWhere((counter) => counter.id == visit.id)),
        ),
      ),
    );
  }

  Widget _tile(Visit visit, Venue counter) {
    // 選ばれた時間帯の受付終了時刻を表示する。未指定なら閉館時刻。
    final window =
        visit.windowIndex == null ? null : counter.windows[visit.windowIndex!];
    final checkIn = window == null
        ? '受付時間なし'
        : '受付 ${_clock(window.lastEntry ?? window.closes)}まで';
    final message = switch (visit.reason) {
      VisitReason.ok => '${_clock(visit.latestDeparture!)}までに出発',
      VisitReason.entryClosed => '${_clock(visit.arrival)}着で受付に間に合いません',
      VisitReason.queueTooLong => '待ち時間が長く手続きを始められません',
      VisitReason.finishTooLate => '閉館までに終わりません',
      VisitReason.noWindow => '営業時間が未設定です',
    };
    return ListTile(
      leading: visit.canFinish
          ? const Icon(Icons.check_circle_outline, color: Colors.teal)
          : const Icon(Icons.schedule, color: Colors.deepOrange),
      title: Text(visit.id),
      subtitle: Text('$checkIn・$message'),
    );
  }
}
