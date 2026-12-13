#!/usr/bin/env bash
# 模块：安装 Caddy 2（官方 Cloudsmith APT 源）
# 依赖：无
# 注意：
#   - GPG key 和源列表通过管道写入，已用 bash -c 包裹以便日志记录
#   - chmod o+r 两条是官方文档要求，供 caddy 非 root 读取
set -euo pipefail

caddy_setup() {
  set_module_log "30-caddy"
  step "安装 Caddy 2"

  run $SUDO apt install -y debian-keyring debian-archive-keyring apt-transport-https curl

  run $SUDO bash -c "curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg"

  run $SUDO bash -c "curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | tee /etc/apt/sources.list.d/caddy-stable.list"

  run $SUDO chmod o+r /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  run $SUDO chmod o+r /etc/apt/sources.list.d/caddy-stable.list

  run $SUDO apt update
  run $SUDO apt install -y caddy

  run caddy version
  log "Caddy 安装完成，systemd 服务 caddy 已自动启动"
}
