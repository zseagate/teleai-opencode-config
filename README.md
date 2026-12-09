# TeleAI 星辰大模型接入 OpenCode 配置仓库

把中国电信天翼 AI（TeleAI）星辰大模型接入 OpenCode 的可复用配置包。下次配置（或换机器）时直接运行 `scripts/setup.sh` 即可，无需重新摸索。

- 适用模型：`Xing4.0-29B-A4B`、`Xing4.1-Preview`、`Xing4.0-29B-Intent`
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
2. OpenCode ≥ v2.0（建议最新版）。
3. Key 获取方式二选一：
   - **`/connect` 手动输入**（推荐）：在 OpenCode 里运行 `/connect`，选对应 provider，粘贴 Key，存入 SQLite 数据库。
   - **环境变量**：`TELEAI_API_KEY_A/B/C`，适合自动化脚本或 Linux 桌面版（`environment.d` + `.bashrc`）。

## 快速使用

### 方式一：`/connect` 手动输入（推荐，跨平台）

```bash
# 1. 合并配置块（可选，或手动粘贴）
bash scripts/setup.sh --merge-only

# 2. 启动 OpenCode，运行：
/connect
# → 选「TeleAI 星辰 Xing4.1-Preview (A)」→ Manually enter API Key → 粘贴 Key
# → 选「TeleAI 星辰 Xing4.1-Preview (B)」→ 同上（多账号才需要）
# → 选「TeleAI 星辰 Xing4.1-Preview (C)」→ 同上

# 3. 选模型 /models
# → 选 teleai-a/xing4.1-preview（或 teleai-b/...、teleai-c/...）
```

### 方式二：环境变量（Linux 自动化）

```bash
# 1. 挂载 NAS 共享（如需要）
gio mount smb://<your-nas-host>/<your-nas-share>

# 2. 一键配置（KEY_FILE 必填）：
KEY_FILE=/run/user/$(id -u)/gvfs/smb-share:server=<your-nas-host>,share=<your-nas-share>/tianyiAI.key.md \
  bash scripts/setup.sh

# 或用本地 key 文件
KEY_FILE=/path/to/keys.txt bash scripts/setup.sh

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

> `--merge-only` 模式：跳过 Key 文件读取与环境变量写入，只合并 providers 配置块（配合 `/connect` 手动输入 Key 使用）。

## 手动配置参考

### providers 配置块（templates/opencode-providers.jsonc）

```jsonc
{
  "xinghe4.1-preview-a": {
    "name": "TeleAI 星辰 Xing4.1-Preview (A)",
    "env": ["TELEAI_API_KEY_A"],
    "package": "@opencode/ai/providers/openai-compatible",
    "settings": {
      "baseURL": "https://api-maas.teleai.com.cn/v1"
    },
    "compatibility": {
      "supportsPromptCacheKey": false
    },
    "models": {
      "Xing4.1-Preview": {
        "modelID": "Xing4.1-Preview",
        "name": "Xing4.1-Preview",
        "capabilities": {
          "tools": true,
          "input": ["text"],
          "output": ["text"],
          "reasoning": { "supported": true }
        },
        "compatibility": {
          "reasoningField": "reasoning_content",
          "requireReasoning": false
        },
        "limit": {
          "context": 1048576,
          "output": 131072
        }
      },
      "Xing4.0-29B-A4B": {
        "modelID": "Xing4.0-29B-A4B",
        "name": "Xing4.0-29B-A4B",
        "capabilities": {
          "tools": true,
          "input": ["text"],
          "output": ["text"]
        },
        "limit": {
          "context": 262144,
          "output": 65536
        }
      },
      "Xing4.0-29B-Intent": {
        "modelID": "Xing4.0-29B-Intent",
        "name": "Xing4.0-29B-Intent",
        "capabilities": {
          "tools": true,
          "input": ["text"],
          "output": ["text"]
        },
        "limit": {
          "context": 32768,
          "output": 8192
        }
      }
    }
  }
  // ... B、C 同构，替换 env 和 name 后缀即可
}
```

要点：

- `package` 用 `@opencode/ai/providers/openai-compatible`（OpenCode V2 结构）。
- **Key 管理**：通过 `env` 字段声明环境变量名，配合 `/connect` 手动输入或设置环境变量，**不要把真实 Key 写进配置文件**。
- `modelID` 必须是官方模型 ID（`Xing4.1-Preview` 等），不可自定义。
- **`limit` 字段必须声明**，否则 OpenCode 按默认 200K/32K 处理，长对话会被过早压缩。

| 模型 | 上下文 | 输出 | 限流（服务端强制） | 输入价格 |
|---|---|---|---|---|
| Xing4.1-Preview | 1,048,576 | 131,072 | 100 RPM | 0.0003 元/千Tokens |
| Xing4.0-29B-A4B | 262,144 | 65,536 | 5 QPS | 0.0015 元/千Tokens |
| Xing4.0-29B-Intent | 32,768 | 8,192 | 5 QPS | 0.0015 元/千Tokens |

> 限流说明：OpenCode 配置无法声明请求限流（schema 中无相关字段），由 TeleAI 服务端强制，超限返回 429。
> A/B/C 三个 provider 对应三个账号额度，可分摊请求量。A/B/C 之间切换方式见下方「多 Key 额度切换」。

- **`compatibility.supportsPromptCacheKey: false`**（provider 级）：TeleAI 接口不支持 `prompt_cache_key` 请求头，避免被拒绝。
- **`compatibility.reasoningField: "reasoning_content"`**（Xing4.1-Preview 模型级）：OpenCode 通过此字段正确读取和回传思考内容，多轮对话时思考不丢失。
- **`tools: false`**（Xing4.0-29B-Intent 模型级）：Intent 是垂类意图模型，不做工具调用，只输出结构化 JSON，不影响作为文本/JSON 输出模型使用。

### 默认模型

在 `opencode.jsonc` 顶层设置：

```jsonc
"model": "xinghe4.1-preview-a/Xing4.1-Preview"
```

### 多 Key 额度切换

同一模型配 A/B/C 三个 provider（不同账号额度），一个用尽后在 `/models` 里切到 `-b` / `-c`。

### 变体：关闭深度思考

Xing4.1-Preview 默认开启深度思考，可通过 `#no-thinking` 变体关闭以减少 token 消耗：

```jsonc
// 在模型配置里添加
"variants": [
  {
    "id": "no-thinking",
    "body": {
      "chat_template_kwargs": { "enable_thinking": false }
    }
  }
]
```

使用时选 `xinghe4.1-preview-a/Xing4.1-Preview#no-thinking`。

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
| 桌面版模型 Key 解析为空 | 桌面服务不读 `~/.bashrc`；需注销重登加载 `environment.d`，或改用 `/connect` 手动输入 |
| `gio mount` 报"无效的参数" | 检查 NAS 是否在线、共享名是否正确；也可用文件管理器手动挂载 |
| 模型列表里没有 TeleAI | 检查 `opencode.jsonc` 中 providers 块是否合并成功、JSON 是否合法 |
| HTTP 401 | Key 无效或未订阅对应模型，到控制台检查 |
| 输出被截断 | `max_completion_tokens`/`max_tokens` 太小，文档建议输出 ≤ 64K（Xing4.1-Preview ≤ 128K） |
| 思考内容不显示 | 检查 Xing4.1-Preview 模型是否声明了 `compatibility.reasoningField: "reasoning_content"` |
| 长对话过早压缩 | 检查模型是否声明了正确的 `limit.context` 值 |
| 报错 `max_completion_tokens=... cannot be greater than max_model_len` | 声明的 `limit.output` 超过模型实际上限，按报错里的 `max_total_tokens` 调小 `limit.context`/`limit.output` 后重跑 `setup.sh --merge-only` |
| HTTP 429（限流） | 超出模型限流（Xing4.1-Preview 100 RPM / Xing4.0-29B 系列 5 QPS），稍后重试或切换到 B/C provider |

## 安全说明

- 本仓库**不含任何真实 API Key**，模板里全部是占位符。
- `/connect` 方式：Key 存在 OpenCode 的 SQLite 数据库（`~/.local/share/opencode/opencode.db`），不落 shell 文件。
- 环境变量方式：Key 只存在于 NAS Key 文件、`~/.config/environment.d/teleai.conf`、`~/.bashrc`，属敏感文件，不要提交到公开仓库。
- Key 在聊天/日志中明文出现过的话，建议到控制台轮换后重新配置。
