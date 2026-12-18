#!/bin/bash
# 后台常驻：只要 credentials.json 还没生成，就不断刷新微信登录二维码（每张约 5 分钟有效）
cd "$(dirname "$0")"
while [ ! -f credentials.json ]; do
  python3 -u ima_recover.py --timeout 900 >> recover.log 2>&1
  sleep 2
done
echo "[$(date '+%F %T')] credentials.json 已生成，二维码刷新循环结束" >> recover.log
