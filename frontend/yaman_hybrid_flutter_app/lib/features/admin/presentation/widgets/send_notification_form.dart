import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/providers/notification_providers.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/widgets/audience_selector.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/widgets/channel_selector.dart';

class SendNotificationForm extends ConsumerStatefulWidget {
  final VoidCallback? onNotificationSent;
  final List<String> availableRoles;
  final List<Map<String, dynamic>> availableUsers;

  const SendNotificationForm({
    super.key,
    this.onNotificationSent,
    required this.availableRoles,
    required this.availableUsers,
  });

  @override
  ConsumerState<SendNotificationForm> createState() =>
      _SendNotificationFormState();
}

class _SendNotificationFormState extends ConsumerState<SendNotificationForm> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;

  Set<NotificationChannel> _selectedChannels = {};
  AudienceType _selectedAudience = AudienceType.all;
  Set<String> _selectedRoles = {};
  Set<String> _selectedUserIds = {};

  final Map<String, String?> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    _fieldErrors.clear();

    // التحقق من العنوان
    if (_titleController.text.trim().isEmpty) {
      _fieldErrors['title'] = 'يرجى إدخال عنوان الإشعار';
    } else if (_titleController.text.length > 255) {
      _fieldErrors['title'] = 'يجب ألا يتجاوز العنوان 255 حرفاً';
    }

    // التحقق من المحتوى
    if (_contentController.text.trim().isEmpty) {
      _fieldErrors['content'] = 'يرجى إدخال محتوى الإشعار';
    } else if (_contentController.text.length > 5000) {
      _fieldErrors['content'] = 'يجب ألا يتجاوز المحتوى 5000 حرف';
    }

    // التحقق من القنوات
    if (_selectedChannels.isEmpty) {
      _fieldErrors['channels'] = 'اختر قناة إرسال واحدة على الأقل';
    }

    // التحقق من الجمهور
    if (_selectedAudience == AudienceType.roleBased && _selectedRoles.isEmpty) {
      _fieldErrors['audience'] = 'اختر دور واحد على الأقل';
    } else if (_selectedAudience == AudienceType.specificUsers &&
        _selectedUserIds.isEmpty) {
      _fieldErrors['audience'] = 'اختر مستخدم واحد على الأقل';
    }

    return _fieldErrors.isEmpty;
  }

  void _resetForm() {
    _titleController.clear();
    _contentController.clear();
    setState(() {
      _selectedChannels.clear();
      _selectedAudience = AudienceType.all;
      _selectedRoles.clear();
      _selectedUserIds.clear();
      _fieldErrors.clear();
    });
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) {
      setState(() {});
      return;
    }

    final request = SendNotificationRequest(
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      channels: _selectedChannels.toList(),
      audienceType: _selectedAudience,
      targetRoles: _selectedAudience == AudienceType.roleBased
          ? _selectedRoles.toList()
          : [],
      targetUserIds: _selectedAudience == AudienceType.specificUsers
          ? _selectedUserIds.toList()
          : [],
    );

    // استدعاء provider للإرسال
    try {
      await ref
          .read(notificationFormNotifierProvider.notifier)
          .sendNotification(request);

      // إذا نجح، امسح النموذج
      _resetForm();

      // استدعاء callback إن وجد
      widget.onNotificationSent?.call();

      // عرض رسالة نجاح
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('تم إرسال الإشعار بنجاح'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // سيتم التعامل مع الخطأ من خلال state الذي يتابعه الـ UI
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(notificationFormNotifierProvider);
    final isLoading = formState.isLoading;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // عنوان النموذج
          Row(
            children: [
              const Icon(Icons.notifications, color: Colors.blue, size: 24),
              const SizedBox(width: 12),
              Text(
                'إرسال إشعار جديد',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // حقل العنوان
          TextFormField(
            controller: _titleController,
            enabled: !isLoading,
            maxLength: 255,
            decoration: InputDecoration(
              labelText: 'عنوان الإشعار *',
              hintText: 'أدخل عنوان الإشعار...',
              prefixIcon: const Icon(Icons.title, color: Colors.blue),
              errorText: _fieldErrors['title'],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 1,
            textDirection: TextDirection.rtl,
            onChanged: (_) {
              if (_fieldErrors.containsKey('title')) {
                setState(() => _fieldErrors.remove('title'));
              }
            },
          ),

          const SizedBox(height: 20),

          // حقل المحتوى
          TextFormField(
            controller: _contentController,
            enabled: !isLoading,
            maxLength: 5000,
            maxLines: 5,
            minLines: 3,
            decoration: InputDecoration(
              labelText: 'محتوى الإشعار *',
              hintText: 'أدخل محتوى الإشعار...',
              prefixIcon: const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Icon(Icons.description, color: Colors.blue),
              ),
              errorText: _fieldErrors['content'],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              alignLabelWithHint: true,
            ),
            textDirection: TextDirection.rtl,
            onChanged: (_) {
              if (_fieldErrors.containsKey('content')) {
                setState(() => _fieldErrors.remove('content'));
              }
            },
          ),

          const SizedBox(height: 24),

          // محدد القنوات
          ChannelSelector(
            selectedChannels: _selectedChannels,
            onChannelsChanged: (channels) {
              setState(() {
                _selectedChannels = channels;
                if (channels.isNotEmpty) {
                  _fieldErrors.remove('channels');
                }
              });
            },
            errorMessage: _fieldErrors['channels'],
          ),

          const SizedBox(height: 24),

          // محدد الجمهور
          AudienceSelector(
            selectedAudience: _selectedAudience,
            onAudienceChanged: (audience) {
              setState(() {
                _selectedAudience = audience;
                if (_fieldErrors.containsKey('audience')) {
                  _fieldErrors.remove('audience');
                }
              });
            },
            selectedRoles: _selectedRoles,
            onRolesChanged: (roles) {
              setState(() {
                _selectedRoles = roles;
                if (_fieldErrors.containsKey('audience')) {
                  _fieldErrors.remove('audience');
                }
              });
            },
            selectedUserIds: _selectedUserIds,
            onUserIdsChanged: (userIds) {
              setState(() {
                _selectedUserIds = userIds;
                if (_fieldErrors.containsKey('audience')) {
                  _fieldErrors.remove('audience');
                }
              });
            },
            availableUsers: widget.availableUsers,
            availableRoles: widget.availableRoles,
          ),

          const SizedBox(height: 24),

          // رسالة الخطأ العامة
          if (formState.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      formState.error ?? 'حدث خطأ',
                      style: const TextStyle(color: Colors.red, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),

          // الأزرار
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : _submitForm,
                  icon: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(isLoading ? 'جاري الإرسال...' : 'إرسال الإشعار'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: isLoading ? null : _resetForm,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة تعيين'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),

          // معلومات إضافية
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملاحظات مهمة:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• سيتم إرسال الإشعار للمستخدمين المحددين فقط\n'
                    '• تأكد من كتابة محتوى واضح ومختصر\n'
                    '• يمكنك اختيار قنوات إرسال متعددة في نفس الوقت',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue.shade600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
