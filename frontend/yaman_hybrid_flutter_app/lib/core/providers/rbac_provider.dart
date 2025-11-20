// ============================================================================
// RBAC Provider - Phase 10
// Riverpod state management for Role-Based Access Control
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:flutter/foundation.dart';

// ============================================================================
// MODELS
// ============================================================================

/// Role Model
class Role {
  final int id;
  final String name;
  final String? description;
  final String type; // 'static' or 'dynamic'
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Permission> permissions;
  final int userCount;

  Role({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.permissions = const [],
    this.userCount = 0,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      type: json['type'] ?? 'static',
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
      permissions:
          (json['permissions'] as List?)
              ?.map((p) => Permission.fromJson(p))
              .toList() ??
          [],
      userCount: json['user_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'type': type,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'permissions': permissions.map((p) => p.toJson()).toList(),
    'user_count': userCount,
  };

  /// Get role display name with emoji
  String get displayName {
    switch (name.toLowerCase()) {
      case 'engineer':
        return '👨‍🔧 فني الإصلاح';
      case 'sales':
        return '🧑‍💼 المبيعات';
      case 'supervisor':
        return '👨‍🏫 المشرف';
      case 'customer':
        return '👤 العميل';
      case 'admin':
        return '👨‍💼 مدير النظام';
      default:
        return name;
    }
  }
}

/// Permission Model
class Permission {
  final int id;
  final String name;
  final String? description;
  final String? category;
  final String? resource;
  final String? action;
  final bool isActive;
  final DateTime createdAt;

  Permission({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.resource,
    this.action,
    required this.isActive,
    required this.createdAt,
  });

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      category: json['category'],
      resource: json['resource'],
      action: json['action'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'resource': resource,
    'action': action,
    'is_active': isActive,
    'created_at': createdAt.toIso8601String(),
  };
}

/// User with roles and permissions
class AuthenticatedUser {
  final int userId;
  final String email;
  final String fullName;
  final List<Role> roles;
  final List<Permission> permissions;
  final String token;
  final DateTime tokenExpiresAt;

  AuthenticatedUser({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.roles,
    required this.permissions,
    required this.token,
    required this.tokenExpiresAt,
  });

  factory AuthenticatedUser.fromToken(String token) {
    Map<String, dynamic> decodedToken = JwtDecoder.decode(token);

    return AuthenticatedUser(
      userId: decodedToken['sub'] ?? 0,
      email: decodedToken['email'] ?? '',
      fullName: decodedToken['full_name'] ?? '',
      roles: [],
      permissions: [],
      token: token,
      tokenExpiresAt: DateTime.fromMillisecondsSinceEpoch(
        (decodedToken['exp'] ?? 0) * 1000,
      ),
    );
  }

  bool get isTokenExpired => DateTime.now().isAfter(tokenExpiresAt);

  /// Get primary role (first static role)
  String? get primaryRole {
    if (roles.isEmpty) return null;

    // Prefer static roles
    final staticRole = roles.firstWhere(
      (r) => r.type == 'static',
      orElse: () => roles.first,
    );
    return staticRole.name;
  }

  /// Check if user has a specific role
  bool hasRole(String roleName) {
    return roles.any((r) => r.name.toLowerCase() == roleName.toLowerCase());
  }

  /// Check if user has any of the given roles
  bool hasAnyRole(List<String> roleNames) {
    return roles.any(
      (r) => roleNames.any((rn) => rn.toLowerCase() == r.name.toLowerCase()),
    );
  }

  /// Check if user has a specific permission
  bool hasPermission(String permissionName) {
    return permissions.any(
      (p) => p.name.toLowerCase() == permissionName.toLowerCase(),
    );
  }

  /// Check if user has any of the given permissions
  bool hasAnyPermission(List<String> permissionNames) {
    return permissions.any(
      (p) =>
          permissionNames.any((pn) => pn.toLowerCase() == p.name.toLowerCase()),
    );
  }

  /// Check if user has all of the given permissions
  bool hasAllPermissions(List<String> permissionNames) {
    return permissionNames.every(
      (pn) => permissions.any((p) => p.name.toLowerCase() == pn.toLowerCase()),
    );
  }

  /// Check if user is admin
  bool get isAdmin => hasRole('admin');
}

// ============================================================================
// STATE NOTIFIERS
// ============================================================================

/// RBAC State Notifier
class RBACNotifier extends StateNotifier<AuthenticatedUser?> {
  final Dio _dio;

  RBACNotifier(this._dio) : super(null) {
    _loadSavedUser();
  }

  /// Load saved user from storage
  Future<void> _loadSavedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && !JwtDecoder.isExpired(token)) {
        // Fetch fresh user data with roles and permissions
        await _fetchUserData(token);
        state = AuthenticatedUser.fromToken(token);
      }
    } catch (e) {
      if (kDebugMode) print('Error loading saved user: $e');
    }
  }

  /// Fetch user data from server
  Future<void> _fetchUserData(String token) async {
    try {
      final response = await _dio.get(
        'http://localhost:8001/api/v1/auth/me',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      final data = response.data as Map<String, dynamic>;
      final roles =
          (data['roles'] as List?)?.map((r) => Role.fromJson(r)).toList() ?? [];

      final permissions =
          (data['permissions'] as List?)
              ?.map((p) => Permission.fromJson(p))
              .toList() ??
          [];

      state = AuthenticatedUser(
        userId: data['id'],
        email: data['email'],
        fullName: data['full_name'],
        roles: roles,
        permissions: permissions,
        token: token,
        tokenExpiresAt: DateTime.parse(
          data['token_expires_at'] ??
              DateTime.now().add(const Duration(hours: 8)).toIso8601String(),
        ),
      );
    } catch (e) {
      if (kDebugMode) print('Error fetching user data: $e');
    }
  }

  /// Login user
  Future<bool> login(String email, String password) async {
    try {
      final response = await _dio.post(
        'http://localhost:8001/api/v1/auth/login',
        data: {'email': email, 'password': password},
      );

      final token = response.data['access_token'];
      await _fetchUserData(token);

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      return true;
    } catch (e) {
      if (kDebugMode) print('Login error: $e');
      return false;
    }
  }

  /// Logout user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    state = null;
  }

  /// Refresh user permissions
  Future<void> refreshPermissions() async {
    if (state?.token != null) {
      await _fetchUserData(state!.token);
    }
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

// Dio instance provider
final dioProvider = Provider((ref) {
  return Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8001',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
});

// RBAC state provider
final rbacProvider = StateNotifierProvider<RBACNotifier, AuthenticatedUser?>((
  ref,
) {
  final dio = ref.watch(dioProvider);
  return RBACNotifier(dio);
});

// Current user provider
final currentUserProvider = Provider<AuthenticatedUser?>((ref) {
  return ref.watch(rbacProvider);
});

// Current user ID provider
final currentUserIdProvider = Provider<int?>((ref) {
  return ref.watch(currentUserProvider)?.userId;
});

// User roles provider
final userRolesProvider = Provider<List<Role>>((ref) {
  return ref.watch(currentUserProvider)?.roles ?? [];
});

// User permissions provider
final userPermissionsProvider = Provider<List<Permission>>((ref) {
  return ref.watch(currentUserProvider)?.permissions ?? [];
});

// Is admin provider
final isAdminProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider)?.isAdmin ?? false;
});

// Role check provider factory
final roleCheckProvider = Provider.family<bool, String>((ref, roleName) {
  return ref.watch(currentUserProvider)?.hasRole(roleName) ?? false;
});

// Permission check provider factory
final permissionCheckProvider = Provider.family<bool, String>((
  ref,
  permissionName,
) {
  return ref.watch(currentUserProvider)?.hasPermission(permissionName) ?? false;
});

// All roles from server provider
final allRolesProvider = FutureProvider<List<Role>>((ref) async {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);

  if (user?.token == null) return [];

  try {
    final response = await dio.get(
      '/api/v1/rbac/roles',
      options: Options(headers: {'Authorization': 'Bearer ${user!.token}'}),
    );

    return (response.data as List).map((r) => Role.fromJson(r)).toList();
  } catch (e) {
    if (kDebugMode) print('Error fetching roles: $e');
    return [];
  }
});

// All permissions from server provider
final allPermissionsProvider = FutureProvider<List<Permission>>((ref) async {
  final dio = ref.watch(dioProvider);
  final user = ref.watch(currentUserProvider);

  if (user?.token == null) return [];

  try {
    final response = await dio.get(
      '/api/v1/rbac/permissions',
      options: Options(headers: {'Authorization': 'Bearer ${user!.token}'}),
    );

    return (response.data as List).map((p) => Permission.fromJson(p)).toList();
  } catch (e) {
    if (kDebugMode) print('Error fetching permissions: $e');
    return [];
  }
});
