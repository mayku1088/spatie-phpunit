FROM php:8.0-cli AS vendor

RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    && docker-php-ext-install exif pcntl sockets zip

COPY --from=composer:2.1 /usr/bin/composer /usr/bin/composer

WORKDIR /app

COPY backend ./

RUN composer install --optimize-autoloader




FROM php:8.0-fpm

WORKDIR /var/www/html

COPY ./backend .

COPY --from=vendor /app/vendor ./vendor

RUN chown -R www-data:www-data storage bootstrap/cache

RUN apt-get update && apt-get install -y libpq-dev \
    && docker-php-ext-install pdo pdo_mysql

CMD ["php-fpm"]