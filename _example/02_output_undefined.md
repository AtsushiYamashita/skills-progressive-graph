# Stage 02 Output: 未定義検出レポート

```
[STAGE-START]    Stage:02 | Name:undefined_detection | Input:requirements_doc(45 lines) | Timestamp:2026-02-11T03:20:12+09:00
[STAGE-PROGRESS] Stage:02 | Step:undefined_scan | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:02 | Step:severity_classification | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:02 | Step:resolution_generation | Status:IN_PROGRESS
```

## サマリ

- 🔴 BLOCKER: 0件
- 🟡 RISK: 3件
- 🟢 MINOR: 1件

## 検出項目一覧

### [UNDEFINED-001] バックエンドサーバー環境

- **検出箇所**: 要件定義書 §4 (Where)
- **分類**: 🟡 RISK
- **問題**: バックエンドのホスティング先が未指定
- **解決案A**: AWS Lambda + API Gateway（サーバーレスで低コスト、社内データは暗号化）
- **解決案B**: ユーザーに質問「バックエンドのホスティング先に希望はありますか？」
- **推奨**: A（社内FAQボット規模ではサーバーレスが一般的）
- **採用**: 解決案A — AWS Lambda + API Gateway

### [UNDEFINED-002] FAQ検索エンジン

- **検出箇所**: 要件定義書 §6 (How)
- **分類**: 🟡 RISK
- **問題**: ベクトル検索 or キーワード検索が未決定
- **解決案A**: ベクトル検索（OpenAI Embeddings + Pinecone）— 精度が高い
- **解決案B**: キーワード検索（Elasticsearch）— 社内データ外部送信の制約に適合
- **推奨**: B（§7.4「外部APIへのデータ送信に制限」に適合）
- **採用**: 解決案B — Elasticsearch（社内データ保護の制約を優先）

### [UNDEFINED-003] スケジュール

- **検出箇所**: 要件定義書 §5 (When)
- **分類**: 🟡 RISK
- **問題**: 期限が未指定
- **解決案A**: 2週間スプリント（FAQ Bot規模の標準）
- **解決案B**: ユーザーに質問
- **推奨**: A
- **採用**: 解決案A — 2週間スプリント

### [UNDEFINED-004] FAQデータの形式

- **検出箇所**: 要件定義書 §7.3 前提条件
- **分類**: 🟢 MINOR
- **問題**: 「何らかの形式で存在する」が曖昧
- **解決案A**: CSV形式（質問, 回答）を標準とし、JSON/Markdownも許容
- **推奨**: A
- **採用**: 解決案A — CSV標準、JSON/Markdown許容

```
[STAGE-PROGRESS] Stage:02 | Step:risk_threshold | Status:OK | Detail:RISK_count=3, within threshold(10)
```

## 解決済み要件定義書（改訂版）

（01の出力に以下の解決結果を反映）

- §4: バックエンド → AWS Lambda + API Gateway
- §5: スケジュール → 2週間スプリント
- §6: FAQ検索 → Elasticsearch（社内データ保護優先）
- §7.3: FAQデータ → CSV形式標準

```
[STAGE-ARTIFACT] Stage:02 | Artifact:undefined_report | Format:markdown | Size:62 lines
[STAGE-ARTIFACT] Stage:02 | Artifact:revised_requirements | Format:markdown | Size:48 lines
[STAGE-END]      Stage:02 | Result:PASS | Duration:8s | Handoff→03
```

## Completion Criteria Check

- [x] 全 `[UNDEFINED]` タグが解決済み or BLOCKERとして明示されている
- [x] 🔴 BLOCKER が0件
- [x] 改訂版要件定義書が出力されている
- [x] `[ASSUMED]` タグ付き項目なし（全てRISK以下でデフォルト解決）
