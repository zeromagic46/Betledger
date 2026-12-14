#!/usr/bin/env bash
set -euo pipefail

# 上传 GitHub / CI 前运行：检查是否有敏感信息或个人数据文件残留
status=0

echo "扫描硬编码密钥 / token ..."
hit=$(grep -rniE '(sk-[a-zA-Z0-9]{20,}|bce-v3/[a-zA-Z0-9]|[0-9a-f]{32,}|Bearer [a-zA-Z0-9]{20,})' \
  --include='*.js' --include='*.json' --include='*.html' . 2>/dev/null | grep -v 'check_before_publish' || true)
if [ -n "$hit" ]; then
  echo "⚠  发现疑似密钥,请核查后再上传:"
  echo "$hit"
  status=1
else
  echo "✓ 未发现硬编码密钥"
fi

echo ""
echo "检查是否误含个人数据文件 ..."
personal=$(find . -not -path '*/.git/*' -not -path '*/node_modules/*' \
  \( -name '*backup*.json' -o -name '*.har' -o -name 'test_*.png' \) 2>/dev/null || true)
if [ -n "$personal" ]; then
  echo "⚠  发现疑似个人数据文件,请移除后再上传:"
  echo "$personal"
  status=1
else
  echo "✓ 无个人数据文件"
fi

exit "$status"
