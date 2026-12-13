#!/usr/bin/env bash
# 模块：安装 PHP 8.6（Sury 源）+ Composer
# 依赖：无
# 注意：
#   - Sury 官方已改用 keyring .deb 方式，不再用旧的 apt.gpg
#   - signed-by 路径为 /usr/share/keyrings/debsuryorg-archive-keyring.gpg
#   - cgi.fix_pathinfo 修改针对 /etc/php/8.6/fpm/php.ini
set -euo pipefail

php_setup() {
  set_module_log "40-php"
  step "安装 PHP 8.6 (Sury)"

  run $SUDO apt update
  run $SUDO apt upgrade -y
  run $SUDO apt install -y curl vim wget gnupg dpkg apt-transport-https lsb-release ca-certificates

  # Sury 官方 keyring 方式（替代旧 wget apt.gpg）
  run $SUDO bash -c 'curl -sSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb'
  run $SUDO dpkg -i /tmp/debsuryorg-archive-keyring.deb

  run $SUDO bash -c 'echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/debsuryorg-archive-keyring.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/php.list'

  run $SUDO apt update
  run $SUDO apt upgrade -y

  run $SUDO apt install -y php8.6-{fpm,cli,mysql,curl,gd,mbstring,xml,zip,imap,soap,gmp,bcmath}

  run $SUDO sed -i 's/;cgi.fix_pathinfo=1/cgi.fix_pathinfo=0/' /etc/php/8.6/fpm/php.ini

  run $SUDO apt install -y php8.6-pgsql

  run $SUDO systemctl restart php8.6-fpm

  run $SUDO apt update
  run $SUDO apt install -y php-cli curl unzip
  run $SUDO bash -c 'curl -sS https://getcomposer.org/installer | php'
  run $SUDO mv composer.phar /usr/local/bin/composer
  run $SUDO chmod +x /usr/local/bin/composer

  run composer -V
  run $SUDO php -v
}
