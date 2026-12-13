#!/usr/bin/env bash
# 模块：源码编译安装 Python（基础组件）
# 依赖：无
# 注意：
#   - libssl-dev 必须在编译前安装，否则 pip 无 ssl 模块、无法联网
#   - 用 make altinstall，不覆盖系统 /usr/bin/python3
#   - 软链接 /usr/bin/python3.15 和 /usr/bin/pip3.15，供 cron 最小 PATH 使用
#   - --enable-optimizations 编译较慢，VPS 上耗时明显
set -euo pipefail

# ===== 版本变量，随时可改 =====
PY_VER_FULL="3.15.3"
PY_VER_SHORT="3.15"
# =============================

python_setup() {
  set_module_log "01-python"
  step "编译安装 Python ${PY_VER_FULL}"

  # 1. 安装编译依赖（关键：libssl-dev 必须在，否则 pip 无法联网）
  run $SUDO apt update
  run $SUDO apt install -y \
    build-essential wget \
    libssl-dev zlib1g-dev libbz2-dev libreadline-dev \
    libsqlite3-dev libffi-dev liblzma-dev libncurses-dev \
    libgdbm-dev uuid-dev tk-dev

  # 2. 下载源码
  cd /usr/src
  run $SUDO wget -O "Python-${PY_VER_FULL}.tgz" \
    "https://www.python.org/ftp/python/${PY_VER_FULL}/Python-${PY_VER_FULL}.tgz"

  # 3. 解压
  run $SUDO tar -xf "Python-${PY_VER_FULL}.tgz"
  cd "Python-${PY_VER_FULL}"

  # 4. 编译安装（altinstall 不覆盖系统 python3）
  run $SUDO ./configure --enable-optimizations --with-ensurepip=install
  run $SUDO make -j"$(nproc)"
  run $SUDO make altinstall

  # 5. 创建版本专用软链接（不碰 /usr/bin/python3）
  local py_bin pip_bin
  py_bin="$(command -v "python${PY_VER_SHORT}")"
  [[ -n "$py_bin" ]] || die "未找到 python${PY_VER_SHORT}，安装可能失败"
  if [[ ! -e "/usr/bin/python${PY_VER_SHORT}" ]]; then
    run $SUDO ln -s "$py_bin" "/usr/bin/python${PY_VER_SHORT}"
  else
    log "/usr/bin/python${PY_VER_SHORT} 已存在，跳过链接"
  fi

  pip_bin="$(command -v "pip${PY_VER_SHORT}")"
  [[ -n "$pip_bin" ]] || die "未找到 pip${PY_VER_SHORT}，安装可能失败"
  if [[ ! -e "/usr/bin/pip${PY_VER_SHORT}" ]]; then
    run $SUDO ln -s "$pip_bin" "/usr/bin/pip${PY_VER_SHORT}"
  else
    log "/usr/bin/pip${PY_VER_SHORT} 已存在，跳过链接"
  fi

  # 6. 验证 ssl 和 pip
  run "/usr/bin/python${PY_VER_SHORT}" -c "import ssl; print('SSL:', ssl.OPENSSL_VERSION)"
  run "/usr/bin/pip${PY_VER_SHORT}" --version

  # 6.5 安装常用 Python 库（用 3.15 的 pip，避免装到系统 Python）
  step "安装常用 Python 库"
  run "/usr/bin/pip${PY_VER_SHORT}" install arrow lxml openpyxl numpy pandas jinja2 requests DrissionPage zhconv beautifulsoup4 cn-sort pyyaml
  run "/usr/bin/pip${PY_VER_SHORT}" list

  run env -i HOME=/root PATH=/usr/bin:/bin "python${PY_VER_SHORT}" -c "import arrow, lxml, numpy, pandas, requests; print('libs ok')"

  # 7. cron 干净环境检测（env -i 模拟 cron 的最小环境）
  step "cron 环境检测"
  run env -i HOME=/root PATH=/usr/bin:/bin "python${PY_VER_SHORT}" --version
  run env -i HOME=/root PATH=/usr/bin:/bin "pip${PY_VER_SHORT}" --version

  log "Python ${PY_VER_FULL} 安装完成"
  log "  可执行文件: /usr/bin/python${PY_VER_SHORT}  /usr/bin/pip${PY_VER_SHORT}"
  log "  系统 python3 未被改动"
}
