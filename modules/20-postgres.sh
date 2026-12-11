#!/usr/bin/env bash
set -euo pipefail

PG_NAME="pg19"
PG_PORT="5432"
PG_VOLUME="pg19_data"
PG_IMAGE="postgres:19"
PG_MOUNT="/var/lib/postgresql"

postgres_setup() {
  set_module_log "20-postgres"
  step "安装 PostgreSQL (docker)"

  [[ -n "${DB_PASSWORD:-}" ]] || die "DB_PASSWORD 未设置，请先执行 00-base"
  local pg_pass="$DB_PASSWORD"

  step "检查镜像 $PG_IMAGE"
  run $SUDO docker manifest inspect "$PG_IMAGE" >/dev/null

  if $SUDO docker ps -a --format '{{.Names}}' | grep -qx "$PG_NAME"; then
    die "容器 $PG_NAME 已存在，请先手动处理（docker rm -f $PG_NAME）"
  fi

  run $SUDO docker run -d \
    --name "$PG_NAME" \
    -e POSTGRES_PASSWORD="$pg_pass" \
    -p "${PG_PORT}:5432" \
    -v "${PG_VOLUME}:${PG_MOUNT}" \
    --restart unless-stopped \
    "$PG_IMAGE"

  log "PostgreSQL 19 已启动"
  log "  容器名 : $PG_NAME"
  log "  端口   : $PG_PORT"
  log "  镜像   : $PG_IMAGE"
  log "  数据卷 : $PG_VOLUME（容器内路径 $PG_MOUNT）"
  log "  密码   : 见 $CRED_FILE 的 DB_PASSWORD"
  echo "POSTGRES_PASSWORD=$pg_pass" >> "$ALL_LOG"
}