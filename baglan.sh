#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo "  Yazilimci Dervis | Qwen4-35B + Claude Code (Colab)"
echo "=========================================================="

read -rp "Colab Tunnel URL (https://xxxx.trycloudflare.com): " URL
read -rp "Colab API Token: " TOKEN
URL="${URL%/}"

STATUS_JSON="$(curl -fsS -H "x-api-key: ${TOKEN}" "${URL}/api/status")"
MODEL="$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["model"])' "$STATUS_JSON")"
echo "[OK] Baglandi | Model: ${MODEL}"

SETTINGS_FILE="$(pwd)/.claude_qwen4_settings.json"
cat > "${SETTINGS_FILE}" <<EOF
{
  "env": {
    "ANTHROPIC_BASE_URL": "${URL}",
    "ANTHROPIC_AUTH_TOKEN": "${TOKEN}",
    "ANTHROPIC_API_KEY": "",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "${MODEL}",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "${MODEL}",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "${MODEL}",
    "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1"
  }
}
EOF

export ANTHROPIC_BASE_URL="${URL}"
export ANTHROPIC_AUTH_TOKEN="${TOKEN}"
export ANTHROPIC_API_KEY=""
export CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC="1"

claude --settings "${SETTINGS_FILE}" --model "${MODEL}"
