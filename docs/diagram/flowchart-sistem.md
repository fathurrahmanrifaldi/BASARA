# Perancangan Flowchart Sistem — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Flowchart Sistem (*System Flowchart* / Bagan Alir Sistem)** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis web.

---

## 1. Pengantar Flowchart Sistem

**Flowchart Sistem (*System Flowchart*)** adalah diagram yang menggambarkan aliran data, pemrosesan fisik maupun elektronik, perpindahan dokumen/nota, serta interaksi antar-entitas operasional di dalam sistem informasi secara menyeluruh.

Berbeda dengan flowchart program yang berfokus pada algoritma baris kode, flowchart sistem menggambarkan hubungan kerja antara:
1. **Entitas Manusia / Aktor:** Nasabah (Warga), Petugas Lapangan (Admin), dan Ketua RW (Super Admin).
2. **Proses Manual:** Penimbangan sampah fisik, penyerahan uang kas, pemeriksaan fisik limbah.
3. **Proses Komputer (Aplikasi Web):** Validasi masukan, kalkulasi subtotal dan total dinamis, eksekusi algoritma SPK SAW, otentikasi peran.
4. **Media Penyimpanan (Basis Data MySQL):** Penyimpanan tabel transaksi, saldo nasabah, master tarif sampah, dan mutasi kas.
5. **Keluaran / Dokumen (*Output / Document*):** Tampilan dasbor, bukti transaksi, dan laporan rekapitulasi keuangan/operasional.

Terdapat **5 modul flowchart sistem utama** pada BASARA:
1. **Flowchart Sistem: Pencatatan Transaksi Setoran Sampah Warga**
2. **Flowchart Sistem: Pengajuan & Pencairan Penarikan Dana Tabungan**
3. **Flowchart Sistem: Penilaian Kinerja Nasabah Terbaik (SPK Metode SAW)**
4. **Flowchart Sistem: Penjualan Sampah ke Mitra Pengepul**
5. **Flowchart Sistem: Pelaporan & Monitoring Eksekutif (Super Admin)**

---

## 2. Flowchart Sistem 1: Pencatatan Transaksi Setoran Sampah

### A. Deskripsi Alur Prosedur
1. Warga (Nasabah) mendatangi posko bank sampah RW 042 dengan membawa sampah yang telah dipilah.
2. Petugas Admin melakukan penimbangan fisik per kategori sampah.
3. Admin membuka aplikasi BASARA pada modul Transaksi Setoran dan memilih nama nasabah yang bersangkutan.
4. Admin menginput jenis kategori sampah dan bobot (kg).
5. Sistem secara otomatis menghitung nilai rupiah per kategori ($\text{berat} \times \text{tarif}$) dan menjumlahkan total setoran.
6. Admin menanyakan opsi pencairan: apakah saldo disimpan sebagai tabungan, atau langsung dicairkan sebagian/seluruhnya (*penarikan segera*).
7. Admin menekan tombol simpan, sistem memvalidasi dan mengeksekusi *database transaction*: mencatat ke tabel `transaksi`, rincian ke `detail_transaksi`, dan menambahkan nilai ke saldo `nasabah`.
8. Jika ada penarikan segera, sistem sekaligus memotong saldo dan mencatat ke tabel `penarikan_dana` berstatus `disetujui`.
9. Sistem menampilkan konfirmasi sukses, dan petugas mengembalikan bukti transaksi/uang tunai kepada nasabah.

### B. Visualisasi Diagram (Mermaid)

```mermaid
flowchart TD
    %% Partisi
    subgraph Warga ["Warga (Nasabah)"]
        W1([Mulai]) --> W2[/Membawa sampah terpilah ke posko/]
        W10[/Menerima info saldo bertambah / uang pencairan tunai/] --> W11([Selesai])
    end

    subgraph Admin ["Petugas Lapangan (Admin)"]
        W2 --> A1[Menimbang fisik sampah per kategori]
        A1 --> A2[/Akses menu Tambah Transaksi/]
        A3[/Pilih nasabah & tanggal setoran/]
        A4[/Input baris kategori & bobot kg/]
        A5[/Pilih opsi penarikan: Tidak / Segera / Terjadwal/]
        A6[Klik tombol 'Simpan Transaksi']
        A9[Menyerahkan uang pencairan tunai jika opsi segera]
    end

    subgraph Sistem ["Sistem Web BASARA (Laravel)"]
        A2 --> S1[Render formulir input setoran]
        S1 --> A3
        A3 --> A4
        A4 --> S2[Kalkulasi subtotal dan total rupiah secara otomatis]
        S2 --> A5
        A5 --> A6
        A6 --> S3{Validasi input berhasil?}
        S3 -- Tidak --> S4[Tampilkan pesan error validasi]
        S4 --> A4
        S3 -- Ya --> S5[Buka DB::transaction]
        S5 --> S6[Hitung total nilai setoran]
        S11{Opsi penarikan?}
        S12[Kurangi saldo & catat penarikan status 'disetujui']
        S13[Catat pengajuan penarikan status 'menunggu']
        S14[Commit transaksi database]
        S15[Tampilkan notifikasi berhasil & bukti transaksi]
    end

    subgraph Database ["Basis Data (MySQL)"]
        S6 --> D1[(Simpan header ke tabel 'transaksi')]
        D1 --> D2[(Simpan detail ke tabel 'detail_transaksi')]
        D2 --> D3[(Update penambahan saldo di tabel 'nasabah')]
        D3 --> S11
        S12 --> D4[(Insert ke 'penarikan_dana' & update saldo)]
        S13 --> D5[(Insert ke 'penarikan_dana')]
        D4 --> S14
        D5 --> S14
        S11 -- Tidak Ada Penarikan --> S14
        S14 --> S15
    end

    S15 --> A9
    A9 --> W10
```

### C. Kode PlantUML Flowchart Sistem Setoran

```plantuml
@startuml Flowchart_Sistem_Setoran
skinparam monochrome false
skinparam roundcorner 5

|Warga|
start
:Membawa sampah terpilah ke posko;

|Admin|
:Menimbang sampah fisik per kategori;
:Buka menu Tambah Transaksi di aplikasi;

|Sistem|
:Tampilkan formulir transaksi dinamis;

|Admin|
:Pilih data nasabah & tanggal;
:Input kategori sampah & berat (kg);

|Sistem|
:Hitung otomatis subtotal & total nilai (berat x harga);

|Admin|
:Tentukan opsi penarikan dana;
:Klik "Simpan Transaksi";

|Sistem|
if (Validasi data valid?) then (Ya)
  :Buka DB::transaction;
  |Basis Data|
  :Insert record ke tabel 'transaksi';
  :Insert record ke tabel 'detail_transaksi';
  :Update 'nasabah' (saldo = saldo + total_nilai);
  |Sistem|
  if (Opsi Penarikan Dana?) then (Segera / Tunai Langsung)
    |Basis Data|
    :Update 'nasabah' (saldo = saldo - total_nilai);
    :Insert 'penarikan_dana' (status: 'disetujui');
    |Admin|
    :Serahkan uang tunai pencairan kepada nasabah;
  else if (Terjadwal) then
    |Basis Data|
    :Insert 'penarikan_dana' (status: 'menunggu');
  else (Tidak Menarik Saldo)
    ' Tabungan disimpan
  endif
  |Basis Data|
  :Commit transaksi basis data;
  |Sistem|
  :Tampilkan notifikasi sukses & cetak bukti transaksi;
  |Warga|
  :Menerima bukti penimbangan & mutasi saldo;
  stop
else (Tidak)
  |Sistem|
  :Tampilkan notifikasi kesalahan input;
  |Admin|
  :Koreksi data timbangan;
  detach
endif
@enduml
```

---

## 3. Flowchart Sistem 2: Pengajuan & Verifikasi Penarikan Dana

### A. Deskripsi Alur Prosedur
1. Nasabah login ke portal mandiri dan membuka menu **Penarikan Dana**.
2. Sistem memeriksa apakah nasabah memiliki permohonan penarikan terdahulu yang masih berstatus `menunggu`. Jika ada, pengajuan baru dikunci untuk mencegah *double claim*.
3. Jika bersih, nasabah menginput nominal penarikan (minimal Rp 10.000, maksimal senilai saldo terkini) dan memilih tipe pencairan (*segera* / *terjadwal*).
4. Nasabah menekan kirim, sistem memvalidasi dan menyimpan pengajuan ke tabel `penarikan_dana` berstatus `menunggu`.
5. Petugas Admin menerima daftar pengajuan di dashboard admin.
6. Admin memeriksa ketersediaan saldo nasabah dan kas posko, kemudian memilih aksi: **Setujui (*Approve*)** atau **Tolak (*Reject*)**.
7. Jika disetujui: sistem secara transaksional memotong saldo nasabah dan mengubah status penarikan menjadi `disetujui`. Petugas menyerahkan uang tunai pada hari pencairan.
8. Jika ditolak: admin memasukkan alasan pada catatan penolakan, saldo tidak terpotong, dan nasabah menerima notifikasi alasan penolakan di portalnya.

### B. Visualisasi Diagram (Mermaid)

```mermaid
flowchart TD
    subgraph Nasabah ["Nasabah (Warga)"]
        N1([Mulai]) --> N2[/Buka menu Tarik Dana di portal nasabah/]
        N4[/Input jumlah penarikan, jenis, & catatan/]
        N5[Klik tombol 'Kirim Pengajuan']
        N15[/Cek status di portal: Disetujui / Ditolak/]
        N16[/Menerima uang tunai pencairan/] --> N17([Selesai])
    end

    subgraph Sistem ["Sistem Web BASARA (Laravel)"]
        N2 --> S1{Ada antrean status 'menunggu'?}
        S1 -- Ya --> S2[Kunci tombol & tampilkan peringatan: Ada permohonan pending]
        S2 --> N17
        S1 -- Tidak --> S3[Tampilkan form pengajuan & saldo terkini]
        S3 --> N4
        N4 --> N5
        N5 --> S4{Validasi nominal: >= 10.000 & <= saldo?}
        S4 -- Gagal --> S5[Tampilkan notifikasi error nominal tidak valid]
        S5 --> N4
        S4 -- Berhasil --> S6[Simpan ke basis data status: 'menunggu']
        
        A2 --> S7[Tampilkan tabel antrean penarikan dana]
        A4 --> S8{Keputusan Admin?}
        S8 -- Approve --> S9{Saldo nasabah masih mencukupi?}
        S9 -- Tidak Cukup --> S10[Tolak aksi & beri peringatan saldo kurang]
        S9 -- Cukup --> S11[Buka DB::transaction]
        S11 --> S12[Potong saldo nasabah & ubah status: 'disetujui']
        S8 -- Reject --> S13[Ubah status: 'ditolak' & simpan catatan admin]
        S12 --> S14[Tampilkan notifikasi berhasil diproses]
        S13 --> S14
    end

    subgraph Admin ["Petugas Lapangan (Admin)"]
        S6 --> A1[Menerima informasi pengajuan baru]
        A1 --> A2[/Buka menu Penarikan Dana di portal admin/]
        S7 --> A3[Tinjau data nasabah & nominal penarikan]
        A3 --> A4{Persetujuan Admin}
        A4 -- Setujui --> A4_A[Klik 'Setujui']
        A4 -- Tolak --> A4_R[Input alasan penolakan & klik 'Tolak']
        A4_A --> S8
        A4_R --> S8
        S14 --> A5[Menyerahkan uang kas fisik saat nasabah mengambil]
    end

    subgraph Database ["Basis Data (MySQL)"]
        S6 -.-> D1[(Insert tabel 'penarikan_dana' status: 'menunggu')]
        S12 -.-> D2[(Update tabel 'nasabah' decrement saldo)]
        D2 -.-> D3[(Update tabel 'penarikan_dana' status: 'disetujui')]
        S13 -.-> D4[(Update tabel 'penarikan_dana' status: 'ditolak')]
    end

    S14 --> N15
    A5 --> N16
```

### C. Kode PlantUML Flowchart Sistem Penarikan Dana

```plantuml
@startuml Flowchart_Sistem_Penarikan
skinparam monochrome false
skinparam roundcorner 5

|Nasabah|
start
:Buka menu Penarikan Dana;

|Sistem|
if (Apakah terdapat pengajuan yang masih 'menunggu'?) then (Ya)
  :Tampilkan pesan: Pengajuan sebelumnya masih diproses;
  stop
else (Tidak)
  :Tampilkan formulir penarikan dana;
endif

|Nasabah|
:Input jumlah penarikan (min 10.000), jenis (segera/terjadwal), & catatan;
:Klik "Kirim Pengajuan";

|Sistem|
if (Nominal valid (>= 10.000 dan <= saldo)?) then (Ya)
  |Basis Data|
  :Insert ke tabel 'penarikan_dana' (status: 'menunggu');
  |Sistem|
  :Tampilkan pesan sukses pengajuan;
else (Tidak)
  |Sistem|
  :Tampilkan pesan error validasi nominal;
  stop
endif

|Admin|
:Buka menu Penarikan Dana di dashboard admin;
:Tinjau pengajuan nasabah;

if (Keputusan Verifikasi Admin?) then (Disetujui)
  |Sistem|
  if (Saldo nasabah saat ini mencukupi?) then (Ya)
    :Buka DB::transaction;
    |Basis Data|
    :Update saldo nasabah (decrement jumlah);
    :Update status 'disetujui', tgl_cair, diproses_oleh;
    :Commit transaksi;
    |Admin|
    :Serahkan dana kas tunai ke nasabah;
  else (Tidak)
    |Sistem|
    :Peringatan: Saldo nasabah tidak mencukupi;
    stop
  endif
else (Ditolak)
  |Admin|
  :Ketik alasan penolakan pada catatan admin;
  |Basis Data|
  :Update status 'ditolak' & simpan catatan_admin;
endif

|Nasabah|
:Melihat riwayat status penarikan di portal;
if (Status == Disetujui?) then (Ya)
  :Terima dana pencairan tunai;
  stop
else (Ditolak)
  :Membaca alasan penolakan admin;
  stop
endif
@enduml
```

---

## 4. Flowchart Sistem 3: Penilaian Nasabah Terbaik (Metode SPK SAW)

### A. Deskripsi Alur Prosedur
1. Pada akhir semester, Admin membuka modul **Penilaian Nasabah**.
2. Admin memilih parameter periode: **Semester** (1: Jan-Jun / 2: Jul-Des) dan **Tahun**.
3. Admin menekan tombol **"Hitung Penilaian"**.
4. Sistem mengekstrak seluruh data transaksi dan detail setoran nasabah pada rentang bulan semester terpilih dari database.
5. Sistem mengagregasi nilai kriteria mentah:
   - $C_1$ (Konsistensi): Jumlah bulan aktif menyetor $\times 15$ poin (maksimal 90).
   - $C_2$ (Total Berat): Akumulasi berat limbah (kg) yang disetorkan.
   - $C_3$ (Keragaman Jenis): Total jenis kategori sampah yang disetor.
6. Sistem menentukan pembagi nilai maksimum: $\max(C_1)=90, \max(C_2), \max(C_3)$.
7. Sistem melakukan normalisasi matriks *benefit*:
   $$R_{ij} = \frac{X_{ij}}{\max(X_j)}$$
8. Sistem menghitung nilai preferensi akhir (Skor SAW) berdasarkan bobot:
   $$V_i = (0.50 \times R_{i1}) + (0.30 \times R_{i2}) + (0.20 \times R_{i3})$$
9. Sistem mengurutkan peringkat (*sorting descending*) berdasarkan skor tertinggi.
10. Sistem menghapus rekam penilaian lama pada semester/tahun terkait (`delete`), lalu menyimpan hasil perangkingan baru ke tabel `penilaian`.
11. Sistem menampilkan tabel peringkat nasabah terbaik (disertai medali/predikat) yang dapat dilihat oleh Admin dan Super Admin.

### B. Visualisasi Diagram (Mermaid)

```mermaid
flowchart TD
    subgraph Admin ["Petugas Lapangan (Admin)"]
        SP1([Mulai]) --> SP2[/Buka menu Penilaian Nasabah/]
        SP2 --> SP3[/Pilih parameter Semester 1 atau 2 dan Tahun/]
        SP3 --> SP4[Klik tombol 'Hitung Penilaian']
        SP15[/Melihat tabel ranking nasabah terbaik per semester/] --> SP16([Selesai])
    end

    subgraph Sistem ["Sistem Web BASARA (Engine SPK SAW)"]
        SP4 --> SP5[Tentukan batas rentang bulan semester]
        SP5 --> SP6[Query agregasi setoran nasabah pada periode semester]
        SP6 --> SP7{Ada transaksi pada semester tersebut?}
        SP7 -- Tidak --> SP8[Tampilkan pesan peringatan: Transaksi nihil]
        SP8 --> SP16
        SP7 -- Ya --> SP9["Ekstraksi Nilai Mentah Kriteria:<br/>- C1 = bulan_aktif x 15 poin<br/>- C2 = total berat kg sampah<br/>- C3 = keragaman jenis sampah"]
        SP9 --> SP10["Tentukan Pembagi Maksimum:<br/>max(C1)=90, max(C2), max(C3)"]
        SP10 --> SP11["Normalisasi Matriks Benefit:<br/>R_ij = X_ij / max(X_j)"]
        SP11 --> SP12["Hitung Skor Preferensi SAW:<br/>Skor = (0.50 * R1) + (0.30 * R2) + (0.20 * R3)"]
        SP12 --> SP13[Urutkan nasabah berdasarkan skor tertinggi secara desendens]
        SP13 --> SP14[Buka DB::transaction & timpa data evaluasi semester tersebut]
        SP14 --> SP14_Out[Render tabel peringkat nasabah]
    end

    subgraph Database ["Basis Data (MySQL)"]
        SP6 -.-> DB_Trx[(Query tabel 'transaksi' & 'detail_transaksi')]
        SP14 -.-> DB_Del[(DELETE FROM 'penilaian' WHERE semester & tahun)]
        DB_Del -.-> DB_Ins[(Batch INSERT hasil perhitungan ke tabel 'penilaian')]
    end

    SP14_Out --> SP15
```

---

## 5. Flowchart Sistem 4: Penjualan Sampah ke Mitra Pengepul

### A. Deskripsi Alur Prosedur
1. Sampah yang terkumpul di gudang bank sampah RW 042 dipersiapkan untuk dijual ke pengepul rekanan.
2. Pihak pengepul mendatangi gudang, menimbang total muatan armada, dan menyepakati nominal pembelian kotor/bersih.
3. Pengepul menyerahkan dana tunai/transfer ke petugas bank sampah.
4. Petugas Admin mengakses menu **Penjualan Pengepul** pada aplikasi BASARA.
5. Admin menginput tanggal penjualan, total nominal uang yang diterima, nama pengepul/catatan pengiriman.
6. Sistem memvalidasi dan menyimpan transaksi ke tabel `penjualan_pengepul`.
7. Nilai penjualan secara otomatis diakumulasikan ke dalam ringkasan kas masuk operasional bank sampah pada laporan bulanan.

### B. Visualisasi Diagram (Mermaid)

```mermaid
flowchart TD
    subgraph Mitra ["Pihak Pengepul / Mitra"]
        P1([Mulai]) --> P2[/Mendatangi gudang posko bank sampah/]
        P2 --> P3[Menimbang total muatan sampah di armada]
        P3 --> P4[/Menyerahkan uang pembayaran ke petugas/]
        P4 --> P9([Selesai])
    end

    subgraph Admin ["Petugas Lapangan (Admin)"]
        P4 --> A1[Menerima uang kas masuk penjualan sampah]
        A1 --> A2[/Buka menu Penjualan ke Pengepul/]
        A2 --> A3[/Input tanggal penjualan, total uang, & catatan armada/]
        A3 --> A4[Klik tombol 'Simpan Penjualan']
        A7[/Menerima konfirmasi pencatatan berhasil/] --> P9
    end

    subgraph Sistem ["Sistem Web BASARA (Laravel)"]
        A2 --> S1[Render form input penjualan pengepul]
        S1 --> A3
        A4 --> S2{Validasi nominal > 0 & tanggal valid?}
        S2 -- Tidak --> S3[Tampilkan pesan error validasi]
        S3 --> A3
        S2 -- Ya --> S4[Simpan data penjualan ke basis data]
        S4 --> S5[Integrasikan total dana ke kalkulasi kas masuk bulanan]
        S5 --> A7
    end

    subgraph Database ["Basis Data (MySQL)"]
        S4 -.-> DB_Jual[(INSERT ke tabel 'penjualan_pengepul')]
        S5 -.-> DB_Lap[(Teragregasi ke modul Laporan Keuangan)]
    end
```

---

## 6. Flowchart Sistem 5: Pelaporan & Monitoring Eksekutif (Super Admin)

### A. Deskripsi Alur Prosedur
1. Super Admin (Ketua RW) login ke portal eksekutif.
2. Membuka menu **Laporan & Analitik Keuangan**.
3. Memilih filter bulan dan tahun yang ingin dievaluasi.
4. Sistem mengekstrak data dari berbagai tabel relasional:
   - Total nilai setoran warga (`transaksi`).
   - Komposisi tonase limbah per kategori (`detail_transaksi` & `kategori_sampah`).
   - Total dana tabungan yang telah dicairkan (`penarikan_dana`).
   - Total pendapatan kas dari mitra daur ulang (`penjualan_pengepul`).
   - Rekap keaktifan input per petugas admin lapangan (`transaksi.admin_id`).
5. Sistem menyajikan data dalam bentuk tabel rekapitulasi, kartu ringkasan keuangan bulanan, serta grafik tren interaktif (*Chart.js*).
6. Super Admin menganalisis neraca perputaran uang dan mengambil keputusan strategis (penetapan insentif nasabah, evaluasi harga sampah, pembinaan warga).

### B. Visualisasi Diagram (Mermaid)

```mermaid
flowchart TD
    subgraph SuperAdmin ["Super Admin (Ketua RW)"]
        SA1([Mulai]) --> SA2[/Login ke portal Super Admin/]
        SA2 --> SA3[/Akses menu Laporan & Analisis Eksekutif/]
        SA3 --> SA4[/Pilih filter periode Bulan dan Tahun/]
        SA4 --> SA5[Klik tombol 'Tampilkan Laporan']
        SA10[/Menganalisis neraca kas, tren tonase, & kinerja admin/]
        SA10 --> SA11[Mengambil keputusan kebijakan lingkungan RW 042] --> SA12([Selesai])
    end

    subgraph Sistem ["Sistem Web BASARA (Laravel)"]
        SA5 --> S1[Tangkap parameter bulan dan tahun]
        S1 --> S2[Kueri agregasi setoran nasabah bulan terkait]
        S1 --> S3[Kueri komposisi sampah per kategori]
        S1 --> S4[Kueri rekapitulasi pencairan tabungan nasabah]
        S1 --> S5[Kueri pendapatan penjualan ke pengepul]
        S1 --> S6[Kueri rekap aktivitas per petugas admin]
        S2 & S3 & S4 & S5 & S6 --> S7[Kalkulasi ringkasan neraca keuangan operasional]
        S7 --> S8[Generate grafik tren Chart.js & tabel rekapitulasi]
        S8 --> SA10
    end

    subgraph Database ["Basis Data (MySQL)"]
        S2 -.-> D1[(Tabel 'transaksi' & 'nasabah')]
        S3 -.-> D2[(Tabel 'detail_transaksi' & 'kategori_sampah')]
        S4 -.-> D3[(Tabel 'penarikan_dana')]
        S5 -.-> D4[(Tabel 'penjualan_pengepul')]
        S6 -.-> D5[(Tabel 'users' role: admin)]
    end
```

---

## 7. Tabel Simbol Standar Flowchart Sistem

Untuk kelengkapan penjelasan simbolik pada bab lampiran laporan ilmiah:

| Simbol Standar | Nama Simbol | Deskripsi Fungsi dalam Sistem BASARA |
| :---: | :--- | :--- |
| ![Terminal](https://via.placeholder.com/60x30/22c55e/ffffff?text=Terminal) | **Terminal Point** | Menunjukkan titik awal (*Start/Mulai*) atau titik akhir (*Stop/Selesai*) dari suatu alur sistem. |
| ![Process](https://via.placeholder.com/60x30/3b82f6/ffffff?text=Proses) | **Proses Komputer** | Pemrosesan data otomatis oleh sistem web Laravel (contoh: kalkulasi subtotal, normalisasi SAW, otentikasi login). |
| ![Manual](https://via.placeholder.com/60x30/f59e0b/ffffff?text=Manual) | **Proses Manual** | Kegiatan fisik manusia tanpa perantara komputer (contoh: menimbang sampah fisik, menyerahkan uang kas tunai). |
| ![Decision](https://via.placeholder.com/60x30/ef4444/ffffff?text=Decision) | **Keputusan / Decision** | Percabangan kondisi logika sistem (contoh: validasi formulir, verifikasi persetujuan penarikan, cek ketersediaan saldo). |
| ![Data](https://via.placeholder.com/60x30/6366f1/ffffff?text=I%2FO) | **Input / Output Data** | Masukan data pengguna melalui formulir web atau keluaran informasi pada layar monitor. |
| ![Database](https://via.placeholder.com/60x30/0ea5e9/ffffff?text=Database) | **Penyimpanan Basis Data** | Penyimpanan tabel relasional fisik pada basis data MySQL. |
| ![Flow](https://via.placeholder.com/60x30/64748b/ffffff?text=%E2%86%92) | **Garis Alir (*Flowline*)** | Menunjukkan arah pergerakan instruksi data atau dokumen dari satu tahapan ke tahapan lainnya. |

