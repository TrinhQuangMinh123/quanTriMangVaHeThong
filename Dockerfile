FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libicu-dev \
    libldap2-dev \
    libcurl4-openssl-dev \
    libxml2-dev \
    libzip-dev \
    libbz2-dev \
    libexif-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libonig-dev \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-configure ldap --with-libdir=lib/x86_64-linux-gnu \
    && docker-php-ext-install -j$(nproc) \
        mysqli \
        pdo_mysql \
        gd \
        intl \
        ldap \
        curl \
        xml \
        zip \
        mbstring \
        opcache \
        bz2 \
        exif \
        fileinfo

# Install PECL extensions
RUN pecl install apcu \
    && docker-php-ext-enable apcu

# Enable Apache modules
RUN a2enmod rewrite headers

# Copy Apache VirtualHost config
COPY apache-glpi.conf /etc/apache2/sites-available/glpi.conf
RUN a2ensite glpi.conf && a2dissite 000-default.conf

# Copy GLPI files
COPY glpi/ /var/www/html/glpi/

# Set permissions
RUN chown -R www-data:www-data /var/www/html/glpi \
    && chmod -R 755 /var/www/html/glpi \
    && chmod -R 775 /var/www/html/glpi/files \
    && chmod -R 775 /var/www/html/glpi/config \
    && chmod -R 775 /var/www/html/glpi/marketplace \
    && chmod -R 775 /var/www/html/glpi/plugins

# PHP configuration
RUN echo "memory_limit = 256M" >> /usr/local/etc/php/conf.d/glpi.ini \
    && echo "upload_max_filesize = 20M" >> /usr/local/etc/php/conf.d/glpi.ini \
    && echo "post_max_size = 20M" >> /usr/local/etc/php/conf.d/glpi.ini \
    && echo "max_execution_time = 600" >> /usr/local/etc/php/conf.d/glpi.ini \
    && echo "session.cookie_httponly = On" >> /usr/local/etc/php/conf.d/glpi.ini \
    && echo "date.timezone = Asia/Ho_Chi_Minh" >> /usr/local/etc/php/conf.d/glpi.ini

EXPOSE 80
