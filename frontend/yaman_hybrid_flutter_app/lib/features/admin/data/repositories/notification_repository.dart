// Notification Repository - API communication layer
import 'package:dio/dio.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final Dio _dio;
  static const String _baseUrl = 'http://localhost:8007/api/v1/notifications';

  NotificationRepository({required Dio dio}) : _dio = dio;

  /// Send a notification
  Future<Map<String, dynamic>> sendNotification(
    SendNotificationRequest request,
  ) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/send',
        data: request.toJson(),
      );

      if (response.statusCode == 201) {
        return {
          'success': true,
          'data': response.data,
          'message': 'تم إرسال الإشعار بنجاح',
        };
      } else {
        return {
          'success': false,
          'message': response.data['detail'] ?? 'فشل إرسال الإشعار',
        };
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// Get list of notifications
  Future<Map<String, dynamic>> getNotifications({
    int page = 1,
    int pageSize = 10,
  }) async {
    try {
      final response = await _dio.get(
        _baseUrl,
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final notifications = (data['items'] as List)
            .map((item) => Notification.fromJson(item))
            .toList();

        return {
          'success': true,
          'notifications': notifications,
          'total': data['total'],
          'page': data['page'],
          'page_size': data['page_size'],
        };
      } else {
        return {'success': false, 'message': 'فشل جلب الإشعارات'};
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// Get notification details
  Future<Map<String, dynamic>> getNotificationDetails(int id) async {
    try {
      final response = await _dio.get('$_baseUrl/$id');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'notification': Notification.fromJson(response.data),
        };
      } else {
        return {'success': false, 'message': 'فشل جلب بيانات الإشعار'};
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// Get notification recipients
  Future<Map<String, dynamic>> getNotificationRecipients(
    int notificationId, {
    int page = 1,
    int pageSize = 50,
  }) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$notificationId/recipients',
        queryParameters: {'page': page, 'page_size': pageSize},
      );

      if (response.statusCode == 200) {
        final recipients = (response.data as List)
            .map((item) => NotificationRecipient.fromJson(item))
            .toList();

        return {'success': true, 'recipients': recipients};
      } else {
        return {'success': false, 'message': 'فشل جلب بيانات المستقبلين'};
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  /// Handle Dio errors
  Map<String, dynamic> _handleDioError(DioException error) {
    String message = 'حدث خطأ (An error occurred)';

    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final responseData = error.response!.data;

      switch (statusCode) {
        case 400:
          message = responseData is Map
              ? responseData['detail'] ?? 'بيانات غير صحيحة'
              : 'بيانات غير صحيحة';
          break;
        case 401:
          message = 'غير مخول (Unauthorized)';
          break;
        case 403:
          message = 'ممنوع - يتطلب صلاحيات الإدارة (Forbidden - Admin only)';
          break;
        case 404:
          message = 'غير موجود (Not found)';
          break;
        case 500:
          message = responseData is Map
              ? responseData['detail'] ?? 'خطأ في الخادم'
              : 'خطأ في الخادم';
          break;
        default:
          message = 'خطأ: $statusCode';
      }
    } else if (error.type == DioExceptionType.connectionTimeout) {
      message = 'انتهاء مهلة الاتصال (Connection timeout)';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      message = 'انتهاء مهلة الاستقبال (Receive timeout)';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'فشل الاتصال بالخادم (Connection error)';
    }

    return {'success': false, 'message': message, 'error': error.toString()};
  }
}
