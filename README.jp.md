# Progressive Graph オーケストレーター

> 「計画をたてて」を、厳密で検証済みの実行計画に変換するAgent Skill。

## 概要

本スキルは **コマンダー・ワーカーパターン** による構造化プロジェクト計画を実装します:

- **コマンダー** (メインエージェント): `SKILL.md` を読み、9段パイプラインをオーケストレーション、品質ゲートを強制
- **ワーカー** (サブエージェント): 個別パイプラインステージを実行し、構造化成果物を返却

## パイプライン

```
ユーザー: 「計画をたてて」
  │
  ▼
┌─────────────────────────────────────────────────┐
│ SKILL.md — オーケストレーター（コマンダー）      │
├─────────────────────────────────────────────────┤
│ 01  指示詳細化                    → ワーカーA   │
│ 02  曖昧性検出                    → ワーカーB   │
│ 03  WBS分解                                     │
│ 04  DoD定義                                     │
│ 05  依存関係抽出                                │
│ 06  Mermaid図出力                               │
│ 07  計画検証 ◄──── FAIL → 03にループ           │
│ 08  LangGraph設計                               │
│ 09  サブエージェント検証 ◄─ FAIL → 07にループ  │
└─────────────────────────────────────────────────┘
  │
  ▼
検証済み計画 + Mermaid図 + LangGraph設計仕様
```

## 成果物

| #   | 成果物           | 形式                                          |
| --- | ---------------- | --------------------------------------------- |
| 1   | 構造化要件定義書 | Markdown (5W1H)                               |
| 2   | WBSツリー + 辞書 | Markdown + JSON                               |
| 3   | DoD一覧表        | Markdownテーブル                              |
| 4   | 依存グラフ       | JSON隣接リスト                                |
| 5   | Mermaid可視化    | フローチャート + Gantt                        |
| 6   | LangGraph設計書  | Python擬似コード + Mermaid stateDiagram       |
| 7   | 検証レポート     | Stage 07 + 09 レポート                        |
| 8   | 失敗登録簿       | FAILイベント、フォールバック履歴、ASSUMED項目 |

## ファイル構成

```
skills-progressive-graph/
├── SKILL.md                         # オーケストレーターのエントリポイント
├── README.md                        # 英語版README
├── README.jp.md                     # このファイル
├── skills/
│   ├── 01_plan_before_exec.md       # ワーカーA: 指示詳細化
│   ├── 02_undefined_detection.md    # ワーカーB: 曖昧性検出
│   ├── 03_wbs_decomposition.md      # WBS分解（100%ルール）
│   ├── 04_dod_definition.md         # DoD定義（SMART基準）
│   ├── 05_dependency_extractor.md   # 依存グラフ + クリティカルパス
│   ├── 06_marmaid_output.md         # Mermaid図
│   ├── 07_plan_verification.md      # 品質ゲート（6チェック）
│   ├── 08_langgraph_immpe.md        # LangGraph StateGraph テンプレート
│   ├── 09_subagent_verification.md  # 最終検証ゲート
│   └── protocol/
│       └── dod_definition.d         # DoDプロトコルテンプレート
├── docs/
│   ├── refelences.md                # 参考文献
│   └── temp/                        # ダウンロードした参考資料
└── .agent/
    ├── _skills_memo.md              # スキルシステムメモ
    ├── _rules_memo.md               # ルールシステムメモ
    └── _remote-subagent.md          # リモートサブエージェントメモ
```

## Verbose Logging

全パイプラインステージは構造化ログエントリを出力します:

```
[STAGE-START]  Stage:01 | Name:plan_before_exec | Input:{summary}
[STAGE-PROGRESS] Stage:01 | Step:5W1H_extraction | Status:IN_PROGRESS
[STAGE-ARTIFACT] Stage:01 | Artifact:requirements_doc | Size:{n} lines
[STAGE-END]    Stage:01 | Result:PASS | Duration:{t} | Handoff→02
```

DoDレベルのログ形式は `skills/protocol/dod_definition.d` を参照してください。

## 使い方

このスキルは Agent Skills 互換環境（Antigravity, Gemini CLI 等）向けに設計されています。

1. このリポジトリをエージェントのスキル検索パスに配置
2. エージェントが `SKILL.md` のフロントマターにより自動検出
3. ユーザーが計画をトリガーすると、エージェントが `SKILL.md` を読みパイプラインを実行
4. 各ステージファイルは段階的にロード（Progressive Disclosure）

## ライセンス

MIT
