---
name: remote-control-workflow
description: 通过向日葵+SSH控制2号机的流程和注意事项
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 92d05755-d768-4d58-92e5-32d5502233a5
---

向日葵远程桌面复制粘贴长命令会被自动换行，导致 PowerShell 解析失败。

**Why:** 2026-05-19 多次尝试通过向日葵粘贴 PowerShell 命令，均因换行导致语法错误。`sp` 缩写比 `Set-ItemProperty` 短但仍然可能被断行。

**How to apply:**
1. 需要传命令给2号机时，先写到 3号机的共享数据目录生成 .txt 文件，用户从 3号机打开 txt 复制粘贴到向日葵
2. 命令尽量用 PowerShell 缩写：`sp`=`Set-ItemProperty`, `ac`=`Add-Content`, `ni`=`New-Item`
3. 2号机 SSH 配好后，优先用 SSH 执行命令，不再依赖向日葵传命令
4. 2号机 Administrator 账户无密码，已开启 LimitBlankPasswordUse=0 允许空密码远程登录
