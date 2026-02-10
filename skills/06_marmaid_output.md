# Mermaid図出力 (Human-Readable Visualization)

## Purpose

依存グラフとWBSを人間が直感的に理解できるMermaid図に変換する。
コマンダーがユーザーに提示する「計画の全体像」の視覚的表現。

## Input

- 03の出力: WBSツリー
- 05の出力: 依存関係分析レポート（隣接リスト、クリティカルパス、並列グループ）

## Process

### Step 1: フローチャート生成（依存グラフの可視化）

WBSのリーフノード（ワークパッケージ）を使い、依存フローを描画:

#### ノード数ガードレール

- **WP数 ≤ 20**: 単一フローチャート
- **WP数 > 20**: L1デリバラブル単位で`subgraph`分割。各サブグラフ内は10ノード以下を目安とする

#### Mermaid特殊文字エスケープルール

ノードラベルに以下の文字が含まれる場合、必ずダブルクォートで囲む:

| 文字 | 問題               | 対処                      |
| ---- | ------------------ | ------------------------- |
| `()` | 丸角ノードと誤解釈 | `["DB設計 (PostgreSQL)"]` |
| `[]` | 角丸ノードと誤解釈 | `["WP [v2]"]`             |
| `{}` | 菱形ノードと誤解釈 | `["config {prod}"]`       |
| `"`  | 構文エラー         | `#quot;` に置換           |
| `<>` | HTMLタグと誤解釈   | `#lt;` `#gt;` に置換      |

```mermaid
graph LR
    subgraph Batch1["Batch 1 (並列)"]
        WP_1_1_1_1["WP-1.1.1.1<br/>タスク名<br/>⏱ M"]
        WP_1_2_1_1["WP-1.2.1.1<br/>タスク名<br/>⏱ S"]
    end
    subgraph Batch2["Batch 2"]
        WP_1_1_2_1["WP-1.1.2.1<br/>タスク名<br/>⏱ L"]
    end
    WP_1_1_1_1 -->|FS| WP_1_1_2_1
    WP_1_2_1_1 -->|FS| WP_1_1_2_1

    style WP_1_1_1_1 fill:#ff6b6b,color:#fff
    style WP_1_1_2_1 fill:#ff6b6b,color:#fff

    classDef critical fill:#ff6b6b,color:#fff
```

> クリティカルパス上のノードは赤色でハイライトする。

### Step 2: Gantt図生成（スケジュールの可視化）

並列実行グループとクリティカルパスを反映:

```mermaid
gantt
    title プロジェクト実行計画
    dateFormat  YYYY-MM-DD
    axisFormat  %m/%d

    section Batch 1
    タスクA (WP-1.1.1.1)  :active, a1, 2025-01-01, 3d
    タスクB (WP-1.2.1.1)  :active, b1, 2025-01-01, 2d

    section Batch 2
    タスクC (WP-1.1.2.1)  :crit, c1, after a1, 5d

    section Batch 3
    タスクD (WP-1.3.1.1)  :d1, after c1, 2d
```

> `crit` マーカーでクリティカルパスを明示。

#### 日付情報がない場合のフォールバック

Whenが`[UNDEFINED]`または未指定の場合、相対日で代替:

```mermaid
gantt
    title プロジェクト実行計画（相対日）
    dateFormat  YYYY-MM-DD
    axisFormat  Day %j

    section Batch 1
    タスクA  :a1, 2025-01-01, 3d
```

> 相対日の場合、開始日を2025-01-01に固定し、「Day N」形式で表示。
> Gantt図に`※ 日付は相対推定です`の注記を付与。

### Step 3: WBS階層図（オプション）

要求があれば、WBSツリー自体もMermaid化:

```mermaid
graph TD
    P["1.0 プロジェクト"]
    P --> D1["1.1 デリバラブルA"]
    P --> D2["1.2 デリバラブルB"]
    D1 --> C1["1.1.1 コンポーネント"]
    C1 --> W1["1.1.1.1 WP"]
    C1 --> W2["1.1.1.2 WP"]
```

## Output Format

```markdown
# Mermaid Visualization Report

## 1. 依存フローチャート

（Mermaid graph LR）

## 2. Gantt図

（Mermaid gantt）

## 3. WBS階層図（オプション）

（Mermaid graph TD）

## 4. 凡例

- 🔴 赤ノード: クリティカルパス
- ⏱ S/M/L/XL: 推定工数
- →: Finish-to-Start依存
- ⇉: Start-to-Start依存
```

## Completion Criteria (DoD)

- [ ] 依存フローチャートが全WPを含んでいる
- [ ] クリティカルパスが視覚的にハイライトされている
- [ ] Gantt図が並列グループを正しく反映している
- [ ] 全Mermaidコードブロックの構文が有効である

## Handoff → 07

Mermaid可視化レポートを `07_plan_verification` に渡す。
03–06の全出力を検証入力としてバンドルする。
