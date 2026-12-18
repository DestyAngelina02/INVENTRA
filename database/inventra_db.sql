-- ============================================================
-- SKEMA BASIS DATA INVENTRA POLINELA (VERSI TERBARU)
-- Program Studi D3 Manajemen Informatika (MI 5B)
-- Pemrograman Berbasis Mobile - Praktikum Skema Relasional
-- Dosen Pengampu: Dwi Handoko, S.Kom., M.T.I.
--
-- Konsep Sistem:
-- 1. Admin Tunggal: Pengelola Lab D3 Manajemen Informatika (MI)
-- 2. Peminjam: Mahasiswa Lintas Program Studi (TRI, TRPL, Akuntansi, dll.)
-- ============================================================

-- 1. Tabel pengguna
CREATE TABLE IF NOT EXISTS pengguna (
    id VARCHAR(50) PRIMARY KEY,
    nama VARCHAR(150) NOT NULL,
    identifier VARCHAR(50) UNIQUE NOT NULL, -- NIM Mahasiswa atau NIP Admin
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL DEFAULT '123456',
    role VARCHAR(20) NOT NULL CHECK(role IN ('MAHASISWA', 'ADMIN')),
    department VARCHAR(100) NOT NULL, -- Jurusan Asal
    unit_name VARCHAR(150) NOT NULL,  -- Program Studi Asal Peminjam
    phone VARCHAR(30),
    is_active INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabel inventaris (Aset Laboratorium Manajemen Informatika)
CREATE TABLE IF NOT EXISTS inventaris (
    id VARCHAR(50) PRIMARY KEY,
    nama VARCHAR(150) NOT NULL,
    kategori VARCHAR(50) NOT NULL,
    deskripsi TEXT,
    owner_name VARCHAR(100) NOT NULL DEFAULT 'Lab Manajemen Informatika',
    owner_department VARCHAR(100) NOT NULL DEFAULT 'Teknologi Informasi',
    owner_type VARCHAR(20) NOT NULL DEFAULT 'prodi',
    total_stock INT NOT NULL,
    available_stock INT NOT NULL,
    kondisi VARCHAR(50) NOT NULL,
    lokasi VARCHAR(150) NOT NULL,
    borrow_rules TEXT,
    image_url TEXT,
    is_verified INT DEFAULT 1,
    rental_price_per_day DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabel peminjaman (Transaksi Mahasiswa Lintas Prodi ke Lab MI)
CREATE TABLE IF NOT EXISTS peminjaman (
    id VARCHAR(50) PRIMARY KEY,
    item_id VARCHAR(50) NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    item_category VARCHAR(50) NOT NULL,
    item_owner_name VARCHAR(100) NOT NULL DEFAULT 'Lab Manajemen Informatika',
    item_location VARCHAR(150) NOT NULL,
    borrower_id VARCHAR(50) NOT NULL,
    borrower_name VARCHAR(150) NOT NULL,
    borrower_identifier VARCHAR(50) NOT NULL,
    borrower_department VARCHAR(100) NOT NULL,
    borrower_unit VARCHAR(150) NOT NULL, -- Asal Prodi Peminjam (TRI, TRPL, Akuntansi, dll.)
    borrower_phone VARCHAR(30) NOT NULL,
    quantity INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    purpose TEXT NOT NULL,
    notes TEXT,
    status VARCHAR(30) NOT NULL CHECK(status IN ('MENUNGGU', 'DISETUJUI', 'DITOLAK', 'SEDANG_DIPINJAM', 'SELESAI')),
    rejection_reason TEXT,
    total_cost DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (item_id) REFERENCES inventaris(id) ON DELETE CASCADE,
    FOREIGN KEY (borrower_id) REFERENCES pengguna(id) ON DELETE CASCADE
);

-- SEED DATA AWAL
-- Admin Tunggal: Pengelola Lab MI
INSERT INTO pengguna (id, nama, identifier, email, password, role, department, unit_name, phone, is_active) VALUES
('admin_mi_01', 'Admin Lab Manajemen Informatika', '198005122005011002', 'admin.mi@polinela.ac.id', 'admin', 'ADMIN', 'Teknologi Informasi', 'Lab Manajemen Informatika', '081122334455', 1),
-- Mahasiswa Lintas Program Studi:
('user_tri_01', 'Rian Pratama', '22753051', 'rian.tri@polinela.ac.id', '123456', 'MAHASISWA', 'Teknologi Informasi', 'Teknologi Rekayasa Internet (TRI)', '081278901234', 1),
('user_trpl_01', 'Dimas Surya Saputra', '23753088', 'dimas.trpl@polinela.ac.id', '123456', 'MAHASISWA', 'Teknologi Informasi', 'Teknologi Rekayasa Perangkat Lunak (TRPL)', '082155667788', 1),
('user_akt_01', 'Siti Nurhaliza', '22751042', 'siti.akt@polinela.ac.id', '123456', 'MAHASISWA', 'Ekonomi dan Bisnis', 'Akuntansi Perpajakan', '085299887766', 1),
('user_mi_01', 'Fadhil Ramadhan', '22753018', 'fadhil.mi@polinela.ac.id', '123456', 'MAHASISWA', 'Teknologi Informasi', 'D3 Manajemen Informatika (MI)', '081398765432', 1);

-- Aset Milik Lab Manajemen Informatika
INSERT INTO inventaris (id, nama, kategori, deskripsi, owner_name, owner_department, owner_type, total_stock, available_stock, kondisi, lokasi, borrow_rules, is_verified, rental_price_per_day) VALUES
('item_01', 'Proyektor Epson EB-X500 3600 Lumens', 'Audio & Visual', 'Proyektor presentasi XGA 3600 Lumens.', 'Lab Manajemen Informatika', 'Teknologi Informasi', 'prodi', 5, 4, 'Sangat Baik', 'Gedung TI Lt. 2 - Lab Multimedia MI', 'Wajib titip KTM asli peminjam.', 1, 0.00),
('item_02', 'Cisco Catalyst Managed Switch 2960 24-Port', 'Elektronik & Jaringan', 'Managed switch Gigabit Layer 2 enterprise untuk pengujian server.', 'Lab Manajemen Informatika', 'Teknologi Informasi', 'prodi', 4, 3, 'Sangat Baik', 'Gedung TI Lt. 2 - Ruang Server MI', 'Gunakan kabel power orisinal.', 1, 0.00),
('item_03', 'Kamera DSLR Canon EOS 80D Studio Kit', 'Multimedia & Kamera', 'Kamera dokumentasi liputan seminar prodi & pameran aplikasi.', 'Lab Manajemen Informatika', 'Teknologi Informasi', 'prodi', 2, 2, 'Sangat Baik', 'Gedung TI Lt. 2 - Studio Foto MI', 'Cek kebersihan lensa bersama laboran.', 1, 0.00),
('item_04', 'Sound System Wireless Portable 12" + 2 Mic', 'Audio & Visual', 'Speaker aktif portabel 12 inch baterai 6 jam.', 'Lab Manajemen Informatika', 'Teknologi Informasi', 'prodi', 3, 3, 'Baik', 'Gedung TI Lt. 2 - Ruang Perlengkapan MI', 'Matikan unit saat pengisian baterai.', 1, 0.00),
('item_05', 'Arduino & ESP32 IoT Sensor Board Kit', 'Hardware & Lab', 'Kit mikrokontroler sensor IoT untuk riset tugas akhir.', 'Lab Manajemen Informatika', 'Teknologi Informasi', 'prodi', 8, 8, 'Sangat Baik', 'Gedung TI Lt. 2 - Lab Hardware MI', 'Kembalikan komponen lengkap ke kotak.', 1, 0.00);

-- Riwayat Transaksi Awal
INSERT INTO peminjaman (id, item_id, item_name, item_category, item_owner_name, item_location, borrower_id, borrower_name, borrower_identifier, borrower_department, borrower_unit, borrower_phone, quantity, start_date, end_date, purpose, status) VALUES
('loan_01', 'item_01', 'Proyektor Epson EB-X500 3600 Lumens', 'Audio & Visual', 'Lab Manajemen Informatika', 'Gedung TI Lt. 2 - Lab Multimedia MI', 'user_tri_01', 'Rian Pratama', '22753051', 'Teknologi Informasi', 'Teknologi Rekayasa Internet (TRI)', '081278901234', 1, '2026-11-20', '2026-11-22', 'Sidang Uji Kompetensi Jaringan Komputer TRI', 'MENUNGGU'),
('loan_02', 'item_02', 'Cisco Catalyst Managed Switch 2960 24-Port', 'Elektronik & Jaringan', 'Lab Manajemen Informatika', 'Gedung TI Lt. 2 - Ruang Server & Jaringan MI', 'user_trpl_01', 'Dimas Surya Saputra', '23753088', 'Teknologi Informasi', 'Teknologi Rekayasa Perangkat Lunak (TRPL)', '082155667788', 1, '2026-11-18', '2026-11-20', 'Pengujian Komunikasi Server TRPL', 'SEDANG_DIPINJAM');
