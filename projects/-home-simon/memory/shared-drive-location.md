---
name: shared-drive-location
description: Linux机器上的Windows共享盘挂载路径，用于和103服务器交换文件
metadata: 
  node_type: memory
  type: reference
  originSessionId: 04a24007-b65a-4cba-a109-8201c31b7d49
---

Windows共享盘（Y盘）在Linux机器上的挂载路径是 `/mnt/court_storage/shared/`。

**子目录映射：**
- `Y:\incoming` → `/mnt/court_storage/shared/incoming/`
- `Y:\knowledge` → `/mnt/court_storage/shared/knowledge/`
- `Y:\mcp-services` → `/mnt/court_storage/shared/mcp-services/`
- `Y:\mem0` → `/mnt/court_storage/shared/mem0/`
- `Y:\novelforge` → `/mnt/court_storage/shared/novelforge/`
- `Y:\projects` → `/mnt/court_storage/shared/projects/`
- `Y:\shared` → `/mnt/court_storage/shared/shared/`
- `Y:\simon-cache` → `/mnt/court_storage/shared/simon-cache/`
- `Y:\tmp_cleanup` → `/mnt/court_storage/shared/tmp_cleanup/`
- `Y:\videos` → `/mnt/court_storage/shared/videos/`
- `Y:\hermes_data` → `/mnt/court_storage/shared/hermes_data/`

**使用规则：**
- 需要给103服务器传文件时，直接写入 `/mnt/court_storage/shared/` 下的对应目录
- 103服务器通过 `Y:\` 映射访问
- 不需要再问用户共享盘在哪里
