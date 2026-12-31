FROM php:8.4-fpm-alpine

ENV COMPOSER_CACHE_DIR=/tmp/composer/cache

# Installer les dépendances système
RUN apk update && apk add --no-cache \
  bash \
  curl \
  git \
  wget \
  unzip \
  freetype-dev \
  libjpeg-turbo-dev \
  libpng-dev \
  libwebp-dev \
  libzip-dev \
  icu-dev \
  libxml2-dev \
  libxslt-dev \
  bzip2-dev \
  imap-dev \
  openssl-dev \
  openldap-dev \
  gmp-dev \
  postgresql-dev \
  ffmpeg \
  tzdata

# Installer les extensions PHP
ADD https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions /usr/local/bin/
RUN chmod +x /usr/local/bin/install-php-extensions && \
  install-php-extensions --cleanup \
  bcmath \
  bz2 \
  calendar \
  exif \
  gd \
  gettext \
  gmp \
  iconv \
  imap \
  intl \
  ldap \
  mysqli \
  opcache \
  pcntl \
  pdo_mysql \
  pdo_pgsql \
  pdo_sqlite \
  pgsql \
  redis \
  soap \
  sockets \
  xsl \
  zip \
  @composer

# Installer Symfony CLI directement depuis GitHub
RUN ARCH=$(uname -m) && \
  case "$ARCH" in \
  x86_64) ARCH="amd64" ;; \
  aarch64) ARCH="arm64" ;; \
  armv7l) ARCH="arm" ;; \
  *) echo "Architecture non supportée: $ARCH" && exit 1 ;; \
  esac && \
  wget -q "https://github.com/symfony-cli/symfony-cli/releases/latest/download/symfony-cli_linux_${ARCH}.tar.gz" -O symfony-cli.tar.gz && \
  tar -xzf symfony-cli.tar.gz -C /usr/local/bin/ && \
  rm symfony-cli.tar.gz && \
  chmod +x /usr/local/bin/symfony

# Alternative avec curl
# RUN curl -sS https://get.symfony.com/cli/installer | bash && mv /root/.symfony5/bin/symfony /usr/local/bin/symfony

# Installer le security checker
RUN ARCH=$(uname -m) && \
  case "$ARCH" in \
  x86_64) ARCH="amd64" ;; \
  aarch64) ARCH="arm64" ;; \
  esac && \
  wget -q "https://github.com/fabpot/local-php-security-checker/releases/latest/download/local-php-security-checker_linux_${ARCH}" \
  -O /usr/local/bin/local-php-security-checker && \
  chmod +x /usr/local/bin/local-php-security-checker

# Nettoyer le cache
RUN rm -rf /var/cache/apk/* /tmp/* \
  && mkdir -p /tmp/composer/cache \
  && chmod -R 777 /tmp/composer

RUN composer self-update

WORKDIR /var/www

# Vérifier l'installation
RUN symfony version && \
  composer --version && \
  php --version