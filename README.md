# VPS 一键配置脚本

Debian 13 (Trixie) 一键安装/配置常用程序。模块化设计，支持按套餐选择性安装，可随时增删模块。

## 特性

- **模块化**：每个程序一个 `modules/XX-名字.sh`，互不影响
- **套餐选择**：通过 `profiles/*.list` 组合要装的模块
- **失败即停**：任一步失败立即退出，日志标明失败命令
- **日志分离**：总日志 + 分模块日志，结束自动打包
- **统一密码**：自动生成 9 位数据库统一密码，写入 `/etc/setup-credentials.env`（权限 600），PostgreSQL 与 MariaDB 共用
- 密码会打印在屏幕上 安装完成以后  会删除相关日志和密码 自己要记一下密码

## 一键使用

```bash
# 全装
curl -fsSL https://raw.githubusercontent.com/xingganheguan/Linux-Shells/main/install.sh | sudo bash -s full

# Web 环境（base + python最新版 + caddy + php）
curl -fsSL https://raw.githubusercontent.com/xingganheguan/Linux-Shells/main/install.sh | sudo bash -s web

# 只做基础配置
curl -fsSL https://raw.githubusercontent.com/xingganheguan/Linux-Shells/main/install.sh | sudo bash -s minimal

## 模块注意事项

### 00-base
- 统一密码生成在 `/etc/setup-credentials.env`（权限 600），已存在则复用，不覆盖
- 解除 pip 限制的路径固定为 `/usr/lib/python3.13/EXTERNALLY-MANAGED`，非 3.13 环境会跳过
- `rsync.service` 依赖前面的 `apt install` 里的 rsync，顺序不可调换
- 配置 `rsync.service`，开机自启

### 01-python
- 版本变量 `PY_VER_FULL` / `PY_VER_SHORT` 可改
- `libssl-dev` 必须编译前装好，否则 pip 无 ssl 模块
- 用 `make altinstall`，不覆盖系统 `/usr/bin/python3`
- 软链接 `/usr/bin/python3.15` 和 `/usr/bin/pip3.15`，供 cron 最小 PATH 使用
- `--enable-optimizations` 编译慢，VPS 上耐心等
- 用 `env -i HOME=/root PATH=/usr/bin:/bin python3.15 --version` 模拟 cron 环境验证

### 02-golang
- 版本变量 `GO_VER`、`GO_ARCH` 可改
- 升级时 `rm -rf /usr/local/go`，旧版本被清除
- PATH 写入 `/etc/profile.d/golang.sh`；cron 建议写绝对路径 `/usr/local/go/bin/go`
- 国内网络可启用 `GOPROXY=https://goproxy.cn,direct`

### 10-docker
- `get.docker.com` 脚本在 Debian 13 有失败概率，已加官方仓库回退
- `daemon.json` 的 `fixed-cidr-v6` 用标准 ULA `fd00:dead:beef::/64`
- `userland-proxy=false` 时 IPv6 连通依赖容器自身地址
- 日志限制：`max-size 15m`、`max-file 3`

### 20-postgres
- 依赖 `00-base` 的 `DB_PASSWORD` 和 `10-docker`
- 数据卷 `pg19_data`，容器内挂载点 `/var/lib/postgresql`（PG18+ 的 VOLUME）
- 数据实际位于卷内 `/19/docker`
- 容器已存在时 `die`，不自动删除，需手动 `docker rm -f pg19`

### 30-caddy
- 官方 Cloudsmith APT 源
- `chmod o+r` 两条是官方文档要求，供 caddy 非 root 读取

### 40-php
- Sury 官方已改用 keyring `.deb` 方式，不再用旧 `apt.gpg`
- `signed-by` 路径为 `/usr/share/keyrings/debsuryorg-archive-keyring.gpg`
- `cgi.fix_pathinfo` 修改针对 `/etc/php/8.6/fpm/php.ini`
- Composer 安装到 `/usr/local/bin/composer`

### 50-mariadb
- 依赖 `00-base` 的 `DB_PASSWORD` 和 `10-docker`
- root 密码通过 `MARIADB_ROOT_PASSWORD` 首次初始化设定
- 数据卷 `mariadb_data`，容器内 `/var/lib/mysql`
- 镜像 tag 不可用时改用 `mariadb:lts`
- 登录：`docker exec -it mariadb mariadb -u root -p`

### 60-xvfb
- systemd 服务，`DISPLAY=:99`，分辨率 `1920x1080x24`
- 非 root 执行时用 `$SUDO tee` 写 service 文件

### 70-chrome
- 安装后自动添加 Google APT 源，后续可 `apt upgrade` 更新
- 若遇 `NO_PUBKEY`，是 Google 源密钥问题，单独处理
- 无头运行场景依赖 `60-xvfb`

### 通用
- 仅支持 Debian/Ubuntu 系（依赖 `apt`）
- 日志：`/var/log/setup/all.log` + 分模块日志，结束打包 `logs-*.tar.gz`
- 凭据：`/etc/setup-credentials.env`（600）
- 所有 `*_setup` 函数第一行 `set_module_log`，日志分离到对应模块文件
