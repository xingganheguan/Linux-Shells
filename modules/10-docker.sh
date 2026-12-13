#!/usr/bin/env bash
# 模块：安装 Docker + daemon.json 配置
# 依赖：无
# 注意：
#   - get.docker.com 脚本在 Debian 13 有已知失败概率，失败时回退官方仓库
#   - daemon.json 的 fixed-cidr-v6 使用标准 ULA fd00:dead:beef::/64
#   - userland-proxy=false 时 IPv6 连通依赖容器自身地址
set -euo pipefail

docker_setup() {
  set_module_log "10-docker"
  step "安装 Docker"

  run $SUDO apt update
  run $SUDO apt install -y curl ca-certificates git

  if ! $SUDO bash -c 'curl -fsSL https://get.docker.com | bash -s docker' >> "$CURRENT_LOG" 2>&1; then
    log "get.docker.com 脚本失败，回退到官方仓库安装"
    run $SUDO install -m 0755 -d /etc/apt/keyrings
    run $SUDO bash -c 'curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc'
    run $SUDO chmod a+r /etc/apt/keyrings/docker.asc
    run $SUDO bash -c '. /etc/os-release && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian ${VERSION_CODENAME} stable" | tee /etc/apt/sources.list.d/docker.list'
    run $SUDO apt update
    run $SUDO apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  else
    log "get.docker.com 安装成功"
  fi

  run $SUDO mkdir -p /etc/docker
  run $SUDO tee /etc/docker/daemon.json >/dev/null <<'EOF'
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "15m",
        "max-file": "3"
    },
    "userland-proxy": false,
    "ipv6": true,
    "fixed-cidr-v6": "fd00:dead:beef::/64",
    "experimental": true,
    "ip6tables": true
}
EOF

  run $SUDO systemctl enable docker
  run $SUDO systemctl restart docker

  run $SUDO docker version
  run $SUDO docker info --format '{{.LoggingDriver}}'
  log "Docker 安装完成，daemon.json 已生效"
}
