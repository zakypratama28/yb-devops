#!/usr/bin/env bash
set -u
LOG=${LOG:-/var/log/ybdemo-health.log}
for spec in dev:18081 stg:18082; do
  name=${spec%%:*}; port=${spec##*:}
  if curl -fsS -m 3 -o /dev/null "http://127.0.0.1:$port/health"; then st=OK; else st=FAIL; fi
  echo "$(date -Is) $name port=$port $st" >> "$LOG"
done
