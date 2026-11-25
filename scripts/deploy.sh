#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ENVN=${1:?dev|stg|beta|live}; TAG=${2:?tag}
ENV_FILE=${ENV_FILE:-env/$ENVN.env}; S=.state; mkdir -p $S
set -a; . "$ENV_FILE"; set +a
export IMAGE_TAG=$TAG
CUR=$(cat $S/$ENVN.current 2>/dev/null || true)

if [ "${DRY_RUN:-0}" = 1 ]; then
  docker compose --env-file "$ENV_FILE" config -q
  echo "[dry-run] $ENVN $TAG config valid"
  exit 0
fi

echo "[deploy] $ENVN: ${CUR:-none} -> $TAG"
docker compose --env-file "$ENV_FILE" up -d --remove-orphans

st=none
for i in $(seq 1 15); do
  st=$(docker inspect -f '{{.State.Health.Status}}' "$COMPOSE_PROJECT_NAME" 2>/dev/null || echo none)
  [ "$st" = healthy ] && break
  sleep 2
done

if [ "$st" = healthy ] && ./scripts/smoke.sh "http://127.0.0.1:$HOST_PORT" "$APP_ENV" "$TAG"; then
  if [ -n "$CUR" ] && [ "$CUR" != "$TAG" ]; then echo "$CUR" > $S/$ENVN.previous; fi
  echo "$TAG" > $S/$ENVN.current
  [ "$ENV_FILE" -ef "$S/$ENVN.lastgood.env" ] || cp "$ENV_FILE" "$S/$ENVN.lastgood.env"
  echo "[deploy] OK $ENVN=$TAG"
else
  echo "[deploy] GAGAL (health=$st). Log terakhir:"
  docker logs --tail 15 "$COMPOSE_PROJECT_NAME" 2>&1 || true
  if [ -n "$CUR" ] && [ "${NO_ROLLBACK:-0}" != 1 ]; then
    echo "[rollback] otomatis ke $CUR (image + config terakhir yang baik)"
    IMAGE_TAG=$CUR docker compose --env-file "$S/$ENVN.lastgood.env" up -d
  fi
  exit 1
fi
