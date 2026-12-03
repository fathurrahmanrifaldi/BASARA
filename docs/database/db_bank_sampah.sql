-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Jun 08, 2026 at 02:21 PM
-- Server version: 8.0.30
-- PHP Version: 7.4.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_bank_sampah`
--

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('bank-sampah-rw-042-cache-356a192b7913b04c54574d18c28d46e6395428ab', 'i:1;', 1780903061),
('bank-sampah-rw-042-cache-356a192b7913b04c54574d18c28d46e6395428ab:timer', 'i:1780903061;', 1780903061),
('bank-sampah-rw-042-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:2;', 1780916991),
('bank-sampah-rw-042-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1780916991;', 1780916991),
('bank-sampah-rw-042-cache-bd307a3ec329e10a2cff8fb87480823da114f8f4', 'i:1;', 1780917046),
('bank-sampah-rw-042-cache-bd307a3ec329e10a2cff8fb87480823da114f8f4:timer', 'i:1780917046;', 1780917046),
('bank-sampah-rw-042-cache-ujang@gmail.com|127.0.0.1', 'i:2;', 1780913779),
('bank-sampah-rw-042-cache-ujang@gmail.com|127.0.0.1:timer', 'i:1780913779;', 1780913779);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `detail_transaksi`
--

CREATE TABLE `detail_transaksi` (
  `id` bigint UNSIGNED NOT NULL,
  `transaksi_id` bigint UNSIGNED NOT NULL,
  `kategori_id` bigint UNSIGNED NOT NULL,
  `berat_kg` decimal(8,3) NOT NULL,
  `nilai` decimal(10,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `detail_transaksi`
--

INSERT INTO `detail_transaksi` (`id`, `transaksi_id`, `kategori_id`, `berat_kg`, `nilai`, `created_at`, `updated_at`) VALUES
(1, 1, 1, '1.000', '3000.00', '2026-05-21 20:08:53', '2026-05-21 20:08:53'),
(2, 1, 2, '3.000', '4500.00', '2026-05-21 20:08:53', '2026-05-21 20:08:53'),
(3, 2, 1, '2.000', '24000.00', '2026-05-31 06:02:52', '2026-05-31 06:02:52'),
(4, 2, 2, '3.000', '9000.00', '2026-05-31 06:02:52', '2026-05-31 06:02:52'),
(5, 3, 16, '2.000', '8000.00', '2026-05-31 06:03:19', '2026-05-31 06:03:19'),
(6, 3, 8, '2.000', '3400.00', '2026-05-31 06:03:19', '2026-05-31 06:03:19'),
(7, 4, 1, '2.000', '24000.00', '2026-05-31 06:20:08', '2026-05-31 06:20:08'),
(8, 4, 18, '3.000', '21000.00', '2026-05-31 06:20:08', '2026-05-31 06:20:08'),
(9, 5, 1, '1.000', '12000.00', '2026-05-31 06:48:57', '2026-05-31 06:48:57'),
(10, 5, 2, '2.000', '6000.00', '2026-05-31 06:48:57', '2026-05-31 06:48:57'),
(11, 6, 1, '4.000', '48000.00', '2026-05-31 06:49:45', '2026-05-31 06:49:45'),
(12, 6, 2, '2.000', '6000.00', '2026-05-31 06:49:45', '2026-05-31 06:49:45'),
(13, 7, 2, '3.000', '9000.00', '2026-06-05 00:08:52', '2026-06-05 00:08:52'),
(14, 8, 1, '5.000', '60000.00', '2026-06-05 01:03:59', '2026-06-05 01:03:59'),
(15, 8, 2, '2.000', '6000.00', '2026-06-05 01:03:59', '2026-06-05 01:03:59'),
(16, 9, 2, '2.000', '6000.00', '2026-06-07 09:18:53', '2026-06-07 09:18:53'),
(17, 9, 1, '2.000', '24000.00', '2026-06-07 09:18:53', '2026-06-07 09:18:53'),
(18, 10, 2, '2.000', '6000.00', '2026-06-08 00:48:09', '2026-06-08 00:48:09'),
(19, 10, 2, '1.000', '3000.00', '2026-06-08 00:48:09', '2026-06-08 00:48:09');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `kategori_sampah`
--

CREATE TABLE `kategori_sampah` (
  `id` bigint UNSIGNED NOT NULL,
  `nama_kategori` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jenis` enum('organik','anorganik','minyak_bekas','tidak_dapat_diolah') COLLATE utf8mb4_unicode_ci NOT NULL,
  `harga_per_kg` decimal(8,2) NOT NULL,
  `keterangan` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `kategori_sampah`
--

INSERT INTO `kategori_sampah` (`id`, `nama_kategori`, `jenis`, `harga_per_kg`, `keterangan`, `created_at`, `updated_at`) VALUES
(1, 'Alumunium', 'anorganik', '12000.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:47:29'),
(2, 'Besi', 'anorganik', '3000.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:47:46'),
(3, 'Botol Plastik Bersih', 'anorganik', '4500.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:48:18'),
(4, 'Botol Beling', 'organik', '1800.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:48:51'),
(5, 'Buku', 'organik', '4000.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:49:07'),
(6, 'Gelas Plastik Bersih', 'organik', '3500.00', NULL, '2026-05-21 20:02:45', '2026-05-26 00:49:47'),
(7, 'Aki Motor', 'anorganik', '7000.00', NULL, '2026-05-22 00:48:17', '2026-05-26 00:47:08'),
(8, 'Gelas/Botol Kotor', 'organik', '1700.00', NULL, '2026-05-26 00:50:31', '2026-05-26 00:50:31'),
(9, 'Gelas Berwarna', 'organik', '3300.00', NULL, '2026-05-26 00:50:58', '2026-05-26 00:50:58'),
(10, 'Kaleng/Seng', 'anorganik', '3700.00', NULL, '2026-05-26 00:51:40', '2026-05-26 00:51:40'),
(11, 'Kardus', 'organik', '4200.00', NULL, '2026-05-26 00:52:07', '2026-05-26 00:52:07'),
(12, 'Duplek/Kertas Semen', 'anorganik', '1300.00', NULL, '2026-05-26 00:52:47', '2026-05-26 00:52:47'),
(13, 'Kertas Putih', 'organik', '7000.00', NULL, '2026-05-26 00:53:01', '2026-05-26 00:53:01'),
(14, 'Kertas Koran', 'organik', '2800.00', NULL, '2026-05-26 00:53:23', '2026-05-26 00:53:23'),
(15, 'Kuningan', 'anorganik', '88000.00', NULL, '2026-05-26 00:53:58', '2026-05-26 00:53:58'),
(16, 'Minyak Jelantah', 'minyak_bekas', '4000.00', NULL, '2026-05-26 00:54:37', '2026-05-26 00:54:37'),
(17, 'Plastik Campuran', 'organik', '3500.00', NULL, '2026-05-26 00:55:21', '2026-05-26 00:55:21'),
(18, 'Plastik Bening', 'organik', '7000.00', NULL, '2026-05-26 00:55:49', '2026-05-26 00:55:49'),
(19, 'Stall', 'anorganik', '6000.00', NULL, '2026-05-26 00:56:14', '2026-05-26 00:56:14'),
(20, 'Tembaga', 'anorganik', '170000.00', NULL, '2026-05-26 00:56:39', '2026-05-26 00:56:39'),
(21, 'Tutup Botol/Galon', 'anorganik', '3800.00', NULL, '2026-05-26 00:57:32', '2026-05-26 00:57:32'),
(22, 'Knalpot', 'anorganik', '15000.00', NULL, '2026-06-05 01:02:05', '2026-06-05 01:02:05'),
(23, 'Botol Plastik', 'anorganik', '3000.00', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(24, 'Kardus / Kertas', 'anorganik', '1500.00', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(25, 'Kaleng Besi', 'anorganik', '5000.00', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(26, 'Sampah Organik', 'organik', '500.00', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(27, 'Residu', 'tidak_dapat_diolah', '0.00', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(28, 'Plastik Kecil', 'organik', '15000.00', NULL, '2026-06-08 00:43:27', '2026-06-08 00:43:27');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_05_06_101253_create_nasabah_table', 1),
(5, '2026_05_06_101459_create_kategori_sampah_table', 1),
(6, '2026_05_06_101554_create_transaksi_table', 1),
(7, '2026_05_06_101635_create_detail_transaksi_table', 1),
(8, '2026_05_06_101709_create_penilaian_table', 1),
(9, '2026_05_07_040213_create_sessions_table', 1),
(10, '2026_05_22_050347_add_status_and_google_id_to_users_table', 2),
(11, '2026_05_22_081500_update_penilaian_table_for_saw', 3),
(12, '2026_05_31_125159_create_penjualan_pengepul_table', 4),
(13, '2026_06_01_100048_make_alamat_and_no_hp_nullable_in_nasabah_table', 5),
(14, '2026_06_07_000001_create_penarikan_dana_table', 6),
(15, '2026_06_07_171327_add_email_verified_at_to_users_table', 7),
(16, '2026_06_08_000001_add_super_admin_role_to_users_table', 8);

-- --------------------------------------------------------

--
-- Table structure for table `nasabah`
--

CREATE TABLE `nasabah` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `nik` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alamat` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `no_hp` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `saldo` decimal(10,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `nasabah`
--

INSERT INTO `nasabah` (`id`, `user_id`, `nik`, `alamat`, `no_hp`, `saldo`, `created_at`, `updated_at`) VALUES
(1, 2, '3275012345678910', 'Jl. P', '0877', '183900.00', '2026-05-21 20:08:07', '2026-06-07 09:19:59'),
(2, 3, '1234567891234567', 'Jl. P.', '0812', '69000.00', '2026-05-21 22:51:02', '2026-06-08 00:48:09'),
(4, 5, '1234435566678890', NULL, NULL, '0.00', '2026-06-04 23:42:07', '2026-06-04 23:42:07'),
(7, 8, '1232132312312323', NULL, NULL, '0.00', '2026-06-05 00:19:40', '2026-06-05 00:19:40'),
(8, 9, '2121313123132113', NULL, NULL, '0.00', '2026-06-07 10:56:00', '2026-06-07 10:56:00'),
(9, 10, '1234567890120304', NULL, NULL, '0.00', '2026-06-07 20:20:35', '2026-06-07 20:20:35'),
(10, 15, '1231232131233213', 'Jl. P. Sawo 3', '0878123', '0.00', '2026-06-08 00:45:52', '2026-06-08 00:45:52');

-- --------------------------------------------------------

--
-- Table structure for table `penarikan_dana`
--

CREATE TABLE `penarikan_dana` (
  `id` bigint UNSIGNED NOT NULL,
  `nasabah_id` bigint UNSIGNED NOT NULL,
  `jumlah` decimal(10,2) NOT NULL,
  `jenis` enum('segera','terjadwal') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'segera',
  `tanggal_diminta` date NOT NULL,
  `tanggal_pencairan` date DEFAULT NULL,
  `catatan_nasabah` text COLLATE utf8mb4_unicode_ci,
  `status` enum('menunggu','disetujui','ditolak') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'menunggu',
  `catatan_admin` text COLLATE utf8mb4_unicode_ci,
  `diproses_oleh` bigint UNSIGNED DEFAULT NULL,
  `transaksi_id` bigint UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `penarikan_dana`
--

INSERT INTO `penarikan_dana` (`id`, `nasabah_id`, `jumlah`, `jenis`, `tanggal_diminta`, `tanggal_pencairan`, `catatan_nasabah`, `status`, `catatan_admin`, `diproses_oleh`, `transaksi_id`, `created_at`, `updated_at`) VALUES
(1, 1, '30000.00', 'terjadwal', '2026-06-30', '2026-06-07', NULL, 'disetujui', NULL, 1, 9, '2026-06-07 09:18:53', '2026-06-07 09:19:59'),
(2, 1, '50000.00', 'terjadwal', '2026-06-30', NULL, NULL, 'menunggu', NULL, NULL, NULL, '2026-06-08 00:52:14', '2026-06-08 00:52:14');

-- --------------------------------------------------------

--
-- Table structure for table `penilaian`
--

CREATE TABLE `penilaian` (
  `id` bigint UNSIGNED NOT NULL,
  `nasabah_id` bigint UNSIGNED NOT NULL,
  `tahun` int NOT NULL,
  `semester` tinyint NOT NULL COMMENT '1 = Jan-Jun, 2 = Jul-Des',
  `konsistensi` decimal(8,4) NOT NULL DEFAULT '0.0000' COMMENT 'C1: rata-rata transaksi per bulan (bobot 30%)',
  `total_berat` decimal(10,3) NOT NULL DEFAULT '0.000',
  `keragaman_kategori` decimal(8,4) NOT NULL DEFAULT '0.0000' COMMENT 'C3: jumlah kategori unik (bobot 20%)',
  `tren_pertumbuhan` decimal(10,4) NOT NULL DEFAULT '0.0000' COMMENT 'C4: selisih rata-rata berat 3 bulan akhir vs awal (bobot 25%)',
  `norm_konsistensi` decimal(8,6) NOT NULL DEFAULT '0.000000',
  `norm_total_berat` decimal(8,6) NOT NULL DEFAULT '0.000000',
  `norm_keragaman` decimal(8,6) NOT NULL DEFAULT '0.000000',
  `norm_tren` decimal(8,6) NOT NULL DEFAULT '0.000000',
  `skor` decimal(8,2) NOT NULL DEFAULT '0.00',
  `predikat` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `penilaian`
--

INSERT INTO `penilaian` (`id`, `nasabah_id`, `tahun`, `semester`, `konsistensi`, `total_berat`, `keragaman_kategori`, `tren_pertumbuhan`, `norm_konsistensi`, `norm_total_berat`, `norm_keragaman`, `norm_tren`, `skor`, `predikat`, `created_at`, `updated_at`) VALUES
(1, 2, 2026, 1, '0.3333', '8.000', '2.0000', '4.0000', '0.499925', '0.421053', '0.400000', '1.000000', '0.59', 'Emas', '2026-06-01 00:25:32', '2026-06-01 00:25:32'),
(2, 1, 2026, 1, '0.6667', '19.000', '5.0000', '2.0000', '1.000000', '1.000000', '1.000000', '0.500000', '0.88', 'Perak', '2026-06-01 00:25:32', '2026-06-01 00:25:32');

-- --------------------------------------------------------

--
-- Table structure for table `penjualan_pengepul`
--

CREATE TABLE `penjualan_pengepul` (
  `id` bigint UNSIGNED NOT NULL,
  `tanggal_jual` date NOT NULL,
  `total_uang` decimal(12,2) NOT NULL,
  `catatan` text COLLATE utf8mb4_unicode_ci,
  `admin_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `penjualan_pengepul`
--

INSERT INTO `penjualan_pengepul` (`id`, `tanggal_jual`, `total_uang`, `catatan`, `admin_id`, `created_at`, `updated_at`) VALUES
(1, '2026-05-31', '30000.00', NULL, 1, '2026-05-31 06:48:03', '2026-05-31 06:48:03'),
(2, '2026-04-30', '62000.00', NULL, 1, '2026-05-31 06:50:09', '2026-05-31 07:12:26'),
(3, '2026-03-31', '40000.00', NULL, 1, '2026-05-31 07:05:40', '2026-05-31 07:05:40'),
(4, '2026-06-05', '5000.00', 'tunai', 1, '2026-06-05 00:10:35', '2026-06-05 00:10:35'),
(5, '2026-06-05', '75000.00', NULL, 1, '2026-06-05 01:08:28', '2026-06-05 01:08:28'),
(6, '2026-06-08', '9000.00', 'Tunai', 13, '2026-06-08 00:50:31', '2026-06-08 00:50:31');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('nHeF8kHow7eQls8K4l0W2GcNnJXnaXOl3m9xPj3s', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36 Edg/149.0.0.0', 'eyJfdG9rZW4iOiJMUWxKcFB5OHhsSzdtN3ZqZEhxS2lSczBlTkZaejMxbXI2VUw4TXFaIiwidXJsIjp7ImludGVuZGVkIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL2FkbWluXC9wZW5qdWFsYW4tcGVuZ2VwdWwifSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9sb2dpbiIsInJvdXRlIjoibG9naW4ifSwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119fQ==', 1780917053),
('Uyxa0jlPrc9Hpw2ykuwryo05sf0uM3JAsjJ2SGGB', 13, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJsWjBMZ3loajAwU2NDMXJaanBhQ2xydDROWDhiUndtaEhDWU9YS1U4IiwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJfcHJldmlvdXMiOnsidXJsIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL2FkbWluXC9wZW5qdWFsYW4tcGVuZ2VwdWwiLCJyb3V0ZSI6ImFkbWluLnBlbmp1YWxhbi1wZW5nZXB1bC5pbmRleCJ9LCJ1cmwiOltdLCJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI6MTMsImF1dGgiOnsicGFzc3dvcmRfY29uZmlybWVkX2F0IjoxNzgwOTE2OTYyfX0=', 1780917032),
('XzMOHFfNkpNSIAib9tmjnRMwZJIy2DnPb88kW3Fh', 12, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJ2UDBNM0k2SEluZnc0T2EwRjZkMmtpVXFzYUNHMjg5RlJyNGdmbEI2IiwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJfcHJldmlvdXMiOnsidXJsIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL3N1cGVyLWFkbWluXC9sYXBvcmFuIiwicm91dGUiOiJzdXBlci1hZG1pbi5sYXBvcmFuLmluZGV4In0sImxvZ2luX3dlYl81OWJhMzZhZGRjMmIyZjk0MDE1ODBmMDE0YzdmNThlYTRlMzA5ODlkIjoxMiwiYXV0aCI6eyJwYXNzd29yZF9jb25maXJtZWRfYXQiOjE3ODA5MTY5MzF9fQ==', 1780917060);

-- --------------------------------------------------------

--
-- Table structure for table `transaksi`
--

CREATE TABLE `transaksi` (
  `id` bigint UNSIGNED NOT NULL,
  `nasabah_id` bigint UNSIGNED NOT NULL,
  `admin_id` bigint UNSIGNED NOT NULL,
  `tanggal` date NOT NULL,
  `total_nilai` decimal(10,2) NOT NULL DEFAULT '0.00',
  `catatan` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transaksi`
--

INSERT INTO `transaksi` (`id`, `nasabah_id`, `admin_id`, `tanggal`, `total_nilai`, `catatan`, `created_at`, `updated_at`) VALUES
(1, 1, 1, '2026-05-22', '7500.00', NULL, '2026-05-21 20:08:53', '2026-05-21 20:08:53'),
(2, 2, 1, '2026-05-31', '33000.00', NULL, '2026-05-31 06:02:52', '2026-05-31 06:02:52'),
(3, 1, 1, '2026-05-31', '11400.00', NULL, '2026-05-31 06:03:19', '2026-05-31 06:03:19'),
(4, 1, 1, '2026-03-31', '45000.00', NULL, '2026-05-31 06:20:08', '2026-05-31 06:20:08'),
(5, 2, 1, '2026-04-30', '18000.00', NULL, '2026-05-31 06:48:57', '2026-05-31 06:48:57'),
(6, 1, 1, '2026-04-30', '54000.00', NULL, '2026-05-31 06:49:45', '2026-05-31 06:49:45'),
(7, 2, 1, '2026-06-05', '9000.00', NULL, '2026-06-05 00:08:52', '2026-06-05 00:08:52'),
(8, 1, 1, '2026-06-05', '66000.00', NULL, '2026-06-05 01:03:59', '2026-06-05 01:03:59'),
(9, 1, 1, '2026-06-07', '30000.00', NULL, '2026-06-07 09:18:53', '2026-06-07 09:18:53'),
(10, 2, 13, '2026-06-08', '9000.00', NULL, '2026-06-08 00:48:09', '2026-06-08 00:48:09');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','approved','rejected') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `google_id` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('admin','nasabah','super_admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'nasabah',
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `status`, `google_id`, `role`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Ujang Kurniawan', 'ujang@gmail.com', '2026-06-07 10:24:27', '$2y$12$CdTXeCPc5YeWjfUNYlwMxeXejRmE6HgiIBHUqWB1lrUQbdUfcUT.S', 'approved', NULL, 'admin', NULL, '2026-05-21 20:02:45', '2026-06-08 01:05:15'),
(2, 'Fathur Rahman Rifaldi', 'fathur@gmail.com', '2026-06-07 10:24:27', '$2y$12$37vE5bC07f9BCL2wjaJ2j.msLEVnuqVMM3BnSnScIn.7IaBngUafS', 'approved', NULL, 'nasabah', NULL, '2026-05-21 20:08:07', '2026-05-26 00:41:25'),
(3, 'Rama', 'rama@gmail.com', '2026-06-07 10:24:27', '$2y$12$O53zrW6LTbm5.s4M.96aAuodY5g374cUd8BIHScJodbPoQEHcxEsW', 'approved', NULL, 'nasabah', NULL, '2026-05-21 22:51:02', '2026-05-21 22:52:02'),
(5, 'Juwita', 'juwita@gmail.com', '2026-06-07 10:24:27', '$2y$12$vW/pcnnngeSjWFvRvQMumeorqZpxLkFjGiuw7pp.AvPb0Xrh.O6jG', 'approved', NULL, 'nasabah', NULL, '2026-06-04 23:42:07', '2026-06-04 23:42:07'),
(8, 'Rizki', 'rizki@gmail.com', '2026-06-07 10:24:27', '$2y$12$ksj1RDl4aBBCQwt5eLv/Ze86TchVbZ3qseYl8.g6J.h.0zLvhMWZm', 'approved', NULL, 'nasabah', NULL, '2026-06-05 00:19:40', '2026-06-05 00:20:42'),
(9, 'Ramdan', 'fathurrifaldi19@gmail.com', NULL, '$2y$12$CQ46HYrJhR169/7t.mERre0HlRO8esBBI9Md5NslAFIBNDbK2QR8y', 'approved', NULL, 'nasabah', NULL, '2026-06-07 10:56:00', '2026-06-07 10:56:00'),
(10, 'Fathur Rahman', 'fathurrahmanrifaldi@gmail.com', NULL, '$2y$12$Ft1GX1.ZfYrfOPWcs96W8.RZ1lp7KbqIZxHD/eSQukl6ZIlpcTFDO', 'approved', NULL, 'nasabah', NULL, '2026-06-07 20:20:35', '2026-06-07 20:20:35'),
(11, 'Ketua RW 042', 'superadmin@banksampah.id', '2026-06-07 21:35:58', '$2y$12$akSM8tHOCttkQU7XLP8rpOL3rvL7Eob5KhqrX4kT8C5i1PtsPZkse', 'pending', NULL, 'super_admin', NULL, '2026-06-07 21:35:59', '2026-06-07 21:35:59'),
(12, 'Ketua RW 042', 'superadmin@gmail.com', '2026-06-08 00:22:09', '$2y$12$n337s2xOoLY0qhOvTzErnOFcjz0aeW.mfCIWWlpQKypkfjgV5fQv6', 'pending', NULL, 'super_admin', NULL, '2026-06-08 00:22:09', '2026-06-08 00:22:09'),
(13, 'Sutoyo', 'sutoyo@gmail.com', '2026-06-08 00:22:10', '$2y$12$AsB3.gyrB56MM39VtesVWOImE5C7LsmdwGg.74tmbr7zv.jxcLLEW', 'pending', NULL, 'admin', NULL, '2026-06-08 00:22:10', '2026-06-08 01:04:19'),
(14, 'Rama', 'rama2@gmail.com', '2026-06-08 00:42:40', '$2y$12$61LtjAT/eiANmlp4wOKD6OTKrVvbLf4EbTvdrW1RjTiay4fLAYrI.', 'pending', NULL, 'admin', NULL, '2026-06-08 00:42:40', '2026-06-08 00:42:40'),
(15, 'Ramadhani', 'ramadhani@gmail.com', NULL, '$2y$12$VD1OW/v/8d36M8woK2EhxODGkpIHD.i/c4PgHBFsGe9GVw1KcesnK', 'approved', NULL, 'nasabah', NULL, '2026-06-08 00:45:52', '2026-06-08 00:45:52');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `detail_transaksi`
--
ALTER TABLE `detail_transaksi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `detail_transaksi_transaksi_id_foreign` (`transaksi_id`),
  ADD KEY `detail_transaksi_kategori_id_foreign` (`kategori_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `kategori_sampah`
--
ALTER TABLE `kategori_sampah`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `nasabah`
--
ALTER TABLE `nasabah`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nasabah_nik_unique` (`nik`),
  ADD KEY `nasabah_user_id_foreign` (`user_id`);

--
-- Indexes for table `penarikan_dana`
--
ALTER TABLE `penarikan_dana`
  ADD PRIMARY KEY (`id`),
  ADD KEY `penarikan_dana_nasabah_id_foreign` (`nasabah_id`),
  ADD KEY `penarikan_dana_diproses_oleh_foreign` (`diproses_oleh`),
  ADD KEY `penarikan_dana_transaksi_id_foreign` (`transaksi_id`);

--
-- Indexes for table `penilaian`
--
ALTER TABLE `penilaian`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `penilaian_nasabah_semester_tahun_unique` (`nasabah_id`,`semester`,`tahun`);

--
-- Indexes for table `penjualan_pengepul`
--
ALTER TABLE `penjualan_pengepul`
  ADD PRIMARY KEY (`id`),
  ADD KEY `penjualan_pengepul_admin_id_foreign` (`admin_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `transaksi`
--
ALTER TABLE `transaksi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `transaksi_nasabah_id_foreign` (`nasabah_id`),
  ADD KEY `transaksi_admin_id_foreign` (`admin_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `detail_transaksi`
--
ALTER TABLE `detail_transaksi`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `kategori_sampah`
--
ALTER TABLE `kategori_sampah`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `nasabah`
--
ALTER TABLE `nasabah`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `penarikan_dana`
--
ALTER TABLE `penarikan_dana`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `penilaian`
--
ALTER TABLE `penilaian`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `penjualan_pengepul`
--
ALTER TABLE `penjualan_pengepul`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `transaksi`
--
ALTER TABLE `transaksi`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `detail_transaksi`
--
ALTER TABLE `detail_transaksi`
  ADD CONSTRAINT `detail_transaksi_kategori_id_foreign` FOREIGN KEY (`kategori_id`) REFERENCES `kategori_sampah` (`id`),
  ADD CONSTRAINT `detail_transaksi_transaksi_id_foreign` FOREIGN KEY (`transaksi_id`) REFERENCES `transaksi` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `nasabah`
--
ALTER TABLE `nasabah`
  ADD CONSTRAINT `nasabah_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `penarikan_dana`
--
ALTER TABLE `penarikan_dana`
  ADD CONSTRAINT `penarikan_dana_diproses_oleh_foreign` FOREIGN KEY (`diproses_oleh`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `penarikan_dana_nasabah_id_foreign` FOREIGN KEY (`nasabah_id`) REFERENCES `nasabah` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `penarikan_dana_transaksi_id_foreign` FOREIGN KEY (`transaksi_id`) REFERENCES `transaksi` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `penilaian`
--
ALTER TABLE `penilaian`
  ADD CONSTRAINT `penilaian_nasabah_id_foreign` FOREIGN KEY (`nasabah_id`) REFERENCES `nasabah` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `penjualan_pengepul`
--
ALTER TABLE `penjualan_pengepul`
  ADD CONSTRAINT `penjualan_pengepul_admin_id_foreign` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `transaksi`
--
ALTER TABLE `transaksi`
  ADD CONSTRAINT `transaksi_admin_id_foreign` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `transaksi_nasabah_id_foreign` FOREIGN KEY (`nasabah_id`) REFERENCES `nasabah` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
