import 'package:flutter/material.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';

class AudienceSelector extends StatefulWidget {
  final AudienceType selectedAudience;
  final ValueChanged<AudienceType> onAudienceChanged;
  final Set<String> selectedRoles;
  final ValueChanged<Set<String>> onRolesChanged;
  final Set<String> selectedUserIds;
  final ValueChanged<Set<String>> onUserIdsChanged;
  final List<Map<String, dynamic>> availableUsers;
  final List<String> availableRoles;

  const AudienceSelector({
    super.key,
    required this.selectedAudience,
    required this.onAudienceChanged,
    required this.selectedRoles,
    required this.onRolesChanged,
    required this.selectedUserIds,
    required this.onUserIdsChanged,
    required this.availableUsers,
    required this.availableRoles,
  });

  @override
  State<AudienceSelector> createState() => _AudienceSelectorState();
}

class _AudienceSelectorState extends State<AudienceSelector> {
  late AudienceType _selectedAudience;
  late Set<String> _selectedRoles;
  late Set<String> _selectedUserIds;
  String _userSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedAudience = widget.selectedAudience;
    _selectedRoles = Set.from(widget.selectedRoles);
    _selectedUserIds = Set.from(widget.selectedUserIds);
  }

  void _updateAudience(AudienceType type) {
    setState(() {
      _selectedAudience = type;
      widget.onAudienceChanged(type);
    });
  }

  void _toggleRole(String role) {
    setState(() {
      if (_selectedRoles.contains(role)) {
        _selectedRoles.remove(role);
      } else {
        _selectedRoles.add(role);
      }
      widget.onRolesChanged(_selectedRoles);
    });
  }

  void _toggleUser(String userId) {
    setState(() {
      if (_selectedUserIds.contains(userId)) {
        _selectedUserIds.remove(userId);
      } else {
        _selectedUserIds.add(userId);
      }
      widget.onUserIdsChanged(_selectedUserIds);
    });
  }

  List<Map<String, dynamic>> _getFilteredUsers() {
    if (_userSearchQuery.isEmpty) {
      return widget.availableUsers;
    }
    return widget.availableUsers
        .where(
          (user) =>
              (user['name'] as String?)?.toLowerCase().contains(
                _userSearchQuery.toLowerCase(),
              ) ??
              false,
        )
        .toList();
  }

  String _getAudienceDescription() {
    switch (_selectedAudience) {
      case AudienceType.all:
        return 'جميع المستخدمين النشطين';
      case AudienceType.roleBased:
        return 'المستخدمون حسب الأدوار المحددة';
      case AudienceType.specificUsers:
        return 'مستخدمون محددون فقط';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // العنوان
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            children: [
              const Icon(Icons.people, color: Colors.purple),
              const SizedBox(width: 8),
              Text(
                'اختر الجمهور المستهدف',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        // الخيارات الرئيسية
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: RadioGroup<AudienceType>(
            onChanged: (value) {
              if (value != null) _updateAudience(value);
            },
            child: Column(
              children: [
                // جميع المستخدمين
                InkWell(
                  onTap: () => _updateAudience(AudienceType.all),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        const Radio<AudienceType>(value: AudienceType.all),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('جميع المستخدمين'),
                              Text(
                                'إرسال للمستخدمين النشطين (${widget.availableUsers.length})',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Divider(height: 0),

                // حسب الدور
                InkWell(
                  onTap: () => _updateAudience(AudienceType.roleBased),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        const Radio<AudienceType>(
                          value: AudienceType.roleBased,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('حسب الدور'),
                              Text(
                                _selectedRoles.isEmpty
                                    ? 'اختر دور واحد على الأقل'
                                    : '${_selectedRoles.length} أدوار مختارة',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // قائمة الأدوار (إن كانت مختارة)
                if (_selectedAudience == AudienceType.roleBased) ...[
                  const Divider(height: 0),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'اختر الأدوار المطلوبة:',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: widget.availableRoles.map((role) {
                            final isSelected = _selectedRoles.contains(role);
                            return FilterChip(
                              label: Text(
                                role,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : null,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (_) => _toggleRole(role),
                              backgroundColor: Colors.grey.shade200,
                              selectedColor: Colors.purple,
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],

                const Divider(height: 0),

                // مستخدمون محددون
                InkWell(
                  onTap: () => _updateAudience(AudienceType.specificUsers),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      children: [
                        const Radio<AudienceType>(
                          value: AudienceType.specificUsers,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('مستخدمون محددون'),
                              Text(
                                _selectedUserIds.isEmpty
                                    ? 'اختر مستخدم واحد على الأقل'
                                    : '${_selectedUserIds.length} مستخدم مختار',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // قائمة المستخدمين (إن كانت مختارة)
                if (_selectedAudience == AudienceType.specificUsers) ...[
                  const Divider(height: 0),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // حقل البحث
                        TextField(
                          decoration: InputDecoration(
                            hintText: 'ابحث عن مستخدم...',
                            hintStyle: TextStyle(color: Colors.grey.shade400),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: Colors.grey,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() => _userSearchQuery = value);
                          },
                        ),
                        const SizedBox(height: 12),
                        // قائمة المستخدمين
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 300),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: _getFilteredUsers().length,
                            itemBuilder: (context, index) {
                              final user = _getFilteredUsers()[index];
                              final userId = user['id'] as String;
                              final userName =
                                  user['name'] as String? ?? 'مستخدم';
                              final userRole = user['role'] as String? ?? '';
                              final isSelected = _selectedUserIds.contains(
                                userId,
                              );

                              return CheckboxListTile(
                                title: Text(userName),
                                subtitle: Text(
                                  userRole,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                value: isSelected,
                                onChanged: (_) => _toggleUser(userId),
                                visualDensity: VisualDensity.compact,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // ملخص الاختيار
        Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.purple,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getAudienceDescription(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
