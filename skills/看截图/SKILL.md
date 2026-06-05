# 看截图

分析屏幕截图内容，通过 MiniMax MCP 的 understand_image 工具识别图片。

## 触发条件

当用户说"看截图"、"分析截图"、"看看这张图"等时触发。

## 工作流程

### 103 (Windows) — 本地模式

1. 截图保存路径：`C:\Users\Administrator\Pictures\dyserver-win.png`
2. 调用 MCP: `mcp__MiniMax__understand_image`
3. 参数:
   - `prompt`: 用户的问题
   - `image_source`: `C:\Users\Administrator\Pictures\dyserver-win.png`

### 101 (Linux) — 远程模式

1. 通过 SSH 从 103 调取截图到本地临时目录
   ```bash
   scp Administrator@192.168.0.103:C:/Users/Administrator/Pictures/dyserver-win.png /tmp/screenshot_103.png
   ```
2. 调用 MCP: `mcp__MiniMax__understand_image`
3. 参数:
   - `prompt`: 用户的问题
   - `image_source`: `/tmp/screenshot_103.png`

**备选方案**（如果 SCP 失败）：
- 通过 HTTP 访问 103 的截图服务（需提前部署 Flask HTTP 服务）
- `image_source`: `http://192.168.0.103:8091/screenshot.png`

## 依赖

- MiniMax MCP 已配置（含 API Key）
- 103 上 Ditto 或 screenshot.ps1 已运行
- 101 需要 103 上的 HTTP 图片服务（如需跨机访问）

## 配置

```json
{
  "mcpServers": {
    "MiniMax": {
      "command": "uvx",
      "args": ["minimax-coding-plan-mcp", "-y"],
      "env": {
        "MINIMAX_API_KEY": "sk-cp-...",
        "MINIMAX_API_HOST": "https://api.minimaxi.com"
      }
    }
  }
}
```
