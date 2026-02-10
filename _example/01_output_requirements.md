# Stage 01 Output: 要件定義書

```
[STAGE-START]    Stage:01 | Name:plan_before_exec | Input:"社内用のFAQチャットボットを作って。SlackのBotとして動かせるようにしてほしい。" | Timestamp:2026-02-11T03:20:00+09:00
[STAGE-PROGRESS] Stage:01 | Step:context_collection | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:01 | Step:context_collection | Detail:Found 0 files, tech_stack=unknown (new project)
[STAGE-PROGRESS] Stage:01 | Step:5W1H_extraction | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:01 | Step:scope_boundary | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:01 | Step:nonfunctional_req | Status:IN_PROGRESS
```

## 1. 目的 (Why)

社内のFAQ対応を自動化し、人的コストを削減する。繰り返しの質問に対して即時回答を提供する。

## 2. 成果物 (What)

FAQチャットボット — 社内ナレッジベースから回答を検索し、Slack上で応答するBot。

## 3. 利用者 (Who)

社内の全従業員（非技術者を含む）。

## 4. 実行環境 (Where)

Slack Bot として動作。バックエンドサーバーは `[UNDEFINED]`。

## 5. スケジュール (When)

`[UNDEFINED]`

## 6. 技術方針 (How)

- Slack Bot API (Bolt for Python or JavaScript)
- FAQ検索エンジン: `[UNDEFINED]` (ベクトル検索 or キーワード検索)
- ホスティング: `[UNDEFINED]`

## 7. スコープ

### 7.1 IN

- Slack Bot のセットアップと応答機能
- FAQデータの登録・検索機能
- 回答が見つからない場合のフォールバック応答

### 7.2 OUT

- FAQ管理用のWeb UI
- 多言語対応
- 音声入力対応

### 7.3 前提条件

- Slackワークスペースへの管理者アクセスがあること
- FAQデータが何らかの形式で存在すること

### 7.4 制約

- 社内情報を扱うため外部APIへのデータ送信に制限あり

## 8. 非機能要件

- パフォーマンス: 応答時間3秒以内
- セキュリティ: 社内データの外部漏洩防止
- 可用性: 営業時間中の稼働率99%
- 運用: ログ出力、エラー通知

## 9. 付録（5W1Hに収まらない追加情報）

なし

```
[STAGE-ARTIFACT] Stage:01 | Artifact:requirements_doc | Format:markdown | Size:45 lines
[STAGE-END]      Stage:01 | Result:PASS | Duration:12s | Handoff→02
```

## Completion Criteria Check

- [x] 5W1Hの全項目が明示されている（未定義項目は`[UNDEFINED]`タグ付き）
- [x] スコープ IN/OUT が定義されている
- [x] 出力が上記フォーマットに準拠している
