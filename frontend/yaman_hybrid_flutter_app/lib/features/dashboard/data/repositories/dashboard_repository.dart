/// Dashboard Repository - مستودع لوحة التحكم
/// Handles all API calls related to dashboard and analytics
library;

import '../../../../core/services/dio_client.dart';

class DashboardRepository {
  final DioClient dioClient;

  DashboardRepository({required this.dioClient});

  /// الحصول على لوحة التحكم الإدارية
  /// Get Admin Dashboard
  Future<Map<String, dynamic>> getAdminDashboard() async {
    try {
      final response = await dioClient.get('/dashboard/admin');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على لوحة التحكم الخاصة بالفني
  /// Get Technician Dashboard
  Future<Map<String, dynamic>> getTechnicianDashboard() async {
    try {
      final response = await dioClient.get('/dashboard/technician');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على لوحة التحكم الخاصة بالعميل
  /// Get Customer Dashboard
  Future<Map<String, dynamic>> getCustomerDashboard() async {
    try {
      final response = await dioClient.get('/dashboard/customer');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على الإحصائيات السريعة
  /// Get Quick Statistics
  Future<List<dynamic>> getQuickStats() async {
    try {
      final response = await dioClient.get('/dashboard/stats');
      return response.data['data'] ?? [];
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على بيانات أداء الفنيين
  /// Get Technician Performance
  Future<List<dynamic>> getTechnicianPerformance({
    int limit = 5,
    int offset = 0,
  }) async {
    try {
      final response = await dioClient.get(
        '/dashboard/technician-performance',
        queryParameters: {'limit': limit, 'offset': offset},
      );
      return response.data ?? [];
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على الأنشطة الحديثة
  /// Get Recent Activities
  Future<List<dynamic>> getRecentActivities({int limit = 10}) async {
    try {
      final response = await dioClient.get(
        '/dashboard/activities',
        queryParameters: {'limit': limit},
      );
      return response.data ?? [];
    } catch (e) {
      rethrow;
    }
  }

  /// الحصول على بيانات الرسوم البيانية
  /// Get Chart Data
  Future<Map<String, dynamic>> getChartData({
    required String chartType, // 'daily_orders', 'faults', 'revenue', 'heatmap'
    int days = 7,
  }) async {
    try {
      final response = await dioClient.get(
        '/dashboard/chart/$chartType',
        queryParameters: {'days': days},
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
