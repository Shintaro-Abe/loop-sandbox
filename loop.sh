#!/usr/bin/env bash
# loop.sh — 自律実装ループの外側ループ（ADR-0001）
# 使い方: ./loop.sh <要件Issue番号>
# 責務: イテレーションの起動・反復、停止条件の決定的制御、中断と失敗の区別。
set -u

# ===== 設定（対象リポジトリに合わせて調整） =====
MAX_ITER=10            # 最大イテレーション数（Q7）
TIMEOUT_SECS=7200      # 全体タイムアウト 2時間（Q7）
LABEL="agent-ok"       # 要件Issueの対象ラベル
BRANCH_PREFIX="agent/issue-"
# ================================================

ISSUE="${1:-}"
[ -z "$ISSUE" ] && { echo "使い方: ./loop.sh <要件Issue番号>"; exit 64; }

STATE_DIR=".loop"
NOTES="LOOP_NOTES.md"
START_TS=$(date +%s)

say() { echo "[loop] $*"; }

# ---- 事前確認（手順書 Phase 0 相当の最低限） ----
command -v claude >/dev/null || { say "claude が見つかりません"; exit 69; }
command -v gh     >/dev/null || { say "gh が見つかりません"; exit 69; }
gh auth status >/dev/null 2>&1 || { say "gh 未認証です"; exit 69; }

ISSUE_JSON=$(gh issue view "$ISSUE" --json title,body,labels 2>/dev/null) \
  || { say "要件Issue #$ISSUE を取得できません"; exit 66; }
echo "$ISSUE_JSON" | grep -q "\"$LABEL\"" \
  || { say "Issue #$ISSUE に対象ラベル '$LABEL' がありません。対象外です"; exit 65; }

# ---- ブランチ準備（1 Issue = 1 ブランチ） ----
BRANCH="${BRANCH_PREFIX}${ISSUE}"
git fetch origin >/dev/null 2>&1
if git rev-parse --verify "$BRANCH" >/dev/null 2>&1; then
  say "既存ブランチ $BRANCH で再開します"
  git checkout "$BRANCH" >/dev/null 2>&1
else
  git checkout -b "$BRANCH" >/dev/null 2>&1 || { say "ブランチ作成に失敗"; exit 70; }
fi

mkdir -p "$STATE_DIR"
echo "$ISSUE" > "$STATE_DIR/ISSUE"

# ---- 中断からの再開 ----
if [ -f "$STATE_DIR/SUSPENDED" ]; then
  say "前回は中断でした。再開します: $(cat "$STATE_DIR/SUSPENDED")"
  rm -f "$STATE_DIR/SUSPENDED"
fi

# ---- メモリファイルの初期化（二部構成: Q10） ----
if [ ! -f "$NOTES" ] || ! grep -q "^# LOOP_NOTES: Issue #$ISSUE" "$NOTES" 2>/dev/null; then
  TITLE=$(echo "$ISSUE_JSON" | python3 -c 'import sys,json;print(json.load(sys.stdin)["title"])')
  cat > "$NOTES" <<EOF
# LOOP_NOTES: Issue #$ISSUE — $TITLE

## 現在状態（毎イテレーション上書き）
未着手。要件Issue #$ISSUE を読み、実装計画を立てるところから。

## 試行履歴（追記・各イテレーション1〜3行に圧縮）
EOF
  say "メモリファイルを初期化しました"
fi

# ---- イテレーションカウンタ（中断再開をまたいで持続） ----
ITER=0
[ -f "$STATE_DIR/ITER" ] && ITER=$(cat "$STATE_DIR/ITER")

# ---- 外側ループ本体 ----
while true; do
  # 停止条件1: 最大イテレーション数
  if [ "$ITER" -ge "$MAX_ITER" ]; then
    say "最大イテレーション数($MAX_ITER)に到達。失敗として停止します"
    FAIL_REASON="最大イテレーション数 $MAX_ITER に到達"
    break
  fi
  # 停止条件2: 全体タイムアウト
  ELAPSED=$(( $(date +%s) - START_TS ))
  if [ "$ELAPSED" -ge "$TIMEOUT_SECS" ]; then
    say "タイムアウト(${TIMEOUT_SECS}s)に到達。失敗として停止します"
    FAIL_REASON="全体タイムアウト ${TIMEOUT_SECS}s に到達"
    break
  fi

  ITER=$((ITER + 1)); echo "$ITER" > "$STATE_DIR/ITER"
  say "=== イテレーション $ITER / $MAX_ITER (経過 ${ELAPSED}s) ==="

  # イテレーション実行（フレッシュなコンテキスト。記憶はメモリファイルのみ）
  OUT=$(claude -p "/loop $ISSUE" 2>&1)
  RC=$?
  echo "$OUT" > "$STATE_DIR/last-iteration.log"

  # 中断判定: Claude側のサブスク枠枯渇（誤検出防止のため非0終了時のみ判定）
  if [ $RC -ne 0 ] && echo "$OUT" | grep -qiE "usage limit|rate limit|limit reached"; then
    echo "claude usage limit (iter $ITER)" > "$STATE_DIR/SUSPENDED"
  fi
  # 中断判定: 審判(Codex)側の枠枯渇（judge.sh がマーカーを置く）
  if [ -f "$STATE_DIR/SUSPENDED" ]; then
    say "サブスク枠の枯渇を検出。失敗ではなく中断として終了します（再実行で再開）"
    exit 75  # EX_TEMPFAIL
  fi
  [ $RC -ne 0 ] && say "警告: イテレーションが非0終了 (rc=$RC)。ログ: $STATE_DIR/last-iteration.log"

  # 成功停止: 検証済みPRのURL（create-pr.sh がマーカーを置く）
  if [ -f "$STATE_DIR/PR_URL" ]; then
    say "検証済みPR: $(cat "$STATE_DIR/PR_URL")"
    say "正常終了。マージ＝リリースの判断は人間の責務です"
    exit 0
  fi
  # 失敗停止: ループ自身による達成不能の申告
  if [ -f "STOP_REPORT.md" ]; then
    say "ループが達成不能と判断しました。STOP_REPORT.md を確認してください"
    exit 1
  fi
done

# ---- 失敗停止: 停止レポートの生成（LLM申告なしで打ち切られたケース） ----
say "停止レポートを生成します"
claude -p "STOP_REPORT.md を作成してください。内容: 要件Issue #$ISSUE への取り組みが「$FAIL_REASON」により打ち切られました。LOOP_NOTES.md の試行履歴を踏まえ、(1)何を試したか (2)何が障害だったか (3)人間への引き継ぎ事項、を簡潔に書いてください。" >/dev/null 2>&1
[ -f "STOP_REPORT.md" ] || {
  printf '# STOP REPORT: Issue #%s\n\n%s。詳細は LOOP_NOTES.md を参照。\n' "$ISSUE" "$FAIL_REASON" > STOP_REPORT.md
}
say "STOP_REPORT.md を出力しました"
exit 1
