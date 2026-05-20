---
name: hermes-state-db-migration
description: Hermes state.db 和 sessions 迁移到 HDD 的记录，含符号链接路径和注意事项
metadata: 
  node_type: memory
  type: project
  originSessionId: 48866a22-f9ad-400e-a8c9-8a67a2e7a4c5
---

## state.db 迁移到 HDD (2026-05-20)

**问题**：SSD (/) 只剩 9.4G，`~/.hermes/state.db` 占 2.5GB + sessions/ 占 1.2GB

**迁移方案**：符号链接（SQLite 对 symlink 完全透明，Hermes 代码无需修改）

### 迁移映射

| 原路径 (SSD) | 新路径 (HDD) |
|---|---|
| `~/.hermes/state.db` → | `/mnt/hdd/hermes_data/state.db` |
| `~/.hermes/state.db.bak` → | `/mnt/hdd/hermes_data/state.db.bak` |
| `~/.hermes/sessions/` → | `/mnt/hdd/hermes_data/sessions/` |

### 注意事项

1. **WAL/shm 文件**：SQLite 会自动在 state.db 同目录创建 `-wal` 和 `-shm` 文件。迁移时必须删除 HDD 上的旧 WAL/shm，否则与新的 state.db 不匹配会导致 `malformed` 错误
2. **停进程再迁移**：必须先停所有 Hermes 进程，做 WAL checkpoint (`PRAGMA wal_checkpoint(TRUNCATE)`)，再复制。强制 kill 后直接复制会导致数据不一致
3. **系统级 vs 用户级服务**：系统有 `systemd/system/hermes-gateway.service`（系统级）和 `systemd/user/hermes-gateway.service`（用户级）两个服务，会互相冲突。已禁用用户级服务
4. **SQLite 完整性验证**：复制后必须 `PRAGMA integrity_check`，且确保没有残留的 WAL/shm 文件
5. **Hermes 代码**：`hermes_state.py:34` 定义 `DEFAULT_DB_PATH = get_hermes_home() / "state.db"`，符号链接对它完全透明，无需改代码

### 结果

- SSD 可用空间：9.4G → 14G（释放约 4.6GB）
- Gateway 正常运行，通过符号链接访问 HDD 上的 state.db
- sessions/ 目录 8963 个文件正常访问
