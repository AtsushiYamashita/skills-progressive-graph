# サブエージェント検証 (Sub-agent Verification)

## Purpose

LangGraph設計仕様の最終検証。
各ノードの実行可能性、ハンドオフの正当性、全体設計のデプロイ適格性を判定する。
このゲートを通過した計画のみが実行フェーズに移行できる。

## Input

- 08の出力: LangGraph設計仕様
- 03: WBSツリー（WP一覧の照合用）
- 04: DoD定義（充足可能性の検証用）
- 05: 依存関係分析レポート（エッジ正当性の照合用）

## Process

### Verification Checklist

#### S1: ノードカバレッジ

**Mode A** (ユーザープロジェクト用):

- [ ] 全WPに対応するワーカーノードが存在する
- [ ] Supervisorノードが存在する
- [ ] Verifierノードが存在する
- [ ] Human Escalationノードが存在する
- **期待値**: ノード数 ≥ WPリーフ数 + 3

**Mode B** (スキル自身のパイプライン記述):

- [ ] 兩01-09ステージに対応するノードが存在する
- [ ] Supervisor/Verifier/Human Escalationノードが存在する
- **期待値**: ノード数 ≥ 12 (9ステージ + 3インフラ)

#### S2: エッジ整合性

- [ ] 依存グラフの全FS/SS/FF関係がエッジで表現されている
- [ ] フォールバックパス（Verifier → Supervisor）が存在する
- [ ] 終了パス（Verifier → END）が存在する
- [ ] エスカレーションパス（retry > 2 → Human Escalation）が存在する
- **検証方法**: 05の隣接リスト × 08のエッジ定義のクロスチェック

#### S3: State Schema妥当性

- [ ] 全ノードが読み書きするStateフィールドが定義されている
- [ ] Annotated reducerが競合しない（並列ワーカーの結果マージが安全）
- [ ] イミュータブル設計（ノードはpartial updateを返す）

#### S4: DoD充足可能性

- [ ] 各ワーカーノードの出力がDoDの検証方法で確認可能
- [ ] 自動検証のDoDにはVerifierノードでの検証ロジックが対応
- [ ] 手動検証のDoDにはHuman-in-the-loop介入点が対応

#### S5: ハンドオフプロトコル

- [ ] Worker → Supervisor のハンドオフでartifactが確実にStateに書き込まれる
- [ ] Supervisor → Worker のディスパッチでtask_statusが正しく更新される
- [ ] Verifier → Supervisor のフォールバックでretry_countが正しくインクリメントされる

#### S6: 実行可能性

- [ ] LangGraphコードの構文がターゲット言語/ランタイムと互換（デフォルト: Python 3.10+）
- [ ] 循環参照がグラフ定義に含まれていない（条件分岐を除く）
- [ ] コンパイル（`graph.compile()`）が成功する設計

> Mode Bの場合、ターゲット言語はスキル定義言語（Markdown）に置き換え、実行可能性=「ノード定義が実装ステップに変換可能」で判定する。

## Output Format

```markdown
# Sub-agent Verification Report

## Summary

| Check                | Status    | Details |
| -------------------- | --------- | ------- |
| S1: ノードカバレッジ | PASS/FAIL | ...     |
| S2: エッジ整合性     | PASS/FAIL | ...     |
| S3: State Schema     | PASS/FAIL | ...     |
| S4: DoD充足可能性    | PASS/FAIL | ...     |
| S5: ハンドオフ       | PASS/FAIL | ...     |
| S6: 実行可能性       | PASS/FAIL | ...     |

## Overall: PASS / FAIL

## On PASS

計画フェーズ完了。以下の成果物をユーザーに提示:

1. 構造化要件定義書
2. WBSツリー + WBS辞書
3. DoD定義一覧
4. Mermaid可視化（フローチャート + Gantt）
5. LangGraph StateGraph設計仕様
6. 全検証レポート

## On FAIL

### 失敗項目の詳細

- **問題箇所**: ...
- **問題内容**: ...
- **修正案**: ...
- **フォールバック先**: Stage 07（計画検証から再実行）
```

## Decision Logic

```
IF all checks PASS:
  → Pipeline complete
  → Commander presents deliverables to user
  → Transition to EXECUTION phase
ELSE:
  → Report failures to Commander
  → Commander initiates fallback to Stage 07
  → Preserve Stage 01–06 artifacts
  → Increment retry counter
  → IF retry_count > 2: Escalate to user
```

## Completion Criteria (DoD)

- [ ] 全6チェック項目が評価されている
- [ ] 全体判定（PASS/FAIL）が明示されている
- [ ] FAILの場合、修正案が提示されている
- [ ] PASSの場合、最終成果物リストが明示されている

## Terminal State

This is the final stage. On PASS, the orchestrator pipeline terminates
and the Commander transitions to execution oversight mode.
