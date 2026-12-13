#!/usr/bin/env bash
# 模块：通用基础配置
# 依赖：无
# 注意：
#   - 生成统一数据库密码写入 /etc/setup-credentials.env（600），已存在则复用
#   - 配置 rsync.service；rsync 二进制在前面的 apt install 中安装，顺序不可调换
set -euo pipefail

base_setup() {
  set_module_log "00-base"
  step "通用基础配置"

  # 1. 时区
  log "设置时区为 Asia/Shanghai"
  echo "Asia/Shanghai" | $SUDO tee /etc/timezone > /dev/null
  $SUDO ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
  run $SUDO date

  # 2. 更新 + 依赖（rsync 在此安装，后面的 rsync.service 依赖它）
  run $SUDO apt update
  run $SUDO apt upgrade -y
  run $SUDO apt install -y wget curl screen sudo rsync p7zip-full htop chromium \
    libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 \
    libxss1 libxcomposite1 libxdamage1 libxrandr2 \
    libgbm1 libasound2 python3 python3-pip snapd pwgen

  # 3. 解除 pip 限制
  # if [[ -f /usr/lib/python3.13/EXTERNALLY-MANAGED ]]; then
  # run $SUDO mv /usr/lib/python3.13/EXTERNALLY-MANAGED /usr/lib/python3.13/EXTERNALLY-MANAGED.old
  # else
  # log "EXTERNALLY-MANAGED 已不存在，跳过"
  # fi

  # 用debian自带的python3 需要这一句
  # run pip install arrow lxml openpyxl numpy pandas jinja2 requests DrissionPage zhconv beautifulsoup4 cn-sort pyyaml

  # 4. 统一密码（12 位，已存在则复用）
  step "生成统一数据库密码"
  if [[ -f "$CRED_FILE" ]]; then
    log "凭据文件已存在，复用: $CRED_FILE"
  else
    local db_pass
    db_pass="$(pwgen -s 12 1)"
    [[ -n "$db_pass" ]] || die "密码生成失败"
    $SUDO bash -c "umask 077; printf 'DB_PASSWORD=%s\n' '$db_pass' > '$CRED_FILE'"
    log "已生成统一密码并写入 $CRED_FILE"
  fi
  DB_PASSWORD="$(grep '^DB_PASSWORD=' "$CRED_FILE" | cut -d= -f2-)"
  [[ -n "$DB_PASSWORD" ]] || die "无法从 $CRED_FILE 读取密码"
  export DB_PASSWORD
  log "统一密码已就绪（长度 ${#DB_PASSWORD}）"
  log "凭据文件: $CRED_FILE （权限 600）"

  # 5. 检查并安装 cron
  step "检查 cron"
  if ! command -v cron >/dev/null 2>&1; then
    log "cron 未安装，开始安装"
    run $SUDO apt update
    run $SUDO apt install -y cron
  else
    log "cron 已安装，跳过"
  fi
  run $SUDO systemctl enable --now cron
  run $SUDO systemctl is-active cron

  # 6. rsync daemon 服务
  step "配置 rsync.service"
  run $SUDO tee /etc/systemd/system/rsync.service >/dev/null <<'EOF'
[Unit]
Description=Rsync Daemon
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/rsync --daemon --no-detach
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

  run $SUDO systemctl enable rsync.service
  run $SUDO systemctl restart rsync.service
  run $SUDO systemctl is-active rsync.service

  log "基础配置完成"
}
