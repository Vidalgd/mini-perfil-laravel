# Usamos la imagen oficial de PHP 8.4 con Apache
FROM php:8.4-apache

# Instalamos dependencias del sistema y extensiones de PHP (incluyendo PostgreSQL)
RUN apt-get update && apt-get install -y \
    libpq-dev \
    libzip-dev \
    zip \
    unzip \
    && docker-php-ext-install pdo pdo_pgsql zip

# Solución al error AH00534: Apagamos módulos conflictivos de Apache
RUN a2dismod mpm_event mpm_worker || true
RUN a2enmod mpm_prefork

# Habilitamos el módulo rewrite de Apache (necesario para las rutas de Laravel)
RUN a2enmod rewrite

# Apuntamos el DocumentRoot de Apache a la carpeta /public de Laravel
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Instalamos Composer dentro del contenedor
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Configuramos el directorio de trabajo
WORKDIR /var/www/html

# Copiamos todo el código del proyecto al contenedor
COPY . .

# Instalamos las dependencias de Laravel
RUN composer install --no-interaction --optimize-autoloader

# Asignamos los permisos correctos para que Laravel pueda escribir en estas carpetas
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# Exponemos el puerto 80
EXPOSE 80