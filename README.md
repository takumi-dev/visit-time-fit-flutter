# Visit Time Fit for Flutter

Visit Time Fit helps your Flutter app answer “If I leave now, where can I get this done?” It accounts for travel, waiting and service time. Use `VisitList` to show **how long you can wait before leaving** or why you would miss a deadline.

[Try it now](https://takumi-dev.github.io/visit-time-fit-flutter/) · [Custom designs](#customizing-visitlist) · [Use cases](#who-can-use-it) · [Copy the example](example/) · [日本語ガイド](README.ja.md) · [MIT](LICENSE)

## Example · Which counters can you use if you leave at 16:20?

Three counters offer the same service. You only need to visit one. At each counter, expect a **5-minute wait** followed by **15 minutes of service**. You supply the travel estimates, so no maps or location access are required.

| Counter | Travel | Last entry | Closing | If you leave at 16:20 | Leave by |
| --- | --- | --- | --- | --- | --- |
| Library | 10 min | 16:45 | 17:00 | Arrive 16:30 → finish 16:50 | 16:30 |
| West desk | 15 min | 17:10 | 17:30 | Arrive 16:35 → finish 16:55 | 16:55 |
| Civic hall | 20 min | 16:30 | 17:00 | Arrive 16:40 → 10 min late for entry | 16:10 |

### Compare the two departures in Flutter

![At 16:20, only Library and West desk are possible. At 16:05, Civic hall is also possible with five minutes to spare.](docs/visit-list.png)

- **At 16:20**, you finish earliest at the library. “Leave within 10 minutes” means you could delay departure until 16:30 and still finish right at closing time, 17:00.
- **At 16:05**, Civic hall is also an option. You arrive at 16:25, wait five minutes and finish at 16:45. The last time you can leave is 16:10, which gets you there exactly at the 16:30 check-in cutoff.

In the [demo](https://takumi-dev.github.io/visit-time-fit-flutter/?lang=en), select **Compare 16:20 and 16:05** to see arrival and finish times for both departures.

## Who can use it?

| Team | Example |
| --- | --- |
| Municipal service apps | Order branches by projected finish and show how soon residents need to leave. |
| Theme park and amusement venue apps | Account for walking and queues, then distinguish available rides from closed queues with icons. |
| Event company apps | Show activities that fit before the next performance and open the venue map on a tap. |
| Museum and visitor guide apps | Explain whether visitors would miss admission or run out of time to see the exhibit. |
| Shopping center apps | List pickup desks visitors can reach in time and show next-day instructions if none qualify. |

Use `itemBuilder` for icons and labels and `onSelected` for navigation. Omit `includeMisses` and supply an `empty` widget to show instructions when no visit fits.

## Quick start

Flutter 3.24+ and Dart 3.5+. Run `flutter pub get` after editing pubspec.yaml.

```yaml
dependencies:
  visit_time_fit:
    git:
      url: https://github.com/takumi-dev/visit-time-fit-flutter.git
      ref: v0.1.0
```

For a checkout next to the app, replace the entire `git` entry with `path: ../visit-time-fit-flutter` and run `flutter pub get`.

Save the code below as `lib/main.dart` in a sample app and run `flutter run` for the screen on the left. Change `today(16, 20)` to `today(16, 5)` for the screen on the right.

Pass `includeMisses: true` to `findVisits` to keep missed counters in the list. The `itemBuilder` in `VisitList` uses `slackMinutes` to show how long you can delay departure and `reason` to explain missed deadlines.

```dart
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main() {
  DateTime today(int hour, int minute) => DateTime(2027, 4, 5, hour, minute);
  Venue counter(String name, int travel, DateTime deadline, DateTime closing) =>
      Venue(
        id: name, travelMinutes: travel, waitMinutes: 5, serviceMinutes: 15,
        windows: [VisitWindow(
          opens: today(9, 0), lastEntry: deadline, closes: closing,
        )],
      );

  final now = today(16, 20);
  final time = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
  final visits = findVisits([
    counter('Civic hall', 20, today(16, 30), today(17, 0)),
    counter('Library', 10, today(16, 45), today(17, 0)),
    counter('West desk', 15, today(17, 10), today(17, 30)),
  ], now: now, includeMisses: true);

  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Scaffold(
    appBar: AppBar(title: Text('Leave at $time'), backgroundColor: Colors.blue.shade50),
    body: VisitList(
      visits: visits,
      itemBuilder: (_, visit) => ListTile(
        leading: visit.canFinish
            ? const Icon(Icons.check_circle_outline, color: Colors.teal)
            : const Icon(Icons.schedule, color: Colors.deepOrange),
        title: Text(visit.id),
        subtitle: Text(switch (visit.reason) {
          VisitReason.ok => 'Leave within ${visit.slackMinutes!.floor()} minutes',
          VisitReason.entryClosed => 'Too late for check-in',
          VisitReason.queueTooLong => 'Queue too long',
          VisitReason.finishTooLate => 'Too late to finish',
          VisitReason.noWindow => 'No opening hours',
        }),
      ),
    ),
  )));
}
```

## Customizing VisitList

Keep the same `findVisits` calculation and change what `VisitList` renders. The two examples below use the same list widget.

| Municipal counters | Theme park guide |
| --- | --- |
| <img src="docs/counter-cards.png" width="320" alt="Light cards show time left to depart for Library and West desk. Civic hall is too late."> | <img src="docs/park-guide.png" width="320" alt="Dark ride cards show the latest departure for each available ride and a missed entry for Lake cruise."> |

### Change the look of each row

In the quick start above, replace the entire `itemBuilder` argument, including the original `ListTile`, with this code. Set `Card.color` for the background, `accent` for the icon and subtitle, and `borderRadius` for the corners. Keep the text so that the status is clear without color.

```dart
itemBuilder: (context, visit) {
  final ok = visit.canFinish;
  final accent = ok ? const Color(0xff1756a0) : const Color(0xff9d421b);
  return Card(
    margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
    color: ok ? const Color(0xffeaf3ff) : const Color(0xffffeee4),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      leading: Icon(ok ? Icons.check_circle : Icons.schedule, color: accent),
      title: Text(visit.id, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        ok ? 'Leave within ${visit.slackMinutes!.floor()} minutes' : 'Too late for this visit',
        style: TextStyle(color: accent),
      ),
    ),
  );
},
```

For a translated version, [example/lib/translated.dart](example/lib/translated.dart) uses `itemBuilder` to show Japanese labels with each counter's check-in cutoff from the window chosen by `windowIndex`. Run it with `flutter run -t lib/translated.dart` from `example`.

### Build an interactive ride guide

The [runnable park guide](example/lib/custom.dart) uses a custom row called `_rideCard`. Change `_surface`, `_mint` and `_apricot` for your palette and edit `icons` to give each ride its own symbol. These commands run the example from the repository root using Flutter 3.50.1 with FVM.

```sh
cd example
fvm spawn 3.50.1 pub get
fvm spawn 3.50.1 run -d chrome -t lib/custom.dart
```

- **Change the departure time.** At 16:20, the tram and Ferris wheel fit. The cruise misses last entry. The card uses `latestDeparture` for a viable ride and `reason` to explain a miss.
- **Tap a card.** `onSelected` receives the selected `Visit`. The example shows the projected arrival in a `SnackBar`. You can open a map or detail screen here.
- **Try the empty state.** Enable **Only rides that fit** and select 16:55. With `includeMisses: false`, the list has no results and shows `empty`. Switch to 16:05 to see all three rides.

When placing `VisitList` inside a `Column`, wrap it in `Expanded` to give it a bounded height. Result times are UTC. The example uses `toLocal()` because it assumes the device and the park share a time zone.

## Check a start deadline after queueing

Five minutes of travel and six minutes of waiting put the start one minute past the deadline. Set `waitMinutes` to five and `canFinish` becomes true. Both `waitMinutes` and `bufferMinutes` default to zero.

- `reason.code` distinguishes `ok`, `entry-closed`, `queue-too-long`, `finish-too-late` and `no-window`.
- `windowIndex` is the zero-based index of the selected window. Read `arrival`, `admission`, `start` and `finish` for each stage, and `latestDeparture` for the last feasible departure. Without a window, all these times except arrival are null.

In Dart, compare `visit.reason == VisitReason.queueTooLong` to handle that case.

To try the calculation alone, save this as `example.dart` in the app and run `dart run example.dart`.

```dart
import 'package:visit_time_fit/visit.dart';

void main() {
  final now = DateTime.utc(2027, 4, 5, 9);
  final venue = Venue(
    id: 'desk', travelMinutes: 5, waitMinutes: 6, serviceMinutes: 10,
    windows: [
      VisitWindow(
        opens: now,
        lastStart: now.add(const Duration(minutes: 10)),
        closes: now.add(const Duration(hours: 1)),
      ),
    ],
  );
  final visit = evaluateVisit(venue, now: now);
  print([visit.canFinish, visit.reason.code].join(' ')); // => false queue-too-long
}
```

## How it works

Use one window per continuous service period. Supply absolute instants for each date, including the next date for overnight closing. Resolve local time zones and holidays in the host. Minutes are nonnegative integers. Calculate travel and waiting estimates using any provider.

The [overnight example](example/lib/overnight.dart) closes at 01:00 on the next date. It writes every instant with an explicit `+09:00` offset, such as `DateTime.parse('2027-04-06T01:00+09:00')`, and formats results in venue time, so the output does not depend on the device time zone. Run it with `flutter run -t lib/overnight.dart` from `example`.

1. Arrival is departure plus travel. Early arrivals wait for opening.
2. Join the queue by `lastEntry`. Begin service by `lastStart`. Both default to closing.
3. Finish plus the optional buffer must fit before or at closing. The buffer does not change the displayed finish.
4. Pick the earliest successful finish. If all fail, explain the closest miss. The latest departure is null for a window that can never fit the visit. The slack is the time you can delay departure.

The list excludes misses by default. Set `includeMisses` for diagnostics or provide `compare` for custom ordering. Closed windows, missed entry, queue overrun and late finish have distinct reasons. Input order is preserved for ties. This is an estimate, not a reservation. The two implementations share the same millisecond test cases in test/parity.json.

Import `package:visit_time_fit/visit.dart` for the calculation API. Result times are UTC. `VisitList` accepts `itemBuilder`, `empty` and `onSelected`. Pass a bounded height or use Expanded inside a Column. The demo runs the Dart model compiled to JavaScript. Use the example to try Material tiles. A [TypeScript version](https://github.com/takumi-dev/visit-time-fit) is also available.

## Run locally

Download [docs/index.html](docs/index.html) and open it directly, even offline. Adjust the inputs and select **Copy code** to reproduce the result. The page runs the compiled library with fictional examples. It sends no form data anywhere.

From a checkout, run the following commands.

```sh
flutter pub get
dart analyze --fatal-infos
flutter test
dart tool/build_demo.dart
cd example && flutter run -d chrome
```

[Contribute a test or example](CONTRIBUTING.md) · [Changes](CHANGELOG.md)
