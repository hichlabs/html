#!/bin/bash
set -e

MYSQL_DATA="/home/runner/mysql_data"
MYSQL_SOCK="/home/runner/mysql.sock"

# Initialize MySQL data directory if needed
if [ ! -d "$MYSQL_DATA/mysql" ]; then
  echo "[setup] Initializing MySQL data directory..."
  mysqld --initialize-insecure --datadir="$MYSQL_DATA" --user=runner 2>&1
fi

# Start MySQL in background
echo "[setup] Starting MySQL..."
mysqld \
  --datadir="$MYSQL_DATA" \
  --socket="$MYSQL_SOCK" \
  --pid-file="/home/runner/mysql.pid" \
  --port=3306 \
  --skip-mysqlx \
  --log-error="$MYSQL_DATA/error.log" \
  --bind-address=127.0.0.1 &

MYSQLD_PID=$!

# Wait for MySQL to be ready
echo "[setup] Waiting for MySQL to be ready..."
for i in $(seq 1 30); do
  if mysql --socket="$MYSQL_SOCK" -u root --connect-timeout=2 -e "SELECT 1;" 2>/dev/null; then
    echo "[setup] MySQL is ready."
    break
  fi
  sleep 1
done

# Create database and user
echo "[setup] Setting up database..."
mysql --socket="$MYSQL_SOCK" -u root 2>/dev/null <<'SQL'
CREATE DATABASE IF NOT EXISTS pnetlab_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'pnetlab'@'localhost' IDENTIFIED BY 'pnetlab';
GRANT ALL PRIVILEGES ON pnetlab_db.* TO 'pnetlab'@'localhost';
FLUSH PRIVILEGES;
SQL
echo "[setup] Database ready."

# Start PHP built-in server
echo "[setup] Starting PHP server on 0.0.0.0:5000..."
cd /home/runner/workspace
exec php -S 0.0.0.0:5000 router.php
