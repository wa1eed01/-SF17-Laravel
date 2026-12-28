FROM php:8.4-apache
WORKDIR /var/www/html
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
 && docker-php-ext-install pdo_mysql \
 && a2enmod rewrite \
 && rm -rf /var/lib/apt/lists/*
COPY SF17-Laravel-v6.zip /tmp/forum.zip
RUN unzip -q /tmp/forum.zip -d /var/www/html && rm /tmp/forum.zip \
 && test -f artisan && test -f vendor/autoload.php && test -f public/index.php && test ! -e .env \
 && mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
 && chown -R www-data:www-data storage bootstrap/cache \
 && sed -i 's@DocumentRoot /var/www/html@DocumentRoot /var/www/html/public@' /etc/apache2/sites-available/000-default.conf \
 && printf '<Directory /var/www/html/public>\nAllowOverride All\nOptions -Indexes +FollowSymLinks\nRequire all granted\n</Directory>\n' > /etc/apache2/conf-enabled/forum.conf \
 && printf 'upload_max_filesize=50M\npost_max_size=64M\nmemory_limit=256M\ndisplay_errors=Off\n' > /usr/local/etc/php/conf.d/forum.ini
ENV APP_ENV=production APP_DEBUG=false SF_LOCAL_LOGIN=false DB_CONNECTION=mysql LOG_CHANNEL=stderr SESSION_SECURE_COOKIE=true
EXPOSE 8080
CMD ["sh","-ec","port=${PORT:-8080}; sed -i \"s/^Listen 80$/Listen $port/\" /etc/apache2/ports.conf; sed -i \"s/*:80>/*:$port>/\" /etc/apache2/sites-available/000-default.conf; exec apache2-foreground"]
