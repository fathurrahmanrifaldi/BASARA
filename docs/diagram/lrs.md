# Perancangan Logical Record Structure (LRS) — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Logical Record Structure (LRS)** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)**.

---

## 1. Pengantar Logical Record Structure (LRS)

**Logical Record Structure (LRS)** adalah representasi struktur logikal data yang terbentuk dari hasil transformasi diagram konseptual (*Entity Relationship Diagram* / ERD). LRS merepresentasikan tabel-tabel relasional yang telah dinormalisasi lengkap dengan penempatan *Primary Key* (PK), *Foreign Key* (FK), serta tipe data atribut yang siap diimplementasikan pada *Relational Database Management System* (RDBMS MySQL).

### Perbedaan Pokok ERD dan LRS dalam Laporan Ilmiah
* **ERD (*Entity Relationship Diagram*):** Berfokus pada pemodelan konseptual tingkat tinggi mengenai entitas dunia nyata, atribut, dan hubungan bisnis ($1:1, 1:N, M:N$).
* **LRS (*Logical Record Structure*):** Berfokus pada struktur fisik rekaman (*record*) data relasional, di mana seluruh relasi $M:N$ telah diurai (*decomposed*) menjadi entitas perantara, dan setiap *foreign key* telah bermigrasi ke tabel anak (*child table*) mengikuti aturan kardinalitas dan normalisasi (3NF).

---

## 2. Kaidah Transformasi ERD ke LRS pada Sistem BASARA

Transformasi dari ERD BASARA menuju LRS mengikuti 3 kaidah pemetaan relasional:

### A. Relasi 1 : 1 (One-to-One)
* **Kasus:** Relasi antara entitas `users` dan `nasabah`.
* **Kaidah:** Primary Key dari entitas induk (`users.id`) bermigrasi menjadi Foreign Key pada entitas anak (`nasabah.user_id`). Karena sifatnya opsional (hanya akun ber-role nasabah yang memiliki data profil warga), relasi ini bersifat $1 : 0..1$.

### B. Relasi 1 : N (One-to-Many)
* **Kasus:** 
  - `nasabah` $\to$ `transaksi`
  - `users` (Admin) $\to$ `transaksi`
  - `kategori_sampah` $\to$ `detail_transaksi`
  - `nasabah` $\to$ `penarikan_dana`
  - `users` (Admin) $\to$ `penarikan_dana`
  - `nasabah` $\to$ `penilaian`
  - `users` (Admin) $\to$ `penjualan_pengepul`
  - `users` $\to$ `publikasi`
* **Kaidah:** Primary Key dari sisi "One" (1) bermigrasi menjadi Foreign Key pada sisi "Many" ($N$). Contohnya: `nasabah.id` bermigrasi menjadi atribut `transaksi.nasabah_id`.

### C. Relasi M : N (Many-to-Many)
* **Kasus:** Hubungan transaksi antara `transaksi` setoran dan `kategori_sampah` (satu transaksi dapat terdiri dari banyak jenis sampah, dan satu jenis sampah dapat disetor dalam banyak transaksi).
* **Kaidah:** Relasi $M:N$ tidak boleh diimplementasikan langsung. Relasi ini dinormalisasi dengan membentuk tabel perantara (*associative table*) bernama `detail_transaksi`. Tabel ini memuat Foreign Key `transaksi_id` dan `kategori_id` serta atribut persimpangan yaitu `berat_kg` dan `nilai`.

---

## 3. Diagram Visual LRS

### A. Diagram LRS (Mermaid Class/Record Diagram)

```mermaid
classDiagram
    direction TB

    class USERS {
        * id : BIGINT UNSIGNED [PK]
        name : VARCHAR(255)
        email : VARCHAR(255) [UK]
        password : VARCHAR(255)
        role : ENUM('admin','nasabah','super_admin')
        status : ENUM('pending','approved','rejected','aktif','nonaktif')
        google_id : VARCHAR(255)
        email_verified_at : TIMESTAMP
        remember_token : VARCHAR(100)
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class NASABAH {
        * id : BIGINT UNSIGNED [PK]
        ** user_id : BIGINT UNSIGNED [FK]
        alamat : VARCHAR(255)
        no_hp : VARCHAR(15)
        saldo : DECIMAL(10,2)
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class KATEGORI_SAMPAH {
        * id : BIGINT UNSIGNED [PK]
        nama_kategori : VARCHAR(255)
        jenis : ENUM('organik','anorganik','minyak_bekas','tidak_dapat_diolah')
        harga_per_kg : DECIMAL(8,2)
        keterangan : TEXT
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class TRANSAKSI {
        * id : BIGINT UNSIGNED [PK]
        ** nasabah_id : BIGINT UNSIGNED [FK]
        ** admin_id : BIGINT UNSIGNED [FK]
        tanggal : DATE
        total_nilai : DECIMAL(10,2)
        catatan : TEXT
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class DETAIL_TRANSAKSI {
        * id : BIGINT UNSIGNED [PK]
        ** transaksi_id : BIGINT UNSIGNED [FK]
        ** kategori_id : BIGINT UNSIGNED [FK]
        berat_kg : DECIMAL(8,2)
        nilai : DECIMAL(10,2)
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class PENARIKAN_DANA {
        * id : BIGINT UNSIGNED [PK]
        ** nasabah_id : BIGINT UNSIGNED [FK]
        jumlah : DECIMAL(10,2)
        jenis : ENUM('segera','terjadwal')
        tanggal_diminta : DATE
        tanggal_pencairan : DATE
        catatan_nasabah : TEXT
        status : ENUM('menunggu','disetujui','ditolak')
        catatan_admin : TEXT
        ** diproses_oleh : BIGINT UNSIGNED [FK]
        ** transaksi_id : BIGINT UNSIGNED [FK]
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class PENILAIAN {
        * id : BIGINT UNSIGNED [PK]
        ** nasabah_id : BIGINT UNSIGNED [FK]
        semester : TINYINT
        tahun : INT
        konsistensi : DECIMAL(8,4)
        total_berat : DECIMAL(10,3)
        keragaman_kategori : DECIMAL(8,4)
        tren_pertumbuhan : DECIMAL(10,4)
        norm_konsistensi : DECIMAL(8,6)
        norm_total_berat : DECIMAL(8,6)
        norm_keragaman : DECIMAL(8,6)
        norm_tren : DECIMAL(8,6)
        skor : DECIMAL(10,6)
        predikat : VARCHAR(255)
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class PENJUALAN_PENGEPUL {
        * id : BIGINT UNSIGNED [PK]
        tanggal_jual : DATE
        total_uang : DECIMAL(12,2)
        catatan : TEXT
        ** admin_id : BIGINT UNSIGNED [FK]
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    class PUBLIKASI {
        * id : BIGINT UNSIGNED [PK]
        judul : VARCHAR(255)
        slug : VARCHAR(255) [UK]
        ringkasan : TEXT
        konten : LONGTEXT
        gambar : VARCHAR(255)
        status : ENUM('published','draft')
        ** user_id : BIGINT UNSIGNED [FK]
        created_at : TIMESTAMP
        updated_at : TIMESTAMP
    }

    %% Hubungan Foreign Key ke Primary Key
    USERS "1" --> "0..1" NASABAH : user_id
    USERS "1" --> "0..*" TRANSAKSI : admin_id
    USERS "1" --> "0..*" PENJUALAN_PENGEPUL : admin_id
    USERS "1" --> "0..*" PENARIKAN_DANA : diproses_oleh
    USERS "1" --> "0..*" PUBLIKASI : user_id

    NASABAH "1" --> "0..*" TRANSAKSI : nasabah_id
    NASABAH "1" --> "0..*" PENARIKAN_DANA : nasabah_id
    NASABAH "1" --> "0..*" PENILAIAN : nasabah_id

    TRANSAKSI "1" --> "1..*" DETAIL_TRANSAKSI : transaksi_id
    KATEGORI_SAMPAH "1" --> "0..*" DETAIL_TRANSAKSI : kategori_id

    TRANSAKSI "0..1" --> "0..1" PENARIKAN_DANA : transaksi_id
```

> **Keterangan Notasi:**
> - Tanda bintang satu (`*`) = *Primary Key* (PK)
> - Tanda bintang dua (`**`) = *Foreign Key* (FK)
> - Panah relasi mengarah dari entitas anak (*Child Record*) menuju entitas induk (*Parent Record*) atau sebaliknya mengacu pada rujukan kunci.

---

### B. Kode PlantUML LRS (Standar Skripsi / Draw.io)

```plantuml
@startuml LRS_BASARA
skinparam classAttributeIconSize 0
skinparam monochrome false
skinparam roundcorner 5

class "USERS" as users << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  name : VARCHAR(255)
  email : VARCHAR(255) <<UK>>
  password : VARCHAR(255)
  role : ENUM('admin','nasabah','super_admin')
  status : ENUM('pending','approved','rejected','aktif','nonaktif')
  google_id : VARCHAR(255)
  email_verified_at : TIMESTAMP
  remember_token : VARCHAR(100)
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "NASABAH" as nasabah << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  ** user_id : BIGINT UNSIGNED <<FK>>
  alamat : VARCHAR(255)
  no_hp : VARCHAR(15)
  saldo : DECIMAL(10,2)
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "KATEGORI_SAMPAH" as kategori_sampah << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  nama_kategori : VARCHAR(255)
  jenis : ENUM('organik','anorganik','minyak_bekas','tidak_dapat_diolah')
  harga_per_kg : DECIMAL(8,2)
  keterangan : TEXT
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "TRANSAKSI" as transaksi << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  ** nasabah_id : BIGINT UNSIGNED <<FK>>
  ** admin_id : BIGINT UNSIGNED <<FK>>
  tanggal : DATE
  total_nilai : DECIMAL(10,2)
  catatan : TEXT
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "DETAIL_TRANSAKSI" as detail_transaksi << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  ** transaksi_id : BIGINT UNSIGNED <<FK>>
  ** kategori_id : BIGINT UNSIGNED <<FK>>
  berat_kg : DECIMAL(8,2)
  nilai : DECIMAL(10,2)
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "PENARIKAN_DANA" as penarikan_dana << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  ** nasabah_id : BIGINT UNSIGNED <<FK>>
  jumlah : DECIMAL(10,2)
  jenis : ENUM('segera','terjadwal')
  tanggal_diminta : DATE
  tanggal_pencairan : DATE
  catatan_nasabah : TEXT
  status : ENUM('menunggu','disetujui','ditolak')
  catatan_admin : TEXT
  ** diproses_oleh : BIGINT UNSIGNED <<FK>>
  ** transaksi_id : BIGINT UNSIGNED <<FK>>
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "PENILAIAN" as penilaian << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  ** nasabah_id : BIGINT UNSIGNED <<FK>>
  semester : TINYINT
  tahun : INT
  konsistensi : DECIMAL(8,4)
  total_berat : DECIMAL(10,3)
  keragaman_kategori : DECIMAL(8,4)
  tren_pertumbuhan : DECIMAL(10,4)
  norm_konsistensi : DECIMAL(8,6)
  norm_total_berat : DECIMAL(8,6)
  norm_keragaman : DECIMAL(8,6)
  norm_tren : DECIMAL(8,6)
  skor : DECIMAL(10,6)
  predikat : VARCHAR(255)
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "PENJUALAN_PENGEPUL" as penjualan_pengepul << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  tanggal_jual : DATE
  total_uang : DECIMAL(12,2)
  catatan : TEXT
  ** admin_id : BIGINT UNSIGNED <<FK>>
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

class "PUBLIKASI" as publikasi << (R,#FFAAAA) Record >> {
  * id : BIGINT UNSIGNED <<PK>>
  --
  judul : VARCHAR(255)
  slug : VARCHAR(255) <<UK>>
  ringkasan : TEXT
  konten : LONGTEXT
  gambar : VARCHAR(255)
  status : ENUM('published','draft')
  ** user_id : BIGINT UNSIGNED <<FK>>
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

users "1" -- "0..1" nasabah : memiliki >
users "1" -- "0..*" transaksi : mencatat >
users "1" -- "0..*" penjualan_pengepul : menginput >
users "1" -- "0..*" penarikan_dana : memverifikasi >
users "1" -- "0..*" publikasi : menerbitkan >

nasabah "1" -- "0..*" transaksi : menyetor >
nasabah "1" -- "0..*" penarikan_dana : mencairkan >
nasabah "1" -- "0..*" penilaian : dievaluasi >

transaksi "1" -- "1..*" detail_transaksi : memuat >
kategori_sampah "1" -- "0..*" detail_transaksi : mengkategorikan >

transaksi "0..1" -- "0..1" penarikan_dana : referensi >

@enduml
```

---

## 4. Notasi Relasional Skema Basis Data (*Relational Database Schema*)

Dalam naskah akademik, skema relasional LRS dituliskan dengan konvensi:
- **Garis Bawah (*Underline*)** = *Primary Key* (PK)
- **Cetak Miring / Tanda Bintang (*Italic* / \*)** = *Foreign Key* (FK)

1. **USERS** (<ins>id</ins>, name, email, password, role, status, google_id, email_verified_at, remember_token, created_at, updated_at)
2. **NASABAH** (<ins>id</ins>, *user_id*\*, alamat, no_hp, saldo, created_at, updated_at)
   - *Foreign Key* (`user_id`) $\to$ **USERS**(`id`) ON DELETE CASCADE
3. **KATEGORI_SAMPAH** (<ins>id</ins>, nama_kategori, jenis, harga_per_kg, keterangan, created_at, updated_at)
4. **TRANSAKSI** (<ins>id</ins>, *nasabah_id*\*, *admin_id*\*, tanggal, total_nilai, catatan, created_at, updated_at)
   - *Foreign Key* (`nasabah_id`) $\to$ **NASABAH**(`id`) ON DELETE CASCADE
   - *Foreign Key* (`admin_id`) $\to$ **USERS**(`id`)
5. **DETAIL_TRANSAKSI** (<ins>id</ins>, *transaksi_id*\*, *kategori_id*\*, berat_kg, nilai, created_at, updated_at)
   - *Foreign Key* (`transaksi_id`) $\to$ **TRANSAKSI**(`id`) ON DELETE CASCADE
   - *Foreign Key* (`kategori_id`) $\to$ **KATEGORI_SAMPAH**(`id`)
6. **PENARIKAN_DANA** (<ins>id</ins>, *nasabah_id*\*, jumlah, jenis, tanggal_diminta, tanggal_pencairan, catatan_nasabah, status, catatan_admin, *diproses_oleh*\*, *transaksi_id*\*, created_at, updated_at)
   - *Foreign Key* (`nasabah_id`) $\to$ **NASABAH**(`id`) ON DELETE CASCADE
   - *Foreign Key* (`diproses_oleh`) $\to$ **USERS**(`id`) ON DELETE SET NULL
   - *Foreign Key* (`transaksi_id`) $\to$ **TRANSAKSI**(`id`) ON DELETE SET NULL
7. **PENILAIAN** (<ins>id</ins>, *nasabah_id*\*, semester, tahun, konsistensi, total_berat, keragaman_kategori, tren_pertumbuhan, norm_konsistensi, norm_total_berat, norm_keragaman, norm_tren, skor, predikat, created_at, updated_at)
   - *Foreign Key* (`nasabah_id`) $\to$ **NASABAH**(`id`) ON DELETE CASCADE
   - *Unique Constraint:* (`nasabah_id`, `semester`, `tahun`)
8. **PENJUALAN_PENGEPUL** (<ins>id</ins>, tanggal_jual, total_uang, catatan, *admin_id*\*, created_at, updated_at)
   - *Foreign Key* (`admin_id`) $\to$ **USERS**(`id`)
9. **PUBLIKASI** (<ins>id</ins>, judul, slug, ringkasan, konten, gambar, status, *user_id*\*, created_at, updated_at)
   - *Foreign Key* (`user_id`) $\to$ **USERS**(`id`) ON DELETE SET NULL

---

## 5. Analisis Derajat Normalisasi (*Normalization Analysis*)

Struktur record pada LRS BASARA telah memenuhi kriteria **Normalisasi Bentuk Ketiga (3NF / Third Normal Form)**:

| Derajat Normalisasi | Kondisi yang Dipenuhi pada Sistem BASARA |
| :--- | :--- |
| **Bentuk Normal Pertama (1NF)** | Semua tabel tidak memiliki atribut bernilai ganda (*repeating groups*) atau larik (*array*). Sebagai contoh: rincian sampah tidak digabungkan dalam kolom tunggal pada tabel `transaksi`, melainkan dipisahkan ke dalam baris-baris atomik pada entitas `detail_transaksi`. Setiap kolom bersifat atomik (*atomic value*). |
| **Bentuk Normal Kedua (2NF)** | Sistem telah berada pada kondisi 1NF dan seluruh atribut non-kunci sepenuhnya bergantung secara fungsional (*fully functional dependency*) pada *Primary Key* masing-masing tabel. Tidak terdapat ketergantungan parsial (*partial functional dependency*). |
| **Bentuk Normal Ketiga (3NF)** | Sistem telah berada pada kondisi 2NF dan tidak memiliki ketergantungan transitif (*transitive functional dependency*). Sebagai contoh: harga per kg dan jenis sampah tidak disimpan di tabel `detail_transaksi`, melainkan diisolasi pada tabel `kategori_sampah`. `detail_transaksi` hanya menyimpan nilai riil hasil perkalian pada saat transaksi terjadi (`nilai`). Dengan demikian, pembaruan harga master di masa depan tidak akan merusak konsistensi pembukuan histori masa lalu. |

