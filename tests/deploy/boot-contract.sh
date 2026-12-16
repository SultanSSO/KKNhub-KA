#!/bin/sh
# Kontrak boot container KKNHub.
#
# Alasan berkas ini ada: docker/entrypoint.sh pernah menjalankan `db:seed --force`
# setiap container dinyalakan. Render plan free menidurkan container setelah ~15
# menit idle, jadi setiap bangun container seeder berjalan lagi dan membuat ulang
# seluruh data demo yang sudah dihapus lewat UI (firstOrCreate berkunci nilai
# bisnis, bukan ID). Katalog yang dihapus "muncul kembali" bukan karena cache.
#
# Seeding sekarang hanya boleh dilakukan manual: `php artisan db:seed --force`
# dari laptop ke DATABASE_URL, dijalankan sekali saat menyiapkan demo.
#
# Jalankan: sh tests/deploy/boot-contract.sh
set -e

cd "$(dirname "$0")/../.."

ENTRYPOINT="docker/entrypoint.sh"
RENDER="render.yaml"
README="README.md"
FAILED=0

check_absent() {
    # $1 = berkas, $2 = pola regex, $3 = pesan kegagalan
    # Baris komentar diabaikan: dokumentasi di dalam berkas boleh menyebut
    # perintahnya, yang dilarang adalah eksekusinya.
    if grep -vE '^[[:space:]]*#' "$1" | grep -qE "$2"; then
        echo "GAGAL: $3"
        grep -nE "$2" "$1" | sed 's/^/         /'
        FAILED=1
    else
        echo "lulus : $3"
    fi
}

check_present() {
    if grep -qE "$2" "$1"; then
        echo "lulus : $3"
    else
        echo "GAGAL: $3"
        FAILED=1
    fi
}

echo "== Kontrak boot: seeding tidak boleh otomatis =="

check_absent "$ENTRYPOINT" 'db:seed' \
    'entrypoint.sh tidak menjalankan db:seed saat container start'

check_absent "$ENTRYPOINT" 'RUN_SEEDERS' \
    'entrypoint.sh tidak lagi membaca RUN_SEEDERS'

check_absent "$RENDER" 'RUN_SEEDERS' \
    'render.yaml tidak mendeklarasikan RUN_SEEDERS'

check_absent "$README" 'db:seed --force.*setiap container|seeder otomatis|migrasi \+ seeder otomatis|\`migrasi\` \+ seeder otomatis' \
    'README tidak menjanjikan seeder otomatis saat container start'

echo "== Kontrak boot: migrasi tetap otomatis (jangan ikut terhapus) =="

check_present "$ENTRYPOINT" 'migrate --force' \
    'entrypoint.sh tetap menjalankan migrate --force saat container start'

echo "== Kontrak boot: perintah seeding manual tetap terdokumentasi =="

check_present "$README" 'artisan db:seed --force' \
    'README mendokumentasikan perintah db:seed manual'

if [ "$FAILED" -ne 0 ]; then
    echo ""
    echo "HASIL: GAGAL — kontrak boot dilanggar."
    exit 1
fi

echo ""
echo "HASIL: LULUS — semua kontrak boot terpenuhi."
