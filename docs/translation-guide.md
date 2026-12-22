# 英語データの表記ルールと下訳の手順

## 表記ルール（案）

固有名詞

- ローマ字はヘボン式。長音記号は使わない（`Kyōto` ではなく `Kyoto`、`祇園` は `Gion`）
- 神社仏閣は、名前の後ろに種類を英語で添える: `Meiji Jingu Shrine` / `Kiyomizu-dera Temple`
  - 神社は `Shrine`、寺は `Temple`。`-dera` `Jingu` など名前の一部は残す
- 店名は公式の英語表記（公式サイトなど）があればそれを使う。なければローマ字
- エリア名は `-shi` `-ku` を付けない（`宇治市` → `Uji`、`東山区` → `Higashiyama`）

その他の項目

- `description`: 自然な英語にする。日本語にない情報（歴史・味の評価など）は足さない
- `address`: 英語の順（番地, 町名, 区, 市, 府, 郵便番号）。`Kyoto` は府と市の両方に使う
- `access`: 路線名と駅名は鉄道会社の英語表記。`徒歩約10分` → `about 10 min walk`
- `business_hours`: 24 時間表記のまま（`11:00–16:00 (L.O. 15:30)`）
- `holiday`: `水曜日（祝日の場合営業）` → `Wednesdays (open if a national holiday)`
- ジャンル名: 一般的な英語にする（`パフェ` → `Parfait`、`かき氷` → `Kakigori (shaved ice)`）

## 下訳を AI に頼むときの指示

書き出した JSON と、このファイルを一緒に渡す。

> translation-guide.md の表記ルールに従って、各要素の `source` を英訳し、同じキーの `en` に入れてください。
> `en` 以外は変更しないでください。公式の英語表記を確認できない店名はローマ字にし、
> 読みに自信がない固有名詞は `en` を空のままにして、最後に一覧で挙げてください。

固有名詞の読みは間違えやすいので、取り込み後に管理画面か JSON で名前を確認する。

## 手順

取り込み先と同じ DB から書き出す（レコードは `id` で対応させる）。
本番（Neon）に対して実行する場合は、接続文字列を `DATABASE_URL` に指定する。

```bash
# 1. 英語欄が空の項目を書き出す
bin/rails translations:export OUT=tmp/translations.json
# 2. AI に下訳を作ってもらい、tmp/translations.json を上書き保存する
# 3. 内容を確認する（DB は書き換わらない）
bin/rails translations:import FILE=tmp/translations.json
# 4. 書き込む
bin/rails translations:import FILE=tmp/translations.json APPLY=1
```

- `en` が空の項目は取り込まない
- 英語が入力済みの欄は上書きしない（上書きするときは `OVERWRITE=1`）
- 書き出した後に日本語が変わった欄は取り込まない（書き出し直す）
- 1 件でも保存に失敗すると、全件を取り消す
