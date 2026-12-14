#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="${LOG_DIR:-/var/log/setup}"
CRED_FILE="/etc/setup-credentials.env"

[[ $EUID -eq 0 ]] || { echo "请用 root 运行"; exit 1; }

# 1. 显示凭据内容（清理前）
echo "===== 当前凭据 ====="
if [[ -f "$CRED_FILE" ]]; then
  cat "$CRED_FILE"
else
  echo "凭据文件不存在: $CRED_FILE"
fi
echo "===================="

# 2. 清日志（防误删校验）
if [[ -d "$LOG_DIR" ]]; then
  [[ "$LOG_DIR" == /var/log/* ]] || { echo "拒绝删除: $LOG_DIR"; exit 1; }
  rm -rf "$LOG_DIR"
  echo "已删除日志目录: $LOG_DIR"
else
  echo "日志目录不存在，跳过: $LOG_DIR"
fi

# 3. 删凭据文件
# if [[ -f "$CRED_FILE" ]]; then
#   rm -f "$CRED_FILE"
#   echo "已删除凭据文件: $CRED_FILE"
# else
#  echo "凭据文件不存在，跳过: $CRED_FILE"
# fi

echo "清理完成"
