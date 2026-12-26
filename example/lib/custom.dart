// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main() => runApp(const ParkGuide(japanese: bool.fromEnvironment('JA')));

const _surface = Color(0xff1e3047);
const _mint = Color(0xff73e6cb);
const _apricot = Color(0xffffb58c);

// この例では施設と端末のタイムゾーンが同じと仮定する。
String _clock(DateTime instant) {
  final time = instant.toLocal();
  return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
}

/// A theme park guide with a custom result card and an optional filter.
class ParkGuide extends StatefulWidget {
  /// Set [japanese] to use the Japanese sample labels.
  const ParkGuide({super.key, this.japanese = false});

  /// Whether to display Japanese labels.
  final bool japanese;

  @override
  State<ParkGuide> createState() => _ParkGuideState();
}

class _ParkGuideState extends State<ParkGuide> {
  int _departure = 20;
  bool _onlyAvailable = false;

  @override
  Widget build(BuildContext context) {
    final ja = widget.japanese;
    DateTime at(int minutes) => DateTime(2027, 4, 5, 16, minutes);
    Venue ride(String id, int walk, int wait, int duration, int cutoff) =>
        Venue(
            id: id,
            travelMinutes: walk,
            waitMinutes: wait,
            serviceMinutes: duration,
            windows: [
              VisitWindow(
                  opens: DateTime(2027, 4, 5, 9),
                  lastEntry: at(cutoff),
                  closes: DateTime(2027, 4, 5, 17)),
            ]);

    final rides = [
      ride(ja ? '空中トラム' : 'Sky tram', 5, 5, 8, 40),
      ride(ja ? '大観覧車' : 'Ferris wheel', 8, 10, 12, 40),
      ride(ja ? '湖上クルーズ' : 'Lake cruise', 12, 5, 15, 30),
    ];
    final icons = {
      rides[0].id: Icons.tram_outlined,
      rides[1].id: Icons.attractions_outlined,
      rides[2].id: Icons.directions_boat_outlined,
    };
    final visits =
        findVisits(rides, now: at(_departure), includeMisses: !_onlyAvailable);

    // サンプルのMaterialAppの内側で、タップした行の到着予定を表示する。
    final list = Builder(
        builder: (context) => VisitList(
              visits: visits,
              empty: Center(
                  child: Text(ja ? '出発を早めてみてください' : 'Try leaving earlier.')),
              itemBuilder: (_, visit) => _rideCard(visit, icons[visit.id]!),
              onSelected: (visit) {
                final arrival = _clock(visit.arrival);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(
                      content: Text(ja
                          ? '${visit.id}に$arrival到着予定'
                          : '${visit.id} · Arrive at $arrival')));
              },
            ));

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(ja ? 'アトラクション' : 'Attractions',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(ja ? '出発' : 'Leave at'),
              for (final minute in [5, 20, 55])
                ChoiceChip(
                  label: Text(_clock(at(minute))),
                  selected: _departure == minute,
                  showCheckmark: false,
                  selectedColor: _mint,
                  backgroundColor: _surface,
                  labelStyle: TextStyle(
                      color: _departure == minute
                          ? const Color(0xff102130)
                          : Colors.white),
                  onSelected: (_) => setState(() => _departure = minute),
                ),
            ]),
        Row(children: [
          Expanded(child: Text(ja ? '間に合うものだけ' : 'Only rides that fit')),
          Switch(
              value: _onlyAvailable,
              onChanged: (value) => setState(() => _onlyAvailable = value)),
        ]),
        const SizedBox(height: 8),

        // VisitListがスクロールできるように残りの高さを渡す。
        Expanded(child: list),
      ],
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: _mint,
        scaffoldBackgroundColor: const Color(0xff101c2c),
      ),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(padding: const EdgeInsets.all(16), child: content),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rideCard(Visit visit, IconData icon) {
    final ja = widget.japanese;
    final color = visit.canFinish ? _mint : _apricot;
    final message = switch (visit.reason) {
      VisitReason.ok => ja
          ? '${_clock(visit.latestDeparture!)}までに出発'
          : 'Leave by ${_clock(visit.latestDeparture!)}',
      VisitReason.entryClosed => ja ? '受付に間に合いません' : 'Too late for entry',
      VisitReason.queueTooLong => ja ? '開始時刻に間に合いません' : 'Queue too long',
      VisitReason.finishTooLate =>
        ja ? '閉園までに終わりません' : 'Finishes after closing',
      VisitReason.noWindow => ja ? '営業時間が未設定です' : 'No hours listed',
    };
    // 背景をInkで描き、VisitListが付けるタップ時の波紋を見せる。
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Ink(
        decoration: BoxDecoration(
            color: _surface, borderRadius: BorderRadius.circular(18)),
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: color,
              foregroundColor: const Color(0xff102130),
              child: Icon(icon)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(visit.id,
                    style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(message,
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w600)),
              ])),
          const Icon(Icons.chevron_right, color: Colors.white70),
        ]),
      ),
    );
  }
}
