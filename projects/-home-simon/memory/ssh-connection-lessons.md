---
name: ssh-connection-lessons
description: SSH连接三号机的常见错误及正确用法
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 15e0ce78-0ee3-4679-affb-bab27ca89f21
---

SSH 连接三号机必须用 `ssh '3号机'`（SSH config 别名），不要手动拼 `ssh administrator@192.168.1.103`。

**Why:** 手动拼容易犯三个错：1) 子网搞错（1.x vs 0.x）2) 用户名搞错（simon vs Administrator）3) 绕过 SSH config 丢失密钥/连接复用配置。SSH config 别名已经全部配好了，直接用就行。

**How to apply:** 连三号机用 `ssh '3号机'`，连二号机用 `ssh 192.168.0.107`。永远不要手动拼 IP+用户名。

**相关记忆:** [[network-topology]]
