#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

FROM=${1:?asal: dev|stg}; TO=${2:?tujuan: stg|beta|live}

[ -f ".state/$FROM.current" ] || { echo "[promote] $FROM belum punya versi terdeploy"; exit 1; }
TAG=$(cat ".state/$FROM.current")

docker image inspect "ybdemo:$TAG" >/dev/null 2>&1 || { echo "[promote] image kyapp:$TAG tidak ada"; exit 1; }

if [ "$TO" = beta ] || [ "$TO" = live ]; then
  if [ ! -f "approvals/$TO-$TAG.approved" ]; then
    echo "[BLOCKED] $TO butuh approval manual. Jalankan: ./scripts/approve.sh $TO $TAG"
    exit 2
  fi
  export DRY_RUN=${DRY_RUN:-1}   # Beta/Live hanya simulasi
fi

ID=$(docker image inspect -f '{{.Id}}' "ybdemo:$TAG" | cut -c8-19)
echo "[promote] $TAG: $FROM -> $TO (image id: $ID)"
./scripts/deploy.sh "$TO" "$TAG"
