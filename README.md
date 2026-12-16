# KKNHub - Platform Rekrutmen Terbuka KKN Universitas Gadjah Mada

KKNHub adalah sistem informasi berbasis cloud untuk manajemen pendaftaran terbuka (*Open Recruitment / OPREC*) anggota tim Kuliah Kerja Nyata Pembelajaran Pemberdayaan Masyarakat (KKN-PPM) Universitas Gadjah Mada.

Aplikasi ini dibangun menggunakan arsitektur modern berbasis **Laravel 13**, **Blade + Tailwind CSS**, dan **Docker**, serta dirancang *cloud-ready* untuk kemudahan *deployment* ke **Render.com** (Docker Web Service, Managed PostgreSQL, dan object storage S3-compatible untuk berkas privat dengan *Temporary Pre-signed URLs*).

---

## Fitur Utama Sistem

1. **Autentikasi Domain Ketat UGM**:
   - Validasi regex ketat hanya menerima alamat surel resmi `@ugm.ac.id`.
   - Pencegahan pendaftaran surel non-resmi atau subdomain tidak valid.
2. **Role-Based Access Control (RBAC 3 Peran)**:
   - **Administrator**: Memverifikasi pengajuan registrasi PIC tim KKN baru dan memoderasi proposal katalog rekrutmen terbuka (*Approve/Reject*).
   - **PIC Tim KKN**: Mengelola profil tim, kontak narahubung, membuat draf katalog, mengatur divisi & alokasi kuota, serta menyeleksi lamaran masuk (*Accept/Reject*).
   - **Mahasiswa**: Mengeksplorasi katalog OPREC aktif, mengajukan berkas pendaftaran ke divisi spesifik (1 lamaran per tim), memantau riwayat seleksi, dan membatalkan lamaran yang masih berstatus pending.
3. **Logika Transaksional & Pencegahan Balapan Data (*Concurrency Control*)**:
   - *Pessimistic locking* (`lockForUpdate`) untuk mencegah kuota divisi terlampaui (*over-quota*) saat seleksi bersamaan.
   - Pembatalan otomatis berkas lamaran lain secara kaskade (*auto-cancellation*) ketika mahasiswa telah resmi diterima di satu tim KKN.
4. **Penyimpanan Berkas Privat & Aman**:
   - Unggah CV (PDF maks 5 MB) dan Portofolio (PDF maks 10 MB).
   - Akses berkas melalui tautan bertenggat waktu (*Pre-signed Temporary URLs*, TTL 15 menit), menjaga kerahasiaan dokumen pribadi pelamar.
5. **Penutupan Otomatis Katalog**:
   - Scheduler/Artisan command berkala untuk menutup katalog OPREC yang telah melewati batas waktu pendaftaran (*deadline*).
6. **Antarmuka Standar Resmi UGM**:
   - Desain presisi warna UGM `#083d62`, tipografi Plus Jakarta Sans & Inter, latar belakang resmi Balairung UGM, dan sepenuhnya bebas emotikon.

---

## Kredensial Akun Pengujian (Seeder Default)

Seluruh akun di bawah ini telah disiapkan melalui Database Seeder untuk pengujian alur peran dan sinkronisasi lintas peran secara langsung:

| Peran | Alamat Email | Kata Sandi | Deskripsi Skenario Pengujian |
| :--- | :--- | :--- | :--- |
| **Administrator DPkM** | `admin@ugm.ac.id` | `password123` | Akses panel admin, verifikasi calon PIC tim dari berbagai daerah, dan moderasi proposal katalog. |
| **PIC Tim Sleman** | `pic.kkn@ugm.ac.id` | `password123` | PIC tim aktif (Unit Sleman Barat) dengan 2 pelamar pending yang menunggu seleksi di dasbor. |
| **PIC Tim Raja Ampat** | `pic.rajaampat@ugm.ac.id` | `password123` | PIC tim aktif Unit Raja Ampat Bahari dengan katalog aktif terpublikasi di portal publik. |
| **PIC Tim Karimunjawa** | `pic.karimunjawa@ugm.ac.id` | `password123` | PIC tim aktif Unit Karimunjawa Lestari dengan fokus konservasi mangrove dan kemaritiman. |
| **PIC Tim Kulon Progo** | `pic.kulonprogo@ugm.ac.id` | `password123` | PIC tim dengan katalog berstatus *Pending Approval* (siap diuji moderasi dan di-approve oleh Admin). |
| **Calon PIC Bantul (Pending)** | `calonpic@ugm.ac.id` | `password123` | Mahasiswa pengaju tim KKN-PPM Bantul Lestari (siap diuji approval di panel Verifikasi PIC Admin). |
| **Calon PIC Gunungkidul (Pending)** | `calonpic2@ugm.ac.id` | `password123` | Mahasiswa pengaju tim KKN-PPM Gunungkidul Hijau (siap diuji verifikasi oleh Admin). |
| **Mahasiswa Pelamar (Ahmad)** | `mahasiswa@ugm.ac.id` | `password123` | Mahasiswa yang telah melamar ke Unit Sleman Barat (dapat menguji alur pembatalan lamaran). |
| **Mahasiswa Pelamar (Sarah)** | `sarah.mahasiswa@ugm.ac.id` | `password123` | Mahasiswa FEB yang melamar ke Divisi Pubdok Sleman Barat (berkas CV siap diunduh PIC). |
| **Mahasiswa Baru (Bebas)** | `mhs.bebas@ugm.ac.id` | `password123` | Mahasiswa baru yang belum melamar dan belum mengajukan tim, siap menguji alur pendaftaran dari awal. |

---

## Panduan Uji Alur Sinkronisasi Sistem

### Skenario 1: Pembuatan Akun PIC dari Daerah Mana Saja & Approval Admin
1. Buka halaman `/register` peramban.
2. Pilih peran pendaftaran: **Koordinator / PIC Tim**.
3. Masukkan data diri mahasiswa serta informasi tim KKN baru (nama tim, lokasi pengabdian di daerah mana saja di Indonesia, periode, dan deskripsi).
4. Klik **Daftar & Ajukan Tim KKN**. Akun akan masuk dan menampilkan kartu status *Menunggu Verifikasi Admin* di halaman `/my-applications`.
5. Keluar dan masuk sebagai Administrator (`admin@ugm.ac.id` / `password123`), buka menu **Verifikasi PIC**.
6. Klik tombol **Approve**.
7. Masuk kembali ke akun pengaju PIC: status di riwayat berubah menjadi kartu hijau **Disetujui Admin**, menu navbar otomatis bertambah (*Panel PIC Tim*, *Kelola OPREC*, *Profil Tim*), dan pengguna dapat langsung membuka Dasbor PIC Tim.

### Skenario 2: Pendaftaran Mahasiswa & Review Real-Time oleh PIC Tim
1. Masuk sebagai mahasiswa (`mhs.bebas@ugm.ac.id` / `password123`).
2. Buka menu **Katalog OPREC**, pilih salah satu tim (misal Unit Sleman Barat).
3. Pilih divisi yang diinginkan, lampirkan berkas CV (PDF), dan klik **Kirim Berkas Lamaran**.
4. Keluar dan masuk sebagai PIC tim terkait (`pic.kkn@ugm.ac.id` / `password123`).
5. Pada **Dasbor PIC Tim**, kartu metrik *Menunggu Seleksi* dan kolom *Pelamar Masuk* otomatis memutakhirkan jumlah pelamar yang menunggu review.
6. Klik **Review Pelamar**, klik **Unduh CV** untuk mengunduh dokumen PDF pelamar ke komputer lokal.
7. Klik **Terima (Accept)** atau **Tolak (Reject)**.
8. Masuk kembali ke akun mahasiswa: status seleksi di halaman **Lamaran Saya** langsung tersinkronisasi menjadi *ACCEPTED* atau *REJECTED*.

### Skenario 3: Pengajuan Katalog oleh PIC & Moderasi Admin
1. Masuk sebagai PIC (`pic.kulonprogo@ugm.ac.id` / `password123`).
2. Katalog unit Kulon Progo saat ini berstatus *Pending Approval*.
3. Masuk sebagai Administrator (`admin@ugm.ac.id` / `password123`), buka menu **Moderasi Katalog**.
4. Tinjau proposal Kulon Progo dan klik **Setujui & Publikasikan**.
5. Buka katalog publik (`/catalog`): katalog tim Kulon Progo langsung tayang secara otomatis dan siap dilamar oleh seluruh mahasiswa UGM.

---

## Panduan Instalasi & Menjalankan Proyek

Pilih salah satu metode di bawah ini untuk menjalankan aplikasi di komputer lokal:

### Metode 1: Menggunakan PHP & Composer Lokal

#### Prasyarat:
- PHP >= 8.2 (ekstensi: `pdo_sqlite`, `mbstring`, `openssl`, `curl`, `fileinfo`)
- Composer
- Node.js & NPM

#### Langkah-langkah:
```bash
# 1. Kloning repository
git clone https://github.com/naufal1555/kknhub.git
cd kknhub

# 2. Gandakan konfigurasi environment
cp .env.example .env

# 3. Instal dependensi PHP dan Node.js
composer install
npm install
npm run build

# 4. Generate Application Encryption Key
php artisan key:generate

# 5. Buat berkas database SQLite dan jalankan migrasi beserta seeder
touch database/database.sqlite
php artisan migrate --seed

# 6. Jalankan server pengembangan
php artisan serve
```
Aplikasi dapat langsung diakses melalui peramban web di: **http://localhost:8000**

---

### Metode 2: Menggunakan Docker & Docker Compose

#### Prasyarat:
- Docker Desktop aktif

#### Langkah-langkah:
```bash
# 1. Kloning repository
git clone https://github.com/naufal1555/kknhub.git
cd kknhub

# 2. Gandakan konfigurasi environment
cp .env.example .env

# 3. Jalankan container aplikasi (PostgreSQL 16 + Laravel App)
docker compose up -d --build

# 4. Generate key & migrasi database di dalam container
docker compose exec app php artisan key:generate
docker compose exec app php artisan migrate --seed
```
Aplikasi dapat diakses di: **http://localhost:8000**

---

## Panduan Deployment ke Render.com (Docker + PostgreSQL)

Deployment memakai **Render.com** sebagai platform cloud, **Docker** sebagai runtime (Render tidak menyediakan runtime PHP native), **PostgreSQL** sebagai basis data, dan **object storage S3-compatible** (Cloudflare R2 atau Backblaze B2) untuk menyimpan berkas CV/portofolio.

### Ringkasan arsitektur

| Komponen | Teknologi | Keterangan |
| --- | --- | --- |
| Application server | Render Web Service (Docker) | PHP 8.5-FPM + Nginx + OPcache, dijalankan supervisord |
| Basis data | Managed PostgreSQL | Render Postgres atau Neon, diakses lewat `DATABASE_URL` |
| Penyimpanan berkas | Cloudflare R2 / Backblaze B2 (S3 API) | Wajib: filesystem container Render bersifat sementara |
| Sumber kode | GitHub `naufal1555/kknhub` | Auto-deploy dari branch yang dipilih |

### Prasyarat

1. Akun **Render** ([dashboard.render.com](https://dashboard.render.com)).
2. Akun **Cloudflare** (menu R2) atau **Backblaze B2** untuk bucket penyimpanan.
3. Akses ke repositori GitHub proyek.

### Dependency yang sudah disiapkan di dalam repo

| Berkas | Fungsi |
| --- | --- |
| `render.yaml` | Infrastructure as Code: mendefinisikan web service + database + env var |
| `Dockerfile` | Build image production: `composer install`, ekstensi `pdo_pgsql`/`intl`/`zip`/`opcache`, batas upload 15M |
| `docker/entrypoint.sh` | Menyesuaikan port Nginx ke `$PORT`, `storage:link`, cache config/rute/view, `migrate --force`. **Tidak** menjalankan seeder |
| `docker/nginx.conf` | Konfigurasi Nginx (root `public/`, `client_max_body_size 25M`) |
| `docker/supervisord.conf` | Menjalankan PHP-FPM + Nginx dalam satu container |
| `docker/opcache.ini` | Konfigurasi OPcache production |
| `.dockerignore` | Mengecualikan `vendor`, `node_modules`, `.env`, `tests` dari build context |
| `config/filesystems.php` | Disk `s3` membaca `AWS_*` env (dipakai `DocumentStorageService`) |

### Langkah deployment

1. Hubungkan akun GitHub ke **Render Dashboard**.
2. Klik **New +** → pilih **Blueprint**.
3. Pilih repositori `naufal1555/kknhub` dan branch yang berisi konfigurasi deploy.
4. Render membaca `render.yaml` dan menyiapkan dua layanan:
   - **kknhub-postgres** — PostgreSQL terkelola, region Singapore.
   - **kknhub-web** — web service berbasis Docker, region Singapore, plan free.
5. Isi empat nilai rahasia yang diminta Render (lihat tabel env var di bawah).
6. Klik **Apply**. Build pertama memakan waktu 5–10 menit karena kompilasi ekstensi PHP dan `composer install`.
7. `docker/entrypoint.sh` otomatis menjalankan `storage:link`, cache config/rute/view, dan `migrate --force` setiap container start. **Seeder tidak dijalankan otomatis** — lihat bagian *Mengisi data demo* di bawah.
8. Setelah status **Live**, aplikasi dapat diakses di `https://<nama-service>.onrender.com`.

### Mengisi data demo (akun & katalog contoh)

Seeding **sengaja manual, sekali**, bukan bagian dari boot container. Alasannya:
plan free Render menidurkan container setelah ±15 menit tanpa trafik, jadi blok
seeder di entrypoint akan berjalan setiap container bangun — bukan hanya saat
deploy. `DatabaseSeeder` memakai `firstOrCreate` berkunci nilai bisnis (email,
nama tim, judul katalog), sehingga data yang sudah dihapus lewat UI akan dibuat
ulang, dan berkas CV di bucket **ditimpa PDF dummy** (`Storage::put`).

```bash
# dari laptop, langsung ke database produksi — jalankan sekali saja
DB_CONNECTION=pgsql \
DATABASE_URL="<connection string>" \
php artisan db:seed --force
```

Seeder idempoten (`firstOrCreate`), jadi menjalankannya dua kali tidak
menggandakan data. Yang berbahaya bukan pengulangannya, melainkan waktu
eksekusinya: setelah data demo dibersihkan lewat UI, jalankan lagi hanya bila
memang ingin mengembalikan data contoh.

Bersih-bersih data demo tanpa mengembalikannya:

```bash
# hapus akun demo (contoh: satu akun), lalu jangan jalankan seeder lagi
DB_CONNECTION=pgsql DATABASE_URL="<connection string>" \
php artisan tinker --execute="App\Models\User::where('email','tes.diagnosa@ugm.ac.id')->delete();"
```

### Variabel environment

Diisi di dashboard Render (bukan di file `.env` yang ter-commit).

| Variabel | Nilai | Sumber |
| --- | --- | --- |
| `APP_ENV` | `production` | `render.yaml` |
| `APP_DEBUG` | `false` | `render.yaml` |
| `APP_KEY` | dibuat otomatis | `generateValue: true` |
| `DATABASE_URL` | connection string | `fromDatabase` (otomatis) |
| `DB_CONNECTION` | `pgsql` | `render.yaml` |
| `SESSION_DRIVER` | `database` | `render.yaml` |
| `CACHE_STORE` | `database` | `render.yaml` |
| `QUEUE_CONNECTION` | `sync` | `render.yaml` |
| `FILESYSTEM_DISK` | `s3` | `render.yaml` |
| `AWS_ACCESS_KEY_ID` | *Access Key ID* bucket | **manual** (`sync: false`) |
| `AWS_SECRET_ACCESS_KEY` | *Secret Access Key* bucket | **manual** (`sync: false`) |
| `AWS_BUCKET` | nama bucket | **manual** (`sync: false`) |
| `AWS_ENDPOINT` | `https://<ACCOUNT_ID>.r2.cloudflarestorage.com` | **manual** (`sync: false`) |
| `AWS_DEFAULT_REGION` | `auto` (khusus R2) | `render.yaml` |
| `AWS_USE_PATH_STYLE_ENDPOINT` | `true` | `render.yaml` |

Catatan penting:

- `SESSION_DRIVER` dan `CACHE_STORE` **harus** `database`. Filesystem container Render bersifat sementara, sehingga session berbasis file akan hilang setiap redeploy (pengguna ter-logout sendiri).
- `FILESYSTEM_DISK` **harus** `s3`. Tanpa ini seluruh CV/portofolio hilang saat redeploy, karena plan free Render tidak menyediakan persistent disk.
- Jangan memakai `APP_KEY` yang tertulis di `docker-compose.yml` — nilai itu sudah ada di repositori publik.
- **Jangan pernah menuliskan kredensial bucket, `APP_KEY`, atau connection string ke dalam repositori.** Simpan hanya di dashboard Render atau di `.env` lokal yang tidak ter-track git.

### Opsi basis data: Render Postgres atau Neon

**Opsi A — Render Postgres (bawaan `render.yaml`)**

- Paling praktis: dibuat otomatis, `DATABASE_URL` terisi sendiri lewat `fromDatabase`.
- Plan free **kedaluwarsa 30 hari** setelah dibuat, ditambah masa tenggang 14 hari, setelah itu basis data dihapus permanen.
- Pilih opsi ini bila tugas/demo selesai dalam satu bulan.

**Opsi B — Neon (disarankan untuk jangka panjang)**

- Free tier tidak kedaluwarsa, kuota ±0,5 GB — cukup untuk proyek sebesar ini.
- Langkah penggantian:
  1. Buat proyek di [neon.tech](https://neon.tech), salin **connection string** (`postgresql://user:pass@host/db?sslmode=require`).
  2. Hapus seluruh blok `databases:` dari `render.yaml`.
  3. Hapus entri `DATABASE_URL` yang memakai `fromDatabase`, ganti dengan `sync: false`.
  4. Isi `DATABASE_URL` tersebut secara manual di dashboard Render.
  5. Deploy ulang. `config/database.php` sudah membaca `DB_URL` lalu `DATABASE_URL`, jadi tidak ada perubahan kode.
- Jangan lupa `?sslmode=require` pada connection string Neon; tanpa itu koneksi ditolak.

### Batasan plan free Render

- Web service **tidur setelah 15 menit** tanpa trafik; permintaan pertama setelahnya butuh ±1 menit untuk bangun. Hangatkan URL sebelum demo atau penilaian.
- Kuota 750 jam instance per bulan (cukup untuk satu service yang selalu hidup).
- RAM 512 MB, CPU 0,1 — cukup untuk aplikasi ini, tapi build pertama relatif lambat.
- Tidak ada persistent disk; seluruh berkas harus berada di object storage.

### Verifikasi setelah deploy

1. `https://<service>.onrender.com/up` → HTTP 200 (health check Laravel dan Render).
2. `/catalog` → katalog tim tampil beserta filter lokasi (membuktikan koneksi PostgreSQL).
3. Login `admin@ugm.ac.id` / `password123` → dashboard admin (membuktikan session tersimpan di database).
4. Login `mhs.bebas@ugm.ac.id` → ajukan lamaran + unggah CV PDF → klik tombol unduh → berkas terbuka lewat pre-signed URL (membuktikan bucket terhubung).
5. Login `pic.kkn@ugm.ac.id` → **Accept** pelamar → kuota divisi berkurang, lamaran lain berstatus ter-cancel (membuktikan perbaikan kompatibilitas PostgreSQL).
6. Jalankan **Manual Deploy** sekali lagi → data dan berkas CV tetap ada (membuktikan tidak ada yang bergantung pada filesystem sementara).

### Troubleshooting umum

| Gejala | Penyebab | Solusi |
| --- | --- | --- |
| Build gagal di `composer install` | `composer.lock` tidak cocok dengan `composer.json` | Jalankan `composer update --lock` lalu commit |
| Aplikasi 502 / port tidak merespons | Nginx tidak mendengarkan `$PORT` | Pastikan `docker/entrypoint.sh` menjalankan `sed` pada `listen 80;` |
| Upload CV gagal, `AccessDenied` | Kunci salah, atau token tidak diberi izin pada bucket | Buat ulang token R2: *Object Read & Write*, batasi ke bucket yang dipakai |
| Upload gagal, `SignatureDoesNotMatch` | `AWS_ACCESS_KEY_ID` tertukar dengan Account ID, atau region bukan `auto` | Periksa ulang nilai env; Access Key ID ≠ Account ID |
| Unduh CV `401 Unauthorized` | Pre-signed URL dibuat dengan kunci berbeda | Pastikan `AWS_*` di Render identik dengan saat berkas diunggah |
| Pengguna ter-logout setelah redeploy | `SESSION_DRIVER` bukan `database` | Set `SESSION_DRIVER=database` |
| Data hilang setelah redeploy | `FILESYSTEM_DISK` bukan `s3` | Set `FILESYSTEM_DISK=s3` dan isi `AWS_*` |
| Tombol Accept pelamar error 500 | PostgreSQL menolak `FOR UPDATE` pada query agregat | Sudah diperbaiki di `ApplicationSelectionService` (lihat riwayat commit) |

---

## Menjalankan Pengujian Otomatis (Automated Testing)

Aplikasi dilengkapi dengan rangkaian pengujian komprehensif (*Unit & Feature Tests*) yang mencakup pengujian validasi regex domain, RBAC, single-submission, kuota divisi, dan status transaksional:

```bash
# Menggunakan vendor PHPUnit
./vendor/bin/phpunit

# Atau menggunakan Artisan test runner
php artisan test
```
**Status Pengujian**: `40 tests, 144 assertions` — 100% Lulus (SQLite maupun PostgreSQL).

---

## Lisensi

Proyek ini dikembangkan di bawah lisensi [MIT License](LICENSE).
Universitas Gadjah Mada - Direktorat Pengabdian kepada Masyarakat.
