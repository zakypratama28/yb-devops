#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

URL=${1:?url}; ENVN=${2:?env}; VER=${3:-}
C="curl -fsS --retry 10 --retry-all-all-errors --retry-delay 1"

$C "$URL/health" | grep -q "OK"
$C "$URL/environment" | grep -q "$ENVN"
if [ -n "$VER" ]; then
  $C "$URL/version" | grep -q "$VER"
fi
echo "smoke OK: $URL"
