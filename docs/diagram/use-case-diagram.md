# Perancangan Use Case Diagram — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Use Case Diagram** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis Laravel.

---

## 1. Identifikasi Aktor (*Actor Identification*)

Dalam sistem BASARA, terdapat **4 aktor utama** yang berinteraksi dengan sistem sesuai peran dan hak aksesnya (*Role-Based Access Control*):

| No | Aktor | Deskripsi Peran & Hak Akses |
| :---: | :--- | :--- |
| 1 | **Pengunjung (*Guest*)** | Pengguna publik yang belum terautentikasi; dapat melihat profil bank sampah, membaca publikasi/edukasi, mendaftar akun, dan melakukan verifikasi email. |
| 2 | **Nasabah (Warga)** | Warga RW 042 terdaftar; dapat memantau saldo tabungan, melihat histori mutasi setoran sampah, mengajukan pencairan/penarikan saldo, serta memperbarui data diri. |
| 3 | **Admin (Petugas)** | Petugas operasional lapangan; bertanggung jawab atas master data kategori, pencatatan transaksi setoran warga, pencatatan penjualan sampah ke pengepul, persetujuan penarikan dana, dan eksekusi SPK penilaian nasabah terbaik (metode SAW). |
| 4 | **Super Admin (Ketua RW)**| Penanggung jawab eksekutif; memiliki hak akses pengawasan penuh, manajemen akun petugas admin, publikasi artikel edukasi, pemantauan analitik dashboard, serta evaluasi laporan rekapitulasi keuangan dan operasional. |

---

## 2. Diagram Use Case (Visualisasi Interaktif)

```mermaid
flowchart LR
    %% Definisi Aktor
    subgraph Aktor ["Aktor Pengguna"]
        direction TB
        G["Pengunjung (Guest)"]
        N["Nasabah (Warga)"]
        A["Admin (Petugas)"]
        SA["Super Admin (Ketua RW)"]
    end

    %% Boundary Sistem
    subgraph BASARA ["Boundary Sistem: Bank Sampah RW 042 (BASARA)"]
        direction TB

        %% Submodul Autentikasi & Landing
        subgraph Modul_Awal ["Modul Akses Publik & Autentikasi"]
            UC1(["Melihat Landing Page & Publikasi"])
            UC2(["Registrasi Akun Baru"])
            UC3(["Verifikasi Email"])
            UC4(["Login Sistem"])
            UC5(["Login via Google OAuth"])
            UC6(["Reset / Lupa Password"])
            UC7(["Mengelola Profil Akun"])
        end

        %% Submodul Nasabah
        subgraph Modul_Nasabah ["Modul Nasabah"]
            UC8(["Melihat Dashboard & Saldo"])
            UC9(["Melihat Riwayat Transaksi"])
            UC10(["Mengajukan Penarikan Dana"])
        end

        %% Submodul Admin Operasional
        subgraph Modul_Admin ["Modul Operasional (Admin)"]
            UC11(["Mengelola Kategori & Harga Sampah"])
            UC12(["Mengelola Data Nasabah"])
            UC13(["Mencatat Transaksi Setoran"])
            UC14(["Import Transaksi dari Excel"])
            UC15(["Mencatat Penjualan ke Pengepul"])
            UC16(["Memverifikasi Penarikan Dana"])
            UC17(["Menghitung Penilaian Nasabah (SAW)"])
        end

        %% Submodul Super Admin
        subgraph Modul_SuperAdmin ["Modul Eksekutif (Super Admin)"]
            UC18(["Melihat Dashboard Eksekutif"])
            UC19(["Mengelola Akun Petugas Admin"])
            UC20(["Mengelola Konten Publikasi"])
            UC21(["Melihat & Menganalisis Laporan Keuangan"])
        end
    end

    %% Relasi Aktor Pengunjung
    G --> UC1
    G --> UC2
    G --> UC3
    G --> UC4

    %% Relasi Aktor Nasabah
    N --> UC4
    N --> UC7
    N --> UC8
    N --> UC9
    N --> UC10

    %% Relasi Aktor Admin
    A --> UC4
    A --> UC7
    A --> UC11
    A --> UC12
    A --> UC13
    A --> UC15
    A --> UC16
    A --> UC17

    %% Relasi Aktor Super Admin
    SA --> UC4
    SA --> UC7
    SA --> UC11
    SA --> UC18
    SA --> UC19
    SA --> UC20
    SA --> UC21

    %% Relasi Include / Extend
    UC5 -. "<<extend>>" .-> UC4
    UC6 -. "<<extend>>" .-> UC4
    UC14 -. "<<extend>>" .-> UC13
```

---

## 3. Tabel Definisi Use Case (*Use Case Dictionary*)

| No | *Use Case* | Aktor Terlibat | Deskripsi Fungsional |
| :---: | :--- | :--- | :--- |
| **UC-01** | Melihat Landing Page & Publikasi | Pengunjung, Nasabah | Mengakses informasi profil bank sampah RW 042, grafik ringkas, dan membaca artikel edukasi publikasi. |
| **UC-02** | Registrasi Akun Baru | Pengunjung | Mendaftarkan akun nasabah baru secara mandiri melalui form registrasi atau Google Account. |
| **UC-03** | Verifikasi Email | Pengunjung | Mengonfirmasi kepemilikan email melalui link aktivasi yang dikirimkan oleh sistem (*MustVerifyEmail*). |
| **UC-04** | Login Sistem | Semua Pengguna | Masuk ke sistem menggunakan email dan password yang terdaftar untuk membuka hak akses portal terkait. |
| **UC-05** | Login via Google OAuth | Semua Pengguna | Masuk/daftar akun otomatis secara terintegrasi menggunakan akun Google (*Single Sign-On*). `<<extend>>` UC-04. |
| **UC-06** | Reset / Lupa Password | Semua Pengguna | Melakukan permohonan pemulihan kata sandi melalui token link email. `<<extend>>` UC-04. |
| **UC-07** | Mengelola Profil Akun | Nasabah, Admin, Super Admin | Mengubah informasi kontak, alamat, biodata pribadi, atau memperbarui password akun. |
| **UC-08** | Melihat Dashboard & Saldo | Nasabah | Menampilkan ringkasan saldo tabungan saat ini, total kg akumulasi sampah yang disetor, dan grafik mutasi. |
| **UC-09** | Melihat Riwayat Transaksi | Nasabah | Menampilkan histori penyetoran sampah (tanggal, rincian jenis/bobot, nominal) dan histori mutasi saldo. |
| **UC-10** | Mengajukan Penarikan Dana | Nasabah | Mengajukan permohonan pencairan saldo tabungan dengan opsi pencairan segera (*instant*) atau terjadwal. |
| **UC-11** | Mengelola Kategori Sampah | Admin, Super Admin | Operasi CRUD (Tambah, Lihat, Ubah, Hapus) jenis sampah, satuan, dan tarif nominal per kg. |
| **UC-12** | Mengelola Data Nasabah | Admin | Operasi CRUD biodata nasabah, pembaruan alamat/telepon warga, dan pemantauan saldo nasabah. |
| **UC-13** | Mencatat Transaksi Setoran | Admin | Menimbang dan menginput setoran sampah warga secara *multi-item* dinamis dengan kalkulasi otomatis. |
| **UC-14** | Import Transaksi dari Excel | Admin | Mengunggah file spreadsheet Excel berisi data timbangan massal untuk digenerate menjadi transaksi. `<<extend>>` UC-13. |
| **UC-15** | Mencatat Penjualan ke Pengepul | Admin | Menginput transaksi penjualan sampah dari gudang bank sampah ke pengepul rekanan (menambah kas operasional). |
| **UC-16** | Memverifikasi Penarikan Dana | Admin | Meninjau antrean penarikan dana nasabah dan menetapkan status verifikasi (*Disetujui* / *Ditolak*). |
| **UC-17** | Menghitung Penilaian Nasabah (SAW) | Admin | Menjalankan proses algoritma *Simple Additive Weighting* (SAW) berdasarkan kriteria konsistensi, berat, dan jenis sampah per semester. |
| **UC-18** | Melihat Dashboard Eksekutif | Super Admin | Memantau ringkasan metrik statistik operasional, pertumbuhan nasabah, total tonase, dan kesehatan arus kas bank sampah. |
| **UC-19** | Mengelola Akun Petugas Admin | Super Admin | Menambahkan petugas baru, memperbarui data admin, dan mengaktifkan/menonaktifkan status akun petugas (*toggle status*). |
| **UC-20** | Mengelola Konten Publikasi | Super Admin | Membuat, mengedit, mengunggah foto, dan mempublikasikan artikel edukasi/berita di halaman utama. |
| **UC-21** | Melihat & Menganalisis Laporan Keuangan | Super Admin | Mengakses rekapitulasi data setoran nasabah, penjualan pengepul, pencairan dana, serta grafik tren bulanan/tahunan. |

---

## 4. Kode PlantUML

```plantuml
@startuml UseCase_BASARA
left to right direction
skinparam packageStyle rectangle
skinparam actorStyle awesome

actor "Pengunjung (Guest)" as Guest
actor "Nasabah (Warga)" as Nasabah
actor "Admin (Petugas)" as Admin
actor "Super Admin (Ketua RW)" as SuperAdmin

rectangle "Sistem Informasi Bank Sampah (BASARA)" {
  ' Modul Publik & Auth
  usecase "UC-01: Melihat Landing Page & Publikasi" as UC01
  usecase "UC-02: Registrasi Akun Baru" as UC02
  usecase "UC-03: Verifikasi Email" as UC03
  usecase "UC-04: Login Sistem" as UC04
  usecase "UC-05: Login via Google OAuth" as UC05
  usecase "UC-06: Reset / Lupa Password" as UC06
  usecase "UC-07: Mengelola Profil Akun" as UC07

  ' Modul Nasabah
  usecase "UC-08: Melihat Dashboard & Saldo" as UC08
  usecase "UC-09: Melihat Riwayat Transaksi" as UC09
  usecase "UC-10: Mengajukan Penarikan Dana" as UC10

  ' Modul Admin
  usecase "UC-11: Mengelola Kategori Sampah" as UC11
  usecase "UC-12: Mengelola Data Nasabah" as UC12
  usecase "UC-13: Mencatat Transaksi Setoran" as UC13
  usecase "UC-14: Import Transaksi dari Excel" as UC14
  usecase "UC-15: Mencatat Penjualan ke Pengepul" as UC15
  usecase "UC-16: Memverifikasi Penarikan Dana" as UC16
  usecase "UC-17: Menghitung Penilaian Nasabah (SAW)" as UC17

  ' Modul Super Admin
  usecase "UC-18: Melihat Dashboard Eksekutif" as UC18
  usecase "UC-19: Mengelola Akun Petugas Admin" as UC19
  usecase "UC-20: Mengelola Konten Publikasi" as UC20
  usecase "UC-21: Melihat Laporan Keuangan" as UC21
}

' Relasi Guest
Guest --> UC01
Guest --> UC02
Guest --> UC03
Guest --> UC04

' Relasi Nasabah
Nasabah --> UC04
Nasabah --> UC07
Nasabah --> UC08
Nasabah --> UC09
Nasabah --> UC10

' Relasi Admin
Admin --> UC04
Admin --> UC07
Admin --> UC11
Admin --> UC12
Admin --> UC13
Admin --> UC15
Admin --> UC16
Admin --> UC17

' Relasi Super Admin
SuperAdmin --> UC04
SuperAdmin --> UC07
SuperAdmin --> UC11
SuperAdmin --> UC18
SuperAdmin --> UC19
SuperAdmin --> UC20
SuperAdmin --> UC21

' Include & Extend
UC05 .> UC04 : <<extend>>
UC06 .> UC04 : <<extend>>
UC14 .> UC13 : <<extend>>

@enduml
```

