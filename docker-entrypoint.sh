#!/bin/sh
set -e

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql

    mysqld --user=mysql --bootstrap <<EOF
FLUSH PRIVILEGES;

-- ROOT
$( [ "$MYSQL_ROOT_NO_PASSWORD" = "yes" ] && echo "
ALTER USER 'root'@'localhost' IDENTIFIED BY '';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
" )

$( [ -n "$MYSQL_ROOT_PASSWORD" ] && [ "$MYSQL_ROOT_NO_PASSWORD" != "yes" ] && echo "
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
" )

-- DATABASE
$( [ -n "$MYSQL_DATABASE" ] && echo "
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
" )

-- USER
$( [ -n "$MYSQL_USER" ] && [ -n "$MYSQL_PASSWORD" ] && echo "
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
" )

-- GRANT
$( [ -n "$MYSQL_USER" ] && [ -n "$MYSQL_PASSWORD" ] && [ -n "$MYSQL_DATABASE" ] && echo "
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
" )

FLUSH PRIVILEGES;
EOF

    echo "MariaDB initialization complete."
fi

exec "$@"
