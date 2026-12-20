#!/usr/bin/env bash
# 在本地（Windows 用 Git Bash 即可）构建并上传静态页面到服务器：
#   SERVER=root@<服务器IP> bash deploy/deploy-local.sh
set -euo pipefail

SERVER="${SERVER:-}"
if [[ -z "$SERVER" ]]; then
  echo "用法: SERVER=root@<服务器IP> bash deploy/deploy-local.sh"
  exit 1
fi

cd "$(dirname "$0")/.."

echo "==> 清理并重新生成静态页面"
npx hexo clean
npx hexo generate

echo "==> 上传 public/ 到 ${SERVER}:/var/www/blog"
tar -C public -czf - . | ssh "$SERVER" "rm -rf /var/www/blog/* && tar -C /var/www/blog -xzf -"

echo "==> 上传完成"
