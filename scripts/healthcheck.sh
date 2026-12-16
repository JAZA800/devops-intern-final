#!/bin/sh
# shellcheck disable=SC3040
set -euo pipefail

url="${1:-http://localhost:8080}"
status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$url") || status="000"

if [ "$status" = "200" ]; then
    echo "OK: $url returned HTTP 200"
else
    echo "FAIL: $url returned HTTP $status (expected 200)" >&2
    exit 1
fi
