#!/bin/bash
set -e

# Inisialisasi database jika kosong
if [ ! -d "/var/lib/mysql/mysql" ]; then
    ${MARIADB_PREFIX}/scripts/mysql_install_db \
        --user=mysql \
        --basedir=${MARIADB_PREFIX} \
        --datadir=/var/lib/mysql

    mysqld_safe --datadir=/var/lib/mysql --skip-networking &
    pid="$!"

    # Tunggu server siap
    for i in {30..0}; do
        if mysqladmin ping &>/dev/null; then
            break
        fi
        sleep 1
    done

    if [ "${MYSQL_ALLOW_EMPTY_PASSWORD}" = "yes" ]; then
        echo "==> Root user tanpa password"
        mysql -uroot <<-EOSQL
            ALTER USER 'root'@'localhost' IDENTIFIED BY '';
            GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
            FLUSH PRIVILEGES;
EOSQL
    else
        echo "==> Set root password"
        mysql -uroot <<-EOSQL
            ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
            GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;
            FLUSH PRIVILEGES;
EOSQL
    fi

    # Buat database & user tambahan jika ada
    if [ -n "${MYSQL_DATABASE}" ]; then
        mysql -uroot ${MYSQL_ROOT_PASSWORD:+-p$MYSQL_ROOT_PASSWORD} <<-EOSQL
            CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
EOSQL
    fi

    if [ -n "${MYSQL_USER}" ] && [ -n "${MYSQL_PASSWORD}" ]; then
        mysql -uroot ${MYSQL_ROOT_PASSWORD:+-p$MYSQL_ROOT_PASSWORD} <<-EOSQL
            CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
            GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
            FLUSH PRIVILEGES;
EOSQL
    fi

    kill -s TERM "$pid"
    wait "$pid"
fi

exec "$@"
