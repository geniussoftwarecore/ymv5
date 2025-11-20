/// لوحة التحكم الإدارية - Admin Dashboard Page
/// Comprehensive dashboard for administrators
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/l10n.dart';
import '../../../../shared/widgets/custom_app_bar.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/error_widget.dart' as error_widget;
import '../providers/dashboard_provider.dart';
import '../widgets/statistic_card.dart';
import '../widgets/recent_activity_tile.dart';

/// Helper function to invalidate FutureProviders
Future<void> _invalidateProviders(WidgetRef ref) async {
  ref.invalidate(adminDashboardProvider);
  ref.invalidate(recentActivitiesProvider);
}

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminDashboard = ref.watch(adminDashboardProvider);
    final recentActivities = ref.watch(recentActivitiesProvider(10));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: S.of(context).dashboard,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(adminDashboardProvider);
              ref.invalidate(recentActivitiesProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('لا توجد إشعارات جديدة')),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _invalidateProviders(ref),
        child: adminDashboard.when(
          loading: () => const LoadingWidget(),
          error: (error, stack) => error_widget.ErrorWidget(
            message: 'حدث خطأ في تحميل البيانات\n$error',
            onRetry: () {
              ref.invalidate(adminDashboardProvider);
            },
          ),
          data: (data) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header - الرأس
                  _buildWelcomeHeader(context),

                  // Statistics Cards - بطاقات الإحصائيات
                  _buildStatisticsSection(context, data),

                  // Performance Section - قسم الأداء
                  _buildPerformanceSection(context, data),

                  // Recent Activities - الأنشطة الحديثة
                  _buildActivitiesSection(context, recentActivities),

                  // Quick Actions - إجراءات سريعة
                  _buildQuickActionsSection(context),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مرحباً بعودتك 👋',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'إليك ملخص أداء نظام الورشة اليوم',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final statistics = (data['statistics'] as List?) ?? [];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الإحصائيات الرئيسية',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: statistics.length,
            itemBuilder: (context, index) {
              final stat = statistics[index];
              final color = _getStatisticColor(stat['color']);

              return StatisticCard(
                title: stat['title'] ?? 'إحصائية',
                value: stat['value'] ?? 0,
                icon: stat['icon'] ?? '📊',
                color: color,
                trend: stat['trend'],
                trendValue: (stat['trend_value'] as num?)?.toDouble(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceSection(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final performance = (data['technician_performance'] as List?) ?? [];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'أداء الفنيين',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[850]
                  : Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[700]!
                    : Colors.grey[300]!,
              ),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: performance.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 12, color: Colors.grey[300]),
              itemBuilder: (context, index) {
                final perf = performance[index];
                return _buildPerformanceRow(
                  context,
                  '${index + 1}',
                  perf['name'] ?? 'فني',
                  (perf['value'] as num?)?.toDouble() ?? 0.0,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceRow(
    BuildContext context,
    String rank,
    String name,
    double value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                rank,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: value / 100,
                    minHeight: 6,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      value >= 80
                          ? Colors.green
                          : value >= 60
                          ? Colors.orange
                          : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${value.toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesSection(
    BuildContext context,
    AsyncValue<List<dynamic>> recentActivities,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الأنشطة الحديثة',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              GestureDetector(
                onTap: () {
                  context.push('/activities');
                },
                child: Text(
                  'عرض الكل',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          recentActivities.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, __) =>
                Center(child: Text('خطأ في تحميل الأنشطة: $error')),
            data: (activities) => activities.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'لا توجد أنشطة حديثة',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activities.length,
                    itemBuilder: (context, index) {
                      final activity = activities[index];
                      return RecentActivityTile(
                        title: activity['title'] ?? 'نشاط',
                        description: activity['description'] ?? 'لا توجد وصف',
                        userName: activity['user_name'] ?? 'مستخدم',
                        timestamp: DateTime.parse(
                          activity['timestamp'] ?? DateTime.now().toString(),
                        ),
                        activityType: activity['activity_type'] ?? 'info',
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    final actions = [
      {
        'icon': Icons.note_add,
        'label': 'أمر عمل جديد',
        'route': '/work-orders/create',
        'color': Colors.blue,
      },
      {
        'icon': Icons.people,
        'label': 'إدارة المستخدمين',
        'route': '/users',
        'color': Colors.purple,
      },
      {
        'icon': Icons.assessment,
        'label': 'التقارير',
        'route': '/reports',
        'color': Colors.orange,
      },
      {
        'icon': Icons.settings,
        'label': 'الإعدادات',
        'route': '/settings',
        'color': Colors.grey,
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'إجراءات سريعة',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              return GestureDetector(
                onTap: () => context.push(action['route'] as String),
                child: Column(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: (action['color'] as Color).withValues(
                          alpha: 0.1,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        action['icon'] as IconData,
                        color: action['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      action['label'] as String,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Color _getStatisticColor(String colorName) {
    switch (colorName) {
      case 'success':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'danger':
        return Colors.red;
      case 'info':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
