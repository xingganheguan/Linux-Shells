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
