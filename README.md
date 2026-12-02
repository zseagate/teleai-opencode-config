# TeleAI 星辰大模型接入 OpenCode 配置仓库

把中国电信天翼 AI（TeleAI）星辰大模型接入 OpenCode 的可复用配置包。
下次配置（或换机器）时直接运行 `scripts/setup.sh` 即可，无需重新摸索。

- 适用模型：`Xing4.0-29B-A4B`、`TeleChat3-438B-A24B`、`Xing4.1-Preview`、`Xing4.0-29B-Intent`
- 接入协议：OpenAI Chat Completions 兼容（`https://api-maas.teleai.com.cn/v1`）
- 官方文档：<https://www.teleai.com.cn/doc/1mfpY9scVkTSGc4lh8HD/my1outsDdIS0SLf1sbDX>

## 目录结构

```
teleai-opencode-config/
├── README.md                        # 本文档
├── templates/
│   └── opencode-providers.jsonc      # OpenCode providers 配置块模板
└── scripts/
    └── setup.sh                      # 一键配置脚本（幂等，可重复运行）
```

## 前置条件

1. 已在 TeleAI 控制台**订阅模型**并创建 API Key：
   - 模型订阅：<https://console.teleai.com.cn/model-service-web/system-management/activation-management>
   - API Key：<https://console.teleai.com.cn/model-service-web/system-management/api-key>
2. Key 文件（本地或 NAS 共享），每行一个 `sk-...`，脚本按顺序映射为账号 A/B/C。
   默认路径：`smb://<your-nas-host>/<your-nas-share>/tianyiAI.key.md`（挂载后位于
   `/run/user/$(id -u)/gvfs/smb-share:server=<your-nas-host>,share=<your-nas-share>/tianyiAI.key.md`），
   可用 `KEY_FILE` 参数覆盖。
3. OpenCode ≥ v1.14.24（建议最新版）。

## 快速使用

```bash
# 1. 挂载 NAS 共享（如需要）
gio mount smb://<your-nas-host>/<your-nas-share>

# 2. 一键配置（KEY_FILE 必填，见上方"Key 文件"）
KEY_FILE=/run/user/$(id -u)/gvfs/smb-share:server=<your-nas-host>,share=<your-nas-share>/tianyiAI.key.md \
  bash scripts/setup.sh

# 或用本地 key 文件 / 指定 OpenCode 配置路径
KEY_FILE=/path/to/keys.txt bash scripts/setup.sh
OPENCODE_CONFIG=~/.config/opencode/opencode.jsonc SET_DEFAULT_MODEL=1 bash scripts/setup.sh

# 3. 桌面版：注销重新登录（加载 environment.d 的环境变量）
#    终端版：source ~/.bashrc
# 4. 验证
opencode models | grep xinghe
```

## 脚本做了什么（幂等，重复运行安全）

1. 从 Key 文件读取 3 个 Key，映射为 `TELEAI_API_KEY_A/B/C`。
2. 写入 `~/.config/environment.d/teleai.conf`（桌面版重启后自动加载，chmod 600）。
3. 同步写入 `~/.bashrc`（终端版使用；先清旧行再写，无重复）。
4. 把 providers 配置块合并进 `opencode.jsonc`（用标记注释定位，已存在则整体替换）。
5. 输出验证命令。

## 手动配置参考

### providers 配置块（templates/opencode-providers.jsonc）

```jsonc
{
  "xinghe4.1-preview-a": {
    "name": "TeleAI 星辰 Xing4.1-Preview (A)",
    "package": "@opencode/ai/providers/openai-compatible",
    "settings": {
      "baseURL": "https://api-maas.teleai.com.cn/v1",
      "apiKey": "{env:TELEAI_API_KEY_A}"
    },
    "models": {
      "Xing4.1-Preview": { "modelID": "Xing4.1-Preview", "name": "Xing4.1-Preview" }
    }
  }
  // ... B、C 同构；多模型时按官方文档再加 provider 段
}
```

要点：

- `package` 用 `@opencode/ai/providers/openai-compatible`（OpenCode V2 结构）。
- `apiKey` 用 `{env:...}` 引用环境变量，**不要把真实 Key 写进配置文件**。
- `modelID` 必须是官方模型 ID（`Xing4.1-Preview` 等），不可自定义。

### 默认模型

在 `opencode.jsonc` 顶层设置：

```jsonc
"model": "xinghe4.1-preview-a/Xing4.1-Preview"
```

### 多 Key 额度切换

同一模型配 A/B/C 三个 provider（不同账号额度），一个用尽后在
`/models` 里切到 `-b` / `-c`。

## 验证

```bash
# 直接测 API（把 <KEY> 换成任一 Key）
curl -s -X POST "https://api-maas.teleai.com.cn/v1/chat/completions" \
  -H "Authorization: Bearer <KEY>" -H "Content-Type: application/json" \
  -d '{"model":"Xing4.1-Preview","messages":[{"role":"user","content":"hi"}],"max_completion_tokens":16}'
# HTTP 200 即通

# OpenCode 识别
opencode models | grep xinghe
```

## 常见问题

| 现象 | 原因 / 处理 |
|---|---|
| 桌面版模型 Key 解析为空 | 桌面服务不读 `~/.bashrc`；需注销重登加载 `environment.d` |
| `gio mount` 报"无效的参数" | 检查 NAS 是否在线、共享名是否正确；也可用文件管理器手动挂载 |
| 模型列表里没有 TeleAI | 检查 `opencode.jsonc` 中 providers 块是否合并成功、JSON 是否合法 |
| HTTP 401 | Key 无效或未订阅对应模型，到控制台检查 |
| 输出被截断 | `max_completion_tokens`/`max_tokens` 太小，文档建议输出 ≤ 64K（Xing4.1-Preview ≤ 128K） |

## 安全说明

- 本仓库**不含任何真实 API Key**，模板里全部是占位符。
- Key 只存在于：NAS Key 文件、`~/.config/environment.d/teleai.conf`、`~/.bashrc`。
- 三个文件都属敏感文件，不要提交到公开仓库、不要外发。
- Key 在聊天/日志中明文出现过的话，建议到控制台轮换后重新运行 `setup.sh`。
