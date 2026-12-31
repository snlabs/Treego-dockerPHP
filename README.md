# Treego PHP-FPM 8.5

Image [sbzteam/php](https://hub.docker.com/r/sbzteam/php) basée sur PHP 8.5.14
FPM et Alpine 3.24. Le répertoire de travail est `/var/www`. Montez votre
application dans ce répertoire ou copiez-la dans une image dérivée.

## Production

```sh
docker build --pull -t sbzteam/php:8.5-alpine .
docker run --rm sbzteam/php:8.5-alpine php -m
docker run --rm sbzteam/php:8.5-alpine php-fpm -t
```

PHP-FPM écoute en FastCGI sur le port 9000. Configurez le serveur web sur
le même réseau Docker avec le même chemin vers les scripts PHP.
Le processus tourne sous `www-data`. Donnez-lui accès en écriture aux
répertoires de cache et de logs de votre application.

La cible par défaut utilise `php.ini-production` et réserve 128 Mio à
OPcache. PHP vérifie les modifications des scripts selon les réglages
par défaut d’OPcache. Redémarrez les conteneurs en cas de déploiement
par remplacement de liens symboliques pour renouveler le cache des chemins.

Les deux variantes incluent FFmpeg, les données ICU complètes, les fuseaux
horaires et les extensions suivantes en complément des modules standard.

- Bases de données et cache — mysqli, PDO MySQL, PDO PostgreSQL, pgsql, PDO SQLite, Redis
- Images et fichiers — GD, EXIF, bz2, zip
- Langues et échanges — gettext, iconv, intl, IMAP, LDAP, SOAP, XSL
- Calcul et système — BCMath, calendar, GMP, OPcache, pcntl, sockets

## Développement

```sh
docker build --target dev -t sbzteam/php:8.5-alpine-dev .
docker run --rm -v "$PWD:/var/www" sbzteam/php:8.5-alpine-dev composer install
```

Cette variante utilise `php.ini-development` et ajoute Bash, Git, unzip,
Composer 2, Symfony CLI, local-php-security-checker et Xdebug.
Pour déboguer avec Docker Desktop, écoutez sur le port 9003 dans l’IDE
et envoyez le paramètre ou cookie `XDEBUG_TRIGGER=1`. Sous Docker Engine
Linux, ajoutez `--add-host=host.docker.internal:host-gateway` à `docker run`.

## Publication sur Docker Hub

```sh
docker login
docker push sbzteam/php:8.5-alpine
docker push sbzteam/php:8.5-alpine-dev
```
