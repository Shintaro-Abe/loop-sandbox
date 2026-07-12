#!/usr/bin/env bash
# create-pr.sh — PR作成ゲート
# 二段検証（機械検証 --full → 審判）を通過しない限り PR を作成できない構造的ゲート。
# settings.json では `gh pr create` を直接許可せず、本スクリプト経由のみとする。
set -u

STATE_DIR=".loop"
ISSUE="${1:-$(cat "$STATE_DIR/ISSUE" 2>/dev/null)}"
[ -z "$ISSUE" ] && { echo "[gate] 要件Issue番号が不明です" >&2; exit 64; }
HOOKS_DIR="$(cd "$(dirname "$0")" && pwd)"

# ゲート1: 機械検証（全量）
"$HOOKS_DIR/verify.sh" --full || { echo "[gate] 機械検証で不合格。PRは作成しません" >&2; exit 2; }

# ゲート2: 審判
JUDGE_OUT=$("$HOOKS_DIR/judge.sh" "$ISSUE")
JRC=$?
if [ $JRC -eq 75 ]; then
  echo "[gate] 審判が枠枯渇で中断。外側ループが再開を扱います" >&2; exit 75
fi
if [ $JRC -ne 0 ]; then
  # must_fix をメモリファイルの現在状態に反映（Q8/T8: フィードバック経路）
  MUST_FIX=$(echo "$JUDGE_OUT" | python3 -c 'import sys,json;d=json.load(sys.stdin);print("\n".join("- [審判must_fix] "+x for x in d.get("must_fix",[])) or "- [審判] fail（must_fix記載なし。reasonsを確認）")' 2>/dev/null)
  python3 - "$MUST_FIX" <<'PY'
import sys, re
must_fix = sys.argv[1]
p = "LOOP_NOTES.md"
s = open(p, encoding="utf-8").read()
s = re.sub(r"(## 現在状態（毎イテレーション上書き）\n)",
           r"\1【審判不合格。次イテレーションで対応必須】\n" + must_fix + "\n\n", s, count=1)
open(p, "w", encoding="utf-8").write(s)
PY
  echo "[gate] 審判で不合格。must_fix をメモリファイルに反映しました:" >&2
  echo "$JUDGE_OUT" >&2
  exit 1
fi

# 両ゲート通過 → 検証済みPRを作成
git push -u origin "$(git branch --show-current)" || { echo "[gate] pushに失敗" >&2; exit 70; }
PR_URL=$(gh pr create \
  --title "$(gh issue view "$ISSUE" --json title --template '{{.title}}') (closes #$ISSUE)" \
  --body "$(printf 'Closes #%s\n\n自律実装ループによる検証済みPR（機械検証・審判の両ゲート通過済み）。\n審判判定: %s\n' "$ISSUE" "$JUDGE_OUT")" \
  ) || { echo "[gate] gh pr create に失敗" >&2; exit 70; }

echo "$PR_URL" > "$STATE_DIR/PR_URL"
echo "[gate] 検証済みPRを作成しました: $PR_URL"
exit 0
