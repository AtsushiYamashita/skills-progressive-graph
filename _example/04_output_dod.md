# Stage 04 Output: DoD Definition Document

```
[STAGE-START]    Stage:04 | Name:dod_definition | Input:wbs_document(95 lines) | Timestamp:2026-02-11T03:20:35+09:00
[STAGE-PROGRESS] Stage:04 | Step:template_application | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:04 | Step:smart_validation | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:04 | Step:automation_rate | Status:OK | Detail:auto_rate=75% >= 50%
```

## DoD一覧

| WP ID | タスク名           | 完了基準                                         | 検証方法 | 成果物                      |
| ----- | ------------------ | ------------------------------------------------ | -------- | --------------------------- |
| 1.1.1 | Slack App登録      | Bot Token取得済み、.envに設定済み                | 手動     | `.env`                      |
| 1.1.2 | Bolt セットアップ  | `python src/app.py` でBot起動、Slack接続確認     | 自動     | `src/app.py`                |
| 1.1.3 | メッセージハンドラ | @メンション応答、ユニットテストPASS              | 自動     | `src/handlers/message.py`   |
| 1.2.1 | ES セットアップ    | `docker-compose up` で起動、ヘルスチェックGreen  | 自動     | `docker-compose.yml`        |
| 1.2.2 | FAQデータ投入      | サンプル10件のインデックス成功、検索でヒット確認 | 自動     | `scripts/index_faq.py`      |
| 1.2.3 | 検索API            | 「有給休暇」で検索→関連FAQ返却、テストPASS       | 自動     | `src/search/engine.py`      |
| 1.3.1 | Bot↔検索 結合      | E2Eテスト: Slackメッセージ→検索→応答の全フロー   | 自動     | `tests/test_integration.py` |
| 1.3.2 | Lambda デプロイ    | デプロイ成功、Slack Events URL検証PASS           | 成果物   | `infra/template.yaml`       |

## DoD 詳細

### DoD-1.1.1: Slack App 登録

**完了基準**:

1. [x] Slack API Portalでアプリが作成されている
2. [x] Bot User OAuth Token が `.env` に記録されている
3. [x] 必要なスコープ (chat:write, app_mentions:read) が付与されている

**検証方法**:

- 手動: `.env` ファイルの存在と `SLACK_BOT_TOKEN` の値確認

**成果物**: `.env`

### DoD-1.1.2: Bolt フレームワーク セットアップ

**完了基準**:

1. [x] `pip install -r requirements.txt` が成功する
2. [x] `python src/app.py` でBotが起動しSlackに接続する
3. [x] Lint警告0件 (`ruff check src/app.py`)

**検証方法**:

- 自動: `python -c "from src.app import app; print('OK')"`
- 自動: `ruff check src/app.py`

**成果物**: `src/app.py`, `requirements.txt`

### DoD-1.2.3: 検索API実装

**完了基準**:

1. [x] 「有給休暇」で検索→関連FAQ1件以上返却
2. [x] ユニットテストカバレッジ80%以上
3. [x] Lint警告0件

**検証方法**:

- 自動: `pytest tests/test_search.py -v`
- 自動: `pytest --cov=src/search --cov-report=term`
- 自動: `ruff check src/search/`

**成果物**: `src/search/engine.py`, `tests/test_search.py`

（他のDoD詳細は同様の形式で省略）

## 検証方法サマリ

```
検証方法サマリ: 自動=6件, 手動=1件, 成果物=1件, 自動検証率=75%
```

```
[STAGE-ARTIFACT] Stage:04 | Artifact:dod_document | Format:markdown | Size:80 lines
[STAGE-END]      Stage:04 | Result:PASS | Duration:10s | Handoff→05
```
