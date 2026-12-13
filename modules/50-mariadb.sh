#!/usr/bin/env bash
# 模块：Docker 方式安装 MariaDB 12.3
# 依赖：00-base（DB_PASSWORD）、10-docker
# 注意：
#   - root 密码通过 MARIADB_ROOT_PASSWORD 首次初始化设定
#   - 数据卷 mariadb_data，容器内 /var/lib/mysql
#   - 镜像 tag 不可用时改用 mariadb:lts
set -euo pipefail

MARIADB_NAME="mariadb"
MARIADB_PORT="3306"
MARIADB_VOLUME="mariadb_data"
MARIADB_IMAGE="mariadb:12.3"

mariadb_setup() {
  set_module_log "50-mariadb"
  step "安装 MariaDB 12.3 (docker)"

  [[ -n "${DB_PASSWORD:-}" ]] || die "DB_PASSWORD 未设置，请先执行 00-base"
  local db_pass="$DB_PASSWORD"

  # 1. 镜像检查
  step "检查镜像 $MARIADB_IMAGE"
  run $SUDO docker manifest inspect "$MARIADB_IMAGE" >/dev/null

  # 2. 容器已存在则中止
  if $SUDO docker ps -a --format '{{.Names}}' | grep -qx "$MARIADB_NAME"; then
    die "容器 $MARIADB_NAME 已存在，请先手动处理（docker rm -f $MARIADB_NAME）"
  fi

  # 3. 启动容器（root 密码通过环境变量设定，首次初始化生效）
  run $SUDO docker run -d \
    --name "$MARIADB_NAME" \
    -e MARIADB_ROOT_PASSWORD="$db_pass" \
    -p "${MARIADB_PORT}:3306" \
    -v "${MARIADB_VOLUME}:/var/lib/mysql" \
    --restart unless-stopped \
    "$MARIADB_IMAGE"

  # 4. 等待就绪（最多 60 秒）
  step "等待 MariaDB 就绪"
  local i
  for i in {1..60}; do
    if $SUDO docker exec "$MARIADB_NAME" mariadb -u root -p"$db_pass" -e 'SELECT 1;' >/dev/null 2>&1; then
      break
    fi
    sleep 1
    [[ $i -eq 60 ]] && die "MariaDB 未在预期时间内就绪"
  done

  # 5. 验证
  run $SUDO docker exec "$MARIADB_NAME" mariadb -u root -p"$db_pass" -e 'SELECT VERSION();'

  log "MariaDB 12.3 (docker) 已启动"
  log "  容器名 : $MARIADB_NAME"
  log "  端口   : $MARIADB_PORT"
  log "  数据卷 : $MARIADB_VOLUME（容器内 /var/lib/mysql）"
  log "  密码   : 见 $CRED_FILE 的 DB_PASSWORD"
  log "  登录方式 : docker exec -it $MARIADB_NAME mariadb -u root -p"
}
