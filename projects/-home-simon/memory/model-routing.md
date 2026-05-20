---
name: model-routing
description: 当前模型路由表 — 各角色的模型/提供商映射
type: reference
---

# 模型路由表（2026-05-20 更新）

## 提供商分工

| 提供商 | 用途 | Token预算 |
|--------|------|-----------|
| **讯飞 XFYun** | 主模型（推理/编码） | 充足 |
| **MiniMax** | 辅助/压缩/审批/搜索/web提取 | 充足 |
| **DeepSeek** | 对弈/深度推理 | 充足 |
| **小米 Xiaomi** | 视觉 + 子Agent委派 | ~1亿token/20天（有限，省着用） |

## 模型路由

| 角色 | 模型 | 提供商 |
|------|------|--------|
| 主模型 | astron-code-latest | 讯飞 XFYun |
| 审批 | MiniMax-M2.7-highspeed | MiniMax |
| 压缩 | MiniMax-M2.7-highspeed | MiniMax |
| session搜索 | MiniMax-M2.7-highspeed | MiniMax |
| skills_hub | MiniMax-M2.7-highspeed | MiniMax |
| web提取 | MiniMax-M2.7-highspeed | MiniMax |
| 视觉 | mimo-v2-pro | 小米 Xiaomi |
| 子Agent委派 | mimo-v2-pro | 小米 Xiaomi |
| 深度推理 | deepseek-v4-pro | DeepSeek |
| 轻量辅助 | MiniMax-M2.7-highspeed | MiniMax |

## 历史变更

- **2026-05-20**: 从全小米(mimo-v2.5-pro)切回讯飞主模型+MiniMax辅助+小米仅视觉/委派。原因：小米token有限(1亿/20天)
- **2026-05-05**: 孔明（kongming）角色已合并到 adversarial/deepseek-v4-pro，不再独立存在
