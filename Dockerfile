# syntax=docker/dockerfile:1
FROM mlocati/php-extension-installer:2@sha256:584fcc217b94a10187367552f6571cd8680ee4bf22bd752f1087a7d55e35e7de AS installer

FROM php:8.5.14-fpm-alpine3.24 AS base
WORKDIR /var/www

# iconv, PDO SQLite et OPcache sont inclus dans l'image PHP officielle.
RUN --mount=type=bind,from=installer,source=/usr/bin/install-php-extensions,target=/usr/local/bin/install-php-extensions \
    install-php-extensions \
        bcmath bz2 calendar exif gd gettext gmp imap intl ldap mysqli \
        pcntl pdo_mysql pdo_pgsql pgsql redis soap sockets xsl zip

RUN apk add --no-cache ffmpeg tzdata icu-data-full
COPY php.ini $PHP_INI_DIR/conf.d/zz-treego.ini

FROM base AS checker
ARG TARGETARCH
RUN case "$TARGETARCH" in \
        amd64) checksum=db03c8c1806924081093fb6e3f752597a6d2ed6aea4621365e87e69d4814fd6c ;; \
        arm64) checksum=7790216090dcf1c4dbe74925d13a9246321213cafc1efb1afa9747766ab33a83 ;; \
        *) exit 1 ;; \
    esac \
    && curl -fsSL "https://github.com/fabpot/local-php-security-checker/releases/download/v2.1.3/local-php-security-checker_linux_${TARGETARCH}" -o checker \
    && echo "$checksum  checker" | sha256sum -c -

FROM base AS dev
RUN --mount=type=bind,from=installer,source=/usr/bin/install-php-extensions,target=/usr/local/bin/install-php-extensions \
    install-php-extensions xdebug
RUN apk add --no-cache bash git unzip \
    && cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"
COPY --from=composer/composer:2-bin /composer /usr/local/bin/composer
COPY --from=ghcr.io/symfony-cli/symfony-cli:5.23.0 /usr/local/bin/symfony /usr/local/bin/symfony
COPY --from=checker --chmod=755 /var/www/checker /usr/local/bin/local-php-security-checker
COPY xdebug.ini $PHP_INI_DIR/conf.d/zzz-xdebug.ini
RUN composer --version && symfony version && local-php-security-checker --help && php --ri xdebug

FROM base AS prod
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
USER www-data
RUN php-fpm -t
