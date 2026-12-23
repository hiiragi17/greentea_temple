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

GitHub の Actions タブにある **Translations** を `main` で手動実行する（`Run workflow`）。
本番（Neon）への接続にはデプロイ用の `secrets.DATABASE_URL` を使うので、接続文字列を手元に持つ必要はない。

1. `mode: export` で実行し、成果物 `translations` をダウンロードする（英語欄が空の項目が入っている。保持は 7 日）
2. AI に下訳を作ってもらい、`db/translations/translations.json` として保存し、PR を作って `main` にマージする
3. `mode: check`（既定）で実行し、ログで更新とスキップの件数・項目と、最後に出る**確認コード**を控える（DB は書き換わらない）
4. `mode: apply` を選び、`confirm` に確認コードを入れて実行し、書き込む

check の後で下訳や DB が変わり、書き込む内容が違ってくると、apply は何も書き込まずに失敗する。check からやり直す。
`overwrite` は check と apply で同じ指定にする。

- `en` が空の項目は取り込まない
- 同じ対象（`type` と `id`）が 2 回あるときは、取り込める内容がある最初の 1 件だけを取り込む
- 英語が入力済みの欄は上書きしない（上書きするときは `overwrite` にチェックする）
- 書き出した後に日本語が変わった欄は取り込まない（書き出し直す）
- 1 件でも保存に失敗すると、全件を取り消す
- このリポジトリは公開なので、下訳の JSON と成果物は他の人からも見える（元のスポット情報は公開中のもの）
- リポジトリへの書き込み権限がある人は、この workflow を実行できる

手元の DB で試すときは次のタスクを直接実行する。

```bash
bin/rails translations:export OUT=tmp/translations.json
bin/rails translations:import FILE=tmp/translations.json          # 確認のみ
# 書き込む。CONFIRM には確認のみの実行で出た確認コードを指定する（OVERWRITE=1 で上書き）
bin/rails translations:import FILE=tmp/translations.json APPLY=1 CONFIRM=<確認コード>
```
