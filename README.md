# INVENTRA - Sistem Manajemen Inventaris & Peminjaman Alat Terpadu Polinela

Aplikasi mobile Android native berbasis **Jetpack Compose** dan **SQLite On-Device** dengan estetika antarmuka modern **Hijau Kekuningan (Lime Green) & Hitam Pekat (Deep Black)**. Sistem ini dirancang untuk peminjaman aset laboratorium milik **Program Studi D3 Manajemen Informatika (MI)** oleh mahasiswa dari berbagai program studi lain di lingkungan **Politeknik Negeri Lampung (POLINELA)**.

---

## 👥 Informasi Praktikum & Tim Pengembang
- **Unit Kompetensi**: Sistem Inventaris & Peminjaman Aset Kampus Terpadu (INVENTRA)
- **Mata Kuliah**: Pemrograman Berbasis Mobile
- **Institusi**: Politeknik Negeri Lampung (POLINELA)
- **Jurusan / Prodi**: Jurusan Teknologi Informasi / D3 Manajemen Informatika (Kelas MI 5B)
- **Dosen Pengampu**: Dwi Handoko, S.Kom., M.T.I.

---

## 🎯 Konsep Sistem & Alur Bisnis
1. **Admin Tunggal (Lab Manajemen Informatika)**:
   - Seluruh alat/aset inventaris yang dikelola di aplikasi merupakan milik **Laboratorium Prodi D3 Manajemen Informatika (MI)**.
   - Hanya ada 1 akun Administrator pengelola yang berwenang menyetujui (*Approve*), menolak (*Reject*), dan memantau stok barang.
2. **Peminjam Lintas Program Studi**:
   - Mahasiswa peminjam dapat berasal dari program studi mana pun, baik dari dalam Jurusan TI (misal: *Teknologi Rekayasa Internet (TRI)*, *TRPL*, *MI*) maupun program studi di luar Jurusan TI (misal: *Akuntansi Perpajakan*, *Mekanisasi Pertanian*, dll.).
3. **Pemisahan Alur Login**:
   - **Tab Mahasiswa**: Login dengan NIM/Email & Password. Tersedia juga fitur **Registrasi Mahasiswa Baru** dengan input nama, NIM, email, nomor WhatsApp, serta pilihan **Asal Program Studi**.
   - **Tab Admin Lab MI**: Login khusus dengan NIP/Email Administrator Lab MI (`admin.mi@polinela.ac.id`) untuk mengakses dasbor persetujuan transaksi dan kontrol alat.

---

## 🗄️ Implementasi Skema Basis Data SQLite Relasional
Aplikasi ini mengimplementasikan skema relasional di SQLite secara lokal (on-device) sehingga dapat dijalankan 100% offline tanpa membutuhkan web server eksternal saat instalasi di HP Android:

1. `pengguna`: Menyimpan identitas akun pengguna, NIM/NIP, email, password, peran (`MAHASISWA`, `ADMIN`), jurusan asal, program studi asal peminjam (`unit_name`), dan status keaktifan akun.
2. `inventaris`: Katalog data aset milik Lab Manajemen Informatika, kategori (*Audio & Visual*, *Elektronik & Jaringan*, *Multimedia & Kamera*, *Hardware & Lab*), spesifikasi, lokasi lab penyimpanan, total stok, stok tersedia, kondisi, dan aturan pinjam.
3. `peminjaman`: Pencatatan transaksi peminjaman alat Lab MI oleh mahasiswa, mencakup identitas peminjam, prodi peminjam, jadwal tanggal mulai s/d selesai, keperluan, jumlah unit, validasi status (`MENUNGGU`, `DISETUJUI`, `SEDANG_DIPINJAM`, `DITOLAK`, `SELESAI`), dan catatan alasan penolakan dari admin.

---

## ✨ Fitur Unggulan & Desain Visual
1. **Desain Modern Hijau Kekuningan & Hitam (Lime & Charcoal Black)**:
   - Banner sambutan bergaya modern dengan tombol aksi pill rounded.
   - Floating Bottom Navigation Bar dengan indikator pill warna Hijau Kekuningan (`#C6EB34`).
   - Selector jumlah unit interaktif (`- 1 +`) pada formulir detail peminjaman.
2. **Validasi Stok Otomatis**:
   - Stok unit inventaris Lab MI berkurang saat pengajuan disetujui, dan pulih saat barang dikembalikan (`SELESAI`).
3. **Kemudahan Berbagi APK ke HP (One-Click Wi-Fi Server)**:
   - Dilengkapi file `BAGIKAN_KE_HP.bat` untuk mengunduh APK langsung dari browser HP Android melalui jaringan Wi-Fi lokal.

---

## 🚀 Cara Menjalankan di Android Studio
1. Buka software **Android Studio**.
2. Buka folder `mobile` (atau direktori proyek ini).
3. Tunggu proses **Gradle Sync** selesai.
4. Pilih target perangkat (**Pixel 10a Emulator** atau HP Android).
5. Klik tombol **Run ▶️** (Shift + F10).

---

## 📱 Cara Membagikan / Install ke HP Android via Wi-Fi
1. Pastikan Laptop dan HP Android terhubung ke **Wi-Fi / Hotspot yang sama**.
2. Di laptop, klik dua kali file **`BAGIKAN_KE_HP.bat`**.
3. Di HP kamu, buka Google Chrome dan buka alamat IP yang tertera (contoh: `http://192.168.1.X:8080/`).
4. Klik tombol **DOWNLOAD APK INVENTRA**, lalu install di HP kamu.
