import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/user_model.dart';
import 'user_status_badge.dart';

typedef UserActionCallback = Future<void> Function(UserModel user);

/// Users DataTable Widget for Desktop/Tablet
class UsersDataTable extends ConsumerStatefulWidget {
  final List<UserModel> users;
  final int currentPage;
  final int pageSize;
  final int totalPages;
  final bool isLoading;
  final Function(int page) onPageChanged;
  final Function(int pageSize) onPageSizeChanged;
  final UserActionCallback onEdit;
  final UserActionCallback onDisable;
  final UserActionCallback onDelete;
  final Function(UserModel)? onSelectUser;

  const UsersDataTable({
    super.key,
    required this.users,
    required this.currentPage,
    required this.pageSize,
    required this.totalPages,
    required this.isLoading,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    required this.onEdit,
    required this.onDisable,
    required this.onDelete,
    this.onSelectUser,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _UsersDataTableState();
}

class _UsersDataTableState extends ConsumerState<UsersDataTable> {
  late Set<int> _selectedRows;

  @override
  void initState() {
    super.initState();
    _selectedRows = {};
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width,
        ),
        child: Column(
          children: [
            DataTable(
              columns: const [
                DataColumn(label: Text('ID')),
                DataColumn(label: Text('الاسم')),
                DataColumn(label: Text('البريد الإلكتروني')),
                DataColumn(label: Text('الهاتف')),
                DataColumn(label: Text('الدور')),
                DataColumn(label: Text('الحالة')),
                DataColumn(label: Text('الإجراءات')),
              ],
              rows: widget.users.map((user) {
                return DataRow(
                  selected: _selectedRows.contains(user.id),
                  onSelectChanged: (selected) {
                    setState(() {
                      if (selected ?? false) {
                        _selectedRows.add(user.id);
                      } else {
                        _selectedRows.remove(user.id);
                      }
                    });
                    widget.onSelectUser?.call(user);
                  },
                  cells: [
                    DataCell(Text('#${user.id}')),
                    DataCell(
                      Text(
                        user.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DataCell(
                      Text(
                        user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    DataCell(Text(user.phone ?? '-')),
                    DataCell(RoleBadge(role: user.role)),
                    DataCell(
                      UserStatusBadge(
                        status: user.status,
                        isActive: user.isActive,
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'تعديل',
                            icon: const Icon(Icons.edit, size: 18),
                            onPressed: () => widget.onEdit(user),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'المزيد',
                            onSelected: (value) async {
                              if (value == 'disable') {
                                await widget.onDisable(user);
                              } else if (value == 'delete') {
                                await widget.onDelete(user);
                              }
                            },
                            itemBuilder: (BuildContext context) {
                              return <PopupMenuEntry<String>>[
                                if (user.isActive)
                                  const PopupMenuItem<String>(
                                    value: 'disable',
                                    child: Text('تعطيل المستخدم'),
                                  )
                                else
                                  const PopupMenuItem<String>(
                                    value: 'disable',
                                    child: Text('تفعيل المستخدم'),
                                  ),
                                const PopupMenuDivider(),
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text(
                                    'حذف نهائي',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ];
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text('عدد الصفوف:'),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: widget.pageSize,
                        items: [10, 25, 50, 100]
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.toString()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            widget.onPageSizeChanged(value);
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: widget.currentPage > 0
                            ? () => widget.onPageChanged(widget.currentPage - 1)
                            : null,
                      ),
                      Text(
                        'الصفحة ${widget.currentPage + 1} من ${widget.totalPages}',
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: widget.currentPage < widget.totalPages - 1
                            ? () => widget.onPageChanged(widget.currentPage + 1)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
