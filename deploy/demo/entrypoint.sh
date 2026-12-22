#!/bin/sh
set -e
DATADIR=/app/mysql-data
mkdir -p "$DATADIR" /run/mysqld /app/data

if [ ! -d "$DATADIR/mysql" ]; then
  echo "[demo] init mariadb data dir"
  mariadb-install-db --user=root --datadir="$DATADIR" --skip-test-db >/dev/null 2>&1 \
    || mariadb-install-db --user=root --datadir="$DATADIR" >/dev/null 2>&1 \
    || true
fi

echo "[demo] starting mariadb"
mariadbd --user=root --datadir="$DATADIR" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 \
  --skip-grant-tables --skip-name-resolve --skip-log-bin \
  --innodb-buffer-pool-size=64M --performance-schema=OFF --max-connections=40 \
  --log-error=/tmp/mariadb.err &

for i in $(seq 1 60); do
  if mariadb --socket=/run/mysqld/mysqld.sock -e "SELECT 1" >/dev/null 2>&1; then
    echo "[demo] mariadb ready"
    break
  fi
  sleep 1
done

mariadb --socket=/run/mysqld/mysqld.sock -e "CREATE DATABASE IF NOT EXISTS yolo CHARACTER SET utf8mb4;" || true

export PLATFORM_DB_BACKEND=mysql
export PLATFORM_DB_HOST=127.0.0.1
export PLATFORM_DB_PORT=3306
export PLATFORM_DB_NAME=yolo
export PLATFORM_DB_USER=root
export PLATFORM_DB_PASSWORD=
export AUTH_MODE=session

echo "[demo] starting yolo-data on :${PORT:-8088}"
exec node src/server.js
