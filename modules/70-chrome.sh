#!/usr/bin/env bash
# 模块：安装 Google Chrome 稳定版
set -euo pipefail

chrome_setup() {
  set_module_log "70-chrome"
  step "安装 Google Chrome"

  # 1. 下载 deb 包（你给的原命令）
  run $SUDO wget -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

  # 2. 更新索引并安装（你给的原命令，apt-get 保留）
  run $SUDO apt-get update
  run $SUDO apt-get install -y /tmp/google-chrome.deb

  # 3. 验证
  run google-chrome --version
  log "Google Chrome 安装完成"
}
