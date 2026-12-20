#!/usr/bin/env bash
# 在全新 Ubuntu 22.04/24.04 服务器上执行一次：
#   sudo bash deploy/server-setup.sh <域名> <邮箱>
# 示例：
#   sudo bash deploy/server-setup.sh blog.example.com me@example.com
set -euo pipefail

DOMAIN="${1:-}"
EMAIL="${2:-}"
if [[ -z "$DOMAIN" || -z "$EMAIL" ]]; then
  echo "用法: sudo bash deploy/server-setup.sh <域名> <邮箱>"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> 安装 Nginx、Docker、Certbot"
apt-get update
apt-get install -y nginx docker.io certbot python3-certbot-nginx curl rsync
apt-get install -y docker-compose-v2 || apt-get install -y docker-compose-plugin || true

systemctl enable --now nginx docker

echo "==> 创建网站目录 /var/www/blog"
mkdir -p /var/www/blog

echo "==> 部署 Waline 到 /opt/waline"
mkdir -p /opt/waline/data
JWT_TOKEN="$(openssl rand -hex 32)"
sed -e 's/\r$//' "${SCRIPT_DIR}/docker-compose.yml" \
  | sed -e "s|__DOMAIN__|${DOMAIN}|g" \
        -e "s|__EMAIL__|${EMAIL}|g" \
        -e "s|__JWT_TOKEN__|${JWT_TOKEN}|g" \
  > /opt/waline/docker-compose.yml

if [[ ! -f /opt/waline/data/waline.sqlite ]]; then
  echo "==> 下载 SQLite 初始化文件 waline.sqlite"
  curl -fL --retry 3 -o /opt/waline/data/waline.sqlite \
    "https://cdn.jsdelivr.net/gh/walinejs/waline@main/assets/waline.sqlite" \
    || curl -fL --retry 3 -o /opt/waline/data/waline.sqlite \
    "https://raw.githubusercontent.com/walinejs/waline/main/assets/waline.sqlite"
fi

(cd /opt/waline && docker compose up -d)

echo "==> 写入 Nginx 配置"
sed -e 's/\r$//' "${SCRIPT_DIR}/nginx-blog.conf" \
  | sed -e "s|__DOMAIN__|${DOMAIN}|g" \
  > /etc/nginx/conf.d/blog.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx

echo
echo "==> 服务器初始化完成。接下来："
echo "1) 在本地项目目录执行: SERVER=root@<服务器IP> bash deploy/deploy-local.sh"
echo "2) 备案通过并把域名解析到服务器 IP 后，执行以下命令申请 HTTPS 证书："
echo "   certbot --nginx -d ${DOMAIN} --redirect -m ${EMAIL} --agree-tos"
echo "3) 打开 https://${DOMAIN}/waline 确认后端已启动（能看到 Waline 提示页即正常）"
