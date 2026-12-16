#!/bin/sh
set -e

# Sesuaikan port Nginx secara dinamis mengikuti alokasi port Render ($PORT)
PORT="${PORT:-80}"
sed -i "s/listen 80;/listen ${PORT};/g" /etc/nginx/http.d/default.conf

echo "=== Memulai KKNHub Production Server pada Port ${PORT} ==="

# Pastikan direktori storage dan hak akses aman
mkdir -p /var/www/html/storage/app/public \
         /var/www/html/storage/framework/cache \
         /var/www/html/storage/framework/sessions \
         /var/www/html/storage/framework/views \
         /var/www/html/storage/logs

chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Buat symbolic link storage public untuk akses berkas CV
php /var/www/html/artisan storage:link --force || true

# Optimasi caching produksi untuk zero-latency
echo "Mengompilasi cache konfigurasi, rute, dan Blade..."
php /var/www/html/artisan config:cache || true
php /var/www/html/artisan route:cache || true
php /var/www/html/artisan view:cache || true

# Jalankan migrasi basis data PostgreSQL jika diaktifkan atau DATABASE_URL terdeteksi
if [ "$RUN_MIGRATIONS" = "true" ] || [ -n "$DATABASE_URL" ] || [ "$DB_CONNECTION" = "pgsql" ]; then
    echo "Menjalankan migrasi basis data (PostgreSQL)..."
    php /var/www/html/artisan migrate --force || true
fi

# Seeding akun & data demo SENGAJA TIDAK dijalankan di sini.
# Render plan free menidurkan container setelah ~15 menit idle, jadi blok ini akan
# berjalan setiap container bangun — bukan hanya saat deploy. DatabaseSeeder memakai
# firstOrCreate berkunci nilai bisnis (email, nama tim, judul katalog), sehingga data
# demo yang sudah dihapus lewat UI akan dibuat ulang pada setiap cold start.
# Seeding dilakukan manual, sekali, saat menyiapkan demo:
#   DB_CONNECTION=pgsql DATABASE_URL="<connection string>" php artisan db:seed --force

echo "=== Inisialisasi Selesai, Menjalankan Supervisor (Nginx + PHP-FPM) ==="
exec "$@"
