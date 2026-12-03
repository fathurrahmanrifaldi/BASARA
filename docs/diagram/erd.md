# Perancangan Entity Relationship Diagram (ERD) — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Entity Relationship Diagram (ERD)** beserta **Kamus Data (*Data Dictionary*)** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis database relasional **MySQL**.

---

## 1. Pengantar Entity Relationship Diagram (ERD)

**Entity Relationship Diagram (ERD)** adalah pemodelan konseptual dan logikal basis data yang menggambarkan struktur penyimpanan data, entitas, atribut (beserta *Primary Key* dan *Foreign Key*), serta derajat relasi (*kardinalitas/multiplisitas*) antar-entitas dalam sistem informasi.

Dalam sistem BASARA, perancangan basis data berfokus pada **9 entitas domain utama**:
1. `users` : Menyimpan kredensial otentikasi, peran (*Super Admin*, *Admin*, *Nasabah*), dan status akun.
2. `nasabah` : Menyimpan data profil warga RW 042 terdaftar dan saldo tabungan terkini.
3. `kategori_sampah` : Master data klasifikasi jenis sampah, satuan, dan tarif nominal per kilogram.
4. `transaksi` : Header transaksi pencatatan setoran sampah oleh warga.
5. `detail_transaksi` : Rincian item setoran per kategori sampah, bobot (kg), dan nilai rupiah.
6. `penarikan_dana` : Riwayat pengajuan pencairan saldo tabungan nasabah beserta status persetujuan.
7. `penilaian` : Data kalkulasi SPK metode *Simple Additive Weighting* (SAW) per semester per nasabah.
8. `penjualan_pengepul` : Pencatatan penjualan sampah dari posko bank sampah ke pihak pengepul/mitra.
9. `publikasi` : Artikel edukasi lingkungan, pengumuman jadwal, dan berita kegiatan bank sampah.

> *Catatan Akademis:* Tabel infrastruktur bawaan framework Laravel (seperti `cache`, `jobs`, `failed_jobs`, `sessions`, dan `password_reset_tokens`) berperan sebagai tabel utilitas sistem dan dipisahkan dari diagram model bisnis inti (*Business Domain ERD*).

---

## 2. Diagram ERD (Notasi Crow's Foot — Mermaid)

```mermaid
erDiagram
    USERS ||--o| NASABAH : "memiliki profil (1:0..1)"
    USERS ||--o{ TRANSAKSI : "mencatat (1:N)"
    USERS ||--o{ PENJUALAN_PENGEPUL : "menginput (1:N)"
    USERS ||--o{ PENARIKAN_DANA : "memverifikasi (1:N)"
    USERS ||--o{ PUBLIKASI : "menerbitkan (1:N)"

    NASABAH ||--o{ TRANSAKSI : "melakukan setoran (1:N)"
    NASABAH ||--o{ PENARIKAN_DANA : "mengajukan penarikan (1:N)"
    NASABAH ||--o{ PENILAIAN : "dievaluasi kinerjanya (1:N)"

    TRANSAKSI ||--|{ DETAIL_TRANSAKSI : "tersusun atas (1:1..N)"
    KATEGORI_SAMPAH ||--o{ DETAIL_TRANSAKSI : "diklasifikasikan (1:N)"

    TRANSAKSI |o--o| PENARIKAN_DANA : "opsional pencairan instan (0..1:0..1)"

    USERS {
        bigint id PK
        varchar name
        varchar email UK
        varchar password
        enum role
        enum status
        varchar google_id
        timestamp email_verified_at
        timestamp created_at
        timestamp updated_at
    }

    NASABAH {
        bigint id PK
        bigint user_id FK
        varchar alamat
        varchar no_hp
        decimal saldo
        timestamp created_at
        timestamp updated_at
    }

    KATEGORI_SAMPAH {
        bigint id PK
        varchar nama_kategori
        enum jenis
        decimal harga_per_kg
        text keterangan
        timestamp created_at
        timestamp updated_at
    }

    TRANSAKSI {
        bigint id PK
        bigint nasabah_id FK
        bigint admin_id FK
        date tanggal
        decimal total_nilai
        text catatan
        timestamp created_at
        timestamp updated_at
    }

    DETAIL_TRANSAKSI {
        bigint id PK
        bigint transaksi_id FK
        bigint kategori_id FK
        decimal berat_kg
        decimal nilai
        timestamp created_at
        timestamp updated_at
    }

    PENARIKAN_DANA {
        bigint id PK
        bigint nasabah_id FK
        decimal jumlah
        enum jenis
        date tanggal_diminta
        date tanggal_pencairan
        text catatan_nasabah
        enum status
        text catatan_admin
        bigint diproses_oleh FK
        bigint transaksi_id FK
        timestamp created_at
        timestamp updated_at
    }

    PENILAIAN {
        bigint id PK
        bigint nasabah_id FK
        tinyint semester
        int tahun
        decimal konsistensi
        decimal total_berat
        decimal keragaman_kategori
        decimal tren_pertumbuhan
        decimal norm_konsistensi
        decimal norm_total_berat
        decimal norm_keragaman
        decimal norm_tren
        decimal skor
        varchar predikat
        timestamp created_at
        timestamp updated_at
    }

    PENJUALAN_PENGEPUL {
        bigint id PK
        date tanggal_jual
        decimal total_uang
        text catatan
        bigint admin_id FK
        timestamp created_at
        timestamp updated_at
    }

    PUBLIKASI {
        bigint id PK
        varchar judul
        varchar slug UK
        text ringkasan
        longtext konten
        varchar gambar
        enum status
        bigint user_id FK
        timestamp created_at
        timestamp updated_at
    }
```

---

## 3. Matriks Relasi dan Kardinalitas Antar-Entitas

| Entitas Asal | Entitas Tujuan | Derajat Relasi | Foreign Key | Keterangan Relasi Bisnis |
| :--- | :--- | :---: | :--- | :--- |
| `users` | `nasabah` | $1 : 0..1$ | `nasabah.user_id` | Satu akun pengguna memiliki maksimal 1 profil nasabah (khusus role nasabah). |
| `users` | `transaksi` | $1 : N$ | `transaksi.admin_id` | Satu petugas admin dapat mencatat banyak transaksi setoran sampah. |
| `users` | `penjualan_pengepul`| $1 : N$ | `penjualan_pengepul.admin_id` | Satu petugas admin dapat menginput banyak transaksi penjualan ke pengepul. |
| `users` | `penarikan_dana` | $1 : N$ | `penarikan_dana.diproses_oleh` | Satu petugas admin dapat memverifikasi banyak pengajuan penarikan dana. |
| `users` | `publikasi` | $1 : N$ | `publikasi.user_id` | Satu pengelola (Super Admin) dapat menulis dan menerbitkan banyak publikasi. |
| `nasabah` | `transaksi` | $1 : N$ | `transaksi.nasabah_id` | Satu nasabah dapat memiliki banyak riwayat transaksi setoran sampah. |
| `nasabah` | `penarikan_dana` | $1 : N$ | `penarikan_dana.nasabah_id` | Satu nasabah dapat melakukan banyak permohonan pencairan saldo tabungan. |
| `nasabah` | `penilaian` | $1 : N$ | `penilaian.nasabah_id` | Satu nasabah memiliki catatan evaluasi kinerja SAW per semester dan per tahun. |
| `transaksi` | `detail_transaksi` | $1 : 1..N$ | `detail_transaksi.transaksi_id` | **Relasi Komposisi (Identifying):** Satu transaksi wajib tersusun atas minimal satu detail sampah. |
| `kategori_sampah`| `detail_transaksi` | $1 : N$ | `detail_transaksi.kategori_id` | Satu kategori sampah dapat tercatat pada banyak baris detail setoran. |
| `transaksi` | `penarikan_dana` | $0..1 : 0..1$ | `penarikan_dana.transaksi_id` | Transaksi setoran dapat terhubung opsional ke penarikan langsung (*instant withdrawal*). |

---

## 4. Kamus Data (*Data Dictionary*)

Berikut adalah spesifikasi struktur fisik tabel basis data pada MySQL:

### 4.1 Tabel: `users`
Menyimpan akun terdaftar untuk autentikasi sistem.
* **Primary Key:** `id`
* **Index / Unique:** `email`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik akun pengguna |
| `name` | VARCHAR(255) | No | - | Nama lengkap pengguna / nama warga |
| `email` | VARCHAR(255) | No | - | Alamat email (unik) untuk login |
| `password` | VARCHAR(255) | No | - | Kata sandi terenkripsi (Bcrypt hash) |
| `role` | ENUM('admin', 'nasabah', 'super_admin') | No | 'nasabah' | Peran pengguna dalam otorisasi RBAC |
| `status` | ENUM('pending', 'approved', 'rejected', 'aktif', 'nonaktif') | No | 'aktif' | Status keaktifan akun pengguna |
| `google_id` | VARCHAR(255) | Yes | NULL | ID unik Google OAuth (jika SSO) |
| `email_verified_at`| TIMESTAMP | Yes | NULL | Tanggal & waktu konfirmasi email |
| `remember_token` | VARCHAR(100) | Yes | NULL | Token sesi persistent login |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan data |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan data |

---

### 4.2 Tabel: `nasabah`
Menyimpan data biodata warga dan saldo tabungan bank sampah.
* **Primary Key:** `id`
* **Foreign Key:** `user_id` $\to$ `users(id)` ON DELETE CASCADE

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik data nasabah |
| `user_id` | BIGINT UNSIGNED | No | - | Relasi ke ID akun pengguna |
| `alamat` | VARCHAR(255) | Yes | NULL | Alamat tempat tinggal nasabah di RW 042 |
| `no_hp` | VARCHAR(15) | Yes | NULL | Nomor kontak WhatsApp/telepon |
| `saldo` | DECIMAL(10,2) | No | 0.00 | Akumulasi saldo tabungan rupiah |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan data |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan data |

---

### 4.3 Tabel: `kategori_sampah`
Menyimpan daftar master sampah yang diterima beserta patokan harga.
* **Primary Key:** `id`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik kategori sampah |
| `nama_kategori` | VARCHAR(255) | No | - | Nama jenis limbah (misal: Kardus, Botol Plastik) |
| `jenis` | ENUM('organik', 'anorganik', 'minyak_bekas', 'tidak_dapat_diolah') | No | - | Klasifikasi tipe penanganan limbah |
| `harga_per_kg` | DECIMAL(8,2) | No | - | Nilai beli/tukar rupiah per 1 kilogram |
| `keterangan` | TEXT | Yes | NULL | Petunjuk teknis pemilahan sampah |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan data |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan data |

---

### 4.4 Tabel: `transaksi`
Menyimpan header kegiatan penyetoran sampah oleh nasabah.
* **Primary Key:** `id`
* **Foreign Key:**
  - `nasabah_id` $\to$ `nasabah(id)` ON DELETE CASCADE
  - `admin_id` $\to$ `users(id)`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik transaksi setoran |
| `nasabah_id` | BIGINT UNSIGNED | No | - | ID nasabah yang melakukan penyetoran |
| `admin_id` | BIGINT UNSIGNED | No | - | ID petugas admin yang melayani setoran |
| `tanggal` | DATE | No | - | Tanggal operasional penimbangan setoran |
| `total_nilai` | DECIMAL(10,2) | No | 0.00 | Total nilai nominal rupiah seluruh setoran |
| `catatan` | TEXT | Yes | NULL | Catatan khusus dari petugas |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pencatatan data |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu modifikasi data |

---

### 4.5 Tabel: `detail_transaksi`
Menyimpan baris rincian jenis sampah dan berat timbangan per transaksi setoran.
* **Primary Key:** `id`
* **Foreign Key:**
  - `transaksi_id` $\to$ `transaksi(id)` ON DELETE CASCADE
  - `kategori_id` $\to$ `kategori_sampah(id)`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik detail transaksi |
| `transaksi_id` | BIGINT UNSIGNED | No | - | ID transaksi induk |
| `kategori_id` | BIGINT UNSIGNED | No | - | ID kategori sampah yang disetor |
| `berat_kg` | DECIMAL(8,2) | No | - | Berat hasil timbangan fisik (kg) |
| `nilai` | DECIMAL(10,2) | No | - | Subtotal nominal rupiah ($\text{berat} \times \text{harga}$) |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan rincian |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu modifikasi rincian |

---

### 4.6 Tabel: `penarikan_dana`
Menyimpan riwayat pengajuan penarikan/pencairan saldo tabungan nasabah.
* **Primary Key:** `id`
* **Foreign Key:**
  - `nasabah_id` $\to$ `nasabah(id)` ON DELETE CASCADE
  - `diproses_oleh` $\to$ `users(id)` ON DELETE SET NULL
  - `transaksi_id` $\to$ `transaksi(id)` ON DELETE SET NULL

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik pengajuan penarikan |
| `nasabah_id` | BIGINT UNSIGNED | No | - | ID nasabah pemohon penarikan |
| `jumlah` | DECIMAL(10,2) | No | - | Nominal dana rupiah yang dicairkan |
| `jenis` | ENUM('segera', 'terjadwal') | No | 'segera' | Tipe pencairan (langsung / terjadwal) |
| `tanggal_diminta` | DATE | No | - | Tanggal permohonan diajukan |
| `tanggal_pencairan`| DATE | Yes | NULL | Tanggal dana diserahkan ke warga |
| `catatan_nasabah` | TEXT | Yes | NULL | Pesan/keterangan dari nasabah |
| `status` | ENUM('menunggu', 'disetujui', 'ditolak') | No | 'menunggu' | Status persetujuan penarikan |
| `catatan_admin` | TEXT | Yes | NULL | Alasan penolakan atau catatan dari admin |
| `diproses_oleh` | BIGINT UNSIGNED | Yes | NULL | ID petugas admin yang memverifikasi |
| `transaksi_id` | BIGINT UNSIGNED | Yes | NULL | ID transaksi setoran jika penarikan langsung |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan pengajuan |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan status |

---

### 4.7 Tabel: `penilaian`
Menyimpan hasil evaluasi kinerja nasabah terbaik menggunakan metode SPK SAW per semester.
* **Primary Key:** `id`
* **Foreign Key:** `nasabah_id` $\to$ `nasabah(id)` ON DELETE CASCADE
* **Unique Key:** `(nasabah_id, semester, tahun)`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik penilaian |
| `nasabah_id` | BIGINT UNSIGNED | No | - | ID nasabah yang dinilai |
| `semester` | TINYINT | No | - | Periode evaluasi (1: Jan-Jun, 2: Jul-Des) |
| `tahun` | INT | No | - | Tahun periode penilaian |
| `konsistensi` | DECIMAL(8,4) | No | 0.0000 | Kriteria $C_1$: Poin aktif setoran (bobot 50%) |
| `total_berat` | DECIMAL(10,3) | No | 0.000 | Kriteria $C_2$: Total akumulasi berat sampah kg (bobot 30%) |
| `keragaman_kategori`| DECIMAL(8,4) | No | 0.0000 | Kriteria $C_3$: Keragaman jenis sampah (bobot 20%) |
| `tren_pertumbuhan` | DECIMAL(10,4) | No | 0.0000 | Atribut historis pertumbuhan |
| `norm_konsistensi` | DECIMAL(8,6) | No | 0.000000 | Hasil normalisasi kriteria $C_1$ ($R_{i1}$) |
| `norm_total_berat` | DECIMAL(8,6) | No | 0.000000 | Hasil normalisasi kriteria $C_2$ ($R_{i2}$) |
| `norm_keragaman` | DECIMAL(8,6) | No | 0.000000 | Hasil normalisasi kriteria $C_3$ ($R_{i3}$) |
| `norm_tren` | DECIMAL(8,6) | No | 0.000000 | Hasil normalisasi tren historis |
| `skor` | DECIMAL(10,6) | No | 0.000000 | Nilai preferensi akhir SAW ($V_i$) |
| `predikat` | VARCHAR(255) | Yes | NULL | Predikat penghargaan (Emas, Perak, Perunggu) |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu eksekusi penilaian |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu update penilaian |

---

### 4.8 Tabel: `penjualan_pengepul`
Menyimpan pencatatan penjualan sampah kolektif dari gudang RW 042 ke pengepul/mitra daur ulang.
* **Primary Key:** `id`
* **Foreign Key:** `admin_id` $\to$ `users(id)`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik penjualan pengepul |
| `tanggal_jual` | DATE | No | - | Tanggal penjualan ke pihak mitra/pengepul |
| `total_uang` | DECIMAL(12,2) | No | - | Total pendapatan tunai yang diterima kas bank |
| `catatan` | TEXT | Yes | NULL | Catatan nama pengepul, armada, atau nomor DO |
| `admin_id` | BIGINT UNSIGNED | No | - | ID petugas admin pencatat transaksi |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pencatatan data |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan data |

---

### 4.9 Tabel: `publikasi`
Menyimpan artikel edukasi, panduan pemilahan sampah, dan informasi kegiatan di landing page.
* **Primary Key:** `id`
* **Foreign Key:** `user_id` $\to$ `users(id)` ON DELETE SET NULL
* **Index / Unique:** `slug`

| Nama Kolom | Tipe Data | Nullable | Default | Keterangan |
| :--- | :--- | :---: | :---: | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Identifier unik publikasi |
| `judul` | VARCHAR(255) | No | - | Judul artikel publikasi |
| `slug` | VARCHAR(255) | No | - | URL friendly string (unik) |
| `ringkasan` | TEXT | Yes | NULL | Cuplikan singkat artikel |
| `konten` | LONGTEXT | No | - | Isi lengkap teks artikel edukasi |
| `gambar` | VARCHAR(255) | Yes | NULL | Path file banner/foto artikel di storage |
| `status` | ENUM('published', 'draft') | No | 'published' | Status visibilitas artikel |
| `user_id` | BIGINT UNSIGNED | Yes | NULL | ID pengelola/penulis artikel |
| `created_at` | TIMESTAMP | Yes | NULL | Waktu pembuatan artikel |
| `updated_at` | TIMESTAMP | Yes | NULL | Waktu pembaruan artikel |

---

## 5. Kode PlantUML (Untuk Ekspor Standar IEEE / Draw.io)

```plantuml
@startuml ERD_BASARA
!define Table(name,desc) class name as "desc" << (T,#FFAAAA) >>
!define primary_key(x) <b><color:DarkBlue>+ x (PK)</color></b>
!define foreign_key(x) <i><color:DarkSlateGray># x (FK)</color></i>
!define unique_key(x) <color:Green>* x (UK)</color>
!define column(x) - x

skinparam monochrome false
skinparam roundcorner 5

entity "users" as users {
  primary_key(id) : BIGINT UNSIGNED
  --
  column(name) : VARCHAR(255)
  unique_key(email) : VARCHAR(255)
  column(password) : VARCHAR(255)
  column(role) : ENUM('admin','nasabah','super_admin')
  column(status) : ENUM('pending','approved','rejected','aktif','nonaktif')
  column(google_id) : VARCHAR(255)
  column(email_verified_at) : TIMESTAMP
  column(remember_token) : VARCHAR(100)
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "nasabah" as nasabah {
  primary_key(id) : BIGINT UNSIGNED
  --
  foreign_key(user_id) : BIGINT UNSIGNED
  column(alamat) : VARCHAR(255)
  column(no_hp) : VARCHAR(15)
  column(saldo) : DECIMAL(10,2)
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "kategori_sampah" as kategori_sampah {
  primary_key(id) : BIGINT UNSIGNED
  --
  column(nama_kategori) : VARCHAR(255)
  column(jenis) : ENUM('organik','anorganik','minyak_bekas','tidak_dapat_diolah')
  column(harga_per_kg) : DECIMAL(8,2)
  column(keterangan) : TEXT
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "transaksi" as transaksi {
  primary_key(id) : BIGINT UNSIGNED
  --
  foreign_key(nasabah_id) : BIGINT UNSIGNED
  foreign_key(admin_id) : BIGINT UNSIGNED
  column(tanggal) : DATE
  column(total_nilai) : DECIMAL(10,2)
  column(catatan) : TEXT
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "detail_transaksi" as detail_transaksi {
  primary_key(id) : BIGINT UNSIGNED
  --
  foreign_key(transaksi_id) : BIGINT UNSIGNED
  foreign_key(kategori_id) : BIGINT UNSIGNED
  column(berat_kg) : DECIMAL(8,2)
  column(nilai) : DECIMAL(10,2)
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "penarikan_dana" as penarikan_dana {
  primary_key(id) : BIGINT UNSIGNED
  --
  foreign_key(nasabah_id) : BIGINT UNSIGNED
  column(jumlah) : DECIMAL(10,2)
  column(jenis) : ENUM('segera','terjadwal')
  column(tanggal_diminta) : DATE
  column(tanggal_pencairan) : DATE
  column(catatan_nasabah) : TEXT
  column(status) : ENUM('menunggu','disetujui','ditolak')
  column(catatan_admin) : TEXT
  foreign_key(diproses_oleh) : BIGINT UNSIGNED
  foreign_key(transaksi_id) : BIGINT UNSIGNED
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "penilaian" as penilaian {
  primary_key(id) : BIGINT UNSIGNED
  --
  foreign_key(nasabah_id) : BIGINT UNSIGNED
  column(semester) : TINYINT
  column(tahun) : INT
  column(konsistensi) : DECIMAL(8,4)
  column(total_berat) : DECIMAL(10,3)
  column(keragaman_kategori) : DECIMAL(8,4)
  column(tren_pertumbuhan) : DECIMAL(10,4)
  column(norm_konsistensi) : DECIMAL(8,6)
  column(norm_total_berat) : DECIMAL(8,6)
  column(norm_keragaman) : DECIMAL(8,6)
  column(norm_tren) : DECIMAL(8,6)
  column(skor) : DECIMAL(10,6)
  column(predikat) : VARCHAR(255)
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "penjualan_pengepul" as penjualan_pengepul {
  primary_key(id) : BIGINT UNSIGNED
  --
  column(tanggal_jual) : DATE
  column(total_uang) : DECIMAL(12,2)
  column(catatan) : TEXT
  foreign_key(admin_id) : BIGINT UNSIGNED
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

entity "publikasi" as publikasi {
  primary_key(id) : BIGINT UNSIGNED
  --
  column(judul) : VARCHAR(255)
  unique_key(slug) : VARCHAR(255)
  column(ringkasan) : TEXT
  column(konten) : LONGTEXT
  column(gambar) : VARCHAR(255)
  column(status) : ENUM('published','draft')
  foreign_key(user_id) : BIGINT UNSIGNED
  column(created_at) : TIMESTAMP
  column(updated_at) : TIMESTAMP
}

users ||--o| nasabah : "user_id"
users ||--o{ transaksi : "admin_id"
users ||--o{ penjualan_pengepul : "admin_id"
users ||--o{ penarikan_dana : "diproses_oleh"
users ||--o{ publikasi : "user_id"

nasabah ||--o{ transaksi : "nasabah_id"
nasabah ||--o{ penarikan_dana : "nasabah_id"
nasabah ||--o{ penilaian : "nasabah_id"

transaksi ||--|{ detail_transaksi : "transaksi_id"
kategori_sampah ||--o{ detail_transaksi : "kategori_id"

transaksi |o--o| penarikan_dana : "transaksi_id"

@enduml
```

