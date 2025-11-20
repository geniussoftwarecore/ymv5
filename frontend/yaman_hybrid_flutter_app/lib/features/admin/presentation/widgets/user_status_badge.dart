import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';

/// User Status Badge Widget
class UserStatusBadge extends StatelessWidget {
  final UserStatus status;
  final bool isActive;

  const UserStatusBadge({
    super.key,
    required this.status,
    required this.isActive,
  });

  Color get _statusColor {
    if (!isActive) return Colors.grey;
    switch (status) {
      case UserStatus.active:
        return Colors.green;
      case UserStatus.inactive:
        return Colors.orange;
      case UserStatus.suspended:
        return Colors.red;
      case UserStatus.pending:
        return Colors.blue;
    }
  }

  IconData get _statusIcon {
    if (!isActive) return Icons.block;
    switch (status) {
      case UserStatus.active:
        return Icons.check_circle;
      case UserStatus.inactive:
        return Icons.pause_circle;
      case UserStatus.suspended:
        return Icons.cancel;
      case UserStatus.pending:
        return Icons.pending_actions;
    }
  }

  String get _statusLabel {
    if (!isActive) return 'معطّل';
    return status.displayName;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.2),
        border: Border.all(color: _statusColor, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon, color: _statusColor, size: 14),
          const SizedBox(width: 6),
          Text(
            _statusLabel,
            style: TextStyle(
              color: _statusColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Role Badge Widget
class RoleBadge extends StatelessWidget {
  final UserRole role;

  const RoleBadge({super.key, required this.role});

  Color get _roleColor {
    switch (role) {
      case UserRole.admin:
        return Colors.red;
      case UserRole.supervisor:
        return Colors.purple;
      case UserRole.engineer:
        return Colors.blue;
      case UserRole.sales:
        return Colors.green;
      case UserRole.customer:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _roleColor.withValues(alpha: 0.2),
        border: Border.all(color: _roleColor, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.displayName,
        style: TextStyle(
          color: _roleColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Verification Badge Widget
class VerificationBadge extends StatelessWidget {
  final bool isVerified;

  const VerificationBadge({super.key, required this.isVerified});

  @override
  Widget build(BuildContext context) {
    if (!isVerified) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'غير مُتحقّق',
          style: TextStyle(
            color: Colors.orange,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'مُتحقّق',
        style: TextStyle(
          color: Colors.green,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
