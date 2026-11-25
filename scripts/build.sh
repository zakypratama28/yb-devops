#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

VER=${1:-$(git describe --tags --always --dirty)}
docker build \
--build-arg APP_VERSION=$VER \
--build-arg GIT_SHA=$(git rev-parse --short HEAD) \
-t ybdemo:$VER app/ >&2
echo $VER
