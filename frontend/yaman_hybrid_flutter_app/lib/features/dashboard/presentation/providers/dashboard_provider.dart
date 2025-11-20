/// Dashboard Provider - مزود حالة لوحة التحكم
/// Manages dashboard state using Riverpod
library;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../../../core/services/dio_client.dart';

// Dio Client Provider
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(dio: Dio());
});

// Repository provider
final dashboardRepositoryProvider = Provider((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DashboardRepository(dioClient: dioClient);
});

// Admin Dashboard provider
final adminDashboardProvider = FutureProvider((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getAdminDashboard();
});

// Technician Dashboard provider
final technicianDashboardProvider = FutureProvider((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getTechnicianDashboard();
});

// Customer Dashboard provider
final customerDashboardProvider = FutureProvider((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getCustomerDashboard();
});

// Quick statistics provider
final quickStatsProvider = FutureProvider((ref) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getQuickStats();
});

// Technician performance provider
final technicianPerformanceProvider = FutureProvider.family((
  ref,
  int limit,
) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getTechnicianPerformance(limit: limit);
});

// Recent activities provider
final recentActivitiesProvider = FutureProvider.family((ref, int limit) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  return repository.getRecentActivities(limit: limit);
});

// Chart data provider
final chartDataProvider = FutureProvider.family((
  ref,
  Map<String, dynamic> params,
) async {
  final repository = ref.watch(dashboardRepositoryProvider);
  final chartType = params['chartType'] as String;
  final days = params['days'] as int? ?? 7;
  return repository.getChartData(chartType: chartType, days: days);
});

// Dashboard refresh provider
class DashboardRefreshNotifier extends StateNotifier<int> {
  DashboardRefreshNotifier() : super(0);

  void refresh() {
    state++;
  }
}

final dashboardRefreshProvider = StateNotifierProvider(
  (ref) => DashboardRefreshNotifier(),
);
