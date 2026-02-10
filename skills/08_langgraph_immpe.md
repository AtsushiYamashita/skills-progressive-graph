# LangGraph実装テンプレート (StateGraph Blueprint)

## Purpose

検証済みの計画をLangGraph StateGraphの設計仕様に変換する。
Supervisor-Workerパターンで、WBSの各ワークパッケージをノードとして配置。

### Scope Clarification: Mode A vs Mode B

このステージは**2つのモード**を持つ。コマンダーが文脈に応じて選択する:

| Mode       | 対象                              | いつ使う                                              |
| ---------- | --------------------------------- | ----------------------------------------------------- |
| **Mode A** | ユーザーのプロジェクト用LangGraph | ユーザーがLangGraphを含むシステムの計画を要求した場合 |
| **Mode B** | このスキル自体のパイプライン記述  | メタ的な自己参照（スキルの設計文書として）            |

- **Mode A** (デフォルト): WBSリーフノード → ワーカーノード、依存関係 → エッジとしてマッピング
- **Mode B**: 01-09ステージ → ノード、パイプライン順序 → エッジとして固定マッピング

> コマンダーは、ユーザーの原文に以下のキーワードが含まれている場合は Mode A を優先する:
> 「LangGraph」「StateGraph」「グラフ構造」「DAG」「ワークフロー」「pipeline」「オーケストレーション」
> 含まれていない場合、LangGraphは計画の内部表現（Mode B）として使用する。

## Input

- 03: WBSツリー + WBS辞書
- 04: DoD定義ドキュメント
- 05: 依存関係分析レポート（隣接リスト、並列グループ）
- 07: 検証レポート（PASS確認済み）

## Process

### Step 1: State定義

LangGraphの共有Stateを設計する:

```python
from typing import TypedDict, Annotated, Literal
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

class PlanExecutionState(TypedDict):
    """Supervisor-Worker共有ステート"""
    # メッセージ履歴（Annotated reducerで追記型）
    messages: Annotated[list, add_messages]

    # 現在のフェーズ
    current_phase: str  # "planning" | "executing" | "verifying"

    # WBSタスクの進捗管理
    task_status: dict[str, Literal["pending", "in_progress", "done", "failed"]]

    # 各ワーカーの出力アーティファクト
    artifacts: dict[str, str]  # {wp_id: artifact_content}

    # 検証結果
    verification_results: dict[str, bool]  # {check_id: pass/fail}

    # リトライカウンター
    retry_count: int
```

### Step 2: ノード定義

#### Supervisorノード（コマンダー）

```python
def supervisor_node(state: PlanExecutionState) -> dict:
    """
    次に実行すべきワーカーを決定する。
    - 依存関係に基づき、実行可能なタスクを選択
    - 並列実行可能なタスクはバッチとして送出
    - 全タスク完了時は検証ノードへルーティング
    """
    pending_tasks = [
        wp_id for wp_id, status in state["task_status"].items()
        if status == "pending"
    ]

    # 依存が解決済みのタスクを抽出
    executable = get_executable_tasks(pending_tasks, state["artifacts"])

    if not executable:
        # 全タスク完了 → 検証へ
        return {"current_phase": "verifying"}

    # 次のバッチを選択（上限: 5ワーカー/バッチ）
    batch = executable[:5]  # 並列上限を超える場合は次バッチに繰り越し
    return {
        "current_phase": "executing",
        "task_status": {wp: "in_progress" for wp in batch}
    }
```

#### Workerノード（汎用テンプレート）

```python
def worker_node(state: PlanExecutionState, wp_id: str) -> dict:
    """
    単一ワークパッケージを実行し、DoDに基づき自己検証する。
    """
    # 1. タスク実行
    artifact = execute_work_package(wp_id, state["artifacts"])

    # 2. DoD自己検証
    dod_met = verify_dod(wp_id, artifact)

    return {
        "artifacts": {wp_id: artifact},
        "task_status": {wp_id: "done" if dod_met else "failed"}
    }
```

#### Verifierノード

```python
def verifier_node(state: PlanExecutionState) -> dict:
    """
    全タスク完了後の最終検証。
    07_plan_verificationの基準を適用。
    """
    results = run_verification_checks(state["artifacts"])

    all_pass = all(results.values())

    return {
        "current_phase": "done" if all_pass else "replanning",
        "verification_results": results,
        "retry_count": state["retry_count"] + (0 if all_pass else 1)
    }
```

### Step 3: エッジ定義

```python
def route_supervisor(state: PlanExecutionState) -> str:
    """Supervisorからのルーティング"""
    if state["current_phase"] == "verifying":
        return "verifier"
    return "worker_batch"

def route_verifier(state: PlanExecutionState) -> str:
    """Verifierからのルーティング"""
    if state["current_phase"] == "done":
        return END
    if state["retry_count"] > 2:
        return "human_escalation"
    return "supervisor"  # 再計画ループ
```

### Step 4: グラフ構築

```python
# StateGraph構築
graph = StateGraph(PlanExecutionState)

# ノード追加
graph.add_node("supervisor", supervisor_node)
graph.add_node("worker_batch", worker_batch_node)
graph.add_node("verifier", verifier_node)
graph.add_node("human_escalation", human_escalation_node)

# エッジ追加
graph.add_edge(START, "supervisor")
graph.add_conditional_edges("supervisor", route_supervisor)
graph.add_edge("worker_batch", "supervisor")
graph.add_conditional_edges("verifier", route_verifier)
graph.add_edge("human_escalation", END)

# コンパイル
app = graph.compile()
```

### Step 5: StateGraph Mermaid図

```mermaid
stateDiagram-v2
    [*] --> Supervisor

    Supervisor --> WorkerBatch : executable tasks exist
    Supervisor --> Verifier : all tasks done

    WorkerBatch --> Supervisor : batch complete

    Verifier --> [*] : ALL PASS
    Verifier --> Supervisor : FAIL (retry ≤ 2)
    Verifier --> HumanEscalation : FAIL (retry > 2)

    HumanEscalation --> [*]

    state WorkerBatch {
        [*] --> Worker1
        [*] --> Worker2
        [*] --> WorkerN
        Worker1 --> [*]
        Worker2 --> [*]
        WorkerN --> [*]
    }
```

## Output Format

```markdown
# LangGraph Design Specification

## 1. State Schema

（TypedDict定義）

## 2. Node Definitions

（各ノードの擬似コード + 責務説明）

## 3. Edge Definitions

（ルーティングロジック）

## 4. Graph Construction

（StateGraph組み立てコード）

## 5. StateGraph Diagram

（Mermaid stateDiagram-v2）

## 6. Node-WP Mapping

| Node ID  | WP IDs  | Worker Type    |
| -------- | ------- | -------------- |
| worker_1 | 1.1.1.1 | Implementation |
| worker_2 | 1.1.1.2 | Testing        |
| ...      | ...     | ...            |
```

## Completion Criteria (DoD)

- [ ] State定義が全必要フィールドを含んでいる
- [ ] ノード数 = WBSリーフ数（ワーカー） + supervisor + verifier + human_escalation
- [ ] エッジ定義がフォールバックパスを含んでいる
- [ ] StateGraph Mermaid図がレンダリング可能
- [ ] Node-WPマッピングが全WPをカバーしている

## Handoff → 09

LangGraph設計仕様全体を `09_subagent_verification` に渡す。
