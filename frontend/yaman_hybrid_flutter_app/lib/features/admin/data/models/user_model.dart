import '../../../../shared/models/user_model.dart';

// Re-export enums for convenience
export '../../../../shared/models/user_model.dart'
    show UserRole, UserStatus, UserModel;

/// User Create Request Model
class CreateUserRequest {
  final String email;
  final String username;
  final String fullName;
  final String password;
  final String? phone;
  final String? address;
  final UserRole role;
  final UserStatus status;

  CreateUserRequest({
    required this.email,
    required this.username,
    required this.fullName,
    required this.password,
    this.phone,
    this.address,
    this.role = UserRole.customer,
    this.status = UserStatus.pending,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'username': username,
      'full_name': fullName,
      'password': password,
      'phone': phone,
      'address': address,
      'role': role.value,
      'status': status.value,
    };
  }
}

/// User Update Request Model
class UpdateUserRequest {
  final String? email;
  final String? username;
  final String? fullName;
  final String? phone;
  final String? address;
  final UserRole? role;
  final UserStatus? status;
  final bool? isActive;
  final bool? isVerified;
  final String? profileImage;
  final String? notes;

  UpdateUserRequest({
    this.email,
    this.username,
    this.fullName,
    this.phone,
    this.address,
    this.role,
    this.status,
    this.isActive,
    this.isVerified,
    this.profileImage,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      if (email != null) 'email': email,
      if (username != null) 'username': username,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (address != null) 'address': address,
      if (role != null) 'role': role!.value,
      if (status != null) 'status': status!.value,
      if (isActive != null) 'is_active': isActive,
      if (isVerified != null) 'is_verified': isVerified,
      if (profileImage != null) 'profile_image': profileImage,
      if (notes != null) 'notes': notes,
    };
  }
}

/// Pagination Model
class PaginationParams {
  final int page;
  final int pageSize;
  final String? searchQuery;
  final UserRole? roleFilter;
  final UserStatus? statusFilter;

  PaginationParams({
    this.page = 0,
    this.pageSize = 10,
    this.searchQuery,
    this.roleFilter,
    this.statusFilter,
  });

  Map<String, dynamic> toQueryParams() {
    return {
      'skip': page * pageSize,
      'limit': pageSize,
      if (searchQuery != null && searchQuery!.isNotEmpty) 'search': searchQuery,
      if (roleFilter != null) 'role': roleFilter!.value,
      if (statusFilter != null) 'status': statusFilter!.value,
    };
  }
}
