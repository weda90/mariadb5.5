#!/bin/sh
set -e

if [ ! -d "/var/lib/mysql/mysql" ]; then
  echo "Initializing MariaDB..."

  mysql_install_db --user=mysql --datadir=/var/lib/mysql

  mysqld --user=mysql --bootstrap <<EOF
-- SECURITY
DELETE FROM mysql.user WHERE User='';
FLUSH PRIVILEGES;

-- ROOT
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;

-- DATABASE
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;

-- APP USER
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO '${MYSQL_USER}'@'%' WITH GRANT OPTION;

FLUSH PRIVILEGES;
EOF

  echo "MariaDB initialized."
fi

exec "$@"