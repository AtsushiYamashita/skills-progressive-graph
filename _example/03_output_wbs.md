# Stage 03 Output: WBS Document

```
[STAGE-START]    Stage:03 | Name:wbs_decomposition | Input:revised_requirements(48 lines) | Timestamp:2026-02-11T03:20:20+09:00
[STAGE-PROGRESS] Stage:03 | Step:deliverable_identification | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:03 | Step:hierarchical_decomposition | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:03 | Step:wp_guard | Status:OK | Detail:WP_count=8, within range(3-30)
```

## 1. WBSツリー

- **1.0** FAQ Slack Bot
  - **1.1** Slack Bot 基盤
    - **1.1.1** Slack App 登録・Bot Token 取得
    - **1.1.2** Bolt フレームワーク セットアップ
    - **1.1.3** メッセージ受信ハンドラ実装
  - **1.2** FAQ検索エンジン
    - **1.2.1** Elasticsearch セットアップ
    - **1.2.2** FAQデータ投入パイプライン（CSV→ES）
    - **1.2.3** 検索API実装
  - **1.3** インテグレーション & デプロイ
    - **1.3.1** Bot ↔ 検索API 結合
    - **1.3.2** AWS Lambda デプロイ

## 2. WBS辞書

### WP-1.1.1: Slack App 登録・Bot Token 取得

- **親**: 1.1
- **説明**: Slack API Portalでアプリを作成し、Bot User OAuth Tokenを取得する
- **推定工数（人間）**: S（30分）
- **推定コスト（エージェント）**: ツールコール ~5, トークン ~2K
- **成果物**: `.env` with `SLACK_BOT_TOKEN`, `SLACK_APP_TOKEN`
- **依存**: なし

### WP-1.1.2: Bolt フレームワーク セットアップ

- **親**: 1.1
- **説明**: Bolt for Python (slack-bolt) の初期化とイベント購読設定
- **推定工数（人間）**: S（1時間）
- **推定コスト（エージェント）**: ツールコール ~10, トークン ~5K
- **成果物**: `src/app.py` (Bolt初期化), `requirements.txt`
- **依存**: WP-1.1.1

### WP-1.1.3: メッセージ受信ハンドラ実装

- **親**: 1.1
- **説明**: @メンションまたはDMでのメッセージ受信→検索API呼び出し→応答返却
- **推定工数（人間）**: M（3時間）
- **推定コスト（エージェント）**: ツールコール ~20, トークン ~10K
- **成果物**: `src/handlers/message.py`
- **依存**: WP-1.1.2, WP-1.2.3

### WP-1.2.1: Elasticsearch セットアップ

- **親**: 1.2
- **説明**: Elasticsearch (Docker or AWS OpenSearch) の起動と日本語アナライザ設定
- **推定工数（人間）**: M（2時間）
- **推定コスト（エージェント）**: ツールコール ~15, トークン ~8K
- **成果物**: `docker-compose.yml`, `es/mappings.json`
- **依存**: なし

### WP-1.2.2: FAQデータ投入パイプライン

- **親**: 1.2
- **説明**: CSVからElasticsearchにFAQドキュメントをバルクインデックスするスクリプト
- **推定工数（人間）**: S（1時間）
- **推定コスト（エージェント）**: ツールコール ~10, トークン ~5K
- **成果物**: `scripts/index_faq.py`, `data/faq_sample.csv`
- **依存**: WP-1.2.1

### WP-1.2.3: 検索API実装

- **親**: 1.2
- **説明**: Elasticsearchに対するクエリを実行し結果を返すAPI関数
- **推定工数（人間）**: M（2時間）
- **推定コスト（エージェント）**: ツールコール ~15, トークン ~8K
- **成果物**: `src/search/engine.py`
- **依存**: WP-1.2.1

### WP-1.3.1: Bot ↔ 検索API 結合

- **親**: 1.3
- **説明**: メッセージハンドラから検索APIを呼び出しSlackに応答する統合テスト
- **推定工数（人間）**: M（2時間）
- **推定コスト（エージェント）**: ツールコール ~20, トークン ~10K
- **成果物**: `tests/test_integration.py`
- **依存**: WP-1.1.3, WP-1.2.3

### WP-1.3.2: AWS Lambda デプロイ

- **親**: 1.3
- **説明**: Lambda関数パッケージング、API Gateway設定、Slack Events URLの設定
- **推定工数（人間）**: L（4時間）
- **推定コスト（エージェント）**: ツールコール ~30, トークン ~15K
- **成果物**: `infra/template.yaml` (SAM or CDK), `deploy.sh`
- **依存**: WP-1.3.1

## 3. サマリ

- 総ワークパッケージ数: 8
- 推定総工数: S×3 + M×4 + L×1 = 約16時間
- 推定エージェントコスト: ツールコール ~125, トークン ~63K

```
[STAGE-ARTIFACT] Stage:03 | Artifact:wbs_document | Format:markdown | Size:95 lines
[STAGE-END]      Stage:03 | Result:PASS | Duration:15s | Handoff→04
```
