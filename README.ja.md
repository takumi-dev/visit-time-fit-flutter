# Visit Time Fit for Flutter 日本語ガイド

「今から出かけて、どの窓口なら手続きを済ませられる？」に答えるFlutterパッケージです。移動・待ち時間・手続きにかかる時間から、受付と閉館に間に合う施設を探します。`VisitList` を使うと、**あと何分で出発すればよいか**や、間に合わない理由を一覧にできます。

[操作デモ](https://takumi-dev.github.io/visit-time-fit-flutter/?lang=ja) ・ [独自デザインの作り方](#独自デザインに変える) ・ [利用者と活用例](#利用者と活用例) ・ [English](README.md) ・ [MIT](LICENSE) ・ [サンプル](example/)

## 使用例　16時20分に出発するなら、どの窓口に行ける？

同じ手続きができる3か所から、1か所を選びます。どこでも受付後に **5分待ち**、手続きに **15分** かかるとします。移動時間は自分で指定でき、地図や位置情報は不要です。

| 窓口 | 移動 | 受付終了 | 閉館 | 16:20に出発した場合 | 最終出発 |
| --- | --- | --- | --- | --- | --- |
| 図書館 | 10分 | 16:45 | 17:00 | 16:30着 → 16:50終了 | 16:30 |
| 西口窓口 | 15分 | 17:10 | 17:30 | 16:35着 → 16:55終了 | 16:55 |
| 市民会館 | 20分 | 16:30 | 17:00 | 16:40着 → 受付に10分遅れる | 16:10 |

### Flutterの画面で比べる

![左は16時20分出発で図書館と西口窓口に間に合い、市民会館は受付終了。右は16時05分出発で、市民会館にも5分の余裕がある。](docs/visit-list.ja.png)

- **16時20分** なら、最も早く終わるのは図書館です。「10分以内に出発」は、16時30分まで出発を遅らせても、閉館の17時ちょうどに手続きが終わるという意味です。
- **16時05分** なら、市民会館も候補に入ります。16時25分に到着し、5分待って16時30分に手続きを始め、16時45分に終了します。受付終了の16時30分までに着けばよいので、最終出発は16時10分です。

[操作デモ](https://takumi-dev.github.io/visit-time-fit-flutter/?lang=ja)で「16時20分と16時05分を比較」を押すと、同じ条件で到着時刻と終了時刻を確認できます。

## 利用者と活用例

| 利用者 | 使い方 |
| --- | --- |
| 自治体の住民向けアプリ | 手続きが終わる順に支所を並べ、窓口ごとに「あと何分以内に出発」と表示する。 |
| 遊園地・アミューズメント施設の公式アプリ | 歩く時間と行列を考慮し、乗れるアトラクションと、すでに列の受付が終わったものをアイコンで区別する。 |
| イベント会社の会場案内アプリ | 次の公演までに参加できる体験を一覧にし、タップするとアプリの会場マップを開く。 |
| 博物館・観光施設のガイドアプリ | 最終入館に遅れる場合と、見学時間が足りない場合で案内文を変える。 |
| 商業施設・百貨店のアプリ | 閉店前に受け取れる店舗だけを表示し、候補がない場合は翌日の受取案内を出す。 |

`itemBuilder` で各行のアイコンや文言を設定できます。地図を開く処理は `onSelected` に渡し、間に合う候補がないときの案内は `includeMisses` を省略して `empty` に指定します。

## 導入

```yaml
dependencies:
  visit_time_fit:
    git:
      url: https://github.com/takumi-dev/visit-time-fit-flutter.git
      ref: v0.1.0
```

アプリとこのリポジトリを同じフォルダに並べている場合は、上の `git` の指定を `path: ../visit-time-fit-flutter` に置き換えて `flutter pub get` を実行します。

Flutter 3.24以上とDart 3.5以上で、`pubspec.yaml` に追加後、`flutter pub get` を実行します。

次のコードをサンプルアプリの `lib/main.dart` に保存し、`flutter run` で起動すると左の画面になります。`today(16, 20)` を `today(16, 5)` に変えると右の画面になります。

`findVisits` に `includeMisses: true` を指定すると、間に合わない窓口も一覧に残せます。`VisitList` の `itemBuilder` で、出発までの余裕（`slackMinutes`）や間に合わない理由（`reason`）を表示します。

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
    counter('市民会館', 20, today(16, 30), today(17, 0)),
    counter('図書館', 10, today(16, 45), today(17, 0)),
    counter('西口窓口', 15, today(17, 10), today(17, 30)),
  ], now: now, includeMisses: true);

  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Scaffold(
    appBar: AppBar(title: Text('$time 出発'), backgroundColor: Colors.blue.shade50),
    body: VisitList(
      visits: visits,
      itemBuilder: (_, visit) => ListTile(
        leading: visit.canFinish
            ? const Icon(Icons.check_circle_outline, color: Colors.teal)
            : const Icon(Icons.schedule, color: Colors.deepOrange),
        title: Text(visit.id),
        subtitle: Text(switch (visit.reason) {
          VisitReason.ok => '${visit.slackMinutes!.floor()}分以内に出発',
          VisitReason.entryClosed => '受付に間に合いません',
          VisitReason.queueTooLong => '開始期限を過ぎます',
          VisitReason.finishTooLate => '閉館までに終わりません',
          VisitReason.noWindow => '営業時間の設定なし',
        }),
      ),
    ),
  )));
}
```

## 独自デザインに変える

時間の計算は `findVisits` に任せたまま、`VisitList` の表示をアプリに合わせられます。次の2つの画面は同じ一覧ウィジェットを使っています。

| 自治体の窓口案内 | 遊園地のアトラクション案内 |
| --- | --- |
| <img src="docs/counter-cards.ja.png" width="320" alt="図書館と西口窓口は青いカードに出発までの余裕を表示。市民会館はオレンジで案内。"> | <img src="docs/park-attractions.ja.png" width="320" alt="紺色のカードに乗り物のアイコンと出発期限を表示。湖上クルーズは受付に間に合わない。"> |

### 窓口ごとに配色とアイコンを変える

導入例の `VisitList` 内で、`itemBuilder:` から `ListTile` の閉じ括弧とカンマまでを次のコードに置き換えます。背景は `Card` の `color`、アイコンと説明文は `accent`、角の丸みは `borderRadius` で調整できます。色だけに頼らず、出発までの余裕や判定も文字で伝えます。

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
        ok ? '${visit.slackMinutes!.floor()}分以内に出発' : '今からでは間に合いません',
        style: TextStyle(color: accent),
      ),
    ),
  );
},
```

[翻訳版のサンプル](example/lib/translated.dart)では、`itemBuilder` で日本語の文言と、`windowIndex` が示す時間帯の受付終了時刻を各行に表示します。`example` で `flutter run -t lib/translated.dart` を実行すると起動できます。

### 遊園地の案内画面を動かす

[遊園地のサンプルコード](example/lib/custom.dart)では、`_rideCard` で行全体を組み立てています。`_surface`、`_mint`、`_apricot` で配色を、`icons` で乗り物ごとのアイコンを変更できます。次の例ではFVMでFlutter 3.50.1を指定し、リポジトリ直下から日本語版を起動します。

```sh
cd example
fvm spawn 3.50.1 pub get
fvm spawn 3.50.1 run -d chrome -t lib/custom.dart --dart-define=JA=true
```

- **出発時刻を変える**　16時20分なら空中トラムと大観覧車には間に合い、湖上クルーズは受付に遅れます。間に合うときは `latestDeparture`、間に合わないときは `reason` に応じた説明を表示します。
- **カードをタップする**　`onSelected` が受け取った `Visit` の到着予定を `SnackBar` に表示します。ここに地図や詳細画面を開く処理も書けます。
- **候補がない画面を試す**　「間に合うものだけ」をオンにして16時55分を選びます。`includeMisses: false` で候補が0件になり、`empty` に指定した案内が表示されます。16時05分に戻すと3件すべてが表示されます。

`Column` に `VisitList` を入れる場合は、`Expanded` で囲んで高さを確保します。結果の時刻はUTCです。この例では端末と施設のタイムゾーンが同じと仮定し、`toLocal()` で表示時刻に変換しています。

## 受付に間に合っても手続きを始められない場合

移動に5分、順番待ちに6分かかるため、10分後の開始期限に1分遅れます。`waitMinutes` を5に変えると `canFinish` は真になります。待ち時間と余裕時間（`bufferMinutes`）は省略すると0分です。

- `reason.code` は利用可能（`ok`）、受付終了（`entry-closed`）、待ち時間超過（`queue-too-long`）、終了が閉館に間に合わない（`finish-too-late`）、時間帯なし（`no-window`）のいずれかです。
- `windowIndex` は選ばれた時間帯の位置（0始まり）です。`arrival` は到着、`admission` は受付、`start` と `finish` は手続きの開始と終了、`latestDeparture` は間に合う最終出発時刻です。時間帯がない場合は到着以外の時刻が `null` になります。

Dartで条件分岐するときは `visit.reason == VisitReason.queueTooLong` と書けます。

計算だけを試す場合は、次の例をアプリの `example.dart` に保存し、`dart run example.dart` を実行します。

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

## 判定の仕組み

昼休みなどで営業が途切れる場合は時間帯を分け、日をまたぐ場合は翌日の終了日時を指定します。休日やタイムゾーンの処理、移動・待ち時間の見積もりはアプリ側で行います。所要時間は0以上の整数の分で指定します。

[日をまたぐサンプル](example/lib/overnight.dart)では翌日1時に閉まる窓口を扱います。`DateTime.parse('2027-04-06T01:00+09:00')` のようにすべての日時を `+09:00` の明示的なオフセット付きで指定し、結果も施設の時刻で表示するため、端末のタイムゾーンに左右されません。`example` で `flutter run -t lib/overnight.dart` を実行して試せます。

1. 出発時刻に移動時間を足し、開館前に着く場合は開館を待ちます。
2. `lastEntry` までに列に並び、`lastStart` までに手続きを開始します。どちらも省略時は閉館時刻です。
3. 手続き終了に余裕時間を加えて閉館までに収まれば利用できます。各締切ちょうどは有効です。表示する終了時刻に余裕時間は加えません。
4. 最も早く終わる時間帯を選び、全候補が失敗した場合は条件を満たすまでの時間差が最も小さい候補の理由を示します。どの出発時刻でも収まらない時間帯では最終出発時刻はnullです。余裕を表す `slackMinutes` は出発を遅らせられる分数です。

既定では間に合う施設を終了見込み順に返し、同順位では入力順を保ちます。`includeMisses` で対象外も含め、営業時間外・受付終了・待ち時間超過・終了遅れを区別できます。`compare` で並び順を変更できます。結果は見積もりで、予約は行いません。両言語の実装は [test/parity.json](test/parity.json) のミリ秒単位のテストケースを共有しています。

計算だけなら `package:visit_time_fit/visit.dart` を読み込みます。結果はUTCです。`VisitList` は `itemBuilder`、`empty`、`onSelected` でカスタマイズできます。高さを指定するか、Column内でExpandedを使います。デモはDartをJavaScriptに変換して計算しています。Materialのリストは[サンプル](example/)で試せます。[TypeScript版](https://github.com/takumi-dev/visit-time-fit)もあります。

## 手元で実行する

[docs/index.html](docs/index.html) を保存してブラウザで開くと、オフラインでもデモを使えます。架空のデータを端末内で処理します。「コードをコピー」で現在の条件をアプリでも試せます。

リポジトリ直下で次を実行します。

```sh
flutter pub get
dart analyze --fatal-infos
flutter test
dart tool/build_demo.dart
cd example && flutter run -d chrome
```

[テスト・サンプルの追加](CONTRIBUTING.md) · [変更履歴](CHANGELOG.md)
