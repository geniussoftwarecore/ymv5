import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import 'user_status_badge.dart';

typedef UserActionCallback = Future<void> Function(UserModel user);

/// Users List Tiles Widget for Mobile
class UsersListTiles extends ConsumerWidget {
  final List<UserModel> users;
  final bool isLoading;
  final UserActionCallback onEdit;
  final UserActionCallback onDisable;
  final UserActionCallback onDelete;
  final Function(UserModel)? onSelectUser;

  const UsersListTiles({
    super.key,
    required this.users,
    required this.isLoading,
    required this.onEdit,
    required this.onDisable,
    required this.onDelete,
    this.onSelectUser,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (users.isEmpty && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'لا توجد مستخدمين',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بإضافة مستخدم جديد',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: users.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final user = users[index];
        return UserListTile(
          user: user,
          onEdit: onEdit,
          onDisable: onDisable,
          onDelete: onDelete,
          onSelectUser: onSelectUser,
        );
      },
    );
  }
}

/// Individual User List Tile
class UserListTile extends ConsumerWidget {
  final UserModel user;
  final UserActionCallback onEdit;
  final UserActionCallback onDisable;
  final UserActionCallback onDelete;
  final Function(UserModel)? onSelectUser;

  const UserListTile({
    super.key,
    required this.user,
    required this.onEdit,
    required this.onDisable,
    required this.onDelete,
    this.onSelectUser,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      onTap: () => onSelectUser?.call(user),
      leading: CircleAvatar(
        backgroundColor: Colors.blue,
        child: Text(
          user.initials,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        user.fullName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            user.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              RoleBadge(role: user.role),
              const SizedBox(width: 8),
              UserStatusBadge(status: user.status, isActive: user.isActive),
            ],
          ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) async {
          if (value == 'edit') {
            await onEdit(user);
          } else if (value == 'disable') {
            await onDisable(user);
          } else if (value == 'delete') {
            await onDelete(user);
          }
        },
        itemBuilder: (BuildContext context) {
          return <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 18),
                  SizedBox(width: 8),
                  Text('تعديل'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            if (user.isActive)
              const PopupMenuItem<String>(
                value: 'disable',
                child: Row(
                  children: [
                    Icon(Icons.block, size: 18),
                    SizedBox(width: 8),
                    Text('تعطيل'),
                  ],
                ),
              )
            else
              const PopupMenuItem<String>(
                value: 'disable',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 18),
                    SizedBox(width: 8),
                    Text('تفعيل'),
                  ],
                ),
              ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 18, color: Colors.red),
                  SizedBox(width: 8),
                  Text('حذف نهائي', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ];
        },
      ),
    );
  }
}
