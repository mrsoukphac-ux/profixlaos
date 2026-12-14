/// Supported User Roles in ProfixLaos (ລູກຄ້າ, ຊ່າງ/ຜູ້ໃຫ້ບໍລິການ, ຜູ້ດູແລລະບົບ)
enum UserRole {
  customer,
  technician,
  admin;

  String get value => name;

  String get laoLabel {
    switch (this) {
      case UserRole.customer:
        return 'ລູກຄ້າ (ຜູ້ໃຊ້ບໍລິການ)';
      case UserRole.technician:
        return 'ຊ່າງສ້ອມແປງ / ຜູ້ໃຫ້ບໍລິການ';
      case UserRole.admin:
        return 'ຜູ້ດູແລລະບົບ (Admin)';
    }
  }

  String get shortLaoLabel {
    switch (this) {
      case UserRole.customer:
        return 'ລູກຄ້າ';
      case UserRole.technician:
        return 'ຊ່າງ / ບໍລິການ';
      case UserRole.admin:
        return 'ຜູ້ດູແລລະບົບ';
    }
  }

  static UserRole fromString(String? role) {
    final normalized = role?.toLowerCase().trim();
    if (normalized == 'technician' || normalized == 'provider') {
      return UserRole.technician;
    }
    if (normalized == 'admin' || normalized == 'administrator') {
      return UserRole.admin;
    }
    return UserRole.customer;
  }
}

/// User model representing authenticated Customer, Technician, or Admin
class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String address;
  final String? avatarUrl;
  final String? coverImageUrl;
  final String? technicianId; // Linked technician profile ID if role == technician

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.address,
    this.avatarUrl,
    this.coverImageUrl,
    this.technicianId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: UserRole.fromString(json['role']?.toString()),
      address: (json['address'] ?? 'ນະຄອນຫຼວງວຽງຈັນ').toString(),
      avatarUrl: json['avatar_url']?.toString(),
      coverImageUrl: json['cover_image_url']?.toString(),
      technicianId: json['technician_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.value,
      'address': address,
      'avatar_url': avatarUrl,
      'cover_image_url': coverImageUrl,
      'technician_id': technicianId,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? address,
    String? avatarUrl,
    String? coverImageUrl,
    String? technicianId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      technicianId: technicianId ?? this.technicianId,
    );
  }
}
