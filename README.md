# VPS 一键配置脚本

Debian 13 (Trixie) 一键安装/配置常用程序。模块化设计，支持按套餐选择性安装，可随时增删模块。

## 特性

- **模块化**：每个程序一个 `modules/XX-名字.sh`，互不影响
- **套餐选择**：通过 `profiles/*.list` 组合要装的模块
- **失败即停**：任一步失败立即退出，日志标明失败命令
- **日志分离**：总日志 + 分模块日志，结束自动打包
- **统一密码**：自动生成 12 位数据库统一密码，写入 `/etc/setup-credentials.env`（权限 600），PostgreSQL 与 MariaDB 共用

## 一键使用

```bash
# 全装
curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s full

# 只装 Web 环境（base + caddy + php）
curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s web

# 只装数据库（base + postgres + mariadb）
curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s db

# 只做基础配置
curl -fsSL https://raw.githubusercontent.com/你的用户名/仓库名/main/install.sh | sudo bash -s minimal
