# Perancangan Class Diagram — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Class Diagram** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis Laravel.

---

## 1. Deskripsi Class Diagram

Dalam pemodelan berorientasi objek (*Object-Oriented Analysis and Design* / OOAD), **Class Diagram** menggambarkan struktur statis sistem dengan memperlihatkan kelas-kelas entitas domain (*Domain Model / Eloquent Model*), atribut, operasi/metode, serta relasi dan multiplisitas antar-objek dalam sistem informasi Bank Sampah.

Sistem BASARA memiliki **9 kelas entitas utama**:
1. `User` (Manajemen otentikasi, hak akses multi-role: Nasabah, Admin, Super Admin)
2. `Nasabah` (Profil nasabah, alamat, kontak, dan akumulasi saldo)
3. `KategoriSampah` (Master data jenis dan tarif sampah per kg)
4. `Transaksi` (Header transaksi penyetoran sampah)
5. `DetailTransaksi` (Item rincian setoran sampah multi-kategori)
6. `PenarikanDana` (Pengajuan dan realisasi pencairan tabungan)
7. `PenjualanPengepul` (Pencatatan penjualan sampah ke mitra/pengepul)
8. `Penilaian` (Sistem Pendukung Keputusan nasabah terbaik berbasis metode *Simple Additive Weighting* / SAW)
9. `Publikasi` (Artikel, pengumuman, dan berita edukasi persampahan)

---

## 2. Visualisasi Class Diagram (UML)

```mermaid
classDiagram
    direction TB

    class User {
        +int id
        +string name
        +string email
        +string password
        +string role
        +string status
        +string google_id
        +datetime email_verified_at
        +timestamp created_at
        +timestamp updated_at
        +isSuperAdmin() bool
        +isAdmin() bool
        +isAktif() bool
        +isVerified() bool
        +nasabah() HasOne
    }

    class Nasabah {
        +int id
        +int user_id
        +string alamat
        +string no_hp
        +decimal saldo
        +timestamp created_at
        +timestamp updated_at
        +user() BelongsTo
        +transaksi() HasMany
        +penarikanDana() HasMany
        +penilaian() HasMany
    }

    class KategoriSampah {
        +int id
        +string nama_kategori
        +string jenis
        +decimal harga_per_kg
        +string keterangan
        +timestamp created_at
        +timestamp updated_at
        +detailTransaksi() HasMany
    }

    class Transaksi {
        +int id
        +int nasabah_id
        +int admin_id
        +date tanggal
        +decimal total_nilai
        +string catatan
        +timestamp created_at
        +timestamp updated_at
        +nasabah() BelongsTo
        +admin() BelongsTo
        +detail() HasMany
    }

    class DetailTransaksi {
        +int id
        +int transaksi_id
        +int kategori_id
        +decimal berat_kg
        +decimal nilai
        +timestamp created_at
        +timestamp updated_at
        +transaksi() BelongsTo
        +kategori() BelongsTo
    }

    class PenarikanDana {
        +int id
        +int nasabah_id
        +decimal jumlah
        +string jenis
        +date tanggal_diminta
        +date tanggal_pencairan
        +string catatan_nasabah
        +string status
        +string catatan_admin
        +int diproses_oleh
        +int transaksi_id
        +timestamp created_at
        +timestamp updated_at
        +nasabah() BelongsTo
        +prosesOleh() BelongsTo
        +transaksi() BelongsTo
        +statusLabel() string
        +statusColor() string
        +jenisLabel() string
    }

    class Penilaian {
        +int id
        +int nasabah_id
        +tinyint semester
        +int tahun
        +decimal konsistensi
        +decimal total_berat
        +decimal keragaman_kategori
        +decimal tren_pertumbuhan
        +decimal norm_konsistensi
        +decimal norm_total_berat
        +decimal norm_keragaman
        +decimal norm_tren
        +decimal skor
        +string predikat
        +timestamp created_at
        +timestamp updated_at
        +nasabah() BelongsTo
        +getLabelSemesterAttribute() string
    }

    class PenjualanPengepul {
        +int id
        +date tanggal_jual
        +decimal total_uang
        +string catatan
        +int admin_id
        +timestamp created_at
        +timestamp updated_at
        +admin() BelongsTo
    }

    class Publikasi {
        +int id
        +string judul
        +string slug
        +string ringkasan
        +string konten
        +string gambar
        +string status
        +int user_id
        +timestamp created_at
        +timestamp updated_at
        +user() BelongsTo
        +scopePublished(query) Builder
        +getGambarUrlAttribute() string
        +generateUniqueSlug(title, ignoreId) string
    }

    %% Relasi & Multiplisitas
    User "1" -- "0..1" Nasabah : memiliki akun
    Nasabah "1" -- "0..*" Transaksi : melakukan
    User "1" -- "0..*" Transaksi : mencatat (admin)
    Transaksi "1" *-- "1..*" DetailTransaksi : tersusun atas (komposisi)
    KategoriSampah "1" -- "0..*" DetailTransaksi : diklasifikasikan
    Nasabah "1" -- "0..*" PenarikanDana : mengajukan
    User "0..1" -- "0..*" PenarikanDana : memverifikasi (admin)
    Transaksi "0..1" -- "0..1" PenarikanDana : integrasi penarikan
    Nasabah "1" -- "0..*" Penilaian : dinilai kinerja (SAW)
    User "1" -- "0..*" PenjualanPengepul : menginput (admin)
    User "0..1" -- "0..*" Publikasi : menerbitkan
```

---

## 3. Tabel Rincian Kelas dan Relasi

| Kelas Utama | Atribut Kunci | Operasi / Metode Utama | Keterangan Relasi |
| :--- | :--- | :--- | :--- |
| **`User`** | `id`, `name`, `email`, `role`, `status`, `google_id` | `isSuperAdmin()`, `isAdmin()`, `isAktif()`, `isVerified()` | Relasi $1 \to 0..1$ ke `Nasabah`. Relasi $1 \to 0..*$ ke `Transaksi`, `PenjualanPengepul`, `PenarikanDana`, `Publikasi`. |
| **`Nasabah`** | `id`, `user_id`, `alamat`, `no_hp`, `saldo` | `transaksi()`, `penarikanDana()`, `penilaian()` | Berelasi $1 \to 1$ ke `User`. Memiliki banyak riwayat transaksi ($1 \to 0..*$), pengajuan dana ($1 \to 0..*$), dan catatan evaluasi SAW ($1 \to 0..*$). |
| **`KategoriSampah`** | `id`, `nama_kategori`, `jenis`, `harga_per_kg`, `keterangan` | `detailTransaksi()` | Digunakan oleh $0..*$ `DetailTransaksi` sebagai acuan harga dan klasifikasi limbah. |
| **`Transaksi`** | `id`, `nasabah_id`, `admin_id`, `tanggal`, `total_nilai`, `catatan` | `detail()`, `nasabah()`, `admin()` | Menggunakan relasi **Komposisi** ($1 \mathbin{*\!-} 1..*$) ke `DetailTransaksi` (jika transaksi dihapus, seluruh detail ikut terhapus). |
| **`DetailTransaksi`** | `id`, `transaksi_id`, `kategori_id`, `berat_kg`, `nilai` | `transaksi()`, `kategori()` | Bagian dari komposisi transaksi. Nilai dihitung dari $\text{berat\_kg} \times \text{harga\_per\_kg}$. |
| **`PenarikanDana`** | `id`, `nasabah_id`, `jumlah`, `jenis`, `status`, `diproses_oleh`, `transaksi_id` | `statusLabel()`, `statusColor()`, `jenisLabel()` | Asosiasi ke `Nasabah` ($N \to 1$), opsional diverifikasi oleh `User` (Admin), dan opsional terhubung ke `Transaksi` penyetoran langsung. |
| **`Penilaian`** | `id`, `nasabah_id`, `semester`, `tahun`, kriteria $C_1, C_2, C_3$, normalisasi, `skor`, `predikat` | `getLabelSemesterAttribute()` | Menyimpan riwayat perankingan SPK metode SAW ($C_1$: konsistensi 50%, $C_2$: berat 30%, $C_3$: keragaman 20%). |
| **`PenjualanPengepul`** | `id`, `tanggal_jual`, `total_uang`, `catatan`, `admin_id` | `admin()` | Asosiasi dengan `User` (Admin) yang bertindak sebagai petugas pencatatan penjualan limbah komunal ke mitra. |
| **`Publikasi`** | `id`, `judul`, `slug`, `ringkasan`, `konten`, `gambar`, `status`, `user_id` | `generateUniqueSlug()`, `scopePublished()`, `getGambarUrlAttribute()` | Berelasi ke `User` sebagai author artikel/edukasi bank sampah. |

---

## 4. Kode PlantUML

```plantuml
@startuml ClassDiagram_BASARA
skinparam classAttributeIconSize 0
skinparam monochrome false
skinparam roundcorner 5

class User {
  +id : int
  +name : string
  +email : string
  +password : string
  +role : enum('admin', 'nasabah', 'super_admin')
  +status : enum('pending', 'approved', 'rejected', 'aktif', 'nonaktif')
  +google_id : string
  +email_verified_at : datetime
  --
  +isSuperAdmin() : bool
  +isAdmin() : bool
  +isAktif() : bool
  +isVerified() : bool
}

class Nasabah {
  +id : int
  +user_id : int
  +alamat : string
  +no_hp : string
  +saldo : decimal(10,2)
  --
  +user() : User
  +transaksi() : List<Transaksi>
  +penarikanDana() : List<PenarikanDana>
  +penilaian() : List<Penilaian>
}

class KategoriSampah {
  +id : int
  +nama_kategori : string
  +jenis : enum('organik', 'anorganik', 'minyak_bekas', 'tidak_dapat_diolah')
  +harga_per_kg : decimal(8,2)
  +keterangan : text
  --
  +detailTransaksi() : List<DetailTransaksi>
}

class Transaksi {
  +id : int
  +nasabah_id : int
  +admin_id : int
  +tanggal : date
  +total_nilai : decimal(10,2)
  +catatan : text
  --
  +nasabah() : Nasabah
  +admin() : User
  +detail() : List<DetailTransaksi>
}

class DetailTransaksi {
  +id : int
  +transaksi_id : int
  +kategori_id : int
  +berat_kg : decimal(8,2)
  +nilai : decimal(10,2)
  --
  +transaksi() : Transaksi
  +kategori() : KategoriSampah
}

class PenarikanDana {
  +id : int
  +nasabah_id : int
  +jumlah : decimal(10,2)
  +jenis : enum('segera', 'terjadwal')
  +tanggal_diminta : date
  +tanggal_pencairan : date
  +catatan_nasabah : text
  +status : enum('menunggu', 'disetujui', 'ditolak')
  +catatan_admin : text
  +diproses_oleh : int
  +transaksi_id : int
  --
  +statusLabel() : string
  +statusColor() : string
  +jenisLabel() : string
}

class Penilaian {
  +id : int
  +nasabah_id : int
  +semester : tinyint
  +tahun : int
  +konsistensi : decimal(8,4)
  +total_berat : decimal(10,3)
  +keragaman_kategori : decimal(8,4)
  +norm_konsistensi : decimal(8,6)
  +norm_total_berat : decimal(8,6)
  +norm_keragaman : decimal(8,6)
  +skor : decimal(10,6)
  +predikat : string
  --
  +getLabelSemesterAttribute() : string
}

class PenjualanPengepul {
  +id : int
  +tanggal_jual : date
  +total_uang : decimal(12,2)
  +catatan : text
  +admin_id : int
  --
  +admin() : User
}

class Publikasi {
  +id : int
  +judul : string
  +slug : string
  +ringkasan : text
  +konten : longText
  +gambar : string
  +status : enum('published', 'draft')
  +user_id : int
  --
  +generateUniqueSlug() : string
  +getGambarUrlAttribute() : string
}

User "1" -- "0..1" Nasabah : memiliki profil >
Nasabah "1" -- "0..*" Transaksi : memiliki >
User "1" -- "0..*" Transaksi : mencatat >
Transaksi "1" *-- "1..*" DetailTransaksi : memuat >
KategoriSampah "1" -- "0..*" DetailTransaksi : mengkategorikan >
Nasabah "1" -- "0..*" PenarikanDana : meminta >
User "0..1" -- "0..*" PenarikanDana : memproses >
Transaksi "0..1" -- "0..1" PenarikanDana : referensi pencairan >
Nasabah "1" -- "0..*" Penilaian : dievaluasi >
User "1" -- "0..*" PenjualanPengepul : mengelola >
User "0..1" -- "0..*" Publikasi : menulis >

@enduml
```

