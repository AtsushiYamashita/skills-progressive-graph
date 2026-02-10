# Stage 08 Output: LangGraph Design Specification

```
[STAGE-START]    Stage:08 | Name:langgraph_blueprint | Mode:A | Input:wbs+dod+dependency+verification | Timestamp:2026-02-11T03:21:04+09:00
[STAGE-PROGRESS] Stage:08 | Step:state_definition | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:08 | Step:node_definition | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:08 | Step:edge_definition | Status:IN_PROGRESS
[STAGE-PROGRESS] Stage:08 | Step:graph_construction | Status:IN_PROGRESS
```

> Mode A 選択理由: ユーザーの原文にグラフ関連キーワードなし → Mode Bを適用するが、プロジェクト自体がBot開発のため Mode A（プロジェクト用StateGraph）を生成。

## 1. State Schema

```python
from typing import TypedDict, Annotated, Literal
from langgraph.graph import StateGraph, START, END
from langgraph.graph.message import add_messages

class FAQBotBuildState(TypedDict):
    messages: Annotated[list, add_messages]
    current_phase: str
    task_status: dict[str, Literal["pending", "in_progress", "done", "failed"]]
    artifacts: dict[str, str]
    verification_results: dict[str, bool]
    retry_count: int
```

## 2. Node Definitions

### Supervisor（コマンダー）

```python
def supervisor_node(state: FAQBotBuildState) -> dict:
    pending = [wp for wp, s in state["task_status"].items() if s == "pending"]
    executable = get_executable_tasks(pending, state["artifacts"])
    if not executable:
        return {"current_phase": "verifying"}
    batch = executable[:5]  # 並列上限5
    return {"current_phase": "executing", "task_status": {wp: "in_progress" for wp in batch}}
```

### Workers

| Node ID  | WP ID | Worker Type    | 責務                           |
| -------- | ----- | -------------- | ------------------------------ |
| worker_1 | 1.1.1 | Setup          | Slack App登録・Token取得       |
| worker_2 | 1.1.2 | Setup          | Boltフレームワークセットアップ |
| worker_3 | 1.1.3 | Implementation | メッセージ受信ハンドラ実装     |
| worker_4 | 1.2.1 | Infrastructure | Elasticsearchセットアップ      |
| worker_5 | 1.2.2 | Data           | FAQデータ投入パイプライン      |
| worker_6 | 1.2.3 | Implementation | 検索API実装                    |
| worker_7 | 1.3.1 | Testing        | Bot↔検索API結合テスト          |
| worker_8 | 1.3.2 | Deployment     | AWS Lambdaデプロイ             |

### Verifier

```python
def verifier_node(state: FAQBotBuildState) -> dict:
    results = {
        "all_dod_met": all(s == "done" for s in state["task_status"].values()),
        "artifacts_exist": len(state["artifacts"]) == 8,
        "integration_pass": state["artifacts"].get("1.3.1") is not None,
    }
    all_pass = all(results.values())
    return {
        "current_phase": "done" if all_pass else "replanning",
        "verification_results": results,
        "retry_count": state["retry_count"] + (0 if all_pass else 1),
    }
```

## 3. Edge Definitions

```python
def route_supervisor(state):
    if state["current_phase"] == "verifying":
        return "verifier"
    return "worker_batch"

def route_verifier(state):
    if state["current_phase"] == "done":
        return END
    if state["retry_count"] > 2:
        return "human_escalation"
    return "supervisor"
```

## 4. Graph Construction

```python
graph = StateGraph(FAQBotBuildState)
graph.add_node("supervisor", supervisor_node)
graph.add_node("worker_batch", worker_batch_node)
graph.add_node("verifier", verifier_node)
graph.add_node("human_escalation", human_escalation_node)

graph.add_edge(START, "supervisor")
graph.add_conditional_edges("supervisor", route_supervisor)
graph.add_edge("worker_batch", "supervisor")
graph.add_conditional_edges("verifier", route_verifier)
graph.add_edge("human_escalation", END)

app = graph.compile()
```

## 5. StateGraph Diagram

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

## 6. Node-WP Mapping

| Node ID  | WP IDs | Worker Type    |
| -------- | ------ | -------------- |
| worker_1 | 1.1.1  | Setup          |
| worker_2 | 1.1.2  | Setup          |
| worker_3 | 1.1.3  | Implementation |
| worker_4 | 1.2.1  | Infrastructure |
| worker_5 | 1.2.2  | Data           |
| worker_6 | 1.2.3  | Implementation |
| worker_7 | 1.3.1  | Testing        |
| worker_8 | 1.3.2  | Deployment     |

```
[STAGE-ARTIFACT] Stage:08 | Artifact:langgraph_spec | Format:markdown+python | Size:120 lines
[STAGE-END]      Stage:08 | Result:PASS | Duration:12s | Handoff→09
```
