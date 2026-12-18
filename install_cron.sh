#!/bin/bash
# 一键安装每日定时签到（crontab，每天北京时间 07:00）
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
PY="$(command -v python3 || true)"
if [ -z "$PY" ]; then
  echo "未找到 python3，请先安装 Python 3.8+" >&2
  exit 1
fi
LINE="0 7 * * * cd $DIR && $PY ima_checkin.py >> $DIR/checkin.log 2>&1"
if crontab -l 2>/dev/null | grep -q "ima_checkin.py"; then
  echo "已存在 ima 签到定时任务："
  crontab -l | grep "ima_checkin.py"
else
  (crontab -l 2>/dev/null; echo "$LINE") | crontab -
  echo "已添加定时任务（每天 07:00）："
  echo "  $LINE"
fi
echo
echo "查看日志：tail -f $DIR/checkin.log"
echo "立即测试：cd $DIR && $PY ima_checkin.py"
