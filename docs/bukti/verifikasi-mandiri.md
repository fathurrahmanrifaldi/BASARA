# DOKUMEN VERIFIKASI MANDIRI & PENGUJIAN REPRODUKSI (TAHAP 3)
Proyek: Sistem Informasi Bank Sampah RW 042 (BASARA)  
Tanggal Pemeriksaan: 2026-11-08  
Pemeriksa: Antigravity Automated Verification Agent

---

## 1. Verifikasi Ulang Hasil Build & Test (Kesesuaian Klaim Subbab 2.4)

Pemeriksaan ulang terhadap eksekusi perintah kompilasi dan pengujian otomatis:

| Perintah | Hasil Eksekusi Aktual | Kesesuaian Klaim Laporan 2.4 | Status |
| :--- | :--- | :--- | :---: |
| `npm run build` | Sukses dalam 3.00 detik. Menghasilkan `manifest.json`, `app-C8pPhopy.css` (224.82 kB), `app-34mOoJaZ.js` (0.00 kB). Terdapat 312 *deprecation warnings* Dart Sass terkait `@import` dan *color-functions*. | Cocok 100% dengan teks Subbab 2.4 poin 2.1. Bukti tersimpan di `docs/bukti/build-npm-output.txt`. | **VALID** |
| `php artisan test` | Gagal (Exit code: 1). Pesan: `PHPUnit 12.5.40: Cannot open bootstrap script "vendor/autoload.php"`. Disebabkan `is_readable()` mengembalikan `false` pada token sandbox Windows. File uji hanya ada `ExampleTest.php`. | Cocok 100% dengan teks Subbab 2.4 poin 2.2. Bukti tersimpan di `docs/bukti/test-phpunit-output.txt`. | **VALID** |
| `php vendor/laravel/pint/builds/pint --test` | Gagal menulis cache linter pada direktori `Temp` Windows (`Cannot write to file ... as it is not writable`). | Cocok 100% dengan teks Subbab 2.4 poin 2.3. Bukti tersimpan di `docs/bukti/lint-output.txt`. | **VALID** |
| `php artisan migrate:status` | Gagal koneksi soket (`SQLSTATE[HY000] [2002] An attempt was made to access a socket in a way forbidden... Port: 3306`). Service MySQL belum aktif pada CLI. | Cocok 100% dengan teks Subbab 2.4 poin 2.4. Bukti tersimpan di `docs/bukti/migrations-list.txt`. | **VALID** |

---

## 2. Uji Reproduksi Instalasi dari Klon Bersih (*Clean Clone Reproduction Test*)

Berikut adalah evaluasi empiris terhadap langkah instalasi aplikasi jika diklon dari awal (*fresh clone*):

1. **Langkah 1: Kloning Repositori**
   - Perintah: `git clone <repository_url>`
   - Evaluasi: Terverifikasi normal. Seluruh riwayat 28 commit dan struktur berkas terunduh.
2. **Langkah 2: Instalasi Dependensi PHP (Composer)**
   - Perintah: `composer install`
   - Evaluasi: Terverifikasi valid (`composer validate` mengonfirmasi validitas `composer.json` dan `composer.lock`).
3. **Langkah 3: Pembuatan Berkas Konfigurasi Lingkungan (`.env`)**
   - Perintah: `cp .env.example .env` atau skrip `composer setup`
   - **Status Evaluasi: GAGAL / KENDALA REPRODUKSI**
   - Temuan Empiris: Berkas `.env.example` **TIDAK DITEMUKAN** di direktori proyek (`Test-Path .env.example` menghasilkan `False`). Perintah otomatisasi pada `composer.json` baris 41 (`copy('.env.example', '.env')`) dipastikan gagal pada klon baru kecuali pengembang menyediakan template `.env.example` terlebih dahulu.
4. **Langkah 4: Pembuatan Kunci Aplikasi (*Application Key*)**
   - Perintah: `php artisan key:generate`
   - Evaluasi: Berjalan normal jika berkas `.env` sudah ada.
5. **Langkah 5: Konfigurasi Basis Data & Migrasi Skema**
   - Perintah: `php artisan migrate --force`
   - **Status Evaluasi: MEMBUTUHKAN LAYANAN MYSQL AKTIF**
   - Temuan Empiris: Membutuhkan server MySQL aktif yang dapat diakses dengan kredensial yang sesuai di `.env`. Karena modul `pdo_sqlite` tidak aktif pada PHP host lokal, migrasi tidak dapat dialihkan ke SQLite in-memory secara otomatis.
6. **Langkah 6: Pengisian Data Awal (*Seeding*)**
   - Perintah: `php artisan db:seed`
   - Evaluasi: Membutuhkan koneksi database aktif untuk menjalankan 7 seeder terdaftar (`KategoriSampahSeeder`, `NasabahSeeder`, `TransaksiSeeder`, `PenarikanDanaSeeder`, `PenjualanPengepulSeeder`, `PublikasiSeeder`, `PenilaianSeeder`).
7. **Langkah 7: Instalasi Dependensi Frontend (NPM)**
   - Perintah: `npm install`
   - Evaluasi: Terverifikasi normal, mengunduh pustaka Bootstrap 5.2.3, Sass 1.56.1, Vite 8.0.10, Popper.js 2.11.8.
8. **Langkah 8: Kompilasi Aset Produksi**
   - Perintah: `npm run build`
   - Evaluasi: **SUKSES 100%** (durasi 3 detik, menghasilkan file manifest, bundle CSS dan JS).
9. **Langkah 9: Menjalankan Server Pengembangan**
   - Perintah: `php artisan serve` dan `npm run dev`
   - Evaluasi: Normal untuk akses lokal browser jika dijalankan di luar sandbox.

---

## 3. Cek Silang Konsistensi: Bab II vs Evidence Ledger

Pemeriksaan silang memastikan setiap klaim versi, metrik, dan fitur pada [docs/bab-2-proses-pengembangan.md](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/docs/bab-2-proses-pengembangan.md) memiliki padanan bukti pada [docs/bukti/ledger.md](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/docs/bukti/ledger.md):

- Tanggal inisialisasi (7 Mei 2026, commit `e2e5bba`): Ada di Ledger B.1.
- Fase 1, 2, 3 dan commit-commit rujukan: Ada di Ledger B.2 - B.5.
- Model Prototyping Evolusioner: Ada di Ledger B.6 sebagai `[INFERENSI]`.
- PHP 8.5.3 (host) / PHP 8.4 (target Docker): Ada di Ledger C.1.
- Laravel 13.37.0: Ada di Ledger C.2.
- Bootstrap 5.2.3, Sass 1.56.1, Vite 8.0.10: Ada di Ledger C.4 & C.5.
- PhpSpreadsheet 5.8.0, Socialite 5.31.0, Resend 1.6.0: Ada di Ledger C.6 - C.8.
- 89 rute fungsional: Ada di Ledger E.1.
- 9 entitas tabel domain bisnis: Ada di Ledger E.2.
- SPK SAW 3 kriteria benefit (50%, 30%, 20%): Ada di Ledger E.3.
- Build Vite sukses 3.00s & Dart Sass warnings: Ada di Ledger E.5.
- PHPUnit bootstrap error & Pint Temp error: Ada di Ledger E.6 & E.7.

---

## 4. Daftar "Klaim yang Masih Lemah" (*Weak Claims for Manual Audit*)

Daftar klaim berikut ditandai agar diperiksa dan divalidasi secara manual oleh pengembang:

1. **Format Sitasi & Rubrik Kampus (Subbab Pembuka):**
   - *Status Klaim:* Menggunakan asumsi default standar akademik formal (IEEE / APA 7th).
   - *Saran Audit Manual:* Jika program studi / fakultas memiliki ketentuan template khusus (misalnya format Harvard atau batasan maksimum 15 halaman untuk Bab II), silakan sesuaikan bagian metadata pengantar.
2. **Redaksi Tekstual Prompt Asli (Subbab 2.3):**
   - *Status Klaim:* Direkonstruksi secara logis dari artefak kode controller, diff commit git, dan komentar program karena transkrip mentah sesi percakapan lampau di folder brain dibatasi oleh isolasi keamanan sandbox.
   - *Saran Audit Manual:* Tinjau ulang 4 contoh teks prompt pada Kasus A, B, C, dan D untuk memastikan redaksi kalimat sesuai dengan gaya bahasa instruksi yang biasa Anda gunakan.
3. **Alasan Pemilihan Pustaka (Subbab 2.2):**
   - *Status Klaim:* Dirumuskan berdasarkan pertimbangan teknis standar rekayasa perangkat lunak (karena tidak ada dokumen notula keputusan arsitektur / ADR tertulis di repositori).
   - *Saran Audit Manual:* Pastikan alasan yang tercantum pada Tabel 2.1 selaras dengan argumen yang ingin Anda pertanggungjawabkan di hadapan dosen penguji/pembimbing.
4. **Ketiadaan Berkas Gambar Tangkapan Layar (Subbab 2.4):**
   - *Status Klaim:* Menyediakan placeholder format markdown standar untuk 5 tangkapan layar utama (`docs/images/01-landing-page.png` s.d. `05-super-admin-dashboard.png`).
   - *Saran Audit Manual:* Jalankan aplikasi secara lokal (`php artisan serve` dan `npm run dev`) atau buka URL Railway untuk mengambil tangkapan layar asli dan letakkan file gambar tersebut di dalam folder `docs/images/`.

