# ima 每日签到（Linux 版）

每天自动领取 ima「每日登录福利」算力（日常 50 算力，周六/满签另有奖励）。
纯 Python 标准库，无第三方依赖，Python 3.8+ 即可。

## 文件

| 文件 | 说明 |
|---|---|
| `ima_recover.py` | 微信扫码授权，生成 `credentials.json`（凭证失效时也用它恢复） |
| `ima_checkin.py` | 执行每日签到（`--dry-run` 仅查状态，`--json` 机器可读输出） |
| `install_cron.sh` | 一键写入 crontab（每天 07:00 自动签到） |
| `make_qr_view.py` | 可选：把二维码放大加白边，方便手机识别 |

## 第一步：扫码授权（只需一次）

```bash
cd ima-checkin-linux
python3 ima_recover.py
```

- 脚本会在当前目录生成 `login_qr.png`，用微信扫码并点「确认登录」。
- 二维码约 5 分钟过期，脚本会自动换新（最多 3 张），过期就再扫新图。
- 怎么把图片弄到手机上：
  - 有桌面的机器：直接打开 `login_qr.png`
  - 服务器：`scp user@host:/path/login_qr.png .` 下载到本机再扫
  - 无桌面：先设置环境变量再执行
    ```bash
    export IMA_SMTP_HOST=smtp.qq.com
    export IMA_SMTP_PORT=465
    export IMA_SMTP_USER=你的邮箱@qq.com
    export IMA_SMTP_PASS=邮箱SMTP授权码
    python3 ima_recover.py --to 收件邮箱@qq.com
    ```
    二维码会作为邮件附件发出。
- 成功后生成 `credentials.json`（**这是登录凭证，等同账号，切勿外传**；建议 `chmod 600 credentials.json`）。

## 第二步：手动测试一次签到

```bash
python3 ima_checkin.py
```

输出示例：

```
[ima 每日签到] 2026-12-18 10:00:00
本周进度: 今日:可领  ...
累计: 已签到 N 天, 共 N 算力
签到成功, 获得 50 算力
```

## 第三步：安装每日定时任务

```bash
bash install_cron.sh
```

等价于在 `crontab -e` 中加入（路径换成实际路径）：

```
0 7 * * * cd /path/to/ima-checkin-linux && /usr/bin/python3 ima_checkin.py >> /path/to/ima-checkin-linux/checkin.log 2>&1
```

查看日志：`tail -f checkin.log`

## 凭证失效怎么办

报「刷新登录失败 / code=... msg=...」时，说明 refresh token 失效，重跑一次：

```bash
python3 ima_recover.py --force
```

再次扫码即可，旧的 `credentials.json` 会自动备份为 `credentials.json.bak`。

## 说明与提醒

- 该脚本基于 ima 网页端「每日登录福利」接口（`/cgi-bin/daily_login_activity/check_in`），参考开源项目
  [LeapYa/ima-qiandao](https://github.com/LeapYa/ima-qiandao)，接口若改版可能失效。
- 有第三方反馈称 ima 对非官方客户端调用有风控倾向，如介意可在 ima 客户端「用量统计 → 每日登录福利」手动领。
- 每周日（第 7 天）脚本会自动尝试领取满签奖励。
- 不想自建服务器，也可以用同项目的 GitHub Actions 方案（扫码二维码发邮箱，定时在云端跑）。
