---
name: network-topology
description: 局域网三台机器IP/角色/SSH配置映射
metadata: 
  node_type: memory
  type: reference
  originSessionId: 18cfd537-2523-433e-b907-1ea8fb291232
---

| 编号 | IP | 系统 | 用户名 | SSH别名 | 角色 |
|------|-----|------|--------|---------|------|
| 1号机 | 192.168.0.101 | Linux (Ubuntu) | simon | 本机 | 主力开发机 |
| 2号机 | 192.168.0.107 | Windows | Administrator | 192.168.0.107 | 辅助 |
| 3号机 | 192.168.0.103 | Windows | Administrator | 3号机 | 辅助 |

**子网**: 192.168.0.x（不是 192.168.1.x）

**SSH config** (`~/.ssh/config`):
- 2号机: `Host 192.168.0.107`, User Administrator
- 3号机: `Host 3号机 192.168.0.103`, User Administrator

**Why**: 之前记忆中记录的3号机IP为192.168.1.103（错误子网），导致SSH连接失败。正确子网是192.168.0.x。

**How to apply**: SSH到3号机用 `ssh 3号机` 或 `ssh Administrator@192.168.0.103`，不要用 simon 用户名。
