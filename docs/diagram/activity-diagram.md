# Perancangan Activity Diagram — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Activity Diagram** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis Laravel.

Diagram ini dirancang menggunakan pendekatan **Swimlane (Partisi)** guna memperlihatkan batas tanggung jawab antara **Aktor (Nasabah/Admin)**, **Sistem (Aplikasi Laravel)**, dan **Basis Data (MySQL)** pada 4 alur kerja utama:
1. **Pencatatan Transaksi Setoran Sampah (Operasional Utama)**
2. **Pengajuan dan Verifikasi Penarikan Dana Tabungan**
3. **Kalkulasi Penilaian Nasabah Terbaik (Metode SPK SAW)**
4. **Registrasi Akun Nasabah dan Verifikasi Email**

---

## 1. Activity Diagram: Pencatatan Transaksi Setoran Sampah

### A. Diagram Mermaid (Swimlane)

```mermaid
flowchart TD
    %% Partisi / Swimlane
    subgraph Partisi_Nasabah ["Nasabah (Warga)"]
        A1((Mulai)) --> A2["Mendatangi posko & menyerahkan sampah terpilah"]
        A13(["Menerima bukti setoran / uang tunai"]) --> A14((Selesai))
    end

    subgraph Partisi_Admin ["Admin (Petugas)"]
        A2 --> B1["Menimbang bobot sampah per jenis"]
        B1 --> B2["Membuka menu Transaksi & klik 'Tambah Transaksi'"]
        B3["Memilih data nasabah & tanggal setoran"]
        B4["Memasukkan kategori sampah & bobot (kg)"]
        B7["Memilih opsi penarikan (Tidak / Segera / Terjadwal)"]
        B8["Menekan tombol 'Simpan Transaksi'"]
    end

    subgraph Partisi_Sistem ["Sistem (Aplikasi BASARA)"]
        B2 --> C1["Menampilkan formulir input transaksi"]
        C1 --> B3
        B4 --> C2["Menghitung subtotal per item & total nilai secara dinamis"]
        C2 --> B7
        B8 --> C3{"Validasi data formulir?"}
        C3 -- "Gagal" --> C4["Menampilkan notifikasi error validasi"]
        C4 --> B4
        C3 -- "Berhasil" --> C5["Membuka transaksi basis data (DB::transaction)"]
        C5 --> C6["Kalkulasi total nilai transaksi"]
        C10{"Opsi Penarikan Dana?"}
        C11["Membuat riwayat penarikan dana (status: disetujui) & potong saldo"]
        C12["Membuat riwayat penarikan dana (status: menunggu)"]
        C13["Commit transaksi basis data"]
        C14["Menampilkan pesan sukses transaksi"]
    end

    subgraph Partisi_DB ["Basis Data (MySQL)"]
        C6 --> D1[("Simpan header ke tabel 'transaksi'")]
        D1 --> D2[("Simpan rincian ke tabel 'detail_transaksi'")]
        D2 --> D3[("Update saldo bertambah pada tabel 'nasabah'")]
        D3 --> C10
        C11 --> D4[("Insert ke 'penarikan_dana' & update saldo nasabah")]
        C12 --> D5[("Insert ke 'penarikan_dana'")]
        D4 --> C13
        D5 --> C13
        C10 -- "Tidak" --> C13
        C13 --> C14
    end

    C14 --> A13
```

### B. Kode PlantUML

```plantuml
@startuml Activity_Transaksi_Setoran
skinparam monochrome false
skinparam roundcorner 5

|Nasabah|
start
:Mendatangi posko & menyerahkan sampah terpilah;

|Admin|
:Menimbang sampah per kategori;
:Buka menu Tambah Transaksi;

|Sistem|
:Tampilkan formulir transaksi dinamis;

|Admin|
:Pilih nasabah & tanggal;
:Input kategori & berat timbangan (kg);

|Sistem|
:Hitung otomatis subtotal & total nilai;

|Admin|
:Pilih opsi penarikan (Tidak / Segera / Terjadwal);
:Klik "Simpan Transaksi";

|Sistem|
if (Validasi input berhasil?) then (Ya)
  :Buka DB::transaction;
  |Basis Data|
  :Insert data ke tabel 'transaksi';
  :Insert baris ke tabel 'detail_transaksi';
  :Increment saldo nasabah;
  |Sistem|
  if (Opsi Penarikan?) then (Segera)
    |Basis Data|
    :Insert 'penarikan_dana' (status: disetujui);
    :Decrement saldo nasabah;
  else if (Terjadwal) then
    |Basis Data|
    :Insert 'penarikan_dana' (status: menunggu);
  else (Tidak)
    ' Tidak ada pemotongan
  endif
  |Basis Data|
  :Commit transaksi;
  |Sistem|
  :Tampilkan notifikasi sukses;
  |Nasabah|
  :Terima nota setoran / pencairan tunai;
  stop
else (Tidak)
  |Sistem|
  :Tampilkan pesan error validasi;
  |Admin|
  :Perbaiki data masukan;
  detach
endif
@enduml
```

---

## 2. Activity Diagram: Pengajuan dan Verifikasi Penarikan Dana

### A. Diagram Mermaid (Swimlane)

```mermaid
flowchart TD
    subgraph Partisi_Nasabah ["Nasabah (Warga)"]
        P1((Mulai)) --> P2["Mengakses menu 'Tarik Dana' di portal nasabah"]
        P4["Mengisi jumlah penarikan (min. 10.000) & jenis penarikan"]
        P5["Menekan tombol 'Kirim Pengajuan'"]
        P15(["Melihat status pengajuan berubah (Disetujui / Ditolak)"]) --> P16((Selesai))
    end

    subgraph Partisi_Sistem ["Sistem (Aplikasi BASARA)"]
        P2 --> P3{"Ada pengajuan pending sebelumnya?"}
        P3 -- "Ya" --> P3_Err["Kunci form & tampilkan pesan pengajuan masih menunggu"]
        P3 -- "Tidak" --> P3_Form["Tampilkan formulir penarikan dana"]
        P3_Form --> P4
        P5 --> P6{"Validasi saldo & nominal?"}
        P6 -- "Nominal > Saldo / < Min" --> P7["Tampilkan pesan error validasi"]
        P7 --> P4
        P6 -- "Valid" --> P8["Simpan data pengajuan (status: menunggu)"]
        V2 --> V3["Tampilkan daftar pengajuan dana nasabah"]
        V4 --> V5{"Keputusan Verifikasi?"}
        V5 -- "Setujui (Approve)" --> V6{"Saldo nasabah masih cukup?"}
        V6 -- "Tidak Cukup" --> V7["Tampilkan error: Saldo tidak mencukupi"]
        V6 -- "Cukup" --> V8["Buka DB::transaction & potong saldo nasabah"]
        V8 --> V9["Update status penarikan menjadi 'disetujui'"]
        V5 -- "Tolak (Reject)" --> V10["Input catatan alasan penolakan"]
        V10 --> V11["Update status penarikan menjadi 'ditolak'"]
        V9 --> V12["Tampilkan notifikasi berhasil proses"]
        V11 --> V12
    end

    subgraph Partisi_Admin ["Admin (Petugas)"]
        P8 --> V1["Mendapat notifikasi antrean penarikan dana"]
        V1 --> V2["Membuka menu 'Penarikan Dana' di portal Admin"]
        V3 --> V4["Memeriksa rincian & menentukan aksi (Approve / Reject)"]
    end

    subgraph Partisi_DB ["Basis Data (MySQL)"]
        P8 -.-> D_P8[("Insert ke tabel 'penarikan_dana'")]
        V8 -.-> D_V8[("Kurangi 'saldo' pada tabel 'nasabah'")]
        V9 -.-> D_V9[("Update tabel 'penarikan_dana' (diproses_oleh, tgl_cair)")]
        V11 -.-> D_V11[("Update tabel 'penarikan_dana' (catatan_admin)")]
    end

    V12 --> P15
```

### B. Kode PlantUML

```plantuml
@startuml Activity_Penarikan_Dana
skinparam monochrome false
skinparam roundcorner 5

|Nasabah|
start
:Buka menu "Tarik Dana";

|Sistem|
if (Ada pengajuan yang berstatus 'menunggu'?) then (Ya)
  :Tampilkan pesan: "Masih ada pengajuan tertunda";
  stop
else (Tidak)
  :Tampilkan form penarikan dana;
endif

|Nasabah|
:Input nominal penarikan, jenis (segera/terjadwal), & catatan;
:Klik "Kirim Pengajuan";

|Sistem|
if (Nominal valid (>= 10.000 dan <= saldo)?) then (Ya)
  |Basis Data|
  :Insert 'penarikan_dana' (status: 'menunggu');
  |Sistem|
  :Tampilkan pesan: "Pengajuan berhasil dikirim";
else (Tidak)
  |Sistem|
  :Tampilkan notifikasi error validasi;
  stop
endif

|Admin|
:Buka menu Penarikan Dana di dashboard Admin;
:Tinjau data pengajuan nasabah;

if (Keputusan Verifikasi?) then (Disetujui)
  |Sistem|
  if (Saldo nasabah saat ini mencukupi?) then (Ya)
    :Buka DB::transaction;
    |Basis Data|
    :Kurangi saldo pada tabel 'nasabah';
    :Update status 'disetujui' & set diproses_oleh;
    :Commit transaksi;
    |Sistem|
    :Tampilkan pesan sukses persetujuan;
  else (Tidak)
    :Tolak otomatis / beri peringatan saldo kurang;
    stop
  endif
else (Ditolak)
  |Admin|
  :Masukkan catatan alasan penolakan;
  |Sistem|
  |Basis Data|
  :Update status 'ditolak' & simpan catatan_admin;
  |Sistem|
  :Tampilkan notifikasi penolakan berhasil;
endif

|Nasabah|
:Melihat status akhir pengajuan di portal riwayat;
stop
@enduml
```

---

## 3. Activity Diagram: Kalkulasi Penilaian Nasabah Terbaik (Metode SAW)

### A. Diagram Mermaid (Swimlane)

```mermaid
flowchart TD
    subgraph Partisi_Admin ["Admin (Petugas)"]
        S1((Mulai)) --> S2["Membuka menu 'Penilaian Nasabah'"]
        S2 --> S3["Memilih parameter Semester (I atau II) & Tahun"]
        S3 --> S4["Menekan tombol 'Hitung Penilaian'"]
        S15(["Melihat tabel hasil perankingan nasabah terbaik"]) --> S16((Selesai))
    end

    subgraph Partisi_Sistem ["Sistem (Engine SPK SAW)"]
        S4 --> S5["Menentukan rentang bulan (Sem I: Jan-Jun, Sem II: Jul-Des)"]
        S5 --> S6["Query agregasi data setoran nasabah pada periode semester"]
        S6 --> S7{"Ada data transaksi pada semester terkait?"}
        S7 -- "Tidak Ada" --> S8["Kembalikan notifikasi: 'Tidak ada transaksi pada semester ini'"]
        S8 --> S16
        S7 -- "Ada Data" --> S9["Ekstraksi nilai kriteria mentah:<br/>- C1: Bulan aktif x 15 poin (Konsistensi)<br/>- C2: Total kg sampah (Bobot)<br/>- C3: Keragaman kategori sampah"]
        S9 --> S10["Menentukan nilai maksimum tiap kriteria:<br/>max(C1)=90, max(C2), max(C3)"]
        S10 --> S11["Normalisasi Matriks Benefit:<br/>R_ij = X_ij / max(X_j)"]
        S11 --> S12["Perhitungan Nilai Preferensi (Skor SAW):<br/>V_i = (0.50 * R_i1) + (0.30 * R_i2) + (0.20 * R_i3)"]
        S12 --> S13["Sorting nasabah dari skor tertinggi ke terendah"]
        S13 --> S14["Buka DB::transaction:<br/>1. Hapus penilaian lama pada semester/tahun tersebut<br/>2. Simpan rincian skor & nilai normalisasi baru"]
    end

    subgraph Partisi_DB ["Basis Data (MySQL)"]
        S6 -.-> DB_Q[("Select agregasi dari 'transaksi' & 'detail_transaksi'")]
        S14 -.-> DB_Del[("Delete from 'penilaian' where semester & tahun")]
        DB_Del -.-> DB_Ins[("Batch insert ke tabel 'penilaian'")]
    end

    S14 --> S15
```

### B. Kode PlantUML

```plantuml
@startuml Activity_Penilaian_SAW
skinparam monochrome false
skinparam roundcorner 5

|Admin|
start
:Buka menu "Penilaian Nasabah";
:Pilih filter Semester (1 atau 2) & Tahun;
:Klik "Hitung Penilaian";

|Sistem|
:Tentukan rentang bulan (Semester 1: bln 1-6, Semester 2: bln 7-12);
|Basis Data|
:Query akumulasi transaksi dan detail transaksi per nasabah;

|Sistem|
if (Ditemukan data transaksi?) then (Ya)
  :Hitung nilai mentah tiap kriteria:
  - C1 (Konsistensi) = bulan_aktif * 15 poin
  - C2 (Total Berat) = sum(berat_kg)
  - C3 (Keragaman) = count(kategori_id);

  :Tentukan nilai pembagi maksimal:
  - max(C1) = 90
  - max(C2) = max(total_berat)
  - max(C3) = max(keragaman);

  :Lakukan normalisasi matriks (Benefit):
  - norm_C1 = C1 / max(C1)
  - norm_C2 = C2 / max(C2)
  - norm_C3 = C3 / max(C3);

  :Hitung Nilai Akhir (Preferensi SAW):
  Skor = (0.50 * norm_C1) + (0.30 * norm_C2) + (0.20 * norm_C3);

  :Urutkan nasabah berdasarkan Skor tertinggi (descending);

  |Basis Data|
  :Hapus data penilaian lama pada semester & tahun terpilih;
  :Insert hasil evaluasi ke tabel 'penilaian';

  |Sistem|
  :Tampilkan tabel ranking nasabah terbaik;
  |Admin|
  :Melihat daftar nasabah teladan per semester;
  stop
else (Tidak Ada)
  |Sistem|
  :Tampilkan pesan: "Tidak ada transaksi pada semester ini";
  stop
endif
@enduml
```

---

## 4. Activity Diagram: Registrasi Akun dan Verifikasi Email

### A. Diagram Mermaid (Swimlane)

```mermaid
flowchart TD
    subgraph Partisi_Warga ["Warga (Calon Nasabah)"]
        R1((Mulai)) --> R2["Membuka halaman registrasi akun"]
        R2 --> R3["Mengisi formulir: Nama, Email, Password, Konfirmasi"]
        R3 --> R4["Menekan tombol 'Daftar'"]
        R8["Membuka kotak masuk email & klik tautan verifikasi"]
        R12(["Mengakses Dashboard Nasabah"]) --> R13((Selesai))
    end

    subgraph Partisi_Sistem ["Sistem (Aplikasi BASARA)"]
        R4 --> R5{"Validasi input akun?"}
        R5 -- "Data Tidak Valid" --> R6["Tampilkan pesan error validasi"]
        R6 --> R3
        R5 -- "Valid" --> R7["Enkripsi password (bcrypt), buat user role 'nasabah'"]
        R7 --> R7_Mail["Generate signed URL token & kirim email aktivasi"]
        R8 --> R9{"Validasi tanda tangan token URL?"}
        R9 -- "Kadaluarsa / Invalid" --> R10["Tampilkan pesan error verifikasi"]
        R9 -- "Valid" --> R11["Update email_verified_at & buat record entitas 'nasabah'"]
        R11 --> R12
    end

    subgraph Partisi_DB ["Basis Data (MySQL)"]
        R7 -.-> DB_U[("Insert ke tabel 'users' (status: aktif, role: nasabah)")]
        R11 -.-> DB_V[("Update users.email_verified_at = now()")]
        DB_V -.-> DB_N[("Insert ke tabel 'nasabah' (saldo: 0)")]
    end
```

### B. Kode PlantUML

```plantuml
@startuml Activity_Registrasi_Email
skinparam monochrome false
skinparam roundcorner 5

|Warga|
start
:Buka halaman pendaftaran (/register);
:Isi data formulir (Nama, Email, Password);
:Klik tombol "Daftar";

|Sistem|
if (Validasi form pendaftaran?) then (Valid)
  :Hash password (Bcrypt);
  |Basis Data|
  :Insert user baru (role: 'nasabah');
  |Sistem|
  :Generate signed verification URL;
  :Kirim email verifikasi ke alamat warga;
  :Arahkan warga ke halaman 'Notice Verify Email';
else (Tidak Valid)
  |Sistem|
  :Tampilkan pesan error formulir;
  stop
endif

|Warga|
:Buka inbox email & klik link verifikasi;

|Sistem|
if (Cek validitas signed URL token?) then (Valid)
  |Basis Data|
  :Update users.email_verified_at = now();
  :Buat record entitas nasabah (saldo = 0);
  |Sistem|
  :Otentikasi berhasil & alihkan ke Dashboard Nasabah;
  |Warga|
  :Masuk ke portal nasabah & siap bertransaksi;
  stop
else (Invalid / Expired)
  |Sistem|
  :Tampilkan pesan error token;
  stop
endif
@enduml
```

