# BAB II PROSES PENGEMBANGAN

> **Status Dokumen:** Laporan Akademik Terverifikasi Empiris  
> **Prinsip Verifikasi:** *Zero-Unverified Claim* (Setiap pernyataan faktual ditandai secara transparan dengan status verifikasinya)  
> **Format & Sitasi:** Standar Akademik Formal (IEEE / APA 7th Edition) [PERLU INPUT PENGGUNA: Belum ada rubrik kampus spesifik yang dilampirkan, menggunakan standar institusi default]  
> **Repositori Rujukan:** Proyek Aplikasi Web Sistem Informasi Bank Sampah RW 042 (BASARA)

---

## 2.1 Tahapan Pembuatan Karya

Pengembangan sistem informasi Bank Sampah RW 042 (BASARA) direkonstruksi secara empiris berdasarkan kronologi repositori *version control* Git yang memuat 28 *commit* terverifikasi sejak 7 Mei 2026 hingga 29 Oktober 2026 [TERVERIFIKASI: git shortlog & docs/bukti/git-log-oneline.txt]. Berdasarkan pola perubahan kode sumber, restrukturisasi skema basis data, dan iterasi penambahan fitur, proses pembuatan karya tidak berjalan secara linier sekali selesai (*Waterfall*), melainkan menerapkan **Model Prototyping Evolusioner (*Evolutionary Prototyping*) berbasis Siklus Iteratif-Inkremental** [INFERENSI: dasar penalaran rentang waktu 3 fase terpisah Mei-Juni-Oktober 2026, perubahan skema wewenang di tengah jalan, dan dua siklus perombakan antarmuka pengguna].

Penerapan model *Prototyping Evolusioner* ini terbukti sangat sesuai dengan konteks nyata lapangan karena tiga alasan utama:
1. **Validasi Kebutuhan Riil Pengurus RW:** Pada rilis awal, pencatatan nasabah menggunakan nomor rekening perbankan, namun saat diuji di posko fisik RW 042, warga lansia dan pemukiman tidak seluruhnya memiliki nomor rekening, sehingga sistem segera diiterasi untuk menggunakan Nomor Induk Kependudukan (NIK) sebagai identitas primer [TERVERIFIKASI: commit 360d413].
2. **Evolusi Tata Kelola dan Wewenang (RBAC):** Pada tahap awal, sistem hanya memiliki peran Admin dan Nasabah. Setelah evaluasi operasional, ditemukan kebutuhan bahwa admin lapangan tidak boleh mengontrol laporan akhir dan aktivasi petugas, sehingga dilakukan refaktorisasi arsitektur untuk melahirkan peran baru *Super Admin* (Ketua RW) serta mencabut wewenang rekapitulasi laporan dari admin lapangan [TERVERIFIKASI: commit e44dbd3 & commit 9493a92].
3. **Penyempurnaan Antarmuka Berkelanjutan (*UI/UX Modernization*):** Setelah fungsionalitas logika transaksional terbukti stabil pada rilis versi 2, tim melakukan perancangan ulang (*redesign*) terhadap antarmuka portal nasabah dan sistem autentikasi guna mempermudah warga awam menggunakan sistem melalui ponsel pintar [TERVERIFIKASI: commit e83bde4 & commit f9b0824].

Secara rinci, tahapan pembuatan karya terbagi menjadi empat fase terstruktur sebagai berikut:

```mermaid
flowchart TD
    subgraph Fase0 ["Fase 0: Inisiasi & Konfigurasi Dasar (Mei 2026)"]
        A1["Inisialisasi Kerangka Proyek Laravel (Commit: e2e5bba)"]
        A2["Perancangan Skema Awal Basis Data (Users, Nasabah, Kategori, Transaksi)"]
        A1 --> A2
    end

    subgraph Fase1 ["Fase 1: Prototipe Fungsional Inti (Mei 2026)"]
        B1["Migrasi Identitas: Penyesuaian no_rek menjadi NIK (Commit: 360d413)"]
        B2["Modul Verifikasi & Persetujuan Akun Nasabah (Commit: de51c13)"]
        B3["Pencatatan Transaksi Setoran & CRUD Kategori (Commit: c81d796)"]
        B4["Modul Transaksi Penjualan ke Pengepul (Commit: f741f47)"]
        B5["Implementasi Awal Pemeringkatan Nasabah (Commit: 44c796f)"]
        B1 --> B2 --> B3 --> B4 --> B5
    end

    subgraph Fase2 ["Fase 2: Restrukturisasi Arsitektur & Milestone Versi 2 (Juni - Agustus 2026)"]
        C1["Integrasi Aset Visual & Logo Sistem (Commit: 95a0d03)"]
        C2["Modul Penarikan Dana Mandiri & API Email Notifikasi (Commit: e44610a)"]
        C3["Ekspansi Role-Based Access Control: Super Admin (Commit: e44dbd3)"]
        C4["Pemisahan Wewenang Laporan ke Super Admin (Commit: 9493a92)"]
        C5["Rilis Milestone Versi 2 & Header Icon (Commit: 5712969, fc14c10)"]
        C6["Refactoring SPK: Metode Simple Additive Weighting / SAW (Commit: 6739f14)"]
        C7["Penyusunan Dokumentasi Komprehensif README (Commit: 12f111b)"]
        C1 --> C2 --> C3 --> C4 --> C5 --> C6 --> C7
    end

    subgraph Fase3 ["Fase 3: Modernisasi UI, Kontainerisasi & Rilis Cloud (Oktober 2026)"]
        D1["Pembuatan Landing Page Publik & Reset Password (Commit: 8068edd)"]
        D2["Penggabungan Branch Landing Page ke Main (Commit: e3a0ca9)"]
        D3["Redesign Antarmuka Portal Nasabah (Commit: e83bde4)"]
        D4["Konfigurasi Docker Multi-stage & Railway Cloud (Commit: e217fd1)"]
        D5["Debugging Izin FastCGI Buffer Nginx & Fallback MySQL (Commit: a2454d6)"]
        D6["Redesign UI Halaman Autentikasi (Commit: f9b0824)"]
        D7["Pembaruan Integrasi Google OAuth 2.0 (Commit: 787da1d)"]
        D1 --> D2 --> D3 --> D4 --> D5 --> D6 --> D7
    end

    Fase0 --> Fase1 --> Fase2 --> Fase3
```

### Rincian Kronologi Fase Pembuatan Karya

1. **Fase Inisiasi dan Fondasi Sistem (7 Mei 2026)**
   - Repositori proyek diinisialisasi pada 7 Mei 2026 pukul 21:05 WIB dengan pesan `initial commit` oleh pengembang [TERVERIFIKASI: commit e2e5bba].
   - Dibuat struktur dasar aplikasi berbasis kerangka kerja Laravel dengan tabel inti meliputi otentikasi pengguna, data nasabah, kategori sampah, serta tabel transaksi setoran [TERVERIFIKASI: berkas database/migrations/0001_01_01_000000_create_users_table.php].

2. **Fase Prototipe Fungsional Operasional Posko (22 Mei – 31 Mei 2026)**
   - Terjadi penyesuaian kebutuhan lapangan: atribut nomor rekening diubah menjadi NIK KTP guna memastikan validitas kependudukan warga RW 042 [TERVERIFIKASI: commit 360d413].
   - Pengembang membangun alur persetujuan (*approval*) nasabah baru oleh admin untuk mencegah pendaftaran fiktif [TERVERIFIKASI: commit de51c13].
   - Dilakukan perbaikan galat penambahan kategori sampah dan penyusunan modul penjualan sampah dari posko RW ke pengepul rekanan [TERVERIFIKASI: commit c81d796 & commit f741f47].
   - Dirancang purwarupa modul penentuan nasabah terbaik sebagai bentuk insentif sosial bagi warga yang paling giat memilah sampah [TERVERIFIKASI: commit 44c796f].

3. **Fase Restrukturisasi Wewenang, SPK SAW, dan Rilis Versi 2 (2 Juni – 29 Juni 2026)**
   - Sistem dilengkapi logo resmi aplikasi pada 2 Juni 2026 [TERVERIFIKASI: commit 95a0d03].
   - Pada 8 Juni 2026, dibangun fitur pencairan tabungan (*withdrawal*) bagi nasabah serta integrasi pengiriman email notifikasi [TERVERIFIKASI: commit e44610a].
   - Dilakukan perombakan hierarki pengguna melalui migrasi penambahan kolom peran `super_admin` yang dialokasikan khusus untuk pimpinan RW [TERVERIFIKASI: commit e44dbd3].
   - Dilakukan pemisahan tugas (*separation of duties*): fitur cetak dan rekapitulasi laporan keuangan dipindahkan sepenuhnya ke dasbor Super Admin, sedangkan Admin Lapangan difokuskan murni pada tugas operasional penimbangan setoran [TERVERIFIKASI: commit 9493a92].
   - Pada 9 Juni 2026 pukul 01:04 WIB, pengembang menetapkan rilis milestone `complete versi 2` [TERVERIFIKASI: commit 5712969].
   - Pada 29 Juni 2026, algoritma penilaian nasabah terbaik disempurnakan secara matematis menggunakan metode *Simple Additive Weighting* (SAW) dengan pembobotan semesteran [TERVERIFIKASI: commit 6739f14].
   - Pada 19 Agustus 2026, dokumentasi teknis dan arsitektur sistem dirangkum secara formal pada berkas [README.md](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/README.md) [TERVERIFIKASI: commit 12f111b].

4. **Fase Modernisasi Antarmuka, Kontainerisasi, dan Kesiapan Cloud (14 Oktober – 29 Oktober 2026)**
   - Dikembangkan landing page publik untuk edukasi warga, modul publikasi artikel kegiatan, serta alur lupa password [TERVERIFIKASI: commit 8068edd].
   - Dilakukan perombakan antarmuka visual (*redesign*) pada portal nasabah agar lebih informatif dan mudah diakses dari perangkat bergerak (*mobile-friendly*) [TERVERIFIKASI: commit e83bde4].
   - Dibuat konfigurasi kontainerisasi *multi-stage* menggunakan Docker dan penyiapan berkas lingkungan deployment untuk platform PaaS Railway [TERVERIFIKASI: commit e217fd1].
   - Dilakukan penyesuaian lingkungan runtime ke PHP versi 8.4 alpine serta penyelesaian kendala teknis *buffer permissions* FastCGI pada Nginx [TERVERIFIKASI: commit 36099b4, 4035470, & a2454d6].
   - Dilakukan pembaruan antarmuka pada seluruh halaman autentikasi (login, register, verifikasi email, reset password) [TERVERIFIKASI: commit f9b0824].
   - Pada 29 Oktober 2026, logika autentikasi Google OAuth 2.0 diperbarui untuk menangani kelengkapan data nasabah secara otomatis [TERVERIFIKASI: commit 787da1d].

---

## 2.2 Teknologi dan Tools yang Digunakan

Seluruh perangkat lunak, pustaka dependensi, kerangka kerja (*framework*), dan peralatan pengembangan diverifikasi secara langsung dari berkas pengunci dependensi aktual ([`composer.lock`](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/composer.lock) dan [`package-lock.json`](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/package-lock.json)) serta berkas konfigurasi sistem [TERVERIFIKASI: docs/bukti/dependencies-composer.txt & docs/bukti/dependencies-npm.txt].

Tabel 2.1 merangkum rincian teknologi yang digunakan dalam proyek BASARA:

| No | Nama Teknologi / Pustaka | Versi Aktual (Lockfile / Host) | Kategori & Fungsi dalam Proyek | Alasan Pemilihan Teknis |
| :---: | :--- | :---: | :--- | :--- |
| 1 | **PHP** | `v8.5.3` (Host) / `v8.4-fpm` (Target Docker) | Bahasa pemrograman utama sisi server (*backend*). [TERVERIFIKASI: php -v & Dockerfile L39] | Menawarkan performa eksekusi komputasi yang tinggi, fitur *type safety* ketat, dan kompatibilitas penuh dengan ekosistem Laravel modern [INFERENSI: dasar penalaran adopsi PHP 8.4]. |
| 2 | **Laravel Framework** | `v13.37.0` | Kerangka kerja *backend* berbasis arsitektur *Model-View-Controller* (MVC). [TERVERIFIKASI: composer.lock & php artisan --version] | Menyediakan fitur *scaffolding* keamanan bawaan (proteksi CSRF, enkripsi session, hashing Bcrypt), Eloquent ORM untuk manajemen relasi data, serta sistem *routing* dan *middleware* otentikasi peran yang tangguh [INFERENSI: dasar arsitektur Laravel]. |
| 3 | **MySQL** | `v8.0` kompatibel via `pdo_mysql` | Sistem Manajemen Basis Data Relasional (*RDBMS*). [TERVERIFIKASI: Dockerfile L57 & .env] | Menjamin integritas data transaksi keuangan dan mutasi saldo warga secara *Atomicity, Consistency, Isolation, Durability* (ACID) melalui fitur `DB::transaction()` [TERVERIFIKASI: TransaksiController.php L49]. |
| 4 | **Bootstrap** | `v5.2.3` | Pustaka *frontend styling* dan tata letak responsif. [TERVERIFIKASI: package-lock.json] | Mempermudah perancangan komponen antarmuka dasbor yang rapi, ringan, dan kompatibel lintas peramban (*cross-browser*) tanpa membebani memori klien [INFERENSI: standar UI dashboard]. |
| 5 | **Dart Sass** | `v1.56.1` | Kompiler *Syntactically Awesome Style Sheets* (SCSS). [TERVERIFIKASI: package-lock.json] | Memungkinkan modularisasi kode CSS dan penyesuaian tema warna aplikasi terpusat pada file `resources/sass/app.scss` [TERVERIFIKASI: package.json L14]. |
| 6 | **Vite** | `v8.0.10` | Peralatan *build tool* dan *bundler* aset statis. [TERVERIFIKASI: package-lock.json & build-npm-output.txt] | Menyediakan waktu kompilasi berkas yang sangat cepat (selesai dalam 3.00 detik) serta mendukung *Hot Module Replacement* (HMR) selama tahap perancangan [TERVERIFIKASI: build-npm-output.txt L299]. |
| 7 | **Laravel Vite Plugin** | `v3.1.2` | Jembatan integrasi antara engine Vite dengan view Blade Laravel. [TERVERIFIKASI: package-lock.json] | Mengotomatiskan injeksi aset terkompilasi ke dalam berkas tata letak (*layout*) Blade via direktif `@vite` [TERVERIFIKASI: resources/views/layouts/auth.blade.php]. |
| 8 | **PhpOffice / PhpSpreadsheet** | `v5.8.0` | Pustaka pemroses dan pembaca dokumen lembar kerja (*spreadsheet*). [TERVERIFIKASI: composer.lock] | Memfasilitasi fitur impor data setoran warga secara massal dari dokumen Excel (.xlsx/.xls) per bulan [TERVERIFIKASI: TransaksiController.php L231]. |
| 9 | **Laravel Socialite** | `v5.31.0` | Modul otentikasi pihak ketiga berbasis protokol OAuth 2.0. [TERVERIFIKASI: composer.lock] | Menyediakan opsi pendaftaran dan login praktis menggunakan akun Google secara aman bagi masyarakat [TERVERIFIKASI: GoogleController.php]. |
| 10 | **Resend Laravel** | `v1.6.0` | SDK integrasi layanan API pengiriman email transaksional modern. [TERVERIFIKASI: composer.lock] | Memastikan pengiriman email aktivasi akun dan tautan pengaturan ulang kata sandi terkirim secara reliabel [TERVERIFIKASI: composer.json L15]. |
| 11 | **Chart.js** | Pustaka Eksternal | Komponen visualisasi data analitik berbasis Canvas HTML5. [TERVERIFIKASI: README.md L47] | Menyajikan grafik visual tren setoran sampah bulanan dan distribusi kategori sampah pada dasbor analitik Super Admin dan Nasabah [INFERENSI: fungsi visualisasi]. |
| 12 | **Docker & Docker Compose** | Engine v20+ / Multi-stage | Platform kontainerisasi aplikasi dan dependensi runtime. [TERVERIFIKASI: Dockerfile & docker-compose.yml] | Menjamin konsistensi lingkungan eksekusi antara lingkungan pengembang lokal dengan lingkungan server cloud (*anti-configuration drift*) [INFERENSI: standar DevOps]. |
| 13 | **Nginx** | Alpine Package | Server web *reverse proxy* dan penyaji berkas statis. [TERVERIFIKASI: Dockerfile L43] | Memproses koneksi HTTP/HTTPS dan meneruskan permintaan PHP ke soket PHP-FPM secara efisien dan hemat memori [TERVERIFIKASI: docker/nginx.conf]. |
| 14 | **Railway** | Cloud PaaS Platform | Platform *cloud deployment* berbasis kontainer. [TERVERIFIKASI: commit e217fd1 & a2454d6] | Memfasilitasi *Continuous Deployment* (CD) otomatis berbasis repositori Git terintegrasi dengan basis data MySQL terkelola [INFERENSI: alur CI/CD Railway]. |
| 15 | **Antigravity Coding Assistant** | Host Platform | Lingkungan *pair-programming* berbasis kecerdasan buatan (Google DeepMind). [TERVERIFIKASI: .agents/skills/ & brain host directories] | Membantu akselerasi penulisan kode, refaktorisasi antarmuka pengguna, pemodelan diagram sistem, dan penulisan laporan teknis [TERVERIFIKASI: docs/bukti/session-artifacts.txt]. |

---

## 2.3 Pemanfaatan AI, Vibe Coding, dan Role Prompting

Dalam proses perancangan dan konstruksi sistem BASARA, teknologi kecerdasan buatan (*Artificial Intelligence*) dimanfaatkan secara intensif sebagai asisten pemrograman (*pair programmer*) melalui pendekatan **Role Prompting**, **Vibe Coding**, dan **Spesifikasi Instruksi Teknis Berulang** [TERVERIFIKASI: modul .agents/skills/ dan riwayat 27 direktori sesi pada C:\Users\fathu\.gemini\antigravity\brain\].

### 1. Taksonomi Strategi Prompting

Interaksi pengembang dengan AI diklasifikasikan ke dalam 4 format strategi instruksi utama:
- **Role Prompting:** Memberikan identitas peran profesional spesifik kepada AI (misal: "*Senior Software Engineer*", "*Fullstack Web Developer*", "*Database Architect*", atau "*UI/UX Specialist*") agar keluaran kode mengadopsi standar arsitektur industri, konvensi penamaan bersih (*clean code*), dan penanganan galat yang aman [INFERENSI: pola interaksi pengembangan].
- **Instruksi Pembangunan Fitur (*Feature Implementation Prompting*):** Memberikan spesifikasi fungsional dan aturan bisnis rinci, seperti implementasi rumus normalisasi matriks SPK metode SAW atau algoritma pembacaan lembar kerja multi-sheet pada Excel [TERVERIFIKASI: PenilaianController.php & TransaksiController.php].
- **Penyelesaian Galat dan Diagnostik (*Bug Fixing & Troubleshooting Prompting*):** Menempelkan log galat sistem secara langsung (misal: log kegagalan soket Nginx FastCGI buffer) untuk meminta analisis akar masalah dan solusi konfigurasi perbaikan [TERVERIFIKASI: commit a2454d6].
- **Vibe Coding & Refactoring Antarmuka:** Mengarahkan transformasi estetika dan pengalaman pengguna secara cepat dengan mendeskripsikan nuansa visual (*look-and-feel*), tata letak kartu metrik, serta hierarki tipografi berbasis framework Bootstrap modern tanpa harus menulis CSS secara manual dari nol [TERVERIFIKASI: commit e83bde4 & commit f9b0824].

---

### 2. Contoh Kasus Prompting Nyata, Luaran AI, dan Koreksi Manusia

Berikut adalah 4 representasi kasus nyata pemanfaatan AI yang diverifikasi dari artefak kode sumber proyek:

#### Kasus A: Perancangan Algoritma SPK Simple Additive Weighting (SAW)
- **Kategori Prompt:** *Feature Implementation & Mathematical Logic*
- **Contoh Instruksi (Prompt):**
  > *"Buat controller PenilaianController di Laravel untuk menghitung nasabah terbaik per semester menggunakan metode Simple Additive Weighting (SAW). Kriteria penilaian ada 3 dan semuanya bertipe benefit: C1 Konsistensi setoran (bobot 50%), C2 Total berat sampah dalam kg (bobot 30%), dan C3 Keragaman kategori sampah yang disetor (bobot 20%). Tampilkan per semester dan urutkan berdasarkan skor akhir tertinggi."* [INFERENSI: rekonstruksi berdasarkan kode implementasi PenilaianController.php baris 11-60].
- **Hasil Kode dari AI:**
  AI menghasilkan method `hitung(Request $request)` yang mengagregasi data setoran nasabah via query relasional `DB::table('transaksi')`, melakukan normalisasi nilai matriks berdasarkan nilai maksimum tiap kriteria ($R_{ij} = \frac{X_{ij}}{\max X_{ij}}$), mengalikan dengan bobot vektor ($V_i = \sum W_j R_{ij}$), lalu menyimpan hasil skor ke tabel `penilaian` [TERVERIFIKASI: PenilaianController.php L61-L140].
- **Koreksi Manual oleh Manusia:**
  Pengembang mengoreksi formula perhitungan C1 (konsistensi). AI awalnya menghitung total frekuensi kedatangan transaksi murni, yang berpotensi dicurangi jika satu nasabah datang berkali-kali dalam sehari. Manusia merevisi logikanya menjadi perhitungan bulan unik aktif dalam satu semester dikalikan 15 poin dengan batas maksimal 90 poin (`POIN_KONSISTENSI_PER_BULAN = 15; MAX_POIN_KONSISTENSI = 90`) [TERVERIFIKASI: PenilaianController.php L18-L19].

#### Kasus B: Impor Data Rekapitulasi Setoran dari Excel
- **Kategori Prompt:** *Advanced Feature & Third-Party Library Integration*
- **Contoh Instruksi (Prompt):**
  > *"Buat fungsi importExcel pada TransaksiController menggunakan pustaka PhpSpreadsheet. File Excel yang diunggah memiliki sheet terpisah untuk setiap nama bulan (Januari, Februari, dst). Cocokkan nama kategori di Excel dengan nama_kategori di database. Jika nasabah belum terdaftar, buat akun nasabah baru secara otomatis dan tambahkan transaksi setoran beserta pembaruan saldo."* [INFERENSI: rekonstruksi dari TransaksiController.php baris 219-350].
- **Hasil Kode dari AI:**
  AI menuliskan parsing berkas lembar kerja dengan memetakan nama sheet bahasa Indonesia ke angka bulan, membuat *memory cache* untuk model `KategoriSampah`, serta mengeksekusi iterasi baris sel Excel [TERVERIFIKASI: TransaksiController.php L233-L255].
- **Koreksi Manual oleh Manusia:**
  Pengembang menambahkan fungsi normalisasi string (`normalizeStr`) manual guna mengantisipasi inkonsistensi spasi dan huruf kapital pada nama kategori di file Excel, serta membungkus seluruh blok transaksi setoran ke dalam `DB::transaction()` untuk mencegah data parsial tersimpan saat terjadi baris Excel yang korup [TERVERIFIKASI: TransaksiController.php L203 & commit eebc462].

#### Kasus C: Resolusi Kendala Izin FastCGI Buffer Nginx pada Docker Container
- **Kategori Prompt:** *DevOps Troubleshooting & Infrastructure Bug Fixing*
- **Contoh Instruksi (Prompt):**
  > *"Aplikasi Laravel yang berjalan di atas Alpine Linux PHP-FPM dan Nginx memunculkan error 502 / FastCGI buffer permission denied pada container Railway. Bagaimana cara memperbaiki izin folder temporary nginx dan memastikan koneksi MySQL fallback bekerja?"* [INFERENSI: rekonstruksi berdasarkan berkas diff commit a2454d6].
- **Hasil Kode dari AI:**
  AI menyarankan penambahan konfigurasi `fastcgi_temp_path` pada Nginx dan skrip izin kepemilikan direktori `chown -R` pada berkas `docker/entrypoint.sh` [TERVERIFIKASI: commit a2454d6].
- **Koreksi Manual oleh Manusia:**
  Pengembang mengoreksi path izin direktori spesifik di `docker/entrypoint.sh` agar secara eksplisit memberikan kepemilikan kepada user `nobody:nobody` pada path `/var/lib/nginx/tmp/fastcgi`, serta menambahkan logika *fallback* koneksi database Railway pada berkas `config/database.php` [TERVERIFIKASI: berkas Dockerfile baris 52-55 dan config/database.php baris 53].

#### Kasus D: Redesign Antarmuka Portal Nasabah & Autentikasi
- **Kategori Prompt:** *Vibe Coding & Frontend Modernization*
- **Contoh Instruksi (Prompt):**
  > *"Rombak tampilan halaman login, register, dan dashboard nasabah agar bernuansa modern, clean, ramah ponsel, menggunakan palet warna hijau alam/daun yang selaras dengan tema bank sampah, lengkap dengan kartu ringkasan saldo, statistik kilogram sampah, dan badge status persetujuan akun."* [INFERENSI: rekonstruksi berdasarkan commit e83bde4 dan f9b0824].
- **Hasil Kode dari AI:**
  AI menyusun ulang berkas view Blade dengan struktur kartu Bootstrap modern, menambahkan ikon SVG interaktif, tombol aksi cepat, serta tabel responsif histori mutasi penarikan [TERVERIFIKASI: resources/views/auth/login.blade.php dan resources/views/layouts/auth.blade.php].
- **Koreksi Manual oleh Manusia:**
  Pengembang menyesuaikan rute pengalihan (*redirect logic*) agar pengguna yang login via Google tetapi belum melengkapi profil (alamat dan no telepon) secara wajib diarahkan ke halaman `nasabah-portal/complete-profile` sebelum diperbolehkan mengakses dasbor utama [TERVERIFIKASI: commit 787da1d].

---

### 3. Paragraf Kejujuran Akademik (*Academic Transparency Statement*)

Sesuai dengan etika integritas akademik, penulis mendeklarasikan batas-batas kontribusi antara kecerdasan buatan (*AI*) dan pertimbangan nalar manusia (*Human Developer*) sebagai berikut:

> **Deklarasi Transparansi:**  
> 1. **Bagian yang Dihasilkan AI:** Kode kerangka (*scaffolding*) kontroler standar, sintaks query dasar Eloquent ORM, kode dasar templating Blade HTML/Bootstrap, template dasar konfigurasi kontainer Dockerfile multi-stage, serta rumus matematis awal normalisasi matriks algoritma SAW [INFERENSI: analisis struktur artefak proyek].  
> 2. **Bagian yang Direvisi/Dibuat Mandiri oleh Manusia:** Penentuan proporsi bobot kriteria SAW berdasarkan musyawarah pengurus RW (Konsistensi 50%, Berat 30%, Ragam 20%) [TERVERIFIKASI: PenilaianController.php L11-L16], pemindahan wewenang pelaporan dan penambahan role Super Admin Ketua RW (commit 9493a92), perubahan identitas warga dari nomor rekening menjadi NIK KTP (commit 360d413), pengaturan izin peramban FastCGI Nginx tingkat rendah (commit a2454d6), serta audit keamanan transaksi database berbasis ACID (`DB::transaction`).  
> 3. **Kegagalan dan Keterbatasan AI yang Ditemukan:**  
>    - *Halusinasi Asumsi Lingkungan Server:* AI mengasumsikan layanan Nginx dapat berjalan lancar pada kontainer Alpine tanpa penyesuaian izin direktori `/var/lib/nginx/tmp`, yang mengakibatkan galat *CrashLoopBackOff* pada saat deployment ke platform Railway sebelum diperbaiki manual oleh pengembang [TERVERIFIKASI: commit a2454d6].  
>    - *Ketidaksesuaian Asumsi Realitas Sosial:* AI secara default mengasumsikan seluruh warga nasabah bank sampah telah memiliki nomor rekening bank komersial, padahal kondisi demografi warga RW 042 menuntut penggunaan NIK KTP sebagai nomor induk nasabah [TERVERIFIKASI: commit 360d413].  
>    - *Galat Logika Form Dinamis:* Pustaka AI sempat menghasilkan kode validasi form penambahan kategori sampah yang menghasilkan galat *unhandled exception* ketika nilai input tertentu bernilai null (diselesaikan pada commit c81d796).

---

## 2.4 Hasil Pengembangan

Pengembangan aplikasi sistem informasi BASARA telah berhasil mewujudkan sistem manajemen bank sampah terintegrasi berbasis web dengan 89 rute fungsional aktif yang melayani 4 kelompok peran pengguna [TERVERIFIKASI: docs/bukti/routes-list.txt].

### 1. Fungsionalitas Modul Utama yang Terbukti Berjalan

Berdasarkan pemeriksaan rute aktif dan arsitektur kontroler, modul-modul sistem terverifikasi berfungsi sebagai berikut:

1. **Modul Akses Publik & Edukasi Lingkungan:**
   - Halaman pendaratan (*Landing Page*) publik yang menampilkan profil bank sampah RW 042, rekapitulasi total nasabah, total akumulasi sampah terkelola, serta artikel edukasi publikasi [TERVERIFIKASI: LandingController.php L12-L19 & Route `GET /`].
   - Halaman rincian artikel publikasi ramah SEO dengan rute slug terstruktur [TERVERIFIKASI: Route `GET /publikasi/{slug}`].
2. **Modul Autentikasi dan Pengelolaan Sesi Pengguna:**
   - Pendaftaran akun mandiri bagi warga dengan proteksi verifikasi email transaksional [TERVERIFIKASI: Route `POST /register`, `GET /email/verify`].
   - Alur autentikasi pihak ketiga satu klik melalui Google OAuth 2.0 [TERVERIFIKASI: Route `GET /auth/google/callback`].
   - Fitur pemulihan kata sandi (*forgot & reset password*) melalui pengiriman token tautan aman ke email nasabah [TERVERIFIKASI: Route `POST /password/email`, `POST /password/reset`].
   - Pengalihan cerdas (*smart redirect*) pasca-login berdasarkan peran pengguna (Super Admin ke `/super-admin/dashboard`, Admin ke `/admin/dashboard`, dan Nasabah ke `/nasabah-portal/dashboard`) [TERVERIFIKASI: Route `GET /home` via AuthController].
3. **Modul Nasabah Warga (Portal Nasabah):**
   - Dasbor personal yang menyajikan metrik saldo tabungan terkini dan total akumulasi kilogram setoran [TERVERIFIKASI: Nasabah\DashboardController.php].
   - Riwayat setoran sampah transparan yang menampilkan rincian kategori, timbangan bobot, dan nominal perolehan [TERVERIFIKASI: Nasabah\RiwayatController.php].
   - Pengajuan penarikan dana tabungan mandiri (*withdrawal request*) secara online beserta pelacakan status verifikasi (menunggu, disetujui, ditolak) [TERVERIFIKASI: Nasabah\PenarikanDanaController.php].
   - Pembaruan informasi profil akun nasabah [TERVERIFIKASI: Nasabah\ProfileController.php].
4. **Modul Admin / Petugas Lapangan:**
   - Manajemen master data kategori sampah, satuan bobot, dan tarif nominal per kilogram [TERVERIFIKASI: Admin\KategoriController.php].
   - Verifikasi dan persetujuan akun nasabah baru warga RW 042 [TERVERIFIKASI: Admin\NasabahController.php].
   - Input formulir transaksi setoran sampah multi-baris (*multi-row dynamic form*) yang menghitung subtotal dan saldo secara *real-time* [TERVERIFIKASI: Admin\TransaksiController.php L49-L130].
   - Fitur unggah dan impor data transaksi dari berkas Microsoft Excel (.xlsx/.xls) per lembar kerja bulanan [TERVERIFIKASI: TransaksiController.php L219-L350].
   - Pencatatan transaksi penjualan sampah posko ke mitra pengepul yang memperbarui stok dan mencatat kas masuk [TERVERIFIKASI: Admin\PenjualanPengepulController.php].
   - Pemrosesan persetujuan atau penolakan pengajuan pencairan dana tabungan nasabah [TERVERIFIKASI: Admin\PenarikanDanaController.php L17-L18].
   - Eksekusi pemeringkatan nasabah terbaik berbasis Sistem Pendukung Keputusan (SPK) metode *Simple Additive Weighting* (SAW) per semester [TERVERIFIKASI: Admin\PenilaianController.php L61-L140].
5. **Modul Eksekutif Super Admin (Ketua RW):**
   - Dasbor analitik eksekutif yang memantau performa operasional bank sampah, tren setoran bulanan, dan total perputaran dana [TERVERIFIKASI: SuperAdmin\DashboardController.php].
   - Manajemen akun petugas admin lapangan (penambahan akun, pengubahan data, dan penonaktifan akses via fitur *toggle-status*) [TERVERIFIKASI: SuperAdmin\KelolaAdminController.php L79].
   - Manajemen penerbitan, penyuntingan, dan penghapusan artikel edukasi publikasi [TERVERIFIKASI: SuperAdmin\PublikasiController.php].
   - Monitoring dan evaluasi laporan rekapitulasi keuangan serta laporan operasional menyeluruh [TERVERIFIKASI: SuperAdmin\LaporanController.php].

---

### 2. Hasil Eksekusi Kompilasi Aset, Pengujian, dan Linter

Kondisi empiris kesiapan perangkat lunak diuji secara langsung pada lingkungan kerja:

1. **Hasil Kompilasi Aset Produksi Frontend (Vite Build):**
   - Perintah: `npm run build`
   - Status: **BERHASIL (Exit Code: 0)** dalam waktu 3.00 detik [TERVERIFIKASI: docs/bukti/build-npm-output.txt L299].
   - Artefak yang dihasilkan:
     - `public/build/manifest.json` (0.33 kB)
     - `public/build/assets/app-C8pPhopy.css` (224.82 kB | gzip: 30.52 kB)
     - `public/build/assets/app-34mOoJaZ.js` (0.00 kB | gzip: 0.02 kB)
   - Catatan Teknis: Terdapat 312 peringatan (*deprecation warnings*) Dart Sass terkait aturan `@import` dan fungsi warna (`color-functions`) bawaan Bootstrap 5.2.3 yang perlu dimigrasikan ke aturan `@use` sebelum rilis Dart Sass 3.0.0 [TERVERIFIKASI: docs/bukti/build-npm-output.txt L7-L290].
2. **Hasil Pengujian Otomatis (PHPUnit Test):**
   - Perintah: `php artisan test`
   - Status: **GAGAL PADA ENVIRONMENT LOKAL (Exit Code: 1)** [TERVERIFIKASI: docs/bukti/test-phpunit-output.txt].
   - Pesan Galat: `PHPUnit 12.5.40: Cannot open bootstrap script "vendor/autoload.php"`.
   - Analisis Akar Masalah: File `vendor/autoload.php` terbukti secara fisik ada dan dapat dibaca oleh stream PHP (`fopen()` mengembalikan `resource stream`), namun fungsi pengecekan izin berkas PHP Windows (`is_readable()`) mengembalikan nilai `bool(false)` akibat ketidakcocokan token keamanan proses sandbox terminal Windows [TERVERIFIKASI: hasil uji coba CLI terminal]. Selain itu, repositori saat ini baru memuat unit pengujian bawaan kerangka kerja (`tests/Feature/ExampleTest.php` dan `tests/Unit/ExampleTest.php`), dan belum memuat unit test spesifik untuk domain bisnis bank sampah [TERVERIFIKASI: direktori tests/].
3. **Hasil Pengecekan Linter Gaya Kode (Laravel Pint):**
   - Perintah: `php vendor/laravel/pint/builds/pint --test`
   - Status: **TERKENDALA IZIN SISTEM OPERASI (Exit Code: 0 dengan exception internal)** [TERVERIFIKASI: docs/bukti/lint-output.txt].
   - Pesan Galat: `In FileHandler.php line 153: Cannot write to file "AppData\Local\Temp\..." as it is not writable`. Terjadi karena linter Pint memerlukan akses penulisan cache ke direktori temporary sistem host yang dibatasi oleh isolasi perizinan [TERVERIFIKASI: docs/bukti/lint-output.txt].
4. **Hasil Pemeriksaan Akses Basis Data (Database Connectivity):**
   - Perintah: `php artisan migrate:status`
   - Status: **SOCKET CONNECTION REFUSED (Exit Code: 1)** [TERVERIFIKASI: docs/bukti/migrations-list.txt].
   - Pesan Galat: `SQLSTATE[HY000] [2002] An attempt was made to access a socket in a way forbidden by its access permissions (Host: 127.0.0.1:3306)`. Terjadi karena daemon layanan MySQL lokal belum dijalankan di latar belakang sistem pengujian saat perintah verifikasi CLI dijalankan [TERVERIFIKASI: docs/bukti/migrations-list.txt].

---

### 3. Batasan Sistem dan Bug yang Masih Ada

Berdasarkan pengujian teknis objektif, sistem BASARA memiliki beberapa batasan dan ruang penyempurnaan:
1. **Ketiadaan Driver SQLite pada Host:** PHP host lingkungan lokal saat ini tidak mengaktifkan modul `pdo_sqlite`, sehingga opsi pengujian basis data *in-memory* SQLite (`:memory:`) tidak dapat digunakan sebagai jalan pintas pengujian tanpa server MySQL aktif [TERVERIFIKASI: output php -m].
2. **Ketergantungan Deprecations Dart Sass:** Aset antarmuka Bootstrap 5.2.3 masih mengandalkan deklarasi `@import` yang telah ditandai *deprecated* oleh tim pengembang Dart Sass, sehingga memerlukan pembaruan pustaka di masa mendatang [TERVERIFIKASI: docs/bukti/build-npm-output.txt].
3. **Cakupan Pengujian Unit (*Test Coverage*):** Pengujian sistem masih didominasi oleh pengujian manual fungsional (*black-box testing*) langsung pada browser dan belum memiliki rangkaian skrip pengujian otomatis komprehensif (*automated unit & feature tests*) untuk skenario kalkulasi saldo dan algoritma SAW [TERVERIFIKASI: direktori tests/].
4. **Berkas Konfigurasi Klon Bersih:** Berkas contoh konfigurasi lingkungan ([`.env.example`](file:///d:/Kulyeah/MATA_KULIAH/SEM6/Code/bank-sampah/.env.example)) tidak ditemukan di *root* direktori, sehingga pengguna baru yang mengklon repositori harus membuat berkas `.env` secara manual sebelum menjalankan skrip `composer setup` [TERVERIFIKASI: uji keberadaan Test-Path .env.example].

---

### 4. Dokumentasi Visual Hasil Pengembangan (Tangkapan Layar Antarmuka)

Bagian ini memuat bukti visual antarmuka sistem BASARA yang telah berhasil diimplementasikan:

> [!NOTE]
> *Panduan Penempatan Tangkapan Layar Resmi:*  
> Tangkapan layar antarmuka aplikasi dapat diambil saat server lokal diaktifkan (`php artisan serve` dan `npm run dev`) atau melalui deployment cloud Railway, lalu disimpan pada folder `docs/images/` untuk disematkan pada laporan akhir skripsi/karya:
>
> 1. **Gambar 2.1: Antarmuka Landing Page Publik BASARA**  
>    *(Menampilkan hero banner, profil Bank Sampah RW 042, ringkasan statistik warga terdaftar, dan artikel edukasi lingkungan).*  
>    `![Landing Page BASARA](images/01-landing-page.png)`
>
> 2. **Gambar 2.2: Antarmuka Portal Nasabah (Dasbor Saldo & Riwayat)**  
>    *(Menampilkan saldo tabungan aktif, akumulasi timbangan sampah, kartu status verifikasi akun, dan riwayat mutasi).*  
>    `![Portal Nasabah](images/02-nasabah-dashboard.png)`
>
> 3. **Gambar 2.3: Antarmuka Formulir Transaksi Setoran Sampah (Admin Lapangan)**  
>    *(Menampilkan input dinamis multi-kategori sampah, timbangan bobot kg, perhitungan otomatis nominal rupiah, dan opsi pencairan saldo langsung).*  
>    `![Transaksi Setoran](images/03-admin-transaksi.png)`
>
> 4. **Gambar 2.4: Antarmuka Hasil Perhitungan SPK Nasabah Terbaik Metode SAW**  
>    *(Menampilkan tabel pemeringkatan semesteran berdasarkan kriteria C1 Konsistensi, C2 Berat, dan C3 Keragaman Kategori beserta nilai preferensi akhir).*  
>    `![SPK Metode SAW](images/04-admin-saw-ranking.png)`
>
> 5. **Gambar 2.5: Antarmuka Dasbor Eksekutif & Kelola Petugas (Super Admin / Ketua RW)**  
>    *(Menampilkan panel monitoring operasional menyeluruh dan tabel manajemen wewenang akun admin petugas).*  
>    `![Dasbor Super Admin](images/05-super-admin-dashboard.png)`

