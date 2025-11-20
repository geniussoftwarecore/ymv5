import 'package:dio/dio.dart';
import '../../../../shared/models/user_model.dart';
import '../models/user_model.dart' as user_requests;

/// User Repository Interface
abstract class IUserRepository {
  /// Fetch all users with pagination and filters
  Future<List<UserModel>> getUsers({
    required int skip,
    required int limit,
    UserRole? role,
    UserStatus? status,
    String? search,
  });

  /// Get single user by ID
  Future<UserModel> getUserById(int userId);

  /// Create new user
  Future<UserModel> createUser(user_requests.CreateUserRequest request);

  /// Update user
  Future<UserModel> updateUser(
    int userId,
    user_requests.UpdateUserRequest request,
  );

  /// Disable user (soft delete)
  Future<void> disableUser(int userId);

  /// Delete user permanently (hard delete)
  Future<void> deleteUserPermanently(int userId);

  /// Get user statistics
  Future<Map<String, dynamic>> getUserStats();
}

/// User Repository Implementation
class UserRepository implements IUserRepository {
  final Dio _dio;
  static const String _baseUrl = '/api/v1/users';

  UserRepository({required Dio dio}) : _dio = dio;

  @override
  Future<List<UserModel>> getUsers({
    required int skip,
    required int limit,
    UserRole? role,
    UserStatus? status,
    String? search,
  }) async {
    try {
      final params = {
        'skip': skip,
        'limit': limit,
        if (role != null) 'role': role.value,
        if (status != null) 'status': status.value,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await _dio.get(_baseUrl, queryParameters: params);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data
            .map((json) => UserModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch users: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<UserModel> getUserById(int userId) async {
    try {
      final response = await _dio.get('$_baseUrl/$userId');

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch user: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<UserModel> createUser(user_requests.CreateUserRequest request) async {
    try {
      final response = await _dio.post(_baseUrl, data: request.toJson());

      if (response.statusCode == 201) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to create user: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<UserModel> updateUser(
    int userId,
    user_requests.UpdateUserRequest request,
  ) async {
    try {
      final response = await _dio.put(
        '$_baseUrl/$userId',
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<void> disableUser(int userId) async {
    try {
      final request = user_requests.UpdateUserRequest(isActive: false);
      final response = await _dio.put(
        '$_baseUrl/$userId',
        data: request.toJson(),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to disable user: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<void> deleteUserPermanently(int userId) async {
    try {
      final response = await _dio.delete('$_baseUrl/$userId');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  @override
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final response = await _dio.get('$_baseUrl/stats/overview');

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to fetch stats: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    }
  }

  /// Handle Dio exceptions and convert to user-friendly messages
  String _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهت مهلة انتظار الاتصال';
      case DioExceptionType.sendTimeout:
        return 'انتهت مهلة انتظار الإرسال';
      case DioExceptionType.receiveTimeout:
        return 'انتهت مهلة انتظار الاستقبال';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['detail'] ?? 'خطأ في السيرفر';
        if (statusCode == 400) return message.toString();
        if (statusCode == 401) return 'جلستك انتهت، يرجى تسجيل الدخول مرة أخرى';
        if (statusCode == 403) {
          return 'ليس لديك صلاحيات كافية لتنفيذ هذا الإجراء';
        }
        if (statusCode == 404) return 'المستخدم غير موجود';
        if (statusCode == 500) return 'خطأ في السيرفر';
        return message.toString();
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      case DioExceptionType.connectionError:
        return 'خطأ في الاتصال بالإنترنت';
      case DioExceptionType.unknown:
        return 'حدث خطأ غير متوقع';
      default:
        return e.message ?? 'حدث خطأ غير معروف';
    }
  }
}
