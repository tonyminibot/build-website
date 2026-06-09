#!/usr/bin/env bash
# Create a website from a description, then poll until it's live and print the preview URL.
#
# Usage:  MAW_TOKEN=maw_agt_live_… ./create.sh "A cozy cafe in Da Nang called Drift Coffee — menu + contact"
# Needs:  curl, python3
set -euo pipefail

API="https://api.makeawebsite.app/api/v1"
: "${MAW_TOKEN:?Set MAW_TOKEN to an access token (run link.sh first)}"
DESC="${1:?Pass a site description as the first argument}"

body=$(python3 -c "import json,sys;print(json.dumps({'description':sys.argv[1]}))" "$DESC")
created=$(curl -s -X POST "$API/sites" -H "authorization: Bearer $MAW_TOKEN" -H 'content-type: application/json' -d "$body")

# Surface a payment_required (402) clearly.
if printf '%s' "$created" | grep -q '"payment_required"'; then
  printf '%s' "$created" | python3 -c "import sys,json;d=json.load(sys.stdin);print('Upgrade needed:',d.get('message'),'->',d.get('upgrade_url'))"
  exit 2
fi

id=$(printf '%s' "$created" | python3 -c "import sys,json;print(json.load(sys.stdin).get('id',''))")
[ -n "$id" ] || { echo "create failed: $created" >&2; exit 1; }
echo "Site $id created — building…" >&2

for _ in $(seq 1 60); do
  st=$(curl -s "$API/sites/$id/status" -H "authorization: Bearer $MAW_TOKEN")
  phase=$(printf '%s' "$st" | python3 -c "import sys,json;print(json.load(sys.stdin).get('phase',''))")
  case "$phase" in
    ready) printf '%s' "$st" | python3 -c "import sys,json;d=json.load(sys.stdin);print('LIVE:',d['preview_url'])"; exit 0 ;;
    failed) echo "build failed" >&2; exit 1 ;;
    *) sleep 5 ;;
  esac
done
echo "still building — check status later for site $id" >&2
