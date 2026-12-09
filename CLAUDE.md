# 勤怠・有給・稟議 管理アプリ（kintai.app）

6名ほどの工務店チーム向けの、打刻・休暇（有給）・休日出勤・稟議（購入申請）をまとめたWebアプリ。
使う人は現場の職人・事務・管理者。スマホからの打刻が中心。

## いつも守ってほしいこと

- 書いていないこと・確認していないことを想像で補わない。分からなければ「確認できません」と書く
- 回答・コメント・コミットメッセージ・画面の文言はすべて日本語。専門用語は避け、社員が読んで分かる言葉にする
- 変更したら必ず `npm test` を通してから完了とする
- 集計ルール（締め日・休憩・残業・有給）に関わる変更は、給与に直結する。変更前に影響を説明し、テストを追加する
- 労働時間・有給の法令（労働基準法など）が関わる判断は断定しない。「社労士への確認が必要」と明記する

## 構成（どこに何があるか）

| 場所 | 役割 |
|---|---|
| `gas/Code.gs` | サーバー（Google Apps Script）。先頭の `CONFIG` が集計ルール、`TABLES` がシートの列定義、`route_(...)` がAPI |
| `gas/Index.html` | **自動生成**。`public/` をまとめたもの。直接編集しない |
| `gas/appsscript.json` | Apps Script の設定（タイムゾーン Asia/Tokyo、ウェブアプリ公開設定） |
| `public/` | 画面（`app.js`・`style.css`・`index.html`）。GitHub Pages でも公開する |
| `public/config.js` | 公開中の Apps Script のURL |
| `dev/gas-mock.js` | Google のサービス（スプレッドシート等）をまねた環境。テストと手元確認で使う |
| `dev/server.js` | 手元確認用サーバー（http://localhost:3000） |
| `dev/build-gas-html.js` | `public/` → `gas/Index.html` を作る |
| `test/gas.test.js` | 自動テスト（Node 標準の `node:test`） |
| `.github/workflows/pages.yml` | テスト実行と GitHub Pages 公開 |

データは Google スプレッドシートの各シート（`users` `attendance` `leave_grants` `leave_requests` `holiday_work` `ringi`）、
添付ファイルは Google ドライブの「勤怠アプリ_添付ファイル」フォルダ。

## コマンド

```bash
npm test        # 自動テスト（変更後は必ず実行）
npm run build   # public/ を変えたら実行し gas/Index.html を作り直す
npm start       # http://localhost:3000 で画面確認（ID admin / パスワード admin1234）
```

Node.js 20 以上。外部パッケージは使っていない（`npm install` 不要）。

## 集計ルール（現在の値は `gas/Code.gs` の `CONFIG`）

- 20日締め：21日〜翌月20日を「◯月度」とする（`closingDay: 20`、月末締めは `0`）
- 実働が6時間を超えた日は休憩60分を自動で差し引く（`breakAfter: 360` / `breakMinutes: 60`）
- 8時間を超えた分を残業とする（`standard: 480`）
- 1日の打刻は出勤→退勤・再開→終了の組で最大5回（`maxSegments: 5`）
- 日付をまたぐ勤務（22:00〜翌1:00）は前日の記録として扱う
- 有給の法定付与日数は `STATUTORY`（勤続0.5年→10日 … 6.5年以上→20日）

## コードの書き方

- `gas/Code.gs` は Apps Script で動くため **ES5 寄り**で書く（`var`・`function`。アロー関数・`let/const`・テンプレート文字列は使わない）
- 内部用の関数名は末尾に `_` を付ける（Apps Script の関数一覧に出さないため）
- 入力チェックは `str_` `optDate_` `reqTime_` などを使い、エラーは `bad_('日本語のメッセージ')` で返す
- 日付は `YYYY-MM-DD`、時刻は `HH:MM`、日本時間は `nowJST_()` で取る
- シートに列を足すときは `TABLES` の**末尾**に追加する（既存の列の順番を変えると、公開中のデータがずれる）
- `dev/` `test/` は Node 用なので `const`・アロー関数を使ってよい

## 変更から公開までの流れ

1. 変更する（画面なら `public/`、サーバーなら `gas/Code.gs`）
2. 画面を変えたら `npm run build`
3. `npm test` が全部通ることを確認（`gas/Index.html` の作り直し忘れもテストで検出される）
4. コミットしてプッシュ
5. 利用者側の作業：Apps Script に `gas/Code.gs`・`gas/Index.html` を貼り直し →
   **デプロイ → デプロイを管理 → 編集 → 新バージョン → デプロイ**（URLは変わらない）

手順の詳細は `/gas-release` スキル、集計ルールの変更は `/change-rule` スキルを使う。

## うまくいかないとき

- テスト「gas/Index.html が最新の画面と一致している」が落ちる → `npm run build` を実行
- 「初期設定がまだです」→ Apps Script で `setup` を実行していない（README の公開手順 A-5）
- 公開後に変更が反映されない → 「新バージョン」でデプロイし直していない
- 時刻が9時間ずれる → `nowJST_()` を使わずに `new Date()` を直接使っている

## 禁止事項

- `gas/Index.html` を直接編集しない
- 初期パスワード（`admin1234`）以外のパスワード・社員の個人情報・実データをリポジトリに入れない
- `.env` や Apps Script のスクリプトプロパティの中身を出力しない
- `TABLES` の既存の列を削除・並べ替えしない
- テストを消したり、`skip` にして通したりしない
