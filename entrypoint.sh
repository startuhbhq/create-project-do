#!/bin/bash

set -e

# Redis connection details from DigitalOcean
REDIS_HOST=""
REDIS_PORT=""
REDIS_PASSWORD="" # 🔐 Replace this securely
DEPLOYMENT_ID="${DEPLOYMENT_ID:-default-deployment}"
REDIS_STREAM_KEY="${REDIS_STREAM_KEY:-deployment:${DEPLOYMENT_ID}}"

export REDISCLI_AUTH="$REDIS_PASSWORD"

log_to_redis() {
  local payload="$1"
  redis-cli -h "$REDIS_HOST" --tls -p "$REDIS_PORT" XADD "$REDIS_STREAM_KEY" "*" deployment_id "$DEPLOYMENT_ID" message "$payload" >/dev/null
}

stream_and_log() {
  while IFS= read -r line; do
    echo "$line"
    log_to_redis "$line"
  done
}

echo "📡 Sending logs to Redis stream $REDIS_STREAM_KEY for deployment ID $DEPLOYMENT_ID"
log_to_redis "🚀 Starting entrypoint for $DEPLOYMENT_ID"

# Call the original entrypoint and stream its logs
./original-entrypoint.sh 2>&1 | stream_and_log

log_to_redis "✅ Deployment $DEPLOYMENT_ID completed."

ZIP_PATH="/mnt/volume/final_bundle.zip"

echo "📦 Zipping output directory..."
cd /mnt/volume
zip -r "$ZIP_PATH" ./*

echo "☁️ Uploading zip to Supabase Storage..."
curl -X POST "https://$SUPABASE_PROJECT_ID.supabase.co/storage/v1/object/$SUPABASE_BUCKET/$DEPLOYMENT_ID.zip" \
  -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
  -H "Content-Type: application/zip" \
  -H "x-upsert: true" \
  --data-binary @"$ZIP_PATH"
