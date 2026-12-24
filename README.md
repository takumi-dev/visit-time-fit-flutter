# Visit Time Fit for Flutter

Rank nearby services by arrival, last admission and completion time with a customizable Flutter list.

[Try it now](https://takumi-dev.github.io/visit-time-fit-flutter/) · [Copy the example](example/) · [日本語ガイド](README.ja.md) · [MIT](LICENSE)

受付・終了に間に合う施設を探すFlutterウィジェット。

Pass your own list of places and travel estimates. Use the Dart model alone or show a Flutter list with your own labels. [TypeScript version](https://github.com/takumi-dev/visit-time-fit).

## Quick start

Flutter 3.24+ and Dart 3.5+. Run `flutter pub get` after editing pubspec.yaml.

```yaml
dependencies:
  visit_time_fit:
    git:
      url: https://github.com/takumi-dev/visit-time-fit-flutter.git
      ref: v0.1.0
```

```dart
import 'package:flutter/material.dart';
import 'package:visit_time_fit/visit_time_fit.dart';

void main(){
 final now=DateTime.utc(2027,4,5,16,20);
 final window=VisitWindow(opens:DateTime.utc(2027,4,5,9),lastEntry:DateTime.utc(2027,4,5,16,45),closes:DateTime.utc(2027,4,5,17));
 final visits=findVisits([
 for(final pair in [('Library',10),('Civic hall',30)])
 Venue(id:pair.$1,travelMinutes:pair.$2,waitMinutes:5,serviceMinutes:15,windows:[window]),
 ],now:now,includeMisses:true);
 runApp(MaterialApp(home:Scaffold(appBar:AppBar(title:const Text('Nearby services')),body:VisitList(visits:visits))));
}
```

## How it works

Use one window per continuous service period. Supply absolute instants for each date, including the next date for overnight closing. Resolve local time zones and holidays in the host. Minutes are nonnegative integers. Calculate travel and waiting estimates using any provider.

1. Arrival is departure plus travel. Early arrivals wait for opening.
2. Join the queue by `lastEntry`. Begin service by `lastStart`. Both default to closing.
3. Finish plus the optional buffer must fit before or at closing. The buffer does not change the displayed finish.
4. Pick the earliest successful finish. If all fail, explain the closest miss. The latest departure is null for a window that can never fit the visit. The slack is the time you can delay departure.

The list excludes misses by default. Set `includeMisses` for diagnostics or provide `compare` for custom ordering. Closed windows, missed entry, queue overrun and late finish have distinct reasons. Input order is preserved for ties. This is an estimate, not a reservation. The two implementations share the same millisecond test cases in test/parity.json.

Import `package:visit_time_fit/visit.dart` for the calculation API. Result times are UTC. `VisitList` accepts `itemBuilder`, `empty` and `onSelected`. Pass a bounded height or use Expanded inside a Column. The demo runs the Dart model compiled to JavaScript. Use the example to try Material tiles.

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
