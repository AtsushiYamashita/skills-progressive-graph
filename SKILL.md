---
name: progressive-graph-orchestrator
description: >
  Orchestrates structured planning before execution. Triggered when users request
  planning ("計画をたてて", "plan this", "設計して"). Decomposes ambiguous instructions
  into a verified, deliverable-driven execution plan with WBS, DoD, dependency graphs,
  Mermaid visualizations, and a LangGraph StateGraph blueprint.
---

# オーケストレーター — Progressive Graph

## Role Separation Protocol

When this skill activates, enforce the following role assignment:

| Role                       | Agent      | Responsibility                                                       |
| -------------------------- | ---------- | -------------------------------------------------------------------- |
| **Commander** (コマンダー) | Main Agent | Pipeline orchestration, quality gate enforcement, user communication |
| **Worker** (ワーカー)      | Sub-agents | Execute individual pipeline stages, return structured artifacts      |

### Commander Responsibilities

- Read this file, then progressively load worker definitions as needed
- Dispatch workers in pipeline order (01 → 09)
- Enforce quality gates at stages 07 and 09
- On verification failure: loop back to the indicated stage
- Report final plan to user with Mermaid visualization

### Worker Contract

Each worker receives structured input and must return:

1. **Artifact**: The stage output in the specified format
2. **Status**: `PASS` | `FAIL` with reason
3. **Handoff**: Data for the next stage

## Pipeline Execution

Execute stages sequentially. Load each `skills/0N_*.md` only when dispatching that stage (Progressive Disclosure).

```
01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 09
                                 ↑         |
                                 |    FAIL  |
                                 └─────────┘
                          ↑              |
                          |     FAIL     |
                          └──────────────┘ (→ 07)
```

### Stage Summary

| Stage | File                                | Worker | Purpose                | Output                           |
| ----- | ----------------------------------- | ------ | ---------------------- | -------------------------------- |
| 01    | @skills/01_plan_before_exec.md      | A      | Instruction Refinement | Structured requirements          |
| 02    | @skills/02_undefined_detection.md   | B      | Undefined Detection    | Resolved ambiguities             |
| 03    | @skills/03_wbs_decomposition.md     | —      | WBS Decomposition      | Hierarchical task tree           |
| 04    | @skills/04_dod_definition.md        | —      | DoD Definition         | Verifiable completion criteria   |
| 05    | @skills/05_dependency_extractor.md  | —      | Dependency Extraction  | Dependency graph + critical path |
| 06    | @skills/06_marmaid_output.md        | —      | Mermaid Output         | Human-readable diagrams          |
| 07    | @skills/07_plan_verification.md     | —      | Plan Verification      | Validation report (PASS/FAIL)    |
| 08    | @skills/08_langgraph_immpe.md       | —      | LangGraph Blueprint    | StateGraph design spec           |
| 09    | @skills/09_subagent_verification.md | —      | Final Verification     | Deployment readiness report      |

## Trigger Conditions

Activate this skill when user intent matches ANY of:

### Explicit Planning Requests

- 「計画をたてて」「計画して」「プランを作って」
- "plan this", "create a plan", "design the architecture"
- 「設計して」「分解して」「WBSを作って」

### Implicit Planning Requests (Implementation with Ambiguity)

- 「～を作ってほしい」「～を実装して」where scope is ambiguous
- 「～のスキルを作って」「～のシステムを構築して」
- Any request combining scope definition + execution ordering

> **Commander Rule**: When an implementation request contains 2+ undefined elements
> (What/How/Where unclear), activate this skill BEFORE entering execution mode.
> Propose planning to the user: 「実装前に計画フェーズを実行してよろしいですか？」

## Deliverables

Upon successful pipeline completion (stage 09 PASS), present to user:

1. **Structured Requirements** — 5W1H formatted specification
2. **WBS Tree** — Hierarchical decomposition (Markdown)
3. **DoD Table** — Per-task completion criteria
4. **Dependency Graph** — Mermaid flowchart
5. **Gantt Chart** — Mermaid Gantt diagram
6. **LangGraph Blueprint** — StateGraph node/edge specification
7. **Verification Report** — All quality gates passed
8. **Failure Registry (失敗登録簿)** — All FAIL events, fallback loops, BLOCKER resolutions, `[ASSUMED]` items

### Failure Registry Format

```markdown
# Failure Registry

## Summary

- Total FAIL events: N
- Fallback loops: N
- BLOCKER→ASSUMED demotions: N
- Max retry depth reached: Y/N

## Event Log

### [FAIL-001] Stage:07 | Check:V3 | Retry:1/2

- **Timestamp**: {ISO8601}
- **Failed check**: DoD完全性 — WP-1.1.2のDoD未定義
- **Root cause**: 03で分解追加されたWPに04がDoD生成を漏らした
- **Remediation**: Fallback→04, DoD追加
- **Result**: Resolved at retry 1

### [ASSUMED-001] Stage:02 | Item:UNDEFINED-003

- **Original**: 🔴 BLOCKER — デプロイ先未定
- **User response**: 「わからない」
- **Assumed value**: AWS ECS (業界標準のデフォルト)
- **Risk**: 本番環境で不適合の可能性
```

> Failure Registryはパイプライン実行中にインクリメンタルに構築される。
> 各ステージのFAIL/ASSUMED発生時にコマンダーがエントリを追加する。

## User Interaction Protocol

The pipeline is NOT purely autonomous. The following checkpoints require user interaction:

### Checkpoint 1: BLOCKER Resolution (Stage 02)

When Stage 02 detects 🔴 BLOCKER items:

```
[CMD-PAUSE]      Stage:02 | Reason:BLOCKER_DETECTED | Count:{N}
[CMD-ESCALATE]   Reason:BLOCKER | UserPrompt:{question_list}
```

1. Commander PAUSES the pipeline
2. Commander presents BLOCKER list to user with resolution options
3. Commander WAITS for user response
4. Commander feeds resolved answers back to Stage 02
5. Stage 02 re-evaluates → if BLOCKER count = 0, pipeline resumes

### Checkpoint 2: Plan Confirmation (Stage 06, Optional)

After Stage 06 generates Mermaid visualizations:

```
[CMD-CONFIRM]    Stage:06 | Action:PRESENT_PLAN | Artifacts:[flowchart, gantt]
```

1. Commander presents WBS + Mermaid diagrams to user
2. Commander asks: 「この計画で進めてよろしいですか？」
3. On approval → proceed to Stage 07
4. On rejection → user provides feedback → return to relevant stage

> This checkpoint is RECOMMENDED for large projects (WP count > 10)
> and OPTIONAL for small projects (WP count ≤ 10).

### Checkpoint 3: Escalation (Retry Limit)

When retry_count > 2 at any verification gate:

1. Commander presents all failed checks and attempted remediation
2. Commander asks user for guidance
3. User may: adjust scope, override checks, or abort

## Verbose Logging Protocol

All pipeline stages MUST emit structured log entries. Logging is not optional.

### Stage Lifecycle Logs

```
[STAGE-START]    Stage:{NN} | Name:{file_name} | Input:{summary} | Timestamp:{ISO8601}
[STAGE-PROGRESS] Stage:{NN} | Step:{step_name} | Status:IN_PROGRESS | Detail:{what}
[STAGE-ARTIFACT] Stage:{NN} | Artifact:{name} | Format:{type} | Size:{n} lines
[STAGE-END]      Stage:{NN} | Result:PASS|FAIL | Duration:{elapsed} | Handoff→{next}
```

### Verification Logs

```
[VERIFY-START]   Gate:{07|09} | Checks:{N} total
[VERIFY-CHECK]   Gate:{NN} | Check:{ID} | Name:{name} | Result:PASS|FAIL | Detail:{reason}
[VERIFY-END]     Gate:{NN} | Overall:PASS|FAIL | Passed:{n}/{total}
[VERIFY-FALLBACK] Gate:{NN} | Target:Stage {MM} | Retry:{count}/2 | Reason:{cause}
```

### Commander Logs

```
[CMD-DISPATCH]   Worker:{A|B|—} | Stage:{NN} | Task:{description}
[CMD-RECEIVE]    Stage:{NN} | Status:PASS|FAIL | Artifacts:[list]
[CMD-DECISION]   Action:{proceed|fallback|escalate} | Reason:{why}
[CMD-ESCALATE]   Reason:{cause} | RetryCount:{n} | UserPrompt:{question}
```

### DoD Evaluation Logs

See @skills/protocol/dod_definition.d for per-criterion log format.

## Error Recovery

- **Stage 07 FAIL**: Return to stage 03, preserve 01/02 artifacts
- **Stage 09 FAIL**: Return to stage 07, preserve 01–06 artifacts
- **Worker timeout/error**: Commander reports to user, requests guidance
- **Max retries**: 2 loops per fallback path before escalating to user
