import 'package:intl/intl.dart';

/// User Role Enum
enum UserRole {
  admin('Admin'),
  supervisor('Supervisor'),
  engineer('Engineer'),
  sales('Sales'),
  customer('Customer');

  final String value;
  const UserRole(this.value);

  factory UserRole.fromString(String role) {
    return UserRole.values.firstWhere(
      (e) => e.value == role,
      orElse: () => UserRole.customer,
    );
  }

  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'مسؤول';
      case UserRole.supervisor:
        return 'مشرف';
      case UserRole.engineer:
        return 'مهندس';
      case UserRole.sales:
        return 'مبيعات';
      case UserRole.customer:
        return 'عميل';
    }
  }
}

/// User Status Enum
enum UserStatus {
  active('Active'),
  inactive('Inactive'),
  suspended('Suspended'),
  pending('Pending');

  final String value;
  const UserStatus(this.value);

  factory UserStatus.fromString(String status) {
    return UserStatus.values.firstWhere(
      (e) => e.value == status,
      orElse: () => UserStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case UserStatus.active:
        return 'نشط';
      case UserStatus.inactive:
        return 'غير نشط';
      case UserStatus.suspended:
        return 'معلق';
      case UserStatus.pending:
        return 'قيد الانتظار';
    }
  }

  bool get isActive => this == UserStatus.active;
}

/// User Model
class UserModel {
  final int id;
  final String? uuid;
  final String email;
  final String username;
  final String fullName;
  final String? phone;
  final String? address;
  final UserRole role;
  final UserStatus status;
  final bool isActive;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;
  final String? profileImage;
  final String? notes;

  UserModel({
    required this.id,
    this.uuid,
    required this.email,
    required this.username,
    required this.fullName,
    this.phone,
    this.address,
    required this.role,
    required this.status,
    required this.isActive,
    required this.isVerified,
    required this.createdAt,
    this.updatedAt,
    this.lastLogin,
    this.profileImage,
    this.notes,
  });

  /// Convert from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      uuid: json['uuid'] as String?,
      email: json['email'] as String,
      username: json['username'] as String,
      fullName: json['full_name'] as String? ?? 'Unknown User',
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      role: UserRole.fromString(json['role'] as String? ?? 'Customer'),
      status: UserStatus.fromString(json['status'] as String? ?? 'Pending'),
      isActive: json['is_active'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'])
          : null,
      profileImage: json['profile_image'] as String?,
      notes: json['notes'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'email': email,
      'username': username,
      'full_name': fullName,
      'phone': phone,
      'address': address,
      'role': role.value,
      'status': status.value,
      'is_active': isActive,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'profile_image': profileImage,
      'notes': notes,
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    int? id,
    String? uuid,
    String? email,
    String? username,
    String? fullName,
    String? phone,
    String? address,
    UserRole? role,
    UserStatus? status,
    bool? isActive,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    String? profileImage,
    String? notes,
  }) {
    return UserModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      email: email ?? this.email,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      role: role ?? this.role,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      profileImage: profileImage ?? this.profileImage,
      notes: notes ?? this.notes,
    );
  }

  /// Format date to Arabic locale
  String get createdAtFormatted {
    return DateFormat('yyyy-MM-dd HH:mm', 'ar_SA').format(createdAt);
  }

  String get lastLoginFormatted {
    if (lastLogin == null) return 'لم يتم تسجيل الدخول';
    return DateFormat('yyyy-MM-dd HH:mm', 'ar_SA').format(lastLogin!);
  }

  /// Display status with icon info
  String get statusDisplay {
    return status.displayName;
  }

  /// Display role with icon info
  String get roleDisplay {
    return role.displayName;
  }

  /// Get user initials from full name
  String get initials {
    final parts = fullName.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  /// Check if user has specific role
  bool hasRole(UserRole role) => this.role == role;

  /// Check if user can access admin features
  bool get isAdmin => hasRole(UserRole.admin);

  /// Check if user can access supervisor features
  bool get isSupervisor => hasRole(UserRole.supervisor) || isAdmin;

  /// Check if user can access engineer features
  bool get isEngineer => hasRole(UserRole.engineer) || isSupervisor;

  /// Check if user can access sales features
  bool get isSales => hasRole(UserRole.sales) || isSupervisor;

  @override
  String toString() {
    return 'UserModel(id: $id, username: $username, email: $email, role: $role, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.uuid == uuid &&
        other.email == email &&
        other.username == username &&
        other.fullName == fullName &&
        other.phone == phone &&
        other.address == address &&
        other.role == role &&
        other.status == status &&
        other.isActive == isActive &&
        other.isVerified == isVerified &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.lastLogin == lastLogin &&
        other.profileImage == profileImage &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        uuid.hashCode ^
        email.hashCode ^
        username.hashCode ^
        fullName.hashCode ^
        phone.hashCode ^
        address.hashCode ^
        role.hashCode ^
        status.hashCode ^
        isActive.hashCode ^
        isVerified.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        lastLogin.hashCode ^
        profileImage.hashCode ^
        notes.hashCode;
  }
}
