/// صفحة لوحة التحكم الرئيسية - Main Dashboard Page
/// Routes to the appropriate dashboard based on user role
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../shared/widgets/loading_widget.dart';
import 'admin_dashboard_page.dart';
import 'technician_dashboard_page.dart';
import 'customer_dashboard_page.dart';
import 'sales_dashboard_page.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    // Route to appropriate dashboard based on user role and auth state
    if (authState.user == null) {
      return const LoadingWidget(message: 'جاري التحميل...');
    }

    final userRole = authState.user?.role.value.toLowerCase() ?? '';
    switch (userRole) {
      case 'admin':
        return const AdminDashboardPage();
      case 'engineer':
      case 'supervisor':
        return const TechnicianDashboardPage();
      case 'customer':
        return const CustomerDashboardPage();
      case 'sales':
        return const SalesDashboardPage();
      default:
        return Scaffold(body: Center(child: Text('Unknown role: $userRole')));
    }
  }
}
