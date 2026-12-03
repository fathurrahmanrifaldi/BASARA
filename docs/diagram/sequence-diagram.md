# Perancangan Sequence Diagram — Sistem Informasi Bank Sampah RW 042 (BASARA)

Dokumen ini memuat perancangan **Sequence Diagram** untuk laporan ilmiah aplikasi **BASARA (Bank Sampah RW 042)** berbasis Laravel.

---

## 1. Pengantar Sequence Diagram

**Sequence Diagram** adalah diagram UML yang memodelkan aspek dinamis dari sistem dengan mendokumentasikan interaksi antar-objek berdasarkan urutan waktu (*chronological order*). Diagram ini memperlihatkan pertukaran pesan (*messages*) antara:
- **Aktor (*Actor*)**: Pengguna yang berinteraksi dengan antarmuka sistem.
- **Boundary / View**: Komponen tampilan antarmuka web (Blade Template).
- **Control / Controller**: Pengendali logika bisnis aplikasi Laravel (*MVC Pattern*).
- **Entity / Model**: Representasi entitas Eloquent ORM.
- **Database**: Sistem manajemen basis data (MySQL) yang mengeksekusi *query* dan transaksi atomik.

Terdapat **4 proses bisnis utama** yang dimodelkan:
1. **Pencatatan Transaksi Setoran Sampah Multi-Item & Update Saldo**
2. **Pengajuan dan Verifikasi Penarikan Dana Tabungan Nasabah**
3. **Kalkulasi Penilaian Nasabah Terbaik Menggunakan Metode SAW**
4. **Registrasi Akun Nasabah dan Verifikasi Email**

---

## 2. Sequence Diagram 1: Pencatatan Transaksi Setoran Sampah

### Deskripsi
Admin menimbang sampah warga, menginput rincian per kategori, dan sistem secara otomatis menghitung nilai rupiah, mencatat transaksi, menambah saldo nasabah, serta memproses penarikan saldo langsung (*segera*) jika diminta dalam satu kesatuan transaksi database (`DB::transaction`).

### A. Diagram Mermaid

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Admin (Petugas)
    participant V as Transaksi Create (View)
    participant C as TransaksiController
    participant DB as DB::transaction
    participant T as Transaksi (Model)
    participant DT as DetailTransaksi (Model)
    participant N as Nasabah (Model)
    participant PD as PenarikanDana (Model)
    participant SQL as Basis Data (MySQL)

    Admin->>V: Buka halaman Tambah Transaksi
    V->>C: GET /admin/transaksi/create
    C->>SQL: Query data Nasabah & KategoriSampah
    SQL-->>C: Data Nasabah & Kategori
    C-->>V: Render form create.blade.php
    V-->>Admin: Tampilkan form transaksi

    Admin->>V: Pilih nasabah, tanggal, input kategori, berat (kg), opsi penarikan
    Admin->>V: Klik tombol "Simpan Transaksi"
    V->>C: POST /admin/transaksi (Request Data)
    
    rect rgb(240, 248, 255)
        Note over C: Validasi Input (nasabah_id, tanggal, kategori_id[], berat_kg[])
        alt Validasi Gagal
            C-->>V: Return back with validation errors
            V-->>Admin: Tampilkan pesan error validasi
        end
    end

    C->>DB: DB::transaction(callback)
    activate DB
    Note over DB: Hitung total nilai: sum(berat_kg * harga_per_kg)

    DB->>T: Transaksi::create(nasabah_id, admin_id, tanggal, total_nilai)
    T->>SQL: INSERT INTO transaksi
    SQL-->>T: Transaksi ID

    loop Untuk Setiap Item Sampah
        DB->>DT: $transaksi->detail()->create(kategori_id, berat_kg, nilai)
        DT->>SQL: INSERT INTO detail_transaksi
    end

    DB->>N: Nasabah::find(nasabah_id)->increment('saldo', total_nilai)
    N->>SQL: UPDATE nasabah SET saldo = saldo + total_nilai

    opt Opsi Penarikan Dana Dipilih
        alt penarikan_jenis == 'segera'
            DB->>N: decrement('saldo', total_nilai)
            N->>SQL: UPDATE nasabah SET saldo = saldo - total_nilai
            DB->>PD: PenarikanDana::create(status='disetujui', diproses_oleh=admin_id)
            PD->>SQL: INSERT INTO penarikan_dana
        else penarikan_jenis == 'terjadwal'
            DB->>PD: PenarikanDana::create(status='menunggu', tanggal_diminta)
            PD->>SQL: INSERT INTO penarikan_dana
        end
    end

    DB->>SQL: COMMIT TRANSACTION
    deactivate DB

    C-->>V: Redirect /admin/transaksi with success message
    V-->>Admin: Tampilkan daftar transaksi & notifikasi berhasil
```

### B. Kode PlantUML

```plantuml
@startuml Sequence_Transaksi_Setoran
autonumber
skinparam monochrome false
skinparam roundcorner 5

actor Admin
boundary "admin.transaksi.create\n(View)" as View
control "TransaksiController" as Controller
entity "DB::transaction" as DBTrx
entity "Transaksi" as ModelTrx
entity "DetailTransaksi" as ModelDetail
entity "Nasabah" as ModelNasabah
entity "PenarikanDana" as ModelPenarikan
database "MySQL Database" as DB

Admin -> View : Akses form input setoran
View -> Controller : GET /admin/transaksi/create
Controller -> DB : SELECT Nasabah & KategoriSampah
DB --> Controller : Data Nasabah & Kategori
Controller --> View : Tampilkan form input dinamis
View --> Admin : Form siap diisi

Admin -> View : Input nasabah, tanggal, item sampah (kg), opsi penarikan
Admin -> View : Klik "Simpan Transaksi"
View -> Controller : POST /admin/transaksi (Request)

Controller -> Controller : Validasi form request
alt Validasi Gagal
    Controller --> View : Redirect back dengan error
    View --> Admin : Pesan error validasi
else Validasi Berhasil
    Controller -> DBTrx : Eksekusi DB::transaction()
    activate DBTrx
    
    DBTrx -> ModelTrx : Transaksi::create(...)
    ModelTrx -> DB : INSERT INTO transaksi
    DB --> ModelTrx : ID Transaksi

    loop Tiap baris kategori sampah
        DBTrx -> ModelDetail : $transaksi->detail()->create(...)
        ModelDetail -> DB : INSERT INTO detail_transaksi
    end

    DBTrx -> ModelNasabah : increment('saldo', total_nilai)
    ModelNasabah -> DB : UPDATE nasabah SET saldo = saldo + total_nilai

    alt Penarikan Segera (Instant)
        DBTrx -> ModelNasabah : decrement('saldo', total_nilai)
        ModelNasabah -> DB : UPDATE nasabah SET saldo = saldo - total_nilai
        DBTrx -> ModelPenarikan : create(status='disetujui', tgl_cair=today)
        ModelPenarikan -> DB : INSERT INTO penarikan_dana
    else Penarikan Terjadwal
        DBTrx -> ModelPenarikan : create(status='menunggu', tgl_diminta)
        ModelPenarikan -> DB : INSERT INTO penarikan_dana
    end

    DBTrx -> DB : COMMIT
    deactivate DBTrx

    Controller --> View : Redirect route('admin.transaksi.index')
    View --> Admin : Notifikasi "Transaksi berhasil disimpan"
end
@enduml
```

---

## 3. Sequence Diagram 2: Pengajuan dan Verifikasi Penarikan Dana

### Deskripsi
Nasabah mengajukan penarikan tabungan melalui portal warga. Petugas admin meninjau antrean penarikan dan memutuskan persetujuan (*approval* yang memotong saldo) atau penolakan (*rejection* dengan alasan catatan).

### A. Diagram Mermaid

```mermaid
sequenceDiagram
    autonumber
    actor Nasabah as Nasabah (Warga)
    actor Admin as Admin (Petugas)
    participant NV as Penarikan Nasabah (View)
    participant NC as Nasabah\PenarikanDanaController
    participant AV as Penarikan Admin (View)
    participant AC as Admin\PenarikanDanaController
    participant PD as PenarikanDana (Model)
    participant N as Nasabah (Model)
    participant SQL as Basis Data (MySQL)

    %% Sesi 1: Pengajuan oleh Nasabah
    Note over Nasabah, NC: Fase 1: Pengajuan Pencairan Dana oleh Nasabah
    Nasabah->>NV: Buka form permohonan penarikan
    NV->>NC: GET /nasabah-portal/penarikan/create
    NC->>SQL: Cek apakah ada status 'menunggu'
    alt Masih Ada Pengajuan Tertunda
        SQL-->>NC: Ada record menunggu
        NC-->>NV: Redirect with error: "Masih ada pengajuan menunggu"
        NV-->>Nasabah: Tampilkan peringatan
    else Tidak Ada Pengajuan Tertunda
        NC-->>NV: Render view create form
        NV-->>Nasabah: Tampilkan form penarikan (info saldo saat ini)
    end

    Nasabah->>NV: Input jumlah (min. 10.000), jenis, catatan
    Nasabah->>NV: Klik "Kirim Pengajuan"
    NV->>NC: POST /nasabah-portal/penarikan (jumlah, jenis, tanggal)
    Note over NC: Validasi: numeric, min:10000, max:saldo
    NC->>PD: PenarikanDana::create(status='menunggu')
    PD->>SQL: INSERT INTO penarikan_dana
    SQL-->>PD: Success
    NC-->>NV: Redirect /nasabah-portal/penarikan with success message
    NV-->>Nasabah: Tampilkan status "Menunggu Konfirmasi Admin"

    %% Sesi 2: Verifikasi oleh Admin
    Note over Admin, AC: Fase 2: Verifikasi & Persetujuan oleh Admin
    Admin->>AV: Buka menu Penarikan Dana
    AV->>AC: GET /admin/penarikan-dana
    AC->>SQL: Query PenarikanDana with Nasabah & User
    SQL-->>AC: List antrean penarikan dana
    AC-->>AV: Render index.blade.php
    AV-->>Admin: Tampilkan daftar pengajuan dana

    alt Admin Menyetujui (Approve)
        Admin->>AV: Klik tombol "Setujui"
        AV->>AC: POST /admin/penarikan-dana/{id}/approve
        AC->>SQL: Query Nasabah & cek kecukupan saldo
        alt Saldo Nasabah Tidak Cukup
            AC-->>AV: Return error: "Saldo nasabah tidak mencukupi"
        else Saldo Cukup
            AC->>SQL: BEGIN TRANSACTION
            AC->>N: decrement('saldo', jumlah)
            N->>SQL: UPDATE nasabah SET saldo = saldo - jumlah
            AC->>PD: update(status='disetujui', tgl_cair=today, diproses_oleh=admin_id)
            PD->>SQL: UPDATE penarikan_dana
            AC->>SQL: COMMIT TRANSACTION
            AC-->>AV: Return success: "Penarikan disetujui"
            AV-->>Admin: Status pengajuan diperbarui 'Disetujui'
        end
    else Admin Menolak (Reject)
        Admin->>AV: Input catatan alasan & klik "Tolak"
        AV->>AC: POST /admin/penarikan-dana/{id}/reject
        AC->>PD: update(status='ditolak', catatan_admin, diproses_oleh=admin_id)
        PD->>SQL: UPDATE penarikan_dana
        AC-->>AV: Return success: "Pengajuan ditolak"
        AV-->>Admin: Status pengajuan diperbarui 'Ditolak'
    end
```

### B. Kode PlantUML

```plantuml
@startuml Sequence_Penarikan_Dana
autonumber
skinparam monochrome false
skinparam roundcorner 5

actor Nasabah
actor Admin
boundary "Portal Nasabah (View)" as ViewNasabah
control "Nasabah\\PenarikanDanaController" as CtrNasabah
boundary "Portal Admin (View)" as ViewAdmin
control "Admin\\PenarikanDanaController" as CtrAdmin
entity "PenarikanDana" as ModelPenarikan
entity "Nasabah" as ModelNasabah
database "MySQL Database" as DB

== 1. Pengajuan Penarikan oleh Nasabah ==
Nasabah -> ViewNasabah : Buka form tarik dana
ViewNasabah -> CtrNasabah : GET /nasabah-portal/penarikan/create
CtrNasabah -> DB : Cek apakah ada pengajuan berstatus 'menunggu'
alt Ada Pengajuan Menunggu
    DB --> CtrNasabah : Status menunggu ditemukan
    CtrNasabah --> ViewNasabah : Redirect back dengan error
    ViewNasabah --> Nasabah : Tampilkan pesan peringatan
else Tidak Ada Pengajuan Tertunda
    CtrNasabah --> ViewNasabah : Tampilkan formulir penarikan
    ViewNasabah --> Nasabah : Form input nominal penarikan
end

Nasabah -> ViewNasabah : Masukkan nominal (min 10.000 <= saldo), jenis, catatan
Nasabah -> ViewNasabah : Klik tombol "Kirim Pengajuan"
ViewNasabah -> CtrNasabah : POST /nasabah-portal/penarikan (Request)
CtrNasabah -> CtrNasabah : Validasi nominal <= saldo nasabah
CtrNasabah -> ModelPenarikan : create(status='menunggu')
ModelPenarikan -> DB : INSERT INTO penarikan_dana
DB --> ModelPenarikan : Success
CtrNasabah --> ViewNasabah : Flash pesan sukses
ViewNasabah --> Nasabah : Pengajuan tercatat status "Menunggu"

== 2. Verifikasi Persetujuan oleh Petugas Admin ==
Admin -> ViewAdmin : Buka menu Penarikan Dana
ViewAdmin -> CtrAdmin : GET /admin/penarikan-dana
CtrAdmin -> DB : SELECT * FROM penarikan_dana WHERE status='menunggu'
DB --> CtrAdmin : Daftar pengajuan pending
CtrAdmin --> ViewAdmin : Render data pengajuan
ViewAdmin --> Admin : Tampilkan daftar antrean penarikan

alt Verifikasi: Disetujui (Approve)
    Admin -> ViewAdmin : Klik "Setujui"
    ViewAdmin -> CtrAdmin : POST /admin/penarikan-dana/{id}/approve
    CtrAdmin -> DB : SELECT saldo FROM nasabah
    alt Saldo Masih Mencukupi
        CtrAdmin -> DB : BEGIN TRANSACTION
        CtrAdmin -> ModelNasabah : decrement('saldo', jumlah)
        ModelNasabah -> DB : UPDATE nasabah SET saldo = saldo - jumlah
        CtrAdmin -> ModelPenarikan : update(status='disetujui', diproses_oleh=admin_id)
        ModelPenarikan -> DB : UPDATE penarikan_dana
        CtrAdmin -> DB : COMMIT
        CtrAdmin --> ViewAdmin : Notifikasi sukses disetujui
        ViewAdmin --> Admin : Status berubah menjadi 'Disetujui'
    else Saldo Tidak Cukup
        CtrAdmin --> ViewAdmin : Error: "Saldo tidak mencukupi"
    end
else Verifikasi: Ditolak (Reject)
    Admin -> ViewAdmin : Input catatan alasan & klik "Tolak"
    ViewAdmin -> CtrAdmin : POST /admin/penarikan-dana/{id}/reject (catatan_admin)
    CtrAdmin -> ModelPenarikan : update(status='ditolak', catatan_admin, diproses_oleh)
    ModelPenarikan -> DB : UPDATE penarikan_dana SET status='ditolak'
    CtrAdmin --> ViewAdmin : Notifikasi penolakan berhasil
    ViewAdmin --> Admin : Status berubah menjadi 'Ditolak'
end
@enduml
```

---

## 4. Sequence Diagram 3: Kalkulasi Penilaian Nasabah Terbaik (Metode SPK SAW)

### Deskripsi
Admin mengeksekusi penilaian nasabah teladan per semester. Controller mengekstrak data transaksi, menghitung nilai kriteria mentah ($C_1$: Konsistensi, $C_2$: Total Bobot, $C_3$: Keragaman Sampah), melakukan normalisasi matriks *benefit*, menghitung skor preferensi SAW, menghapus data lama, dan menyimpan perangkingan baru ke database.

### A. Diagram Mermaid

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Admin (Petugas)
    participant V as Penilaian (View)
    participant C as Admin\PenilaianController
    participant T as Transaksi & Detail (DB Query)
    participant P as Penilaian (Model)
    participant SQL as Basis Data (MySQL)

    Admin->>V: Buka menu Penilaian & pilih Semester (1/2) dan Tahun
    Admin->>V: Klik tombol "Hitung Penilaian"
    V->>C: POST /admin/penilaian/hitung (semester, tahun)
    Note over C: Tentukan rentang bulan:<br/>Semester 1: Bulan 1-6<br/>Semester 2: Bulan 7-12

    C->>T: Query agregasi transaksi nasabah pada semester & tahun
    T->>SQL: SELECT nasabah_id, COUNT(DISTINCT bulan) as C1, SUM(berat_kg) as C2, COUNT(kategori_id) as C3
    SQL-->>T: Recordset agregasi data setoran nasabah
    T-->>C: Data mentah nasabah (Collection)

    alt Data Transaksi Kosong
        C-->>V: Redirect back with error: "Tidak ada transaksi pada semester ini"
        V-->>Admin: Tampilkan pesan gagal
    else Data Transaksi Ditemukan
        Note over C: Hitung Nilai Mentah Kriteria:<br/>- C1 = bulan_aktif * 15 (maks 90)<br/>- C2 = total_berat<br/>- C3 = keragaman_kategori
        Note over C: Tentukan Nilai Maksimal Kriteria:<br/>- max(C1) = 90<br/>- max(C2) = max(total_berat)<br/>- max(C3) = max(keragaman)
        Note over C: Normalisasi Matriks Benefit:<br/>- normC1 = C1 / max(C1)<br/>- normC2 = C2 / max(C2)<br/>- normC3 = C3 / max(C3)
        Note over C: Hitung Nilai Preferensi (Skor SAW):<br/>Skor = (0.50 * normC1) + (0.30 * normC2) + (0.20 * normC3)
        Note over C: Urutkan nasabah berdasarkan Skor tertinggi (descending)

        C->>SQL: BEGIN TRANSACTION
        C->>P: Penilaian::where(semester, tahun)->delete()
        P->>SQL: DELETE FROM penilaian WHERE semester = ? AND tahun = ?
        
        loop Tiap Nasabah Terperingkat
            C->>P: Penilaian::create(nasabah_id, semester, tahun, kriteria, normalisasi, skor)
            P->>SQL: INSERT INTO penilaian
        end

        C->>SQL: COMMIT TRANSACTION

        C-->>V: Redirect route('admin.penilaian.index', [semester, tahun])
        V->>SQL: SELECT * FROM penilaian WHERE semester=? AND tahun=? ORDER BY skor DESC
        SQL-->>V: Data peringkat nasabah terbaik
        V-->>Admin: Tampilkan tabel perankingan SAW dan medali nasabah
    end
```

### B. Kode PlantUML

```plantuml
@startuml Sequence_Penilaian_SAW
autonumber
skinparam monochrome false
skinparam roundcorner 5

actor Admin
boundary "admin.penilaian.index\n(View)" as View
control "PenilaianController" as Controller
entity "Transaksi & Detail" as QueryTrx
entity "Penilaian" as ModelPenilaian
database "MySQL Database" as DB

Admin -> View : Pilih Semester (1/2) & Tahun
Admin -> View : Klik "Hitung Penilaian"
View -> Controller : POST /admin/penilaian/hitung (semester, tahun)

Controller -> Controller : Validasi input semester & tahun
Controller -> Controller : Tentukan rentang bulan semester (1-6 atau 7-12)

Controller -> QueryTrx : Query agregasi data setoran per nasabah
QueryTrx -> DB : SELECT COUNT(DISTINCT month) as bulan_aktif,\nSUM(berat_kg) as total_berat,\nCOUNT(kategori_id) as keragaman\nFROM transaksi JOIN detail_transaksi\nWHERE year = ? AND month BETWEEN ? AND ?\nGROUP BY nasabah_id
DB --> QueryTrx : Hasil rekapitulasi data nasabah
QueryTrx --> Controller : Koleksi data mentah

alt Transaksi Kosong (Empty)
    Controller --> View : Redirect back dengan pesan error
    View --> Admin : "Tidak ada transaksi pada semester ini"
else Transaksi Tersedia
    Controller -> Controller : Ekstraksi Kriteria:\nC1 = bulan_aktif * 15 (maks 90)\nC2 = total_berat\nC3 = keragaman_kategori
    Controller -> Controller : Tentukan Pembagi Maksimal:\nmax(C1)=90, max(C2), max(C3)
    Controller -> Controller : Normalisasi Matriks Benefit:\nR_ij = X_ij / max(X_j)
    Controller -> Controller : Kalkulasi Skor Preferensi Akhir:\nSkor = (0.50 * R1) + (0.30 * R2) + (0.20 * R3)
    Controller -> Controller : Urutkan ranking berdasarkan Skor tertinggi

    Controller -> DB : BEGIN TRANSACTION
    Controller -> ModelPenilaian : delete() data lama pada semester & tahun
    ModelPenilaian -> DB : DELETE FROM penilaian WHERE semester=? AND tahun=?
    
    loop Simpan data nasabah terperingkat
        Controller -> ModelPenilaian : create(nasabah_id, nilai_mentah, normalisasi, skor)
        ModelPenilaian -> DB : INSERT INTO penilaian
    end

    Controller -> DB : COMMIT
    Controller --> View : Redirect dengan parameter semester & tahun
    View -> DB : SELECT * FROM penilaian WHERE semester=? AND tahun=? ORDER BY skor DESC
    DB --> View : Data urutan nasabah teladan
    View --> Admin : Tampilkan tabel hasil penilaian SAW
end
@enduml
```

---

## 5. Sequence Diagram 4: Registrasi Akun Nasabah dan Verifikasi Email

### Deskripsi
Calon nasabah mendaftarkan akun di sistem. Sistem mengenkripsi kata sandi, membuat akun pengguna, menghasilkan URL verifikasi bertanda tangan digital (*signed verification URL*), dan mengirim email aktivasi sebelum nasabah dapat mengakses dashboard.

### A. Diagram Mermaid

```mermaid
sequenceDiagram
    autonumber
    actor Warga as Warga (Calon Nasabah)
    participant RV as Register (View)
    participant RC as RegisterController
    participant U as User (Model)
    participant M as Laravel Mailer (SMTP)
    participant VC as VerificationController
    participant N as Nasabah (Model)
    participant SQL as Basis Data (MySQL)

    Warga->>RV: Buka halaman pendaftaran (/register)
    RV-->>Warga: Tampilkan formulir registrasi
    Warga->>RV: Input nama, email, password, konfirmasi password
    Warga->>RV: Klik tombol "Daftar"
    RV->>RC: POST /register (Request)

    Note over RC: Validasi masukan (email unique, password min 8)
    alt Validasi Gagal
        RC-->>RV: Redirect back with errors
        RV-->>Warga: Tampilkan pesan error validasi
    else Validasi Berhasil
        RC->>RC: Hash::make(password)
        RC->>U: User::create(role='nasabah', status='aktif')
        U->>SQL: INSERT INTO users
        SQL-->>U: User ID baru
        RC->>M: Event(Registered) -> Kirim Verifikasi Email
        M-->>Warga: Pengiriman email aktivasi akun (Signed URL Token)
        RC-->>RV: Redirect ke halaman 'Notice Verify Email'
        RV-->>Warga: Tampilkan pesan: "Cek email Anda untuk verifikasi"
    end

    Warga->>Warga: Membuka inbox email & klik link verifikasi
    Warga->>VC: GET /email/verify/{id}/{hash} (Signed Request)
    Note over VC: Validasi Hash & Tanda Tangan URL

    alt Token Invalid / Expired
        VC-->>Warga: Tampilkan pesan: "Link verifikasi tidak valid / kadaluarsa"
    else Token Valid
        VC->>U: markEmailAsVerified()
        U->>SQL: UPDATE users SET email_verified_at = now()
        VC->>N: Nasabah::firstOrCreate(user_id, saldo=0)
        N->>SQL: INSERT INTO nasabah (user_id, saldo)
        SQL-->>N: Success
        VC-->>Warga: Otentikasi sesi aktif & redirect ke /nasabah-portal/dashboard
        Warga->>Warga: Dashboard Nasabah siap digunakan
    end
```

### B. Kode PlantUML

```plantuml
@startuml Sequence_Registrasi_Email
autonumber
skinparam monochrome false
skinparam roundcorner 5

actor "Warga (Calon Nasabah)" as Warga
boundary "auth.register\n(View)" as ViewReg
control "RegisterController" as CtrReg
entity "User" as ModelUser
control "Mailer (SMTP)" as Mailer
boundary "Kotak Masuk Email" as Inbox
control "VerificationController" as CtrVerify
entity "Nasabah" as ModelNasabah
database "MySQL Database" as DB

Warga -> ViewReg : Buka halaman pendaftaran
ViewReg --> Warga : Form pendaftaran nasabah
Warga -> ViewReg : Isi nama, email, password
Warga -> ViewReg : Klik tombol "Daftar"
ViewReg -> CtrReg : POST /register (Request)

CtrReg -> CtrReg : Validasi form (nama, email unique, password)
alt Form Tidak Valid
    CtrReg --> ViewReg : Redirect back dengan pesan error
    ViewReg --> Warga : Tampilkan error validasi
else Form Valid
    CtrReg -> ModelUser : create(name, email, password_hash, role='nasabah')
    ModelUser -> DB : INSERT INTO users
    DB --> ModelUser : User Terdaftar
    CtrReg -> Mailer : Kirim notifikasi event(Registered)
    Mailer -> Inbox : Kirim pesan berisi Signed Verification URL
    CtrReg --> ViewReg : Redirect ke 'verification.notice'
    ViewReg --> Warga : Tampilkan pesan periksa email aktivasi
end

Warga -> Inbox : Buka email & klik link verifikasi
Inbox -> CtrVerify : GET /email/verify/{id}/{hash} (Signed URL)
CtrVerify -> CtrVerify : Validasi kecocokan token hash & expiration

alt Token Kadaluarsa / Tidak Cocok
    CtrVerify --> Warga : Tampilkan error: "Link verifikasi tidak valid"
else Token Valid
    CtrVerify -> ModelUser : markEmailAsVerified()
    ModelUser -> DB : UPDATE users SET email_verified_at = now()
    CtrVerify -> ModelNasabah : firstOrCreate(user_id, saldo=0)
    ModelNasabah -> DB : INSERT INTO nasabah (user_id, saldo)
    CtrVerify --> Warga : Login otomatis & alihkan ke /nasabah-portal/dashboard
    Warga -> Warga : Mengakses Dashboard Nasabah
end
@enduml
```

