---
name: ssh-passwordless-interconnect
description: 101/102/103三台机器SSH无密码互连配置，含密钥路径、用户名、连接命令
metadata: 
  node_type: memory
  type: project
  originSessionId: 9c1d45ca-5a23-4265-991b-cf22d006dd43
---

## 局域网 SSH 无密码互连配置（2026-06-05）

### 三台机器概况

| 机器 | 主机名 | IP | 系统 | 用户名 | SSH状态 |
|------|--------|-----|------|--------|---------|
| 101 | no1-machine | 192.168.0.101 | Linux | simon | ✅ 密钥认证 |
| 102 | DESKTOP-0T79NOJ | 192.168.0.102 | Windows | Administrator | ✅ 密钥认证 |
| 103 | (待确认) | 192.168.0.103 | Windows | Administrator | ✅ 密钥认证 |

### 101 (Linux) 中心节点配置

- **私钥**: `~/.ssh/id_ed25519`
- **公钥**: `~/.ssh/id_ed25519.pub`
- **指纹**: `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOJEiXUtz0J+RSRT//9lNVtIFffjPaWwOZ2B10sLV/ju`
- **SSH Config**: `~/.ssh/config`（含 ControlMaster 连接复用）

### 102 (Windows) 配置要点

- **OpenSSH 安装**: `Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0`
- **服务启动**: `Start-Service sshd; Set-Service -Name sshd -StartupType 'Automatic'`
- **防火墙**: `New-NetFirewallRule -Name 'OpenSSH-Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22`
- **密钥路径**: `C:\ProgramData\ssh\administrators_authorized_keys`（因 Match Group administrators 规则）
- **权限设置**: `icacls "C:\ProgramData\ssh\administrators_authorized_keys" /inheritance:r /grant:r "Administrator:(F)"`

### 103 (Windows) 配置要点

- **密钥路径**: `C:\Users\Administrator\.ssh\authorized_keys`（无 Match Group administrators 规则）
- **注意**: 103 的用户名是 Administrator，不是 simon
- **权限设置**: 同上

### 快速连接命令

```bash
# 101 (本机)
ssh simon@192.168.0.101

# 102
ssh Administrator@192.168.0.102

# 103
ssh Administrator@192.168.0.103

# 或使用别名
ssh 3号机
```

### 故障排查记录

| 问题 | 原因 | 解决 |
|------|------|------|
| 103 Permission denied | 用户名配置错误（config写成了simon） | 修正为 Administrator |
| 103 密钥认证失败 | authorized_keys 位置错误 | Windows无Match规则时用 .ssh/authorized_keys |
| 102 no route to host | IP错误（用了192.168.1.102） | 实际IP是192.168.0.102 |
| 102 密钥认证失败 | administrators_authorized_keys 未配置 | 因 Match Group administrators 规则 |

### 资产登记

- **A1736**: 鸿蒙2号SSH远程控制 (192.168.0.102)
- **A1738**: 鸿蒙3号SSH远程控制 (192.168.0.103)
- **A1737**: 局域网SSH无密码互连配置文档

### 文档位置

`/home/simon/asset-manager/资产管理/详情/局域网SSH互连配置.md`
