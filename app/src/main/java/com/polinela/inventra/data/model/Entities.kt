package com.polinela.inventra.data.model

enum class UserRole(val label: String, val badge: String) {
    MAHASISWA("Mahasiswa Peminjam", "MAHASISWA"),
    ADMIN("Admin Lab Manajemen Informatika", "ADMIN MI")
}

data class User(
    val id: String,
    val name: String,
    val identifier: String, // NIM untuk Mahasiswa, NIP untuk Admin
    val email: String,
    val password: String = "123456",
    val role: UserRole,
    val department: String, // Jurusan asal
    val unitName: String,   // Prodi Asal Peminjam (misal: "Teknologi Rekayasa Internet", "TRPL", dll.)
    val phone: String,
    val isActive: Boolean = true
)

data class InventoryItem(
    val id: String,
    val name: String,
    val category: String,
    val description: String,
    val ownerName: String = "Lab Manajemen Informatika", // Seluruh aset milik Lab MI
    val ownerDepartment: String = "Teknologi Informasi",
    val ownerType: String = "prodi",
    val totalStock: Int,
    val availableStock: Int,
    val condition: String,       // "Sangat Baik", "Baik", "Cukup"
    val location: String,        // Gedung TI Lt. 2 - Lab MI
    val borrowRules: String,
    val imageUrl: String,        // Path foto galeri atau URL gambar
    val isVerified: Boolean = true,
    val rentalPricePerDay: Double = 0.0, // Biaya sewa / peminjaman per hari
    val createdAt: String = ""
) {
    val statusLabel: String
        get() = when {
            availableStock <= 0 -> "Habis Dipinjam"
            availableStock <= 2 && totalStock > 2 -> "Stok Terbatas"
            else -> "Tersedia"
        }
}

enum class LoanStatus(val label: String, val badge: String) {
    MENUNGGU("Menunggu Persetujuan Admin MI", "Menunggu"),
    DISETUJUI("Disetujui Admin MI", "Disetujui"),
    DITOLAK("Ditolak Admin MI", "Ditolak"),
    SEDANG_DIPINJAM("Sedang Dipinjam", "Dipinjam"),
    SELESAI("Selesai Dikembalikan", "Selesai")
}

enum class PaymentStatus(val label: String) {
    GRATIS("Bebas Biaya / Gratis"),
    BELUM_DIBAYAR("Belum Dibayar"),
    SUDAH_DIBAYAR("Lunas / Sudah Dibayar")
}

enum class PaymentMethod(val label: String) {
    TUNAI("Tunai (Cash di Lab MI)"),
    QRIS("QRIS Polinela")
}

data class Loan(
    val id: String,
    val itemId: String,
    val itemName: String,
    val itemCategory: String,
    val itemOwnerName: String = "Lab Manajemen Informatika",
    val itemLocation: String,
    val borrowerId: String,
    val borrowerName: String,
    val borrowerIdentifier: String,   // NIM Mahasiswa
    val borrowerDepartment: String,   // Jurusan Mahasiswa
    val borrowerUnit: String,         // Prodi Asal Mahasiswa (TRI, TRPL, Akuntansi, dll.)
    val borrowerPhone: String,
    val quantity: Int,
    val startDate: String,
    val endDate: String,
    val purpose: String,
    val notes: String = "",
    val status: LoanStatus = LoanStatus.MENUNGGU,
    val rejectionReason: String = "",
    val totalCost: Double = 0.0,
    val paymentStatus: PaymentStatus = PaymentStatus.GRATIS,
    val paymentMethod: PaymentMethod = PaymentMethod.TUNAI,
    val createdAt: String = ""
)

data class SystemStats(
    val totalUsers: Int,
    val totalItems: Int,
    val pendingLoans: Int,
    val activeLoans: Int,
    val completedLoans: Int
)
