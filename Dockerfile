# Usamos la versión CLI pura de PHP 8.4 (Súper ligera, CERO Apache)
FROM php:8.4-cli

# Instalamos dependencias para la base de datos y utilidades
RUN apt-get update && apt-get install -y \
    libpq-dev \
    libzip-dev \
    zip \
    unzip \
    && docker-php-ext-install pdo pdo_pgsql zip

# Limpiamos caché para hacer la imagen más liviana
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Instalamos Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Definimos nuestra carpeta de trabajo
WORKDIR /app

# Copiamos todo tu código al contenedor
COPY . .

# Instalamos dependencias de Laravel
RUN composer install --no-interaction --optimize-autoloader

# Arrancamos el servidor nativo de Laravel
# Usamos $PORT para que Railway decida qué puerto abrir dinámicamente
CMD php artisan serve --host=0.0.0.0 --port=${PORT:-8080}