// ============================================================================
// RBAC Widgets - Phase 10
// Role-based UI widgets and authorization guards for Flutter
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/rbac_provider.dart';

// ============================================================================
// AUTHORIZATION GUARD
// ============================================================================

/// Widget that only renders if user has required role
class RoleGuard extends ConsumerWidget {
  final String requiredRole;
  final Widget child;
  final Widget? fallback;
  final bool requireAll;

  const RoleGuard({
    super.key,
    required this.requiredRole,
    required this.child,
    this.fallback,
    this.requireAll = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return fallback ?? _buildUnauthorized(context);
    }

    final hasRole = user.hasRole(requiredRole);

    if (!hasRole) {
      return fallback ?? _buildUnauthorized(context);
    }

    return child;
  }

  Widget _buildUnauthorized(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'غير مصرح بالوصول',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'الدور المطلوب: $requiredRole',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget that only renders if user has required permission
class PermissionGuard extends ConsumerWidget {
  final String requiredPermission;
  final Widget child;
  final Widget? fallback;

  const PermissionGuard({
    super.key,
    required this.requiredPermission,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return fallback ?? _buildUnauthorized(context);
    }

    final hasPermission = user.hasPermission(requiredPermission);

    if (!hasPermission) {
      return fallback ?? _buildUnauthorized(context);
    }

    return child;
  }

  Widget _buildUnauthorized(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'غير مصرح بالوصول',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'الصلاحية المطلوبة: $requiredPermission',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// CONDITIONAL WIDGETS
// ============================================================================

/// Button that only renders if user has required role
class RoleButton extends ConsumerWidget {
  final String requiredRole;
  final String label;
  final VoidCallback onPressed;
  final ButtonStyle? style;
  final bool showDisabledOnMissing;

  const RoleButton({
    super.key,
    required this.requiredRole,
    required this.label,
    required this.onPressed,
    this.style,
    this.showDisabledOnMissing = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final hasRole = user?.hasRole(requiredRole) ?? false;

    if (!hasRole && !showDisabledOnMissing) {
      return const SizedBox.shrink();
    }

    return ElevatedButton(
      onPressed: hasRole ? onPressed : null,
      style: style,
      child: Text(label),
    );
  }
}

/// Button that only renders if user has required permission
class PermissionButton extends ConsumerWidget {
  final String requiredPermission;
  final String label;
  final VoidCallback onPressed;
  final ButtonStyle? style;
  final bool showDisabledOnMissing;

  const PermissionButton({
    super.key,
    required this.requiredPermission,
    required this.label,
    required this.onPressed,
    this.style,
    this.showDisabledOnMissing = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final hasPermission = user?.hasPermission(requiredPermission) ?? false;

    if (!hasPermission && !showDisabledOnMissing) {
      return const SizedBox.shrink();
    }

    return ElevatedButton(
      onPressed: hasPermission ? onPressed : null,
      style: style,
      child: Text(label),
    );
  }
}

/// Visibility wrapper that hides content if user lacks role
class RoleVisibility extends ConsumerWidget {
  final String requiredRole;
  final Widget child;
  final Widget? replacement;

  const RoleVisibility({
    super.key,
    required this.requiredRole,
    required this.child,
    this.replacement,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final hasRole = user?.hasRole(requiredRole) ?? false;

    return Visibility(
      visible: hasRole,
      replacement: replacement ?? const SizedBox.shrink(),
      child: child,
    );
  }
}

/// Visibility wrapper that hides content if user lacks permission
class PermissionVisibility extends ConsumerWidget {
  final String requiredPermission;
  final Widget child;
  final Widget? replacement;

  const PermissionVisibility({
    super.key,
    required this.requiredPermission,
    required this.child,
    this.replacement,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final hasPermission = user?.hasPermission(requiredPermission) ?? false;

    return Visibility(
      visible: hasPermission,
      replacement: replacement ?? const SizedBox.shrink(),
      child: child,
    );
  }
}

// ============================================================================
// ROLE DISPLAY WIDGETS
// ============================================================================

/// Display user's primary role with badge
class RoleBadge extends ConsumerWidget {
  final int? userId;
  final TextStyle? style;
  final Color backgroundColor;

  const RoleBadge({
    super.key,
    this.userId,
    this.style,
    this.backgroundColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final primaryRole = user?.primaryRole;

    if (primaryRole == null) {
      return const SizedBox.shrink();
    }

    // Get role display name with emoji
    late final String displayName;
    switch (primaryRole.toLowerCase()) {
      case 'engineer':
        displayName = '👨‍🔧 فني الإصلاح';
        break;
      case 'sales':
        displayName = '🧑‍💼 المبيعات';
        break;
      case 'supervisor':
        displayName = '👨‍🏫 المشرف';
        break;
      case 'customer':
        displayName = '👤 العميل';
        break;
      case 'admin':
        displayName = '👨‍💼 مدير النظام';
        break;
      default:
        displayName = primaryRole;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayName,
        style:
            style ??
            const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}

/// Display all user roles
class RolesList extends ConsumerWidget {
  final MainAxisAlignment alignment;
  final MainAxisSize mainAxisSize;

  const RolesList({
    super.key,
    this.alignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(userRolesProvider);

    if (roles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: roles.map((role) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.blue),
          ),
          child: Text(
            role.displayName,
            style: const TextStyle(
              color: Colors.blue,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ============================================================================
// PERMISSION CHECK HELPERS
// ============================================================================

/// Mixin for easier permission checking in widgets
mixin RBACMixin {
  /// Check if current user has role
  bool hasRole(WidgetRef ref, String roleName) {
    final user = ref.watch(currentUserProvider);
    return user?.hasRole(roleName) ?? false;
  }

  /// Check if current user has permission
  bool hasPermission(WidgetRef ref, String permissionName) {
    final user = ref.watch(currentUserProvider);
    return user?.hasPermission(permissionName) ?? false;
  }

  /// Check if current user has any role
  bool hasAnyRole(WidgetRef ref, List<String> roleNames) {
    final user = ref.watch(currentUserProvider);
    return user?.hasAnyRole(roleNames) ?? false;
  }

  /// Check if current user has any permission
  bool hasAnyPermission(WidgetRef ref, List<String> permissionNames) {
    final user = ref.watch(currentUserProvider);
    return user?.hasAnyPermission(permissionNames) ?? false;
  }
}

// ============================================================================
// ADMIN PANEL WIDGETS
// ============================================================================

/// Admin-only drawer item
class AdminDrawerItem extends ConsumerWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const AdminDrawerItem({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);

    if (!isAdmin) {
      return const SizedBox.shrink();
    }

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label),
      onTap: onTap,
    );
  }
}

/// Admin-only app bar action
class AdminAppBarAction extends ConsumerWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final Color? color;

  const AdminAppBarAction({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);

    if (!isAdmin) {
      return const SizedBox.shrink();
    }

    return IconButton(
      icon: Icon(icon, color: color),
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}

// ============================================================================
// PERMISSION CATEGORY WIDGETS
// ============================================================================

/// Display permissions by category
class PermissionsByCategory extends ConsumerWidget {
  final String category;
  final TextStyle? titleStyle;
  final TextStyle? itemStyle;

  const PermissionsByCategory({
    super.key,
    required this.category,
    this.titleStyle,
    this.itemStyle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(userPermissionsProvider);

    final categoryPerms = permissions
        .where((p) => p.category == category)
        .toList();

    if (categoryPerms.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          category,
          style:
              titleStyle ??
              const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...categoryPerms.map(
          (perm) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '• ${perm.name}',
              style: itemStyle ?? const TextStyle(fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
