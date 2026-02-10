# Worker A: 指示詳細化 (Instruction Refinement)

## Purpose

ユーザーの自然言語指示を構造化された要件定義に変換する。
曖昧な「～してほしい」を、実行可能な仕様に昇華させる最初のゲート。

## Input

- ユーザーの原文指示（自然言語）
- プロジェクトコンテキスト（利用可能な場合）

## Process

### Step 0: コンテキスト収集 (Context Collection)

指示の解釈精度を高めるため、プロジェクトの既存コンテキストを自動収集する:

1. **プロジェクト構造の走査**: ルートディレクトリのファイル一覧を取得
2. **既存ドキュメントの読み込み**: `README.md`, `SKILL.md`, `package.json`, `pyproject.toml` 等を確認
3. **技術スタックの推定**: ファイル拡張子・設定ファイルからフレームワーク・言語を推定
4. **既存の計画/設計文書の検出**: `docs/`, `.agent/`, `_example/` 等のディレクトリを走査

```
[STAGE-PROGRESS] Stage:01 | Step:context_collection | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:01 | Step:context_collection | Detail:Found {N} files, tech_stack={langs}
```

> コンテキスト収集結果は5W1H抽出の補助情報として使用する。
> 収集できない場合（新規プロジェクト等）はスキップし、5W1Hの空欄を増やす。

### Step 1: 5W1H 抽出

指示から以下を明示的に抽出する:

| 要素      | 質問           | 例                        |
| --------- | -------------- | ------------------------- |
| **What**  | 何を作るのか   | REST APIサーバー          |
| **Why**   | なぜ必要か     | 既存システムのリプレース  |
| **Who**   | 誰が使うのか   | 社内開発チーム            |
| **Where** | どこで動くのか | AWS ECS on Fargate        |
| **When**  | いつまでに     | 2週間後のスプリント終了時 |
| **How**   | どうやって     | FastAPI + PostgreSQL      |

### Step 2: スコープ境界の明文化

以下を定義する:

```markdown
## スコープ

### IN（含むもの）

- ...

### OUT（含まないもの）

- ...

### 前提条件

- ...

### 制約

- ...
```

### Step 3: 非機能要件の確認

- パフォーマンス要件
- セキュリティ要件
- 可用性要件
- 運用要件

## Output Format

```markdown
# 要件定義書

## 1. 目的 (Why)

## 2. 成果物 (What)

## 3. 利用者 (Who)

## 4. 実行環境 (Where)

## 5. スケジュール (When)

## 6. 技術方針 (How)

## 7. スコープ

### 7.1 IN

### 7.2 OUT

### 7.3 前提条件

### 7.4 制約

## 8. 非機能要件
```

## Completion Criteria (DoD)

- [ ] 5W1Hの全項目が明示されている（未定義項目は次ステージへ引き渡す）
- [ ] スコープ IN/OUT が定義されている
- [ ] 出力が上記フォーマットに準拠している

## Handoff → 02

出力した要件定義書を `02_undefined_detection` に渡す。
未定義と判明した項目には `[UNDEFINED]` タグを付与する。
