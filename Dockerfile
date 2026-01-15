FROM arm64v8/debian:10

ENV MARIADB_VERSION=5.5.68
ENV MARIADB_PREFIX=/usr/local/mysql
ENV DEBIAN_FRONTEND=noninteractive

# ==== FIX Debian 10 (buster) EOL repo ====
RUN echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until \
    && sed -i 's|deb.debian.org|archive.debian.org|g' /etc/apt/sources.list \
    && sed -i 's|security.debian.org|archive.debian.org|g' /etc/apt/sources.list \
    && sed -i '/buster-updates/d' /etc/apt/sources.list

# ==== Install build dependencies ====
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    bison \
    libncurses5-dev \
    libssl-dev \
    libaio-dev \
    libreadline-dev \
    libevent-dev \
    wget \
    perl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*


WORKDIR /usr/src

# ==== Download MariaDB 5.5 source ====
RUN wget https://archive.mariadb.org/mariadb-${MARIADB_VERSION}/source/mariadb-${MARIADB_VERSION}.tar.gz \
    && tar -xzf mariadb-${MARIADB_VERSION}.tar.gz

WORKDIR /usr/src/mariadb-${MARIADB_VERSION}

# ==== Configure & build ====
RUN cmake . \
    -DCMAKE_INSTALL_PREFIX=${MARIADB_PREFIX} \
    -DWITH_INNOBASE_STORAGE_ENGINE=1 \
    -DWITH_ARCHIVE_STORAGE_ENGINE=1 \
    -DWITH_BLACKHOLE_STORAGE_ENGINE=1 \
    -DWITHOUT_TOKUDB=1 \
    -DWITH_SSL=no \
    -DWITH_LIBEVENT=bundled \
    -DWITH_READLINE=1 \
    -DWITH_ATOMIC_OPS=OFF \
    -DWITH_JEMALLOC=OFF \
    -DDEFAULT_CHARSET=utf8 \
    -DDEFAULT_COLLATION=utf8_general_ci \
    -DENABLED_LOCAL_INFILE=1 \
    && make -j$(nproc) \
    && make install


# ==== Create mysql user & data dir ====
RUN groupadd mysql && useradd -r -g mysql mysql \
    && mkdir -p /var/lib/mysql \
    && chown -R mysql:mysql /var/lib/mysql

# ==== Init DB ====
RUN ${MARIADB_PREFIX}/scripts/mysql_install_db \
    --user=mysql \
    --basedir=${MARIADB_PREFIX} \
    --datadir=/var/lib/mysql

EXPOSE 3306

CMD ["/usr/local/mysql/bin/mysqld", \
    "--datadir=/var/lib/mysql", \
    "--user=mysql", \
    "--skip-name-resolve", \
    "--sql-mode="]
