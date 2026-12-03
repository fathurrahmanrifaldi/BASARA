<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database with comprehensive dummy data.
     */
    public function run(): void
    {
        $this->call([
            KategoriSampahSeeder::class,
            NasabahSeeder::class,
            TransaksiSeeder::class,
            PenarikanDanaSeeder::class,
            PenjualanPengepulSeeder::class,
            PublikasiSeeder::class,
            PenilaianSeeder::class,
        ]);
    }
}
