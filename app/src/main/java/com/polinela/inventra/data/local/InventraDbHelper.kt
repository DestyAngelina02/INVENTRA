package com.polinela.inventra.data.local

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.util.Log

class InventraDbHelper(context: Context) : SQLiteOpenHelper(context, DATABASE_NAME, null, DATABASE_VERSION) {

    companion object {
        const val DATABASE_NAME = "inventra.db"
        const val DATABASE_VERSION = 3
        private const val TAG = "InventraDbHelper"
    }

    override fun onConfigure(db: SQLiteDatabase) {
        super.onConfigure(db)
        db.setForeignKeyConstraintsEnabled(true)
    }

    override fun onCreate(db: SQLiteDatabase) {
        Log.d(TAG, "Creating SQLite tables for Inventra...")

        // 1. Tabel pengguna
        db.execSQL(
            """
            CREATE TABLE pengguna (
                id TEXT PRIMARY KEY,
                nama TEXT NOT NULL,
                identifier TEXT UNIQUE NOT NULL,
                email TEXT UNIQUE NOT NULL,
                password TEXT NOT NULL DEFAULT '123456',
                role TEXT NOT NULL,
                department TEXT NOT NULL,
                unit_name TEXT NOT NULL,
                phone TEXT,
                is_active INTEGER DEFAULT 1,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """.trimIndent()
        )

        // 2. Tabel inventaris (Aset Laboratorium Manajemen Informatika)
        db.execSQL(
            """
            CREATE TABLE inventaris (
                id TEXT PRIMARY KEY,
                nama TEXT NOT NULL,
                kategori TEXT NOT NULL,
                deskripsi TEXT,
                owner_name TEXT NOT NULL DEFAULT 'Lab Manajemen Informatika',
                owner_department TEXT NOT NULL DEFAULT 'Teknologi Informasi',
                owner_type TEXT NOT NULL DEFAULT 'prodi',
                total_stock INTEGER NOT NULL,
                available_stock INTEGER NOT NULL,
                kondisi TEXT NOT NULL,
                lokasi TEXT NOT NULL,
                borrow_rules TEXT,
                image_url TEXT,
                is_verified INTEGER DEFAULT 1,
                rental_price_per_day REAL DEFAULT 0.0,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """.trimIndent()
        )

        // 3. Tabel peminjaman (Transaksi Mahasiswa antar Prodi ke Lab MI)
        db.execSQL(
            """
            CREATE TABLE peminjaman (
                id TEXT PRIMARY KEY,
                item_id TEXT NOT NULL,
                item_name TEXT NOT NULL,
                item_category TEXT NOT NULL,
                item_owner_name TEXT NOT NULL DEFAULT 'Lab Manajemen Informatika',
                item_location TEXT NOT NULL,
                borrower_id TEXT NOT NULL,
                borrower_name TEXT NOT NULL,
                borrower_identifier TEXT NOT NULL,
                borrower_department TEXT NOT NULL,
                borrower_unit TEXT NOT NULL,
                borrower_phone TEXT NOT NULL,
                quantity INTEGER NOT NULL,
                start_date TEXT NOT NULL,
                end_date TEXT NOT NULL,
                purpose TEXT NOT NULL,
                notes TEXT,
                status TEXT NOT NULL,
                rejection_reason TEXT,
                total_cost REAL DEFAULT 0.0,
                payment_status TEXT DEFAULT 'GRATIS',
                payment_method TEXT DEFAULT 'TUNAI',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (item_id) REFERENCES inventaris(id) ON DELETE CASCADE,
                FOREIGN KEY (borrower_id) REFERENCES pengguna(id) ON DELETE CASCADE
            )
            """.trimIndent()
        )

        seedInitialData(db)
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        db.execSQL("DROP TABLE IF EXISTS peminjaman")
        db.execSQL("DROP TABLE IF EXISTS inventaris")
        db.execSQL("DROP TABLE IF EXISTS pengguna")
        onCreate(db)
    }

    private fun seedInitialData(db: SQLiteDatabase) {
        // 1. Akun Pengguna (1 Admin Lab MI & Mahasiswa dari Berbagai Prodi)
        val users = listOf(
            // Admin Satu-Satunya: Pengelola Lab Manajemen Informatika
            arrayOf("admin_mi_01", "Admin Lab Manajemen Informatika", "198005122005011002", "admin.mi@polinela.ac.id", "admin", "ADMIN", "Teknologi Informasi", "Lab Manajemen Informatika", "081122334455", "1"),
            // Mahasiswa Prodi Lain: Teknologi Rekayasa Internet (TRI)
            arrayOf("user_tri_01", "Rian Pratama", "22753051", "rian.tri@polinela.ac.id", "123456", "MAHASISWA", "Teknologi Informasi", "Teknologi Rekayasa Internet (TRI)", "081278901234", "1"),
            // Mahasiswa Prodi Lain: Teknologi Rekayasa Perangkat Lunak (TRPL)
            arrayOf("user_trpl_01", "Dimas Surya Saputra", "23753088", "dimas.trpl@polinela.ac.id", "123456", "MAHASISWA", "Teknologi Informasi", "Teknologi Rekayasa Perangkat Lunak (TRPL)", "082155667788", "1"),
            // Mahasiswa Prodi Lain: Akuntansi Perpajakan (Luar Jurusan TI)
            arrayOf("user_akt_01", "Siti Nurhaliza", "22751042", "siti.akt@polinela.ac.id", "123456", "MAHASISWA", "Ekonomi dan Bisnis", "Akuntansi Perpajakan", "085299887766", "1"),
            // Mahasiswa Prodi Manajemen Informatika (MI) Sendiri
            arrayOf("user_mi_01", "Fadhil Ramadhan", "22753018", "fadhil.mi@polinela.ac.id", "123456", "MAHASISWA", "Teknologi Informasi", "D3 Manajemen Informatika (MI)", "081398765432", "1")
        )

        for (u in users) {
            val cv = ContentValues().apply {
                put("id", u[0])
                put("nama", u[1])
                put("identifier", u[2])
                put("email", u[3])
                put("password", u[4])
                put("role", u[5])
                put("department", u[6])
                put("unit_name", u[7])
                put("phone", u[8])
                put("is_active", u[9].toInt())
            }
            db.insert("pengguna", null, cv)
        }

        // 2. Aset Inventaris Laboratorium Manajemen Informatika
        val items = listOf(
            arrayOf(
                "item_01", "Proyektor Epson EB-X500 3600 Lumens", "Audio & Visual",
                "Proyektor 3600 ANSI Lumens resolusi XGA dengan HDMI/VGA. Standar presentasi seminar, sidang tugas akhir prodi, dan workshop lab.",
                "Lab Manajemen Informatika", "Teknologi Informasi", "prodi", "5", "4", "Sangat Baik", "Gedung TI Lt. 2 - Lab Multimedia MI",
                "1. Wajib titip KTM asli peminjam.\n2. Maksimal peminjaman 3 hari kerja.\n3. Kembalikan kabel HDMI & power orisinal.",
                "https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=600", "1", "0.0"
            ),
            arrayOf(
                "item_02", "Cisco Catalyst Managed Switch 2960 24-Port", "Elektronik & Jaringan",
                "Managed Gigabit Switch Layer 2 enterprise, siap digunakan untuk uji sertifikasi jaringan, praktikum VLAN, dan konfigurasi routing antar kampus.",
                "Lab Manajemen Informatika", "Teknologi Informasi", "prodi", "4", "3", "Sangat Baik", "Gedung TI Lt. 2 - Ruang Server & Jaringan MI",
                "1. Gunakan kabel power resmi.\n2. Dilarang mereset konfigurasi lab tanpa izin laboran.",
                "https://images.unsplash.com/photo-1544197150-b99a580bb7a8?w=600", "1", "0.0"
            ),
            arrayOf(
                "item_03", "Kamera DSLR Canon EOS 80D Studio Kit", "Multimedia & Kamera",
                "Kamera DSLR profesional lengkap lensa 18-135mm IS USM, 2 baterai, dan tas untuk liputan seminar prodi, dokumentasi expo, dan pameran aplikasi.",
                "Lab Manajemen Informatika", "Teknologi Informasi", "prodi", "2", "2", "Sangat Baik", "Gedung TI Lt. 2 - Studio Foto & Multimedia MI",
                "1. Cek lensa dan body bersama laboran.\n2. Tidak boleh terkena hujan/debu berlebih.",
                "https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600", "1", "25000.0"
            ),
            arrayOf(
                "item_04", "Sound System Wireless Portable 12\" + 2 Mic", "Audio & Visual",
                "Speaker aktif portabel 12 inch dengan baterai rechargeable 6 jam, Bluetooth, dan 2 mic wireless UHF untuk presentasi outdoor / aula kampus.",
                "Lab Manajemen Informatika", "Teknologi Informasi", "prodi", "3", "3", "Baik", "Gedung TI Lt. 2 - Ruang Perlengkapan MI",
                "1. Matikan unit saat charging.\n2. Simpan mic dalam case busa.",
                "https://images.unsplash.com/photo-1545454675-3531b543be5d?w=600", "1", "15000.0"
            ),
            arrayOf(
                "item_05", "Arduino & ESP32 IoT Sensor Board Kit", "Hardware & Lab",
                "Kit lengkap mikrokontroler ESP32, breadboard, sensor suhu DHT22, gas MQ2, servo, relay, dan kabel jumper untuk riset tugas akhir mahasiswa.",
                "Lab Manajemen Informatika", "Teknologi Informasi", "prodi", "8", "8", "Sangat Baik", "Gedung TI Lt. 2 - Lab Hardware MI",
                "1. Kembalikan semua komponen ke kotak sekat.\n2. Laporkan bila ada sensor rusak.",
                "https://images.unsplash.com/photo-1518770660439-4636190af475?w=600", "1", "0.0"
            )
        )

        for (it in items) {
            val cv = ContentValues().apply {
                put("id", it[0])
                put("nama", it[1])
                put("kategori", it[2])
                put("deskripsi", it[3])
                put("owner_name", it[4])
                put("owner_department", it[5])
                put("owner_type", it[6])
                put("total_stock", it[7].toInt())
                put("available_stock", it[8].toInt())
                put("kondisi", it[9])
                put("lokasi", it[10])
                put("borrow_rules", it[11])
                put("image_url", it[12])
                put("is_verified", it[13].toInt())
                put("rental_price_per_day", it[14].toDouble())
            }
            db.insert("inventaris", null, cv)
        }

        // 3. Peminjaman Awal (Mahasiswa Prodi TRI & TRPL meminjam ke Lab MI)
        val loans = listOf(
            arrayOf(
                "loan_01", "item_01", "Proyektor Epson EB-X500 3600 Lumens", "Audio & Visual", "Lab Manajemen Informatika", "Gedung TI Lt. 2 - Lab Multimedia MI",
                "user_tri_01", "Rian Pratama", "22753051", "Teknologi Informasi", "Teknologi Rekayasa Internet (TRI)", "081278901234",
                "1", "2026-11-20", "2026-11-22", "Sidang Uji Kompetensi Jaringan Komputer TRI",
                "Kabel HDMI sudah disiapkan mandiri.", "MENUNGGU", "", "0.0", "GRATIS", "TUNAI", "2026-11-19 10:15:00"
            ),
            arrayOf(
                "loan_02", "item_03", "Kamera DSLR Canon EOS 80D Studio Kit", "Multimedia & Kamera", "Lab Manajemen Informatika", "Gedung TI Lt. 2 - Studio Foto & Multimedia MI",
                "user_trpl_01", "Dimas Surya Saputra", "23753088", "Teknologi Informasi", "Teknologi Rekayasa Perangkat Lunak (TRPL)", "082155667788",
                "1", "2026-11-18", "2026-11-20", "Dokumentasi Liputan Expo & Pameran Aplikasi TRPL",
                "Disetujui oleh Kepala Lab MI.", "SEDANG_DIPINJAM", "", "50000.0", "SUDAH_DIBAYAR", "QRIS", "2026-11-18 08:30:00"
            )
        )

        for (l in loans) {
            val cv = ContentValues().apply {
                put("id", l[0])
                put("item_id", l[1])
                put("item_name", l[2])
                put("item_category", l[3])
                put("item_owner_name", l[4])
                put("item_location", l[5])
                put("borrower_id", l[6])
                put("borrower_name", l[7])
                put("borrower_identifier", l[8])
                put("borrower_department", l[9])
                put("borrower_unit", l[10])
                put("borrower_phone", l[11])
                put("quantity", l[12].toInt())
                put("start_date", l[13])
                put("end_date", l[14])
                put("purpose", l[15])
                put("notes", l[16])
                put("status", l[17])
                put("rejection_reason", l[18])
                put("total_cost", l[19].toDouble())
                put("payment_status", l[20])
                put("payment_method", l[21])
                put("created_at", l[22])
            }
            db.insert("peminjaman", null, cv)
        }
    }
}
