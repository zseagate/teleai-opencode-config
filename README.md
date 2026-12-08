# TeleAI 鏄熻景澶фā鍨嬫帴鍏?OpenCode 閰嶇疆浠撳簱

鎶婁腑鍥界數淇″ぉ缈?AI锛圱eleAI锛夋槦杈板ぇ妯″瀷鎺ュ叆 OpenCode 鐨勫彲澶嶇敤閰嶇疆鍖呫€?涓嬫閰嶇疆锛堟垨鎹㈡満鍣級鏃剁洿鎺ヨ繍琛?`scripts/setup.sh` 鍗冲彲锛屾棤闇€閲嶆柊鎽哥储銆?
- 閫傜敤妯″瀷锛歚Xing4.0-29B-A4B`銆乣TeleChat3-438B-A24B`銆乣Xing4.1-Preview`銆乣Xing4.0-29B-Intent`
- 鎺ュ叆鍗忚锛歄penAI Chat Completions 鍏煎锛坄https://api-maas.teleai.com.cn/v1`锛?- 瀹樻柟鏂囨。锛?https://www.teleai.com.cn/doc/1mfpY9scVkTSGc4lh8HD/my1outsDdIS0SLf1sbDX>

## 鐩綍缁撴瀯

```
teleai-opencode-config/
鈹溾攢鈹€ README.md                        # 鏈枃妗?鈹溾攢鈹€ templates/
鈹?  鈹斺攢鈹€ opencode-providers.jsonc      # OpenCode providers 閰嶇疆鍧楁ā鏉?鈹斺攢鈹€ scripts/
    鈹斺攢鈹€ setup.sh                      # 涓€閿厤缃剼鏈紙骞傜瓑锛屽彲閲嶅杩愯锛?```

## 鍓嶇疆鏉′欢

1. 宸插湪 TeleAI 鎺у埗鍙?*璁㈤槄妯″瀷**骞跺垱寤?API Key锛?   - 妯″瀷璁㈤槄锛?https://console.teleai.com.cn/model-service-web/system-management/activation-management>
   - API Key锛?https://console.teleai.com.cn/model-service-web/system-management/api-key>
2. OpenCode 鈮?v2.0锛堝缓璁渶鏂扮増锛夈€?3. Key 鑾峰彇鏂瑰紡浜岄€変竴锛?   - **`/connect` 鎵嬪姩杈撳叆**锛堟帹鑽愶級锛氬湪 OpenCode 閲岃繍琛?`/connect`锛岄€夊搴?provider锛岀矘璐?Key锛屽瓨鍏?SQLite 鏁版嵁搴撱€?   - **鐜鍙橀噺**锛歚TELEAI_API_KEY_A/B/C`锛岄€傚悎鑷姩鍖栬剼鏈垨 Linux 妗岄潰鐗堬紙`environment.d` + `.bashrc`锛夈€?
## 蹇€熶娇鐢?
### 鏂瑰紡涓€锛?connect 鎵嬪姩杈撳叆锛堟帹鑽愶紝璺ㄥ钩鍙帮級

```bash
# 1. 鍚堝苟閰嶇疆鍧楋紙鍙€夛紝鎴栨墜鍔ㄧ矘璐达級
bash scripts/setup.sh --merge-only

# 2. 鍚姩 OpenCode锛岃繍琛岋細
/connect
# 鈫?閫夈€孴eleAI 鏄熻景 Xing4.1-Preview (A)銆嶁啋 Manually enter API Key 鈫?绮樿创 Key
# 鈫?閫夈€孴eleAI 鏄熻景 Xing4.1-Preview (B)銆嶁啋 鍚屼笂锛堝璐﹀彿鎵嶉渶瑕侊級
# 鈫?閫夈€孴eleAI 鏄熻景 Xing4.1-Preview (C)銆嶁啋 鍚屼笂

# 3. 閫夋ā鍨?/models
# 鈫?閫?teleai-a/xing4.1-preview锛堟垨 teleai-b/...銆乼eleai-c/...锛?```

### 鏂瑰紡浜岋細鐜鍙橀噺锛圠inux 鑷姩鍖栵級

```bash
# 1. 鎸傝浇 NAS 鍏变韩锛堝闇€瑕侊級
gio mount smb://<your-nas-host>/<your-nas-share>

# 2. 涓€閿厤缃紙KEY_FILE 蹇呭～锛?KEY_FILE=/run/user/$(id -u)/gvfs/smb-share:server=<your-nas-host>,share=<your-nas-share>/tianyiAI.key.md \
  bash scripts/setup.sh

# 鎴栫敤鏈湴 key 鏂囦欢
KEY_FILE=/path/to/keys.txt bash scripts/setup.sh

# 3. 妗岄潰鐗堬細娉ㄩ攢閲嶆柊鐧诲綍锛堝姞杞?environment.d 鐨勭幆澧冨彉閲忥級
#    缁堢鐗堬細source ~/.bashrc
# 4. 楠岃瘉
opencode models | grep xinghe
```

## 鑴氭湰鍋氫簡浠€涔堬紙骞傜瓑锛岄噸澶嶈繍琛屽畨鍏級

1. 浠?Key 鏂囦欢璇诲彇 3 涓?Key锛屾槧灏勪负 `TELEAI_API_KEY_A/B/C`銆?2. 鍐欏叆 `~/.config/environment.d/teleai.conf`锛堟闈㈢増閲嶅惎鍚庤嚜鍔ㄥ姞杞斤紝chmod 600锛夈€?3. 鍚屾鍐欏叆 `~/.bashrc`锛堢粓绔増浣跨敤锛涘厛娓呮棫琛屽啀鍐欙紝鏃犻噸澶嶏級銆?4. 鎶?providers 閰嶇疆鍧楀悎骞惰繘 `opencode.jsonc`锛堢敤鏍囪娉ㄩ噴瀹氫綅锛屽凡瀛樺湪鍒欐暣浣撴浛鎹級銆?5. 杈撳嚭楠岃瘉鍛戒护銆?
## 鎵嬪姩閰嶇疆鍙傝€?
### providers 閰嶇疆鍧楋紙templates/opencode-providers.jsonc锛?
```jsonc
{
  "xinghe4.1-preview-a": {
    "name": "TeleAI 鏄熻景 Xing4.1-Preview (A)",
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
      "TeleChat3-438B-A24B": {
        "modelID": "TeleChat3-438B-A24B",
        "name": "TeleChat3-438B-A24B",
        "capabilities": {
          "tools": true,
          "input": ["text"],
          "output": ["text"]
        },
        "limit": {
          "context": 262144,
          "output": 65536
        }
      }
    }
  }
  // ... B銆丆 鍚屾瀯锛屾浛鎹?env 鍜?name 鍚庣紑鍗冲彲
}
```

瑕佺偣锛?
- `package` 鐢?`@opencode/ai/providers/openai-compatible`锛圤penCode V2 缁撴瀯锛夈€?- **Key 绠＄悊**锛氶€氳繃 `env` 瀛楁澹版槑鐜鍙橀噺鍚嶏紝閰嶅悎 `/connect` 鎵嬪姩杈撳叆鎴栬缃幆澧冨彉閲忥紝**涓嶈鎶婄湡瀹?Key 鍐欒繘閰嶇疆鏂囦欢**銆?- `modelID` 蹇呴』鏄畼鏂规ā鍨?ID锛坄Xing4.1-Preview` 绛夛級锛屼笉鍙嚜瀹氫箟銆?- **`limit` 瀛楁蹇呴』澹版槑**锛屽惁鍒?OpenCode 鎸夐粯璁?200K/32K 澶勭悊锛岄暱瀵硅瘽浼氳杩囨棭鍘嬬缉锛?
  | 妯″瀷 | 涓婁笅鏂?| 杈撳嚭 |
  |---|---|---|
  | Xing4.1-Preview | 1,048,576 | 131,072 |
  | Xing4.0-29B-A4B | 262,144 | 65,536 |
  | TeleChat3-438B-A24B | 262,144 | 65,536 |

- **`compatibility.supportsPromptCacheKey: false`**锛坧rovider 绾э級锛歍eleAI 鎺ュ彛涓嶆敮鎸?`prompt_cache_key` 璇锋眰澶达紝閬垮厤琚嫆銆?- **`compatibility.reasoningField: "reasoning_content"`**锛圶ing4.1-Preview 妯″瀷绾э級锛歄penCode 閫氳繃姝ゅ瓧娈垫纭鍙栧拰鍥炰紶鎬濊€冨唴瀹癸紝澶氳疆瀵硅瘽鏃舵€濊€冧笉涓㈠け銆?
### 榛樿妯″瀷

鍦?`opencode.jsonc` 椤跺眰璁剧疆锛?
```jsonc
"model": "xinghe4.1-preview-a/Xing4.1-Preview"
```

### 澶?Key 棰濆害鍒囨崲

鍚屼竴妯″瀷閰?A/B/C 涓変釜 provider锛堜笉鍚岃处鍙烽搴︼級锛屼竴涓敤灏藉悗鍦?`/models` 閲屽垏鍒?`-b` / `-c`銆?
### 鍙樹綋锛氬叧闂繁搴︽€濊€?
Xing4.1-Preview 榛樿寮€鍚繁搴︽€濊€冿紝鍙€氳繃 `#no-thinking` 鍙樹綋鍏抽棴浠ュ噺灏?token 娑堣€楋細

```jsonc
// 鍦ㄦā鍨嬮厤缃噷娣诲姞
"variants": [
  {
    "id": "no-thinking",
    "body": {
      "chat_template_kwargs": { "enable_thinking": false }
    }
  }
]
```

浣跨敤鏃堕€?`xinghe4.1-preview-a/Xing4.1-Preview#no-thinking`銆?
## 楠岃瘉

```bash
# 鐩存帴娴?API锛堟妸 <KEY> 鎹㈡垚浠讳竴 Key锛?curl -s -X POST "https://api-maas.teleai.com.cn/v1/chat/completions" \
  -H "Authorization: Bearer <KEY>" -H "Content-Type: application/json" \
  -d '{"model":"Xing4.1-Preview","messages":[{"role":"user","content":"hi"}],"max_completion_tokens":16}'
# HTTP 200 鍗抽€?
# OpenCode 璇嗗埆
opencode models | grep xinghe
```

## 甯歌闂

| 鐜拌薄 | 鍘熷洜 / 澶勭悊 |
|---|---|
| 妗岄潰鐗堟ā鍨?Key 瑙ｆ瀽涓虹┖ | 妗岄潰鏈嶅姟涓嶈 `~/.bashrc`锛涢渶娉ㄩ攢閲嶇櫥鍔犺浇 `environment.d`锛屾垨鏀圭敤 `/connect` 鎵嬪姩杈撳叆 |
| `gio mount` 鎶?鏃犳晥鐨勫弬鏁? | 妫€鏌?NAS 鏄惁鍦ㄧ嚎銆佸叡浜悕鏄惁姝ｇ‘锛涗篃鍙敤鏂囦欢绠＄悊鍣ㄦ墜鍔ㄦ寕杞?|
| 妯″瀷鍒楄〃閲屾病鏈?TeleAI | 妫€鏌?`opencode.jsonc` 涓?providers 鍧楁槸鍚﹀悎骞舵垚鍔熴€丣SON 鏄惁鍚堟硶 |
| HTTP 401 | Key 鏃犳晥鎴栨湭璁㈤槄瀵瑰簲妯″瀷锛屽埌鎺у埗鍙版鏌?|
| 杈撳嚭琚埅鏂?| `max_completion_tokens`/`max_tokens` 澶皬锛屾枃妗ｅ缓璁緭鍑?鈮?64K锛圶ing4.1-Preview 鈮?128K锛?|
| 鎬濊€冨唴瀹逛笉鏄剧ず | 妫€鏌?Xing4.1-Preview 妯″瀷鏄惁澹版槑浜?`compatibility.reasoningField: "reasoning_content"` |
| 闀垮璇濊繃鏃╁帇缂?| 妫€鏌ユā鍨嬫槸鍚﹀０鏄庝簡姝ｇ‘鐨?`limit.context` 鍊?|

## 瀹夊叏璇存槑

- 鏈粨搴?*涓嶅惈浠讳綍鐪熷疄 API Key**锛屾ā鏉块噷鍏ㄩ儴鏄崰浣嶇銆?- `/connect` 鏂瑰紡锛欿ey 瀛樺湪 OpenCode 鐨?SQLite 鏁版嵁搴擄紙`~/.local/share/opencode/opencode.db`锛夛紝涓嶈惤 shell 鏂囦欢銆?- 鐜鍙橀噺鏂瑰紡锛欿ey 鍙瓨鍦ㄤ簬 NAS Key 鏂囦欢銆乣~/.config/environment.d/teleai.conf`銆乣~/.bashrc`锛屽睘鏁忔劅鏂囦欢锛屼笉瑕佹彁浜ゅ埌鍏紑浠撳簱銆?- Key 鍦ㄨ亰澶?鏃ュ織涓槑鏂囧嚭鐜拌繃鐨勮瘽锛屽缓璁埌鎺у埗鍙拌疆鎹㈠悗閲嶆柊閰嶇疆銆?