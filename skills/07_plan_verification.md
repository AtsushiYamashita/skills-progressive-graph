# 計画検証 (Plan Verification)

## Purpose

パイプライン前半（01–06）の全出力を横断的に検証し、
計画としての整合性・完全性・実行可能性を保証する品質ゲート。

## Input

- 01: 構造化要件定義書
- 02: 未定義検出レポート + 改訂版要件
- 03: WBSツリー + WBS辞書
- 04: DoD定義ドキュメント
- 05: 依存関係分析レポート
- 06: Mermaid可視化レポート

## Process

### Verification Checklist

各チェック項目を PASS / FAIL で判定:

#### V1: 要件 ↔ WBS 整合性

- [ ] 要件のスコープIN全項目がWBSのいずれかのWPにマッピングされている
- [ ] WBSに要件スコープOUTの項目が混入していない
- **検証方法**: 要件IN項目リスト × WPリストのクロスリファレンス

#### V2: WBS 100%ルール

- [ ] 各親ノードの子ノードが親のスコープを100%カバーしている
- [ ] 重複するWPが存在しない
- **検証方法**: 親子関係の網羅性チェック

#### V3: DoD 完全性

- [ ] 全WPにDoDが定義されている（漏れなし）
- [ ] 全DoDがSMART基準を満たしている
- [ ] 主観的判断を要するDoDが0件
- **検証方法**: WPリスト × DoDリストの全単射チェック

#### V4: 依存グラフ健全性

- [ ] 循環依存が0件
- [ ] 孤立ノードがスコープ内で妥当（独立タスクとして説明可能）
- [ ] クリティカルパスが算出されている
- **検証方法**: トポロジカルソート成功 + 連結性チェック

#### V5: Mermaid構文正当性

- [ ] 全Mermaidコードブロックがパース可能
- [ ] フローチャートのノード数 = WP数
- [ ] Gantt図のタスク数 = WP数
- **検証方法**: Mermaid構文の静的チェック

#### V6: 一貫性（Cross-cutting）

- [ ] WP ID体系が全ドキュメントで統一されている
- [ ] 用語が揺れていない（同一概念に異なる名称を使用していない）

## Output Format

```markdown
# Plan Verification Report

## Summary

| Check                | Status    | Details |
| -------------------- | --------- | ------- |
| V1: 要件↔WBS整合     | PASS/FAIL | ...     |
| V2: WBS 100%ルール   | PASS/FAIL | ...     |
| V3: DoD完全性        | PASS/FAIL | ...     |
| V4: 依存グラフ健全性 | PASS/FAIL | ...     |
| V5: Mermaid構文      | PASS/FAIL | ...     |
| V6: 一貫性           | PASS/FAIL | ...     |

## Overall: PASS / FAIL

## Failure Details（FAILの場合）

### V[N]: 問題の詳細

- **問題箇所**: 具体的な項目ID/セクション
- **問題内容**: 何が不整合/不足か
- **修正案**: どう修正すべきか
- **フォールバック先**: Stage 03
```

## Decision Logic

```
IF all checks PASS:
  → Proceed to 08_langgraph_immpe
ELSE:
  → Report failures to Commander
  → Commander determines fallback target based on failed check:

      V1 (要件↔WBS整合)   → Stage 03 (WBS再分解)
      V2 (100%ルール)      → Stage 03 (WBS再分解)
      V3 (DoD完全性)      → Stage 04 (DoD再定義)
      V4 (依存グラフ)     → Stage 05 (依存再分析)
      V5 (Mermaid構文)    → Stage 06 (Mermaid再生成)
      V6 (一貫性)         → Stage 03 (全体再構築)
      複数チェックFAIL   → 最も上流のステージにフォールバック

  → Preserve upstream artifacts (fallback先より前の成果物を保持)
  → Increment retry counter
  → IF retry_count > 2: Escalate to user
```

## Completion Criteria (DoD)

- [ ] 全6チェック項目が評価されている
- [ ] 全体判定（PASS/FAIL）が明示されている
- [ ] FAILの場合、修正案とフォールバック先が記載されている

## Handoff → 08 (on PASS)

検証レポートを `08_langgraph_immpe` に渡す。
03–06の全出力も併せて引き継ぐ（LangGraph設計の入力）。

## Fallback (on FAIL)

失敗レポートを該当ステージに返す（V1/V2→03、V3→04、V4→05、V5→06、V6→03）。
fallback先より上流の成果物は保持し、該当ステージから再開する。
