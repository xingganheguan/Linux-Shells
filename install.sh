#!/usr/bin/env bash
# 一键入口：curl -fsSL .../install.sh | sudo bash -s <profile>
# 用法示例:
#   curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s full
#   curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s web
set -euo pipefail

# ===== 需替换为你的仓库信息 =====
REPO_OWNER="xingganheguan"
REPO_NAME="Linux-Shells"
BRANCH="main"
# =================================

REPO_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}.git"
TARBALL_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}/archive/refs/heads/${BRANCH}.tar.gz"
PROFILE="${1:-full}"

[[ $EUID -eq 0 ]] || { echo "请用 root 运行（sudo bash）"; exit 1; }

# 引导依赖：有的 VPS 没有 wget/curl/sudo
if ! command -v apt >/dev/null 2>&1; then
  echo "ERROR: 未找到 apt，此脚本仅支持 Debian/Ubuntu 系"; exit 1
fi
echo ">> 安装引导依赖 (wget curl sudo git)"
apt update
apt install -y wget curl sudo git

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo ">> 下载仓库 ${REPO_OWNER}/${REPO_NAME} (${BRANCH})"
if command -v git >/dev/null 2>&1; then
  git clone --depth 1 -b "$BRANCH" "$REPO_URL" "$TMP_DIR/setup"
else
  # 没 git 时用 tarball 兜底
  wget -qO- "$TARBALL_URL" | tar -xz -C "$TMP_DIR"
  mv "$TMP_DIR/${REPO_NAME}-"* "$TMP_DIR/setup"
fi

[[ -f "$TMP_DIR/setup/run.sh" ]] || { echo "ERROR: 未找到 run.sh，仓库结构不对"; exit 1; }

echo ">> 执行套餐: $PROFILE"
chmod +x "$TMP_DIR/setup/run.sh"
"$TMP_DIR/setup/run.sh" "$PROFILE"