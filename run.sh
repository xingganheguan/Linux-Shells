#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib.sh"

PROFILE="${1:-full}"
PROFILE_FILE="$SCRIPT_DIR/profiles/${PROFILE}.list"

[[ -f "$PROFILE_FILE" ]] || die "套餐不存在: $PROFILE_FILE（可用: $(ls "$SCRIPT_DIR/profiles" 2>/dev/null | sed 's/\.list$//' | tr '\n' ' ')）"

mapfile -t SELECTED < <(sed -e 's/\r$//' "$PROFILE_FILE" | grep -vE '^[[:space:]]*(#|$)')

[[ ${#SELECTED[@]} -gt 0 ]] || die "套餐 $PROFILE 的清单为空: $PROFILE_FILE"

step "使用套餐: $PROFILE"
log "将执行模块: ${SELECTED[*]}"

for f in "$SCRIPT_DIR"/modules/*.sh; do
  [[ -f "$f" ]] || continue
  source "$f"
done

for fn in "${SELECTED[@]}"; do
  declare -F "$fn" >/dev/null || die "函数不存在: $fn（检查 profile 或模块是否已加载）"
  step "执行 $fn"
  "$fn" || die "$fn 失败"
done

step "全部完成"
pack_logs
log "总日志: $ALL_LOG"
log "分模块日志目录: $LOG_DIR"
log "数据库凭据: $CRED_FILE"
