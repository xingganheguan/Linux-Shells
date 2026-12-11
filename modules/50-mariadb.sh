#!/usr/bin/env bash
set -euo pipefail

mariadb_setup() {
  set_module_log "50-mariadb"
  step "安装 MariaDB 12.3"

  [[ -n "${DB_PASSWORD:-}" ]] || die "DB_PASSWORD 未设置，请先执行 00-base"
  local db_pass="$DB_PASSWORD"

  run $SUDO bash -c 'curl -sSL https://supplychain.mariadb.com/mariadb-keyring-2025.gpg | gpg --dearmor -o /usr/share/keyrings/mariadb.gpg'

  run $SUDO bash -c 'echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/mariadb.gpg] https://dlm.mariadb.com/repo/mariadb-server/12.3/repo/debian $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/mariadb.list'

  run $SUDO apt update
  run $SUDO apt install -y mariadb-server mariadb-client
  run $SUDO mariadb --version

  step "设置 MariaDB root 密码为统一密码"
  run $SUDO bash -c "mariadb -e \"ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('$db_pass'); FLUSH PRIVILEGES;\""

  run $SUDO bash -c "mariadb -u root -p'$db_pass' -e 'SELECT 1;'"

  log "MariaDB 安装完成"
  log "  root 密码: 见 $CRED_FILE 的 DB_PASSWORD"
  log "  登录方式 : mariadb -u root -p"
}