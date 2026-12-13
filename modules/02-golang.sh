#!/usr/bin/env bash
# 模块：安装 Go（官方二进制）
# 依赖：无
# 注意：
#   - GO_ARCH 按 VPS 架构改（默认 linux-amd64，ARM 改 linux-arm64）
#   - 升级时 rm -rf /usr/local/go，旧版本会被清除
#   - PATH 写入 /etc/profile.d/golang.sh；cron 里建议用绝对路径 /usr/local/go/bin/go
#   - 国内网络可取消注释启用 goproxy.cn
set -euo pipefail

# ===== 版本变量，随时可改 =====
GO_VER="1.27.5"
GO_ARCH="linux-amd64"      # 按 VPS 架构改：linux-arm64 / linux-386 等
# =============================

golang_setup() {
  set_module_log "02-golang"
  step "安装 Go ${GO_VER}"

  # 1. 下载官方 tarball
  cd /tmp
  run $SUDO wget -O "go${GO_VER}.${GO_ARCH}.tar.gz" \
    "https://go.dev/dl/go${GO_VER}.${GO_ARCH}.tar.gz"

  # 2. 清除旧版本（避免残留文件导致版本错乱）
  run $SUDO rm -rf /usr/local/go

  # 3. 解压到 /usr/local
  run $SUDO tar -C /usr/local -xzf "go${GO_VER}.${GO_ARCH}.tar.gz"

  # 4. 写入 PATH（/etc/profile.d 对 root 和 cron 都生效）
  run $SUDO tee /etc/profile.d/golang.sh >/dev/null <<'EOF'
export PATH=$PATH:/usr/local/go/bin
export GOBIN=$HOME/go/bin
export PATH=$PATH:$GOBIN
EOF
  run $SUDO chmod +x /etc/profile.d/golang.sh

  # 5. 当前会话生效 + 验证
  export PATH="$PATH:/usr/local/go/bin"
  run go version
  run go env GOROOT GOPATH

  # 6. cron 干净环境检测（env -i 模拟 cron 最小环境）
  step "cron 环境检测"
  run env -i HOME=/root PATH=/usr/local/go/bin:/usr/bin:/bin go version

  # 7. 可选：国内网络建议设置 Go 模块代理（取消注释启用）
  # run go env -w GOPROXY=https://goproxy.cn,direct

  log "Go ${GO_VER} 安装完成"
  log "  可执行文件: /usr/local/go/bin/go"
  log "  PATH 已写入: /etc/profile.d/golang.sh"
}
