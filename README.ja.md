# Visit Time Fit for Flutter 日本語ガイド

受付・終了に間に合う施設を探すFlutterウィジェット。 [操作デモ](https://takumi-dev.github.io/visit-time-fit-flutter/) ・ [英語のAPI解説](README.md#how-it-works) ・ [サンプル](example/)

営業時間内でも受付が終了していたり、待ち時間を含めると閉館に間に合わない場合があります。移動・待ち・手続き・余裕時間は分単位で指定します。開館前に着いた場合は開館まで待ちます。受付・開始・終了の各締切ちょうどは有効です。昼休みのある施設は時間帯を分けて指定します。

地図や位置情報は不要です。利用側で候補施設と移動時間を渡してください。既定では間に合う施設を終了見込み順に返します。 `VisitList` の `itemBuilder` で表示をアプリの言語やデザインに合わせられます。

## 導入

```yaml
dependencies:
  visit_time_fit:
    git:
      url: https://github.com/takumi-dev/visit-time-fit-flutter.git
      ref: v0.1.0
```

pubspec.yaml に追加後、`flutter pub get` を実行します。デモの設定を変えて「Copy code」を押すと、その設定でのコードを取得できます。ローカルでは `docs/index.html` を直接開けます。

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
