#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

VER=$(./scripts/build.sh)
./scripts/test.sh $VER
./scripts/deploy.sh dev $VER
./scripts/promote.sh dev stg
echo "[pipeline] OK $VER di dev dan stg"
