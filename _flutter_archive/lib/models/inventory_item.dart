enum ItemStatus {
  tersedia,
  terbatas,
  habisDipinjam,
}

extension ItemStatusExtension on ItemStatus {
  String get label {
    switch (this) {
      case ItemStatus.tersedia:
        return 'Tersedia';
      case ItemStatus.terbatas:
        return 'Stok Terbatas';
      case ItemStatus.habisDipinjam:
        return 'Habis Dipinjam';
    }
  }
}

class InventoryItem {
  final String id;
  final String name;
  final String category;
  final String description;
  final String ownerName; // e.g. "Manajemen Informatika" or "UKM Robotika & Otomasi"
  final String ownerDepartment; // e.g. "Teknologi Informasi" or "Unit Kegiatan Mahasiswa"
  final String ownerType; // "prodi" or "ukm"
  final int totalStock;
  final int availableStock;
  final String condition; // "Sangat Baik", "Baik", "Cukup"
  final String location; // e.g. "Gedung TI Lt. 2 - Lab Jaringan"
  final String borrowRules;
  final String imageUrl;
  final bool isVerified;
  final DateTime createdAt;
  // Harga sewa per hari (0 = gratis)
  final double rentalPricePerDay;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.ownerName,
    required this.ownerDepartment,
    required this.ownerType,
    required this.totalStock,
    required this.availableStock,
    required this.condition,
    required this.location,
    required this.borrowRules,
    required this.imageUrl,
    this.isVerified = true,
    required this.createdAt,
    this.rentalPricePerDay = 0,
  });

  ItemStatus get status {
    if (availableStock <= 0) {
      return ItemStatus.habisDipinjam;
    } else if (availableStock <= 2 && totalStock > 2) {
      return ItemStatus.terbatas;
    } else {
      return ItemStatus.tersedia;
    }
  }

  InventoryItem copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    String? ownerName,
    String? ownerDepartment,
    String? ownerType,
    int? totalStock,
    int? availableStock,
    String? condition,
    String? location,
    String? borrowRules,
    String? imageUrl,
    bool? isVerified,
    DateTime? createdAt,
    double? rentalPricePerDay,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      ownerName: ownerName ?? this.ownerName,
      ownerDepartment: ownerDepartment ?? this.ownerDepartment,
      ownerType: ownerType ?? this.ownerType,
      totalStock: totalStock ?? this.totalStock,
      availableStock: availableStock ?? this.availableStock,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      borrowRules: borrowRules ?? this.borrowRules,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      rentalPricePerDay: rentalPricePerDay ?? this.rentalPricePerDay,
    );
  }
}

