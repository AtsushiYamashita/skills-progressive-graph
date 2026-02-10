# Stage 06 Output: Mermaid Visualization Report

```
[STAGE-START]    Stage:06 | Name:marmaid_output | Input:wbs_document+dependency_report | Timestamp:2026-02-11T03:20:53+09:00
[STAGE-PROGRESS] Stage:06 | Step:flowchart_generation | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:06 | Step:gantt_generation | Status:IN_PROGRESS
```

## 1. 依存フローチャート

```mermaid
graph LR
    subgraph Batch1["Batch 1 (並列)"]
        WP_1_1_1["WP-1.1.1<br/>Slack App登録<br/>⏱ S"]
        WP_1_2_1["WP-1.2.1<br/>ESセットアップ<br/>⏱ M"]
    end
    subgraph Batch2["Batch 2"]
        WP_1_1_2["WP-1.1.2<br/>Boltセットアップ<br/>⏱ S"]
        WP_1_2_2["WP-1.2.2<br/>FAQデータ投入<br/>⏱ S"]
        WP_1_2_3["WP-1.2.3<br/>検索API<br/>⏱ M"]
    end
    subgraph Batch3["Batch 3"]
        WP_1_1_3["WP-1.1.3<br/>メッセージハンドラ<br/>⏱ M"]
    end
    subgraph Batch4["Batch 4"]
        WP_1_3_1["WP-1.3.1<br/>Bot↔検索 結合<br/>⏱ M"]
    end
    subgraph Batch5["Batch 5"]
        WP_1_3_2["WP-1.3.2<br/>Lambdaデプロイ<br/>⏱ L"]
    end

    WP_1_1_1 -->|FS| WP_1_1_2
    WP_1_1_2 -->|FS| WP_1_1_3
    WP_1_2_1 -->|FS| WP_1_2_2
    WP_1_2_1 -->|FS| WP_1_2_3
    WP_1_1_3 -->|FS| WP_1_3_1
    WP_1_2_3 -->|FS| WP_1_3_1
    WP_1_3_1 -->|FS| WP_1_3_2

    style WP_1_1_1 fill:#ff6b6b,color:#fff
    style WP_1_1_2 fill:#ff6b6b,color:#fff
    style WP_1_1_3 fill:#ff6b6b,color:#fff
    style WP_1_3_1 fill:#ff6b6b,color:#fff
    style WP_1_3_2 fill:#ff6b6b,color:#fff
```

> 🔴 赤ノード = クリティカルパス (1.1.1 → 1.1.2 → 1.1.3 → 1.3.1 → 1.3.2)

## 2. Gantt図

※ 日付は相対推定です

```mermaid
gantt
    title FAQ Slack Bot 実行計画（相対日）
    dateFormat  YYYY-MM-DD
    axisFormat  Day %j

    section Batch 1
    Slack App登録 (WP-1.1.1)   :crit, a1, 2025-01-01, 1d
    ESセットアップ (WP-1.2.1)  :active, b1, 2025-01-01, 2d

    section Batch 2
    Boltセットアップ (WP-1.1.2) :crit, a2, after a1, 1d
    FAQデータ投入 (WP-1.2.2)   :b2, after b1, 1d
    検索API (WP-1.2.3)         :b3, after b1, 2d

    section Batch 3
    メッセージハンドラ (WP-1.1.3) :crit, a3, after a2, 3d

    section Batch 4
    Bot↔検索 結合 (WP-1.3.1)   :crit, c1, after a3, 2d

    section Batch 5
    Lambdaデプロイ (WP-1.3.2)  :crit, d1, after c1, 4d
```

## 3. 凡例

- 🔴 赤ノード / `crit`: クリティカルパス
- ⏱ S/M/L/XL: 推定工数
- →: Finish-to-Start依存

```
[STAGE-ARTIFACT] Stage:06 | Artifact:mermaid_report | Format:markdown+mermaid | Size:75 lines
[STAGE-END]      Stage:06 | Result:PASS | Duration:6s | Handoff→07
```
