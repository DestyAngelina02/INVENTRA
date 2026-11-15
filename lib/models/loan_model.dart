enum PaymentStatus {
  gratis,
  menungguPembayaran,
  sudahDibayar,
  dikembalikan,
}

extension PaymentStatusExtension on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.gratis:
        return 'Gratis';
      case PaymentStatus.menungguPembayaran:
        return 'Belum Dibayar';
      case PaymentStatus.sudahDibayar:
        return 'Sudah Dibayar';
      case PaymentStatus.dikembalikan:
        return 'Dana Dikembalikan';
    }
  }
}

enum LoanStatus {
  menungguPersetujuan,
  disetujui,
  ditolak,
  sedangDipinjam,
  menungguKonfirmasiPengembalian,
  selesai,
}

extension LoanStatusExtension on LoanStatus {
  String get label {
    switch (this) {
      case LoanStatus.menungguPersetujuan:
        return 'Menunggu Persetujuan';
      case LoanStatus.disetujui:
        return 'Disetujui';
      case LoanStatus.ditolak:
        return 'Ditolak';
      case LoanStatus.sedangDipinjam:
        return 'Sedang Dipinjam';
      case LoanStatus.menungguKonfirmasiPengembalian:
        return 'Menunggu Konfirmasi Pengembalian';
      case LoanStatus.selesai:
        return 'Selesai';
    }
  }

  String get shortLabel {
    switch (this) {
      case LoanStatus.menungguPersetujuan:
        return 'Menunggu';
      case LoanStatus.disetujui:
        return 'Disetujui';
      case LoanStatus.ditolak:
        return 'Ditolak';
      case LoanStatus.sedangDipinjam:
        return 'Dipinjam';
      case LoanStatus.menungguKonfirmasiPengembalian:
        return 'Konfirmasi Kembali';
      case LoanStatus.selesai:
        return 'Selesai';
    }
  }
}

class LoanModel {
  final String id;
  final String itemId;
  final String itemName;
  final String itemCategory;
  final String itemOwnerName; // Unit yang punya barang (e.g. "Manajemen Informatika")
  final String itemLocation;
  final String borrowerId;
  final String borrowerName;
  final String borrowerIdentifier; // NIM or Org ID
  final String borrowerDepartment;
  final String borrowerUnit; // e.g. "Teknologi Rekayasa Internet" or "UKM Pramuka"
  final String borrowerPhone;
  final int quantity;
  final DateTime startDate;
  final DateTime endDate;
  final String purpose;
  final String? notes;
  final LoanStatus status;
  final String? rejectionReason;
  final String? returnNotes;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final DateTime? returnedAt;
  // Harga & Pembayaran
  final double rentalPricePerDay;
  final double totalCost;
  final PaymentStatus paymentStatus;
  final String? paymentMethod;
  final DateTime? paidAt;

  const LoanModel({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.itemCategory,
    required this.itemOwnerName,
    required this.itemLocation,
    required this.borrowerId,
    required this.borrowerName,
    required this.borrowerIdentifier,
    required this.borrowerDepartment,
    required this.borrowerUnit,
    required this.borrowerPhone,
    required this.quantity,
    required this.startDate,
    required this.endDate,
    required this.purpose,
    this.notes,
    required this.status,
    this.rejectionReason,
    this.returnNotes,
    required this.createdAt,
    this.approvedAt,
    this.returnedAt,
    this.rentalPricePerDay = 0,
    this.totalCost = 0,
    this.paymentStatus = PaymentStatus.gratis,
    this.paymentMethod,
    this.paidAt,
  });

  LoanModel copyWith({
    String? id,
    String? itemId,
    String? itemName,
    String? itemCategory,
    String? itemOwnerName,
    String? itemLocation,
    String? borrowerId,
    String? borrowerName,
    String? borrowerIdentifier,
    String? borrowerDepartment,
    String? borrowerUnit,
    String? borrowerPhone,
    int? quantity,
    DateTime? startDate,
    DateTime? endDate,
    String? purpose,
    String? notes,
    LoanStatus? status,
    String? rejectionReason,
    String? returnNotes,
    DateTime? createdAt,
    DateTime? approvedAt,
    DateTime? returnedAt,
    double? rentalPricePerDay,
    double? totalCost,
    PaymentStatus? paymentStatus,
    String? paymentMethod,
    DateTime? paidAt,
  }) {
    return LoanModel(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      itemCategory: itemCategory ?? this.itemCategory,
      itemOwnerName: itemOwnerName ?? this.itemOwnerName,
      itemLocation: itemLocation ?? this.itemLocation,
      borrowerId: borrowerId ?? this.borrowerId,
      borrowerName: borrowerName ?? this.borrowerName,
      borrowerIdentifier: borrowerIdentifier ?? this.borrowerIdentifier,
      borrowerDepartment: borrowerDepartment ?? this.borrowerDepartment,
      borrowerUnit: borrowerUnit ?? this.borrowerUnit,
      borrowerPhone: borrowerPhone ?? this.borrowerPhone,
      quantity: quantity ?? this.quantity,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      purpose: purpose ?? this.purpose,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      returnNotes: returnNotes ?? this.returnNotes,
      createdAt: createdAt ?? this.createdAt,
      approvedAt: approvedAt ?? this.approvedAt,
      returnedAt: returnedAt ?? this.returnedAt,
      rentalPricePerDay: rentalPricePerDay ?? this.rentalPricePerDay,
      totalCost: totalCost ?? this.totalCost,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidAt: paidAt ?? this.paidAt,
    );
  }
}

