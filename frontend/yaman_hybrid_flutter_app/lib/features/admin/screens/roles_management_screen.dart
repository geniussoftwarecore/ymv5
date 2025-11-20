// ============================================================================
// Roles Management Screen - Phase 10
// Admin dashboard for managing roles and permissions
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/providers/rbac_provider.dart';
import '../../../core/widgets/rbac_widgets.dart';

class RolesManagementScreen extends ConsumerStatefulWidget {
  const RolesManagementScreen({super.key});

  @override
  ConsumerState<RolesManagementScreen> createState() =>
      _RolesManagementScreenState();
}

class _RolesManagementScreenState extends ConsumerState<RolesManagementScreen>
    with RBACMixin {
  int? _selectedRoleId;

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    // Check authorization
    if (currentUser == null || !currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('إدارة الأدوار')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(
                'غير مصرح بالوصول',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'هذه الشاشة متاحة فقط لمديري النظام',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('👨‍💼 إدارة الأدوار والصلاحيات'),
          elevation: 0,
          centerTitle: true,
        ),
        body: Row(
          children: [
            // Roles List (Left Sidebar)
            Expanded(flex: 1, child: _buildRolesList(context)),
            const VerticalDivider(),
            // Role Details (Right Panel)
            Expanded(flex: 2, child: _buildRoleDetails(context)),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            _showCreateRoleDialog(context);
          },
          icon: const Icon(Icons.add),
          label: const Text('دور جديد'),
        ),
      ),
    );
  }

  /// Build roles list
  Widget _buildRolesList(BuildContext context) {
    final rolesAsync = ref.watch(allRolesProvider);

    return rolesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('خطأ: $error')),
      data: (roles) {
        return Column(
          children: [
            // Header
            Container(
              color: Colors.blue.shade50,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'الأدوار (${roles.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'عدد الأدوار الثابتة: ${roles.where((r) => r.type == 'static').length}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            // Roles List
            Expanded(
              child: ListView.builder(
                itemCount: roles.length,
                itemBuilder: (context, index) {
                  final role = roles[index];
                  final isSelected = _selectedRoleId == role.id;

                  return Container(
                    color: isSelected ? Colors.blue.shade100 : null,
                    child: ListTile(
                      title: Text(role.displayName),
                      subtitle: Text(
                        '${role.type == 'static' ? '⭐ ثابت' : '🔄 ديناميكي'} • ${role.permissions.length} صلاحيات',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: role.isActive
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : const Icon(Icons.cancel, color: Colors.red),
                      selected: isSelected,
                      onTap: () {
                        setState(() => _selectedRoleId = role.id);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  /// Build role details panel
  Widget _buildRoleDetails(BuildContext context) {
    final rolesAsync = ref.watch(allRolesProvider);

    if (_selectedRoleId == null) {
      return const Center(child: Text('اختر دوراً لعرض التفاصيل'));
    }

    return rolesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('خطأ: $error')),
      data: (roles) {
        final selectedRole = roles.firstWhere(
          (r) => r.id == _selectedRoleId,
          orElse: () => roles.first,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Role Header
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedRole.displayName,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedRole.description ?? 'بدون وصف',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Chip(
                    label: Text(selectedRole.type),
                    backgroundColor: selectedRole.type == 'static'
                        ? Colors.orange.shade100
                        : Colors.blue.shade100,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Statistics
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'المستخدمون',
                      selectedRole.userCount.toString(),
                      Icons.people,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'الصلاحيات',
                      selectedRole.permissions.length.toString(),
                      Icons.security,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Permissions Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الصلاحيات الممنوحة',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      _showPermissionsEditingDialog(context, selectedRole);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('تعديل'),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Permissions List
              if (selectedRole.permissions.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('لا توجد صلاحيات'),
                )
              else
                Column(
                  children: selectedRole.permissions.map((perm) {
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.verified_user),
                        title: Text(perm.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(perm.description ?? ''),
                            Text(
                              'الفئة: ${perm.category}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: Text(
                          '${perm.resource} / ${perm.action}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.edit),
                    label: const Text('تعديل الدور'),
                  ),
                  const SizedBox(width: 12),
                  if (selectedRole.type == 'dynamic')
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.delete),
                      label: const Text('حذف'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build statistic card
  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  /// Show dialog to edit permissions for a role
  void _showPermissionsEditingDialog(
    BuildContext context,
    dynamic selectedRole,
  ) {
    // Get all available permissions and current role permissions
    final currentPermissionIds = selectedRole.permissions
        .map((p) => p.id)
        .toSet();
    final selectedPermissions = <dynamic>{};
    selectedPermissions.addAll(currentPermissionIds);
    var searchQuery = '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('تعديل الصلاحيات'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Search box
                TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث عن صلاحية...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Permissions list with checkboxes
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: selectedRole.permissions
                          .where((perm) {
                            if (searchQuery.isEmpty) return true;
                            return perm.name.toLowerCase().contains(
                                  searchQuery,
                                ) ||
                                (perm.description ?? '').toLowerCase().contains(
                                  searchQuery,
                                ) ||
                                perm.category.toLowerCase().contains(
                                  searchQuery,
                                ) ||
                                perm.resource.toLowerCase().contains(
                                  searchQuery,
                                ) ||
                                perm.action.toLowerCase().contains(searchQuery);
                          })
                          .map<Widget>((perm) {
                            final isSelected = selectedPermissions.contains(
                              perm.id,
                            );
                            return CheckboxListTile(
                              value: isSelected,
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    selectedPermissions.add(perm.id);
                                  } else {
                                    selectedPermissions.remove(perm.id);
                                  }
                                });
                              },
                              title: Text(perm.name),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    perm.description ?? '',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    'الفئة: ${perm.category} • ${perm.resource}/${perm.action}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            );
                          })
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Summary
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'تم تحديد ${selectedPermissions.length} صلاحية من ${selectedRole.permissions.length}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Save permissions logic - update role's permissions via API
                final permissionIds = selectedPermissions.toList().cast<int>();

                try {
                  // Show loading indicator
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                    );
                  }

                  // Call API to update permissions
                  final dio = ref.read(dioProvider);
                  final user = ref.read(currentUserProvider);

                  if (user?.token == null) {
                    if (context.mounted) {
                      Navigator.pop(context); // Close loading
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('خطأ: لم يتم العثور على توكن المستخدم'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }

                  await dio.put(
                    '/api/v1/rbac/roles/${selectedRole.id}/permissions',
                    data: {'permission_ids': permissionIds},
                    options: Options(
                      headers: {'Authorization': 'Bearer ${user!.token}'},
                    ),
                  );

                  if (context.mounted) {
                    Navigator.pop(context); // Close loading dialog
                  }
                  if (context.mounted) {
                    Navigator.pop(context); // Close permissions dialog
                  }

                  // Refresh roles data
                  // ignore: unused_result
                  ref.refresh(allRolesProvider);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تحديث الصلاحيات بنجاح'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // Close loading
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('خطأ: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('حفظ التغييرات'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show dialog to create new role
  void _showCreateRoleDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('إنشاء دور جديد'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Role name input
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم الدور',
                    hintText: 'مثال: مدير المبيعات',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                // Description input
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'الوصف (اختياري)',
                    hintText: 'وصف الدور ومسؤولياته',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى إدخال اسم الدور'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                try {
                  // Show loading indicator
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          const Center(child: CircularProgressIndicator()),
                    );
                  }

                  // Call API to create role
                  final dio = ref.read(dioProvider);
                  final user = ref.read(currentUserProvider);

                  if (user?.token == null) {
                    if (context.mounted) {
                      Navigator.pop(context); // Close loading
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('خطأ: لم يتم العثور على توكن المستخدم'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                    return;
                  }

                  await dio.post(
                    '/api/v1/rbac/roles',
                    data: {
                      'name': nameController.text,
                      'description': descriptionController.text.isEmpty
                          ? null
                          : descriptionController.text,
                      'type': 'dynamic', // New roles are always dynamic
                    },
                    options: Options(
                      headers: {'Authorization': 'Bearer ${user!.token}'},
                    ),
                  );

                  if (context.mounted) {
                    Navigator.pop(context); // Close loading dialog
                  }
                  if (context.mounted) {
                    Navigator.pop(context); // Close create dialog
                  }
                  if (context.mounted) {
                    Navigator.pop(context); // Close permissions dialog if open
                  }

                  // Refresh roles data
                  // ignore: unused_result
                  ref.refresh(allRolesProvider);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم إنشاء الدور "${nameController.text}" بنجاح',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // Close loading
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('خطأ: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );
  }
}
