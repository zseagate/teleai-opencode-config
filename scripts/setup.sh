#!/usr/bin/env bash
# TeleAI -> OpenCode 一键配置（幂等，可重复运行）
# 用法:
#   bash scripts/setup.sh                          # 完整配置（Key 文件 + 环境变量 + 合并）
#   KEY_FILE=/path/to/keys.txt bash scripts/setup.sh
#   bash scripts/setup.sh --merge-only             # 只合并 providers 配置块（配合 /connect 手动输入 Key）
#   OPENCODE_CONFIG=~/.config/opencode/opencode.jsonc SET_DEFAULT_MODEL=1 bash scripts/setup.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

MERGE_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --merge-only) MERGE_ONLY=1 ;;
    *) echo "ERROR: 未知参数: $arg（仅支持 --merge-only）"; exit 1 ;;
  esac
done

# Key 文件路径（每行一个 sk-... Key，按顺序映射 A/B/C）。必填：
#   NAS 挂载示例: /run/user/$(id -u)/gvfs/smb-share:server=<your-nas-host>,share=<your-nas-share>/tianyiAI.key.md
#   本地示例:     /path/to/keys.txt
KEY_FILE="${KEY_FILE:-}"
CONFIG="${OPENCODE_CONFIG:-$HOME/.config/opencode/opencode.jsonc}"
SET_DEFAULT_MODEL="${SET_DEFAULT_MODEL:-0}"

VARS=(TELEAI_API_KEY_A TELEAI_API_KEY_B TELEAI_API_KEY_C)

if [ "$MERGE_ONLY" = "0" ]; then
  echo "==> 1/4 读取 Key 文件: $KEY_FILE"
  if [ -z "$KEY_FILE" ]; then
    echo "ERROR: 未设置 KEY_FILE。用 KEY_FILE=/path/to/keys.txt 指定 key 文件"
    exit 1
  fi
  if [ ! -f "$KEY_FILE" ]; then
    echo "ERROR: Key 文件不存在: $KEY_FILE。先挂载 NAS 或检查路径"
    exit 1
  fi
  mapfile -t KEYS < <(grep -oE 'sk-[A-Za-z0-9]+' "$KEY_FILE" | head -3)
  if [ "${#KEYS[@]}" -ne 3 ]; then
    echo "ERROR: 需要 3 个 Key，实际读到 ${#KEYS[@]} 个"
    exit 1
  fi

  echo "==> 2/4 写入 ~/.config/environment.d/teleai.conf（桌面版重启后自动加载）"
  mkdir -p "$HOME/.config/environment.d"
  for i in 0 1 2; do
    printf '%s="%s"\n' "${VARS[$i]}" "${KEYS[$i]}"
  done > "$HOME/.config/environment.d/teleai.conf"
  chmod 600 "$HOME/.config/environment.d/teleai.conf"

  echo "==> 3/4 同步 ~/.bashrc（终端版用；先清旧行再写，无重复）"
  {
    printf '\n'
    printf '# TeleAI API Keys for OpenCode (xinghe4.1-preview-a/b/c). Do not share this file.\n'
    for i in 0 1 2; do
      printf 'export %s="%s"\n' "${VARS[$i]}" "${KEYS[$i]}"
    done
  } >> "$HOME/.bashrc"
  # 清理可能的历史重复行（以防脚本旧版本运行过）
  sed -i '/^export TELEAI_API_KEY_/d' "$HOME/.bashrc" 2>/dev/null || true
  # 重新追加（sed 已删，上面 append 的行也删了，重写一遍保证顺序干净）
  python3 - "$HOME/.bashrc" "${VARS[@]}" "${KEYS[@]}" <<'PY'
import sys
path, vars_, keys = sys.argv[1], sys.argv[2:5], sys.argv[5:8]
lines = open(path).read().splitlines()
out = [l for l in lines if not l.startswith("export TELEAI_API_KEY_")]
out.append("")
out.append("# TeleAI API Keys for OpenCode (xinghe4.1-preview-a/b/c). Do not share this file.")
for v, k in zip(vars_, keys):
    out.append(f'export {v}="{k}"')
open(path, "w").write("\n".join(out) + "\n")
PY
else
  echo "==> --merge-only 模式：跳过 Key 文件读取与环境变量写入（Key 用 /connect 手动输入）"
fi

echo "==> 合并 providers 配置块到 $CONFIG"
python3 - "$CONFIG" "$SCRIPT_DIR/../templates/opencode-providers.jsonc" "$SET_DEFAULT_MODEL" <<'PY'
import json, os, re, sys

cfg, tpl, set_default = sys.argv[1], sys.argv[2], sys.argv[3] == "1"

def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"(^|\s)//.*$", "", text, flags=re.M)
    return text

block = json.dumps(json.loads(strip_comments(open(tpl).read())),
                   ensure_ascii=False, indent=2)
block = block.strip()
if block.startswith("{") and block.endswith("}"):
    block = block[1:-1].strip()  # 模板是完整对象，取内部键值对
indented = "\n".join(("    " + l if l.strip() else l)
                      for l in block.split("\n"))

MARK_START = "// >>> TELEAI PROVIDERS START"
MARK_END = "// <<< TELEAI PROVIDERS END"

if os.path.exists(cfg):
    text = open(cfg).read()
else:
    text = '{\n  "$schema": "https://opencode.ai/config.json"\n}\n'

if MARK_START in text:
    i = text.find(MARK_END)
    tail = text[i + len(MARK_END):]
    if tail.lstrip().startswith("}"):
        pass
    else:
        indented = indented.rstrip() + ","
    text = re.sub(re.escape(MARK_START) + r".*?" + re.escape(MARK_END),
                  MARK_START + "\n" + indented + "\n" + MARK_END,
                  text, count=1, flags=re.S)
elif re.search(r'"providers"\s*:\s*\{', text):
    m = re.search(r'"providers"\s*:\s*\{', text)
    tail = text[m.end():]
    if not tail.lstrip().startswith("}"):
        indented = indented.rstrip() + ","
    text = (text[:m.end()] + "\n" + MARK_START + "\n" + indented +
            "\n" + MARK_END + tail)
else:
    idx = text.rstrip().rfind("}")
    text = (text[:idx] +
            '\n  "providers": {\n' + MARK_START + "\n" + indented + "\n" + MARK_END + "\n  }\n}"
            + text[idx:])

if set_default:
    m = re.search(r'"model"\s*:\s*"[^"]*"', text)
    if m:
        text = text[:m.start()] + '"model": "xinghe4.1-preview-a/Xing4.1-Preview"' + text[m.end():]
    else:
        text = text.rstrip()[:-1] + ',\n  "model": "xinghe4.1-preview-a/Xing4.1-Preview"\n}'

# 合法性校验（去掉注释后按 JSON 解析）
json.loads(strip_comments(text))
open(cfg, "w").write(text + "\n")
print("    配置合并完成，JSON 合法")
PY

echo "==> 完成"
if [ "$MERGE_ONLY" = "1" ]; then
  echo
  echo "下一步：在 OpenCode 里运行 /connect，为以下 provider 手动输入 Key："
  echo "  TeleAI 星辰 Xing4.1-Preview (A/B/C)"
  echo "然后 /models 选择模型（如 xinghe4.1-preview-a/Xing4.1-Preview）"
else
  echo
  echo "验证："
  echo "  opencode models | grep xinghe"
  echo "  curl -s -X POST https://api-maas.teleai.com.cn/v1/chat/completions \\"
  echo "    -H \"Authorization: Bearer \$(grep -oE 'sk-[A-Za-z0-9]+' $KEY_FILE | head -1)\" \\"
  echo "    -H 'Content-Type: application/json' \\"
  echo "    -d '{\"model\":\"Xing4.1-Preview\",\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}],\"max_completion_tokens\":16}'"
  if [ "$SET_DEFAULT_MODEL" = "1" ]; then
    echo
    echo "已设置默认模型: xinghe4.1-preview-a/Xing4.1-Preview"
  fi
  echo
  echo "桌面版：注销重新登录后生效（加载 environment.d）"
  echo "终端版：source ~/.bashrc 后生效"
fi
