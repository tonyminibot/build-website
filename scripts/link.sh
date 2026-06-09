#!/usr/bin/env bash
# Link to a user's Make A Website account via the device-authorization flow, then print
# the access token. The user must approve the shown code in the Make A Website iOS app.
#
# Usage:  ./link.sh "My Agent Name"
# Needs:  curl, python3
set -euo pipefail

API="https://api.makeawebsite.app/api/v1"
AGENT_NAME="${1:-Agent}"

start=$(curl -s -X POST "$API/agents/link/start" \
  -H 'content-type: application/json' -d "{\"agent_name\":$(python3 -c "import json,sys;print(json.dumps(sys.argv[1]))" "$AGENT_NAME")}")
user_code=$(printf '%s' "$start" | python3 -c "import sys,json;print(json.load(sys.stdin)['user_code'])")
device_code=$(printf '%s' "$start" | python3 -c "import sys,json;print(json.load(sys.stdin)['device_code'])")
verify=$(printf '%s' "$start" | python3 -c "import sys,json;print(json.load(sys.stdin)['verification_url'])")

echo "Ask the user to approve this link in the Make A Website app:" >&2
echo "  Settings → Linked agents → enter code:  $user_code" >&2
echo "  (or open $verify )" >&2
echo "Waiting for approval…" >&2

# Poll until approved (default ~10 min window, 5s interval).
for _ in $(seq 1 120); do
  resp=$(curl -s -X POST "$API/agents/link/poll" -H 'content-type: application/json' -d "{\"device_code\":\"$device_code\"}")
  token=$(printf '%s' "$resp" | python3 -c "import sys,json;print(json.load(sys.stdin).get('access_token',''))" 2>/dev/null || true)
  if [ -n "$token" ]; then echo "$token"; exit 0; fi
  err=$(printf '%s' "$resp" | python3 -c "import sys,json;print(json.load(sys.stdin).get('error',''))" 2>/dev/null || true)
  case "$err" in
    authorization_pending) sleep 5 ;;
    *) echo "link failed: $err" >&2; exit 1 ;;
  esac
done
echo "timed out waiting for approval" >&2; exit 1
