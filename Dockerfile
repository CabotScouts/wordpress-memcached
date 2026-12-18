FROM php:8.6-cli AS memcache

RUN set -eux; \
    export DEBIAN_FRONTEND=noninteractive; \
    apt-get update; \
    apt-get install -y --no-install-recommends git zlib1g-dev; \
    git clone --branch 8.6 https://github.com/websupport-sk/pecl-memcache.git /root/pecl-memcache/; \
    cd /root/pecl-memcache; \
    phpize; \
    ./configure; \
    make install;

FROM wordpress:php8.6

RUN apt-get update; \
    docker-php-source delete; \
    rm -r /var/cache/*

COPY --from=memcache --chown=root:root \
/usr/local/lib/php/extensions/no-debug-zts-20261112/memcache.so \
/usr/local/lib/php/extensions/no-debug-zts-20261112/memcache.so

COPY php.ini $PHP_INI_DIR/conf.d/increase_uploads.ini

LABEL org.opencontainers.image.source=https://github.com/CabotScouts/wordpress-memcached
