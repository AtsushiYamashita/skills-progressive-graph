# Stage 05 Output: 依存関係分析レポート

```
[STAGE-START]    Stage:05 | Name:dependency_extractor | Input:wbs_document+dod_document | Timestamp:2026-02-11T03:20:45+09:00
[STAGE-PROGRESS] Stage:05 | Step:dependency_identification | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:05 | Step:adjacency_list | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:05 | Step:cycle_detection | Status:OK | Detail:no_cycles
[STAGE-PROGRESS] Stage:05 | Step:critical_path | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:05 | Step:parallel_groups | Status:IN_PROGRESS
```

## 1. 依存グラフ（隣接リスト）

```json
{
  "nodes": [
    { "id": "1.1.1", "name": "Slack App登録", "effort": "S" },
    { "id": "1.1.2", "name": "Boltセットアップ", "effort": "S" },
    { "id": "1.1.3", "name": "メッセージハンドラ", "effort": "M" },
    { "id": "1.2.1", "name": "ESセットアップ", "effort": "M" },
    { "id": "1.2.2", "name": "FAQデータ投入", "effort": "S" },
    { "id": "1.2.3", "name": "検索API", "effort": "M" },
    { "id": "1.3.1", "name": "Bot↔検索結合", "effort": "M" },
    { "id": "1.3.2", "name": "Lambdaデプロイ", "effort": "L" }
  ],
  "edges": [
    { "from": "1.1.1", "to": "1.1.2", "type": "FS" },
    { "from": "1.1.2", "to": "1.1.3", "type": "FS" },
    { "from": "1.2.1", "to": "1.2.2", "type": "FS" },
    { "from": "1.2.1", "to": "1.2.3", "type": "FS" },
    { "from": "1.1.3", "to": "1.3.1", "type": "FS" },
    { "from": "1.2.3", "to": "1.3.1", "type": "FS" },
    { "from": "1.3.1", "to": "1.3.2", "type": "FS" }
  ]
}
```

## 2. 循環依存チェック

- 結果: **PASS** (循環なし)

## 3. クリティカルパス

```
WP-1.1.1 (S) → WP-1.1.2 (S) → WP-1.1.3 (M) → WP-1.3.1 (M) → WP-1.3.2 (L)
推定総工数: S + S + M + M + L = 約12時間
```

## 4. 並列実行グループ

- **Batch 1** (並列可能): WP-1.1.1, WP-1.2.1
- **Batch 2** (Batch 1 完了後): WP-1.1.2, WP-1.2.2, WP-1.2.3
- **Batch 3** (Batch 2 完了後): WP-1.1.3
- **Batch 4** (Batch 3 完了後): WP-1.3.1
- **Batch 5** (Batch 4 完了後): WP-1.3.2

## 5. 依存マトリクス

|       | 1.1.1 | 1.1.2 | 1.1.3 | 1.2.1 | 1.2.2 | 1.2.3 | 1.3.1 | 1.3.2 |
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- | ----- |
| 1.1.1 | —     |       |       |       |       |       |       |       |
| 1.1.2 | FS    | —     |       |       |       |       |       |       |
| 1.1.3 | —     | FS    | —     |       |       |       |       |       |
| 1.2.1 | —     | —     | —     | —     |       |       |       |       |
| 1.2.2 | —     | —     | —     | FS    | —     |       |       |       |
| 1.2.3 | —     | —     | —     | FS    | —     | —     |       |       |
| 1.3.1 | —     | —     | FS    | —     | —     | FS    | —     |       |
| 1.3.2 | —     | —     | —     | —     | —     | —     | FS    | —     |

```
[STAGE-ARTIFACT] Stage:05 | Artifact:dependency_report | Format:markdown+json | Size:70 lines
[STAGE-END]      Stage:05 | Result:PASS | Duration:8s | Handoff→06
```
