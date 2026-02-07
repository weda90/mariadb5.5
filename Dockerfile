FROM alpine:3.19

LABEL maintainer="you"
LABEL mariadb.version="10.11"
LABEL alpine.version="3.19"

# Install MariaDB
RUN apk add --no-cache \
    mariadb \
    mariadb-client \
    tzdata \
    bash \
 && mkdir -p /run/mysqld /var/lib/mysql \
 && chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Environment variables
ENV MYSQL_ROOT_PASSWORD=""
ENV MYSQL_ROOT_NO_PASSWORD=""
ENV MYSQL_DATABASE=""
ENV MYSQL_USER=""
ENV MYSQL_PASSWORD=""

# MariaDB legacy-friendly config
COPY my.cnf /etc/my.cnf.d/zzz-network.cnf

# Init script
COPY docker-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

VOLUME ["/var/lib/mysql"]

EXPOSE 3306

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["mysqld"]