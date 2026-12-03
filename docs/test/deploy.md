Analyzed composer.json:L1-90
Analyzed package.json:L1-17
Analyzing .env.example:L1-100
Ran check git status and workflows · Exited with code 1
Analyzed .gitignore:L1-30
Analyzed vite.config.js:L1-14
Ran check .github directory · Exited with code 1
Ran list .env variable names

Project ini adalah **Laravel 13** (`"php": "^8.4"` di [composer.json](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/composer.json#L8-L16)) dengan aset frontend **Vite + Bootstrap/Sass** ([package.json](file:///d:/Kulyeah\MATA_KULIAH\SEM6\Code\bank-sampah\package.json)).

Karena panduan dari DMG-Host masih bersifat umum (untuk web statis/PHP biasa), **jangan langsung copy-paste `deploy.yml` dari panduan tersebut apa adanya**. Folder `/vendor` dan `/public/build` ada di [.gitignore](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/.gitignore#L19-L21), sehingga jika tidak di-build dulu di GitHub Actions, web akan langsung error 500 saat dibuka.

Berikut langkah-langkah lengkap yang perlu kamu lakukan:

---

### 1. Cek Kesiapan Hosting di cPanel DMG-Host
Masuk ke cPanel hosting kamu dan lakukan pengecekan berikut:
1. **Versi PHP (Penting):** Buka menu **Select PHP Version** / **MultiPHP Manager** dan pastikan tersedia & aktif **PHP 8.4** (sesuai syarat `"php": "^8.4"` di [composer.json](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/composer.json#L9)). Aktifkan juga ekstensi umum: `pdo_mysql`, `mbstring`, `xml`, `zip`, `gd`, `fileinfo`, `curl`, `openssl`.
   > Jika paket mini maksimal hanya menyediakan PHP 8.2/8.3 dan tidak bisa naik ke 8.4, hubungi support DMG-Host atau sesuaikan versi Laravel/PHP-nya.
2. **Database MySQL:** Buka **MySQL Databases**, buat database baru, user database baru, lalu hubungkan keduanya (*Add User to Database* dengan *All Privileges*).
3. **Akun FTP:** Buka **FTP Accounts**, buat akun FTP baru.
   - Arahkan **Directory** ke folder root project Laravel di server (disarankan **di luar `public_html`**, misalnya `/home/username_cpanel/bank-sampah`, **bukan** langsung ke `public_html/` agar file `.env` tidak bisa diakses publik).
   - Catat **FTP Server**, **Username**, dan **Password**.

---

### 2. Atur Entry Point `public_html` -> `public/`
Domain utama di cPanel membaca folder `public_html/`, sedangkan entry point Laravel ada di `public/index.php`. Pilih salah satu cara:
- **Jika ada menu Terminal / SSH di cPanel (Paling Rapi):**
  Hapus isi `public_html` bawaan (backup dulu jika perlu), lalu buat symlink agar `public_html` mengarah ke folder `public` milik Laravel:
  ```bash
  rm -rf ~/public_html
  ln -s ~/bank-sampah/public ~/public_html
  ```
- **Jika tidak ada SSH/Terminal (hanya File Manager):**
  Upload isi folder `public/` ke `public_html/`, sedangkan folder Laravel lainnya (`app/`, `bootstrap/`, `vendor/`, `.env`, dll.) taruh di `~/bank-sampah/`. Lalu ubah path di `public_html/index.php` agar mengarah ke `../bank-sampah/vendor/autoload.php` dan `../bank-sampah/bootstrap/app.php`.

---

### 3. Siapkan `.env` dan Database di Server (Sekali di Awal)
1. **Buat file `.env` di server** (langsung lewat File Manager cPanel di dalam folder `~/bank-sampah/.env`, jangan di-commit ke Git). Isi variabel yang dibutuhkan project ini (terlihat di `.env` lokalmu):
   - `APP_ENV=production`
   - `APP_DEBUG=false`
   - `APP_URL=https://domainkamu.com`
   - `APP_KEY=base64:...` (bisa copy dari lokal atau generate baru)
   - `DB_CONNECTION=mysql`, `DB_HOST=127.0.0.1`, `DB_PORT=3306`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`
   - `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URI` (jangan lupa daftarkan URL callback domain production di Google Cloud Console)
   - Konfigurasi email/Resend jika fitur email dipakai.
2. **Migrasi Database & Storage Link:**
   - Jika ada **Terminal** di cPanel: jalankan `php artisan migrate --force` dan `php artisan storage:link`.
   - Jika **tidak ada Terminal**: export database lokal ke file `.sql` lalu import lewat **phpMyAdmin** di cPanel.
   - *(Catatan)*: Di [.gitignore](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/.gitignore#L4), folder `/database/seeders` saat ini ikut di-ignore. Jika butuh seeder di server, pastikan hapus baris `/database/seeders` dari `.gitignore` atau import data awalnya lewat `.sql`.

---

### 4. Konfigurasi GitHub Secrets
Di repositori GitHub kamu, buka **Settings > Secrets and variables > Actions > New repository secret**, lalu tambahkan:
- `FTP_SERVER` → alamat FTP Host dari cPanel
- `FTP_USERNAME` → username FTP (biasanya format `user@domainkamu.com`)
- `FTP_PASSWORD` → password akun FTP

---

### 5. Buat Workflow `.github/workflows/deploy.yml` Khusus Laravel + Vite
Berbeda dari contoh dasar DMG-Host, workflow untuk project ini harus menjalankan `composer install` dan `npm run build` terlebih dahulu, serta mengecualikan `.env`, `storage/`, `node_modules/`, dan `.git/` agar file di server tidak tertimpa/terhapus saat sinkronisasi:

```yaml
name: Deploy to DMG-Host

on:
  push:
    branches:
      - main

jobs:
  web-deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Get latest code
        uses: actions/checkout@v4

      - name: Setup PHP 8.4
        uses: shivammathur/setup-php@v2
        with:
          php-version: '8.4'
          extensions: mbstring, xml, ctype, iconv, intl, pdo_mysql, zip, gd
          coverage: none

      - name: Install Composer dependencies
        run: composer install --no-dev --optimize-autoloader --no-interaction

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '22'

      - name: Install NPM & Build Vite assets
        run: |
          npm ci
          npm run build

      - name: Sync files via FTP
        uses: SamKirkland/FTP-Deploy-Action@v4.3.4
        with:
          server: ${{ secrets.FTP_SERVER }}
          username: ${{ secrets.FTP_USERNAME }}
          password: ${{ secrets.FTP_PASSWORD }}
          exclude: |
            **/.git*
            **/.git*/**
            **/node_modules/**
            **/tests/**
            **/.env
            **/.env.*
            **/storage/**
            **/.agents/**
            **/.vscode/**
            **/docs/**
```

*(Catatan: sebelum push, perhatikan juga saat ini ada beberapa file yang belum di-commit di repo lokalmu, termasuk perubahan di `.gitignore` dan beberapa view/controller).*

---

Jika kamu mau, aku bisa langsung buatkan file `.github/workflows/deploy.yml` di project ini—cukup beri tahu apakah FTP-nya nanti mengarah ke folder root Laravel (seperti `~/bank-sampah`) atau pakai struktur lain.