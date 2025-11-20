import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/widgets/send_notification_form.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/widgets/notifications_list.dart';

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // بيانات مؤقتة - يجب جلبها من API
  final List<String> _availableRoles = [
    'مدير النظام',
    'المشرف',
    'المهندس',
    'موظف المبيعات',
    'العميل',
  ];

  final List<Map<String, dynamic>> _availableUsers = [
    {
      'id': '1',
      'name': 'أحمد علي',
      'role': 'مدير النظام',
      'email': 'ahmed@example.com',
    },
    {
      'id': '2',
      'name': 'سارة محمد',
      'role': 'المشرف',
      'email': 'sarah@example.com',
    },
    {
      'id': '3',
      'name': 'محمود السلام',
      'role': 'المهندس',
      'email': 'mahmoud@example.com',
    },
    {
      'id': '4',
      'name': 'فاطمة حسن',
      'role': 'موظف المبيعات',
      'email': 'fatima@example.com',
    },
    {
      'id': '5',
      'name': 'علي مصطفى',
      'role': 'العميل',
      'email': 'ali@example.com',
    },
    {
      'id': '6',
      'name': 'ليلى خالد',
      'role': 'المهندس',
      'email': 'layla@example.com',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإشعارات والتنبيهات',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'إرسال إشعار',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 18),
                  SizedBox(width: 8),
                  Text('السجل', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // تبويب الإرسال
          SendNotificationForm(
            availableRoles: _availableRoles,
            availableUsers: _availableUsers,
            onNotificationSent: () {
              // تبديل للتبويب الثاني لعرض السجل
              Future.delayed(const Duration(milliseconds: 500), () {
                _tabController.animateTo(1);
              });
            },
          ),

          // تبويب السجل
          NotificationsList(
            pageSize: 10,
            onNotificationTap: () {
              // يمكن إضافة تفاصيل الإشعار هنا لاحقاً
            },
          ),
        ],
      ),
    );
  }
}
