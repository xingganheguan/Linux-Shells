#!/usr/bin/env bash
set -euo pipefail

xvfb_setup() {
  set_module_log "60-xvfb"
  step "安装 Xvfb"

  run $SUDO apt install -y xvfb x11-utils x11-xserver-utils xdotool

  step "配置 xvfb.service"
  run $SUDO tee /etc/systemd/system/xvfb.service >/dev/null <<'EOF'
[Unit]
Description=Xvfb Virtual Display
After=network.target

[Service]
ExecStart=/usr/bin/Xvfb :99 -screen 0 1920x1080x24 -ac
Restart=always
User=root
Environment=DISPLAY=:99

[Install]
WantedBy=multi-user.target
EOF

  run $SUDO systemctl daemon-reload
  run $SUDO systemctl enable --now xvfb.service
  run $SUDO systemctl is-active xvfb.service
  log "Xvfb 已作为 systemd 服务运行在 DISPLAY=:99"
}