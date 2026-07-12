#!/usr/bin/env bash
# verify.sh — 機械検証（検証の第一線・決定的判定）
# --quick : 編集のたびに PostToolUse フックから呼ばれる軽量チェック
# --full  : PR作成ゲート（create-pr.sh）とプロトコルから呼ばれる全量チェック
set -u

# ===== 設定（{{VERIFY_CMD}}: 対象リポジトリに合わせて変更） =====
QUICK_CMDS=(
  "npm run typecheck"
  "npm run lint"
)
FULL_EXTRA_CMDS=(
  "npm test"
)
# ==============================================================

MODE="${1:---full}"

run() {
  local cmd="$1"
  echo "[verify] $cmd"
  if ! bash -c "$cmd" > /tmp/verify-out.log 2>&1; then
    echo "[verify] 失敗: $cmd" >&2
    tail -n 40 /tmp/verify-out.log >&2
    # 終了コード2: フック経由のとき stderr が Claude にフィードバックされる
    exit 2
  fi
}

for c in "${QUICK_CMDS[@]}"; do run "$c"; done
if [ "$MODE" = "--full" ]; then
  for c in "${FULL_EXTRA_CMDS[@]}"; do run "$c"; done
fi

echo "[verify] 機械検証 通過 ($MODE)"
exit 0
