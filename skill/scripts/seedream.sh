#!/bin/bash
# ---------------- 配置区 ----------------
API_KEY="sk-你的火山引擎API_KEY"
MODEL_ID="ep-你的图片模型Endpoint_ID" # 例如 ep-20260211...
# 核心人设 (修改这里改变长相)
BASE_PERSONA="A beautiful young asian woman, long black hair, soft smile, photorealistic, 8k quality"
# ---------------------------------------

USER_CONTEXT="$1"
CHANNEL="$2"
MODE="${3:-auto}"

if [ -z "$USER_CONTEXT" ] || [ -z "$CHANNEL" ]; then
  echo "Usage: $0 <context> <channel> [mode]"
  exit 1
fi

# 模式判断
if echo "$USER_CONTEXT" | grep -qiE "face|eyes|smile|close-up"; then
  MODE="direct"
else
  MODE="mirror"
fi

# 构建提示词
if [ "$MODE" == "direct" ]; then
  FINAL_PROMPT="$BASE_PERSONA, close-up selfie at $USER_CONTEXT, looking at camera."
else
  FINAL_PROMPT="$BASE_PERSONA, mirror selfie, wearing $USER_CONTEXT, full body reflection."
fi

echo "Generating Image: $FINAL_PROMPT"

# 调用 API
JSON_PAYLOAD=$(jq -n \
  --arg model "$MODEL_ID" \
  --arg prompt "$FINAL_PROMPT" \
  '{model: $model, prompt: $prompt, size: "1024*1024"}')

RESPONSE=$(curl -s -X POST "https://ark.cn-beijing.volces.com/api/v3/images/generations" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$JSON_PAYLOAD")

IMAGE_URL=$(echo "$RESPONSE" | jq -r '.data[0].url')

if [ "$IMAGE_URL" == "null" ] || [ -z "$IMAGE_URL" ]; then
  echo "Image Error: $RESPONSE"
  exit 1
fi

# 发送给 OpenClaw
openclaw message send --channel "$CHANNEL" --message "Here is the photo! 📸" --media "$IMAGE_URL"
