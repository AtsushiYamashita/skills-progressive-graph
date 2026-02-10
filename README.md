# Progressive Graph Orchestrator

> An Agent Skill that transforms "計画をたてて" into a rigorous, verified execution plan.

## Overview

This skill implements a **Commander-Worker** pattern for structured project planning:

- **Commander** (Main Agent): Reads `SKILL.md`, orchestrates the 9-stage pipeline, enforces quality gates
- **Workers** (Sub-agents): Execute individual pipeline stages, return structured artifacts

## Pipeline

```
User: "計画をたてて"
  │
  ▼
┌─────────────────────────────────────────────────┐
│ SKILL.md — Orchestrator (Commander)             │
├─────────────────────────────────────────────────┤
│ 01  Instruction Refinement        → Worker A    │
│ 02  Undefined Detection           → Worker B    │
│ 03  WBS Decomposition                           │
│ 04  DoD Definition                              │
│ 05  Dependency Extraction                       │
│ 06  Mermaid Output                              │
│ 07  Plan Verification ◄──── FAIL → loop to 03  │
│ 08  LangGraph Blueprint                         │
│ 09  Sub-agent Verification ◄─ FAIL → loop to 07│
└─────────────────────────────────────────────────┘
  │
  ▼
Verified Plan + Mermaid Diagrams + LangGraph Spec
```

## Deliverables

| #   | Artifact                | Format                                     |
| --- | ----------------------- | ------------------------------------------ |
| 1   | Structured Requirements | Markdown (5W1H)                            |
| 2   | WBS Tree + Dictionary   | Markdown + JSON                            |
| 3   | DoD Table               | Markdown table                             |
| 4   | Dependency Graph        | JSON adjacency list                        |
| 5   | Mermaid Visualizations  | Flowchart + Gantt                          |
| 6   | LangGraph Blueprint     | Python pseudocode + Mermaid stateDiagram   |
| 7   | Verification Reports    | Stage 07 + 09 reports                      |
| 8   | Failure Registry        | FAIL events, fallback loops, ASSUMED items |

## File Structure

```
skills-progressive-graph/
├── SKILL.md                         # Orchestrator entry point
├── README.md                        # This file
├── skills/
│   ├── 01_plan_before_exec.md       # Worker A: Instruction refinement
│   ├── 02_undefined_detection.md    # Worker B: Ambiguity detection
│   ├── 03_wbs_decomposition.md      # WBS decomposition (100% rule)
│   ├── 04_dod_definition.md         # Definition of Done (SMART)
│   ├── 05_dependency_extractor.md   # Dependency graph + critical path
│   ├── 06_marmaid_output.md         # Mermaid diagrams
│   ├── 07_plan_verification.md      # Quality gate (6 checks)
│   ├── 08_langgraph_immpe.md        # LangGraph StateGraph template
│   ├── 09_subagent_verification.md  # Final verification gate
│   └── protocol/
│       └── dod_definition.d         # DoD protocol template
├── docs/
│   ├── refelences.md                # References
│   └── temp/                        # Downloaded research materials
└── .agent/
    ├── _skills_memo.md              # Skills system notes
    ├── _rules_memo.md               # Rules system notes
    └── _remote-subagent.md          # Remote sub-agent notes
```

## Verbose Logging

All pipeline stages emit structured log entries for observability:

```
[STAGE-START]  Stage:01 | Name:plan_before_exec | Input:{summary}
[STAGE-PROGRESS] Stage:01 | Step:5W1H_extraction | Status:IN_PROGRESS
[STAGE-ARTIFACT] Stage:01 | Artifact:requirements_doc | Size:{n} lines
[STAGE-END]    Stage:01 | Result:PASS | Duration:{t} | Handoff→02
```

See `skills/protocol/dod_definition.d` for DoD-level logging format.

## Usage

This skill is designed for Agent Skills-compatible environments (Antigravity, Gemini CLI, etc.).

1. Place this repository in your agent's skill search path
2. The agent discovers the skill via `SKILL.md` frontmatter
3. When user triggers planning, the agent reads `SKILL.md` and follows the pipeline
4. Each stage file is loaded progressively (only when dispatched)

## License

MIT
