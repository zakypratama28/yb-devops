#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
E=${1:?env: dev|stg}; PREV=${2:-$(cat .state/$E.previous 2>/dev/null || true)}
[ -n "$PREV" ] || { echo "[rollback] tidak ada versi sebelumnya untuk $E"; exit 1; }
[ -f ".state/$E.lastgood.env" ] || { echo "[rollback] .state/$E.lastgood.env tidak ada"; exit 1; }
echo "[rollback] $E -> $PREV"
ENV_FILE=".state/$E.lastgood.env" ./scripts/deploy.sh "$E" "$PREV"
