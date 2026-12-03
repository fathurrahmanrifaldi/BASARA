<?php

namespace Database\Seeders;

use App\Models\Publikasi;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class PublikasiSeeder extends Seeder
{
    public function run(): void
    {
        $superAdmin = User::where('role', 'super_admin')->first() ?? User::first();

        $samples = [
            [
                'judul'     => 'Jadwal Penimbangan Rutin dan Edukasi Pemilahan Sampah Bulan Ini',
                'ringkasan' => 'Diberitahukan kepada seluruh warga RW 042 bahwa kegiatan penimbangan sampah anorganik akan dilaksanakan pada hari Minggu ke-1.',
                'konten'    => "Salam sejahtera bagi seluruh warga RW 042 Kelurahan Bahagia,\n\nKami menginformasikan bahwa kegiatan penimbangan rutin sampah anorganik dan minyak jelantah akan diselenggarakan pada:\n• Hari/Tanggal : Setiap Minggu ke-1 dan ke-3 setiap bulan\n• Waktu         : Pukul 08.00 - 12.00 WIB\n• Lokasi        : Posko Bank Sampah Basara RW 042 (Sebelah Balai Warga)\n\nJenis sampah yang diterima meliputi botol dan gelas plastik, kardus/karton, kertas arsip, kaleng minuman, logam/besi tua, serta minyak jelantah. Mohon sampah disetor dalam kondisi bersih dan kering agar mempermudah proses penimbangan.\n\nMari bersama menjaga kebersihan lingkungan sekaligus menabung untuk masa depan!",
                'status'    => 'published',
            ],
            [
                'judul'     => 'Panduan Memilah Sampah dari Rumah Tangga agar Bernilai Jual Maksimal',
                'ringkasan' => 'Pelajari langkah praktis memisahkan sampah plastik, karton, dan logam agar harga setoran sampah Anda optimal saat ditimbang.',
                'konten'    => "Memilah sampah bukan hanya menyelamatkan bumi, tetapi juga memberikan nilai ekonomi nyata bagi keluarga kita.\n\nBerikut 4 tips penting saat memilah sampah di rumah:\n1. Pisahkan Berdasarkan Jenis: Kelompokkan botol plastik PET (bening), kardus/duplek, dan kaleng logam ke kantong terpisah.\n2. Bersihkan Sisa Kotoran: Bilas botol atau kaleng bekas minuman agar tidak berbau dan mengundang lalat atau semut.\n3. Tekan atau Lipat: Pipihkan kardus dan kemasan botol plastik untuk menghemat ruang penyimpanan di rumah dan mempermudah pengangkutan.\n4. Kumpulkan Minyak Jelantah: Jangan buang minyak jelantah ke saluran air! Simpan di botol tertutup untuk ditukarkan ke bank sampah.\n\nDengan memilah sampah secara tepat, Anda turut membantu efisiensi petugas dan menjaga nilai timbangan tetap optimal.",
                'status'    => 'published',
            ],
            [
                'judul'     => 'Sosialisasi Pembuatan Eco-Enzyme Mandiri dari Sisa Kulit Buah',
                'ringkasan' => 'Warga RW 042 diajak mengubah sampah organik dapur menjadi cairan serbaguna ramah lingkungan melalui program workshop eco-enzyme.',
                'konten'    => "Bank Sampah Basara RW 042 sukses menyelenggarakan workshop pembuatan Eco-Enzyme bersama ibu-ibu PKK dan pemuda karang taruna.\n\nEco-enzyme dibuat dari fermentasi sisa kulit buah (seperti jeruk, nanas, pepaya), gula merah/molase, dan air dengan perbandingan 3 : 1 : 10 selama 3 bulan.\n\nManfaat Eco-Enzyme:\n• Sebagai pembersih lantai dan piring alami tanpa bahan kimia keras.\n• Pupuk organik cair penyubur tanaman perkarangan.\n• Menetralkan bau tidak sedap di sekitar saluran pembuangan.\n\nProgram ini menjadi komitmen bersama RW 042 untuk mewujudkan kawasan zero-waste dan ramah lingkungan.",
                'status'    => 'published',
            ],
            [
                'judul'     => 'Program Reward Nasabah Terbaik Semester Ini: Apresiasi Konsistensi Warga',
                'ringkasan' => 'Sistem evaluasi berbasis kriteria SAW (Simple Additive Weighting) diterapkan untuk menentukan nasabah paling giat dan berdampak positif bagi lingkungan.',
                'konten'    => "Sebagai bentuk apresiasi atas partisipasi aktif warga, Bank Sampah Basara memberikan penghargaan bagi nasabah terbaik di setiap akhir semester.\n\nPenilaian dilakukan secara transparan dan objektif menggunakan metode Simple Additive Weighting (SAW) dengan tiga kriteria utama:\n1. Konsistensi Setoran (Bobot 50%): Frekuensi keaktifan nasabah menyetorkan sampah setiap bulannya.\n2. Total Berat Sampah (Bobot 30%): Akumulasi kilogram sampah terpilah yang berhasil dialihkan dari TPA.\n3. Keragaman Kategori Sampah (Bobot 20%): Variasi jenis sampah yang disetor (plastik, kertas, logam, minyak jelantah).\n\nPemenang nasabah terbaik berhak mendapatkan sertifikat penghargaan serta reward bingkisan sembako dan tabungan apresiasi dari pengurus RW 042.",
                'status'    => 'published',
            ],
            [
                'judul'     => 'Laporan Transparansi Kas dan Realisasi Penjualan ke Pengepul Rekanan',
                'ringkasan' => 'Pengurus bank sampah mempublikasikan rekapitulasi penjualan sampah terpilah ke industri daur ulang demi menjaga amanah dan keterbukaan publik.',
                'konten'    => "Transparansi adalah kunci utama kepercayaan warga dalam mengelola Bank Sampah Basara.\n\nSeluruh dana hasil penjualan sampah anorganik ke pengepul resmi dicatat dan dialokasikan untuk:\n• Saldo tabungan nasabah yang dapat dicairkan kapan saja.\n• Kas operasional bank sampah (peralatan timbangan, karung, sarung tangan).\n• Dana sosial dan kebersihan lingkungan RW 042.\n\nWarga dapat memantau catatan transaksi, saldo pribadi, serta riwayat setoran secara langsung melalui portal nasabah.",
                'status'    => 'published',
            ],
        ];

        foreach ($samples as $sample) {
            Publikasi::updateOrCreate(
                ['judul' => $sample['judul']],
                [
                    'slug'      => Str::slug($sample['judul']),
                    'ringkasan' => $sample['ringkasan'],
                    'konten'    => $sample['konten'],
                    'status'    => $sample['status'],
                    'user_id'   => $superAdmin?->id,
                ]
            );
        }
    }
}
