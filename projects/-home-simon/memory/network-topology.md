---
name: network-topology
description: 局域网三台主机 IP/系统/角色映射
metadata: 
  node_type: memory
  type: project
  originSessionId: 92d05755-d768-4d58-92e5-32d5502233a5
---

| 编号 | IP | 系统 | 主机名 | 角色 |
|------|-----|------|--------|------|
| 1号机 | 192.168.0.101 | Ubuntu Linux | no1-machine | Claude Code 主节点，SMB/Samba 共享源 |
| 2号机 | 192.168.0.102 | Windows 10 | 待定 | 远程工作节点，通过 SSH 被控制 |
| 3号机 | 192.168.0.103 | Windows 10 | PC-20251212IPMC | 用户日常主机，向日葵远程控制入口 |

**Why:** 2026-05-19 重新分配 IP，1号机从 194 改为 101，3号机从 107 改为 103，2号机(原159)将改为 102。

**How to apply:** 所有 SSH/SMB 连接、安装脚本、记忆引用中的 IP 地址均按此表更新。
