#!/bin/bash
# ---------------- 配置区 ----------------
API_KEY="sk-你的火山引擎API_KEY"
MODEL_ID="ep-你的视频模型Endpoint_ID" # 必须是视频模型的 Endpoint
# 视频人设 (保持与图片一致；可修改)
BASE_PERSONA="A beautiful young asian woman, long black hair"
# ---------------------------------------

USER_CONTEXT="$1"
CHANNEL="$2"

if [ -z "$USER_CONTEXT" ] || [ -z "$CHANNEL" ]; then
  echo "Usage: $0 <context> <channel>"
  exit 1
fi

FINAL_PROMPT="$BASE_PERSONA, $USER_CONTEXT, high quality video, 4k, cinematic lighting"
echo "Generating Video Task: $FINAL_PROMPT"

# 1. 提交视频生成任务
TASK_PAYLOAD=$(jq -n \
  --arg model "$MODEL_ID" \
  --arg prompt "$FINAL_PROMPT" \
  '{model: $model, prompt: $prompt}')

TASK_RESPONSE=$(curl -s -X POST "https://ark.cn-beijing.volces.com/api/v3/video/generations" \
  -H "Authorization: Bearer $API_KEY" \
  -H "Content-Type: application/json" \
  -d "$TASK_PAYLOAD")

TASK_ID=$(echo "$TASK_RESPONSE" | jq -r '.id')

if [ "$TASK_ID" == "null" ] || [ -z "$TASK_ID" ]; then
  echo "Video Task Error: $TASK_RESPONSE"
  exit 1
fi

echo "Task ID: $TASK_ID - Waiting for video..."

# 2. 轮询等待任务完成 (最多等待 5 分钟)
for i in {1..60}; do
  sleep 5
  
  CHECK_RESPONSE=$(curl -s -X GET "https://ark.cn-beijing.volces.com/api/v3/tasks/$TASK_ID" \
    -H "Authorization: Bearer $API_KEY")
    
  STATUS=$(echo "$CHECK_RESPONSE" | jq -r '.status')
  
  if [ "$STATUS" == "SUCCEEDED" ]; then
    VIDEO_URL=$(echo "$CHECK_RESPONSE" | jq -r '.result.video_url // .result.url // .data.video.url') 
    # 注: 不同模型返回字段可能不同，上面尝试兼容
    
    if [ "$VIDEO_URL" != "null" ]; then
      echo "Video Success!"
      openclaw message send --channel "$CHANNEL" --message "Watch this! 🎥" --media "$VIDEO_URL"
      exit 0
    fi
  elif [ "$STATUS" == "FAILED" ]; then
    echo "Video Generation Failed."
    exit 1
  else
    echo "Status: $STATUS... waiting..."
  fi
done

echo "Timeout waiting for video."
exit 1