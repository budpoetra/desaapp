# ===== Base Image PHP-FPM =====
FROM php:8.3-fpm

# Set working directory
WORKDIR /var/www/html

# Install dependencies & PHP extensions
RUN apt-get update && apt-get install -y \
    git curl unzip zip libpng-dev libjpeg-dev libfreetype6-dev libwebp-dev \
    libonig-dev libxml2-dev libzip-dev \
    && docker-php-ext-configure gd --with-jpeg --with-freetype --with-webp \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy seluruh source code Laravel ke container
COPY . .

# Pastikan file .env ada
RUN if [ ! -f ".env" ]; then cp .env.example .env; fi

# Install dependensi Laravel
RUN composer install --no-interaction --prefer-dist --optimize-autoloader

# Set permission agar Laravel bisa menulis ke storage & cache
RUN chmod -R 777 storage bootstrap/cache

# Expose port PHP-FPM
EXPOSE 9000

# Run PHP-FPM
CMD ["php-fpm"]
