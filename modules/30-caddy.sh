#!/usr/bin/env bash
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