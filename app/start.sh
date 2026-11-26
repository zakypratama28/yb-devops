#!/bin/sh
if [ -z "$APP_ENV" ]; then
  echo "FATAL: APP_ENV kosong"
  exit 1
fi
exec php -S 0.0.0.0:8080 -t /app /app/index.php
