#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

VER=${1:?versi}
CID=$(docker run -d --rm -e APP_ENV=test -p 127.0.0.1:18099:8080 ybdemo:$VER)
trap 'docker stop $CID >/dev/null' EXIT
./scripts/smoke.sh http://127.0.0.1:18099 test $VER
