enum UserRole {
  mahasiswa,
  ukm,
  admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.mahasiswa:
        return 'Mahasiswa';
      case UserRole.ukm:
        return 'Pengurus UKM';
      case UserRole.admin:
        return 'Administrator Kampus';
    }
  }

  String get shortBadge {
    switch (this) {
      case UserRole.mahasiswa:
        return 'MHS';
      case UserRole.ukm:
        return 'UKM';
      case UserRole.admin:
        return 'ADMIN';
    }
  }
}

class UserModel {
  final String id;
  final String name;
  final String identifier; // NIM or NIP or ID Organisasi
  final String email;
  final UserRole role;
  final String department; // Jurusan (e.g., "Teknologi Informasi")
  final String unitName; // Program Studi atau Nama UKM (e.g., "Manajemen Informatika" or "UKM Robotika")
  final String? phone;
  final String? avatarUrl;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.name,
    required this.identifier,
    required this.email,
    required this.role,
    required this.department,
    required this.unitName,
    this.phone,
    this.avatarUrl,
    this.isActive = true,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? identifier,
    String? email,
    UserRole? role,
    String? department,
    String? unitName,
    String? phone,
    String? avatarUrl,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      identifier: identifier ?? this.identifier,
      email: email ?? this.email,
      role: role ?? this.role,
      department: department ?? this.department,
      unitName: unitName ?? this.unitName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'identifier': identifier,
      'email': email,
      'role': role.name,
      'department': department,
      'unitName': unitName,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'isActive': isActive,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      identifier: json['identifier'] as String,
      email: json['email'] as String,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.mahasiswa,
      ),
      department: json['department'] as String,
      unitName: json['unitName'] as String,
      phone: json['phone'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}

