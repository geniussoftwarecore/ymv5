import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/user_model.dart';
import '../providers/user_providers.dart';
import '../widgets/user_form_modal.dart';
import '../widgets/users_data_table.dart';
import '../widgets/users_list_tiles.dart';
import '../widgets/confirmation_dialogs.dart';

/// Users Management Page
class UsersManagementPage extends ConsumerStatefulWidget {
  const UsersManagementPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _UsersManagementPageState();
}

class _UsersManagementPageState extends ConsumerState<UsersManagementPage> {
  late TextEditingController _searchController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();

    // Initial load
    Future.microtask(() {
      ref.read(paginationProvider.notifier).resetFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _openAddUserModal() {
    showDialog(
      context: context,
      builder: (context) => UserFormModal(
        onSuccess: () {
          unawaited(ref.read(usersListProvider.notifier).fetchUsers());
        },
      ),
    );
  }

  Future<void> _openEditUserModal(UserModel user) async {
    showDialog(
      context: context,
      builder: (context) => UserFormModal(
        user: user,
        onSuccess: () {
          unawaited(ref.read(usersListProvider.notifier).fetchUsers());
        },
      ),
    );
  }

  Future<void> _handleDisableUser(UserModel user) async {
    final userFormNotifier = ref.read(userFormProvider.notifier);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer(
          builder: (context, ref, _) {
            final formState = ref.watch(userFormProvider);
            return DisableUserConfirmationDialog(
              user: user,
              isLoading: formState.isLoading,
              onConfirm: () async {
                final success = await userFormNotifier.disableUser(user.id);
                if (mounted && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  if (success) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          user.isActive
                              ? 'تم تعطيل المستخدم بنجاح'
                              : 'تم تفعيل المستخدم بنجاح',
                        ),
                      ),
                    );
                    // Refresh the list
                    final paginationState = ref.read(paginationProvider);
                    ref
                        .read(usersListProvider.notifier)
                        .fetchUsers(
                          skip: paginationState.page * paginationState.pageSize,
                          limit: paginationState.pageSize,
                          role: paginationState.roleFilter,
                          status: paginationState.statusFilter,
                          search: paginationState.searchQuery,
                        );
                  }
                }
              },
            );
          },
        );
      },
    );
  }

  Future<void> _handleDeleteUser(UserModel user) async {
    final userFormNotifier = ref.read(userFormProvider.notifier);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Consumer(
          builder: (context, ref, _) {
            final formState = ref.watch(userFormProvider);
            return DeleteUserConfirmationDialog(
              user: user,
              isLoading: formState.isLoading,
              onConfirm: () async {
                final success = await userFormNotifier.deleteUserPermanently(
                  user.id,
                );
                if (mounted && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                  if (success) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(content: Text('تم حذف المستخدم بنجاح')),
                    );
                    // Refresh the list
                    final paginationState = ref.read(paginationProvider);
                    ref
                        .read(usersListProvider.notifier)
                        .fetchUsers(
                          skip: paginationState.page * paginationState.pageSize,
                          limit: paginationState.pageSize,
                          role: paginationState.roleFilter,
                          status: paginationState.statusFilter,
                          search: paginationState.searchQuery,
                        );
                  }
                }
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final usersList = ref.watch(usersListProvider);
    final pagination = ref.watch(paginationProvider);
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المستخدمين'),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: ElevatedButton.icon(
              onPressed: _openAddUserModal,
              icon: const Icon(Icons.add),
              label: const Text('مستخدم جديد'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search TextField
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن مستخدم...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(paginationProvider.notifier)
                                  .setSearchQuery('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    ref.read(paginationProvider.notifier).setSearchQuery(value);
                  },
                ),
                if (!isMobile) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Role Filter
                      Expanded(
                        child: DropdownButton<UserRole?>(
                          isExpanded: true,
                          value: pagination.roleFilter,
                          hint: const Text('جميع الأدوار'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('جميع الأدوار'),
                            ),
                            ...UserRole.values.map(
                              (role) => DropdownMenuItem(
                                value: role,
                                child: Text(role.displayName),
                              ),
                            ),
                          ],
                          onChanged: (role) {
                            ref
                                .read(paginationProvider.notifier)
                                .setRoleFilter(role);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Status Filter
                      Expanded(
                        child: DropdownButton<UserStatus?>(
                          isExpanded: true,
                          value: pagination.statusFilter,
                          hint: const Text('جميع الحالات'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('جميع الحالات'),
                            ),
                            ...UserStatus.values.map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status.displayName),
                              ),
                            ),
                          ],
                          onChanged: (status) {
                            ref
                                .read(paginationProvider.notifier)
                                .setStatusFilter(status);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Reset Filters Button
                      ElevatedButton.icon(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(paginationProvider.notifier).resetFilters();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('مسح التصفية'),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  // Mobile Filter Buttons
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Role Filter
                        DropdownButton<UserRole?>(
                          value: pagination.roleFilter,
                          hint: const Text('الدور'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('جميع الأدوار'),
                            ),
                            ...UserRole.values.map(
                              (role) => DropdownMenuItem(
                                value: role,
                                child: Text(role.displayName),
                              ),
                            ),
                          ],
                          onChanged: (role) {
                            ref
                                .read(paginationProvider.notifier)
                                .setRoleFilter(role);
                          },
                        ),
                        const SizedBox(width: 8),
                        // Status Filter
                        DropdownButton<UserStatus?>(
                          value: pagination.statusFilter,
                          hint: const Text('الحالة'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('جميع الحالات'),
                            ),
                            ...UserStatus.values.map(
                              (status) => DropdownMenuItem(
                                value: status,
                                child: Text(status.displayName),
                              ),
                            ),
                          ],
                          onChanged: (status) {
                            ref
                                .read(paginationProvider.notifier)
                                .setStatusFilter(status);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Users List/Table
          Expanded(
            child: usersList.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      'حدث خطأ',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(usersListProvider);
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
              data: (users) {
                if (users.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد مستخدمين',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ابدأ بإضافة مستخدم جديد',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _openAddUserModal,
                          icon: const Icon(Icons.add),
                          label: const Text('إضافة مستخدم'),
                        ),
                      ],
                    ),
                  );
                }

                return isMobile
                    ? UsersListTiles(
                        users: users,
                        isLoading: false,
                        onEdit: _openEditUserModal,
                        onDisable: _handleDisableUser,
                        onDelete: _handleDeleteUser,
                      )
                    : UsersDataTable(
                        users: users,
                        currentPage: pagination.page,
                        pageSize: pagination.pageSize,
                        totalPages: (users.length / pagination.pageSize).ceil(),
                        isLoading: false,
                        onPageChanged: (page) {
                          ref.read(paginationProvider.notifier).setPage(page);
                        },
                        onPageSizeChanged: (pageSize) {
                          ref
                              .read(paginationProvider.notifier)
                              .setPageSize(pageSize);
                        },
                        onEdit: _openEditUserModal,
                        onDisable: _handleDisableUser,
                        onDelete: _handleDeleteUser,
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}
