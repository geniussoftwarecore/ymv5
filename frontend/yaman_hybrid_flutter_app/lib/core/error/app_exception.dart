// ============================================================================
// App Exception - Phase 19
// نظام الأخطاء الموحد مع الرسائل الثنائية والنصائح
// ============================================================================

import 'package:dio/dio.dart';

/// أنواع الأخطاء
enum ExceptionType {
  network, // خطأ في الشبكة
  timeout, // انتهاء المهلة الزمنية
  notFound, // لم يتم العثور على المورد
  unauthorized, // غير مصرح
  forbidden, // ممنوع الوصول
  serverError, // خطأ الخادم
  validation, // خطأ في التحقق من البيانات
  noInternet, // لا يوجد إنترنت
  unknown, // خطأ غير معروف
}

extension ExceptionTypeExt on ExceptionType {
  String get titleAr {
    switch (this) {
      case ExceptionType.network:
        return 'خطأ في الاتصال';
      case ExceptionType.timeout:
        return 'انتهت المهلة الزمنية';
      case ExceptionType.notFound:
        return 'لم يتم العثور';
      case ExceptionType.unauthorized:
        return 'غير مصرح';
      case ExceptionType.forbidden:
        return 'ممنوع الوصول';
      case ExceptionType.serverError:
        return 'خطأ في الخادم';
      case ExceptionType.validation:
        return 'خطأ في البيانات';
      case ExceptionType.noInternet:
        return 'لا يوجد إنترنت';
      case ExceptionType.unknown:
        return 'خطأ غير معروف';
    }
  }

  String get titleEn {
    switch (this) {
      case ExceptionType.network:
        return 'Connection Error';
      case ExceptionType.timeout:
        return 'Request Timeout';
      case ExceptionType.notFound:
        return 'Not Found';
      case ExceptionType.unauthorized:
        return 'Unauthorized';
      case ExceptionType.forbidden:
        return 'Forbidden';
      case ExceptionType.serverError:
        return 'Server Error';
      case ExceptionType.validation:
        return 'Validation Error';
      case ExceptionType.noInternet:
        return 'No Internet';
      case ExceptionType.unknown:
        return 'Unknown Error';
    }
  }

  String get iconEmoji {
    switch (this) {
      case ExceptionType.network:
        return '🌐';
      case ExceptionType.timeout:
        return '⏱️';
      case ExceptionType.notFound:
        return '🔍';
      case ExceptionType.unauthorized:
        return '🔐';
      case ExceptionType.forbidden:
        return '🚫';
      case ExceptionType.serverError:
        return '⚠️';
      case ExceptionType.validation:
        return '❌';
      case ExceptionType.noInternet:
        return '📡';
      case ExceptionType.unknown:
        return '❓';
    }
  }
}

/// App Exception - الاستثناء الموحد
class AppException implements Exception {
  final ExceptionType type;
  final String? messageAr;
  final String? messageEn;
  final String? hintAr;
  final String? hintEn;
  final String? userActionAr;
  final String? userActionEn;
  final int? statusCode;
  final dynamic originalError;

  AppException({
    required this.type,
    this.messageAr,
    this.messageEn,
    this.hintAr,
    this.hintEn,
    this.userActionAr,
    this.userActionEn,
    this.statusCode,
    this.originalError,
  });

  /// Factory Constructor من DioException
  factory AppException.fromDioException(DioException error) {
    ExceptionType type;
    String? messageAr;
    String? messageEn;
    String? hintAr;
    String? hintEn;
    String? userActionAr = 'حاول لاحقاً';
    String? userActionEn = 'Try Again Later';

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        type = ExceptionType.timeout;
        messageAr = 'انتهت المهلة الزمنية للاتصال';
        messageEn = 'Connection timeout';
        hintAr = 'الخادم يستغرق وقتاً أطول من المتوقع للاستجابة';
        hintEn = 'The server is taking longer than expected to respond';
        userActionAr = 'تحقق من اتصال الإنترنت وحاول مجدداً';
        userActionEn = 'Check your internet connection and try again';
        break;

      case DioExceptionType.receiveTimeout:
        type = ExceptionType.timeout;
        messageAr = 'انتهت مهلة استقبال البيانات';
        messageEn = 'Receive timeout';
        hintAr = 'استغرق تحميل البيانات وقتاً طويلاً جداً';
        hintEn = 'Data loading took too long';
        userActionAr = 'تحقق من سرعة الإنترنت وحاول مجدداً';
        userActionEn = 'Check your internet speed and try again';
        break;

      case DioExceptionType.sendTimeout:
        type = ExceptionType.timeout;
        messageAr = 'انتهت مهلة إرسال البيانات';
        messageEn = 'Send timeout';
        hintAr = 'استغرق إرسال البيانات وقتاً طويلاً';
        hintEn = 'Sending data took too long';
        break;

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          type = ExceptionType.unauthorized;
          messageAr = 'جلسة انتهت صلاحيتها';
          messageEn = 'Session expired';
          hintAr = 'يجب تسجيل الدخول مرة أخرى';
          hintEn = 'You need to login again';
          userActionAr = 'اضغط لتسجيل الدخول';
          userActionEn = 'Tap to login';
        } else if (statusCode == 403) {
          type = ExceptionType.forbidden;
          messageAr = 'ليس لديك الصلاحية';
          messageEn = 'Access denied';
          hintAr = 'لا يمكنك الوصول إلى هذا المورد';
          hintEn = 'You cannot access this resource';
        } else if (statusCode == 404) {
          type = ExceptionType.notFound;
          messageAr = 'لم يتم العثور على المورد';
          messageEn = 'Resource not found';
          hintAr = 'المورد الذي تبحث عنه غير موجود';
          hintEn = 'The resource you are looking for does not exist';
        } else if (statusCode != null && statusCode >= 500) {
          type = ExceptionType.serverError;
          messageAr = 'خطأ في الخادم';
          messageEn = 'Server error';
          hintAr = 'يحدث شيء خاطئ في الخادم الآن';
          hintEn = 'Something is wrong with the server';
          userActionAr = 'يرجى المحاولة لاحقاً';
          userActionEn = 'Please try again later';
        } else {
          type = ExceptionType.network;
          messageAr = 'خطأ في الاستجابة';
          messageEn = 'Response error';
          hintAr = 'تلقينا استجابة غير متوقعة من الخادم';
          hintEn = 'We received an unexpected response from the server';
        }
        break;

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          type = ExceptionType.noInternet;
          messageAr = 'لا يوجد اتصال إنترنت';
          messageEn = 'No internet connection';
          hintAr = 'تأكد من تفعيل الإنترنت على جهازك';
          hintEn = 'Make sure your internet is enabled';
        } else {
          type = ExceptionType.unknown;
          messageAr = 'حدث خطأ ما';
          messageEn = 'An error occurred';
          hintAr = 'حدث خطأ غير متوقع. يرجى المحاولة لاحقاً';
          hintEn = 'An unexpected error occurred. Please try again later';
        }
        break;

      default:
        type = ExceptionType.network;
        messageAr = 'خطأ في الاتصال';
        messageEn = 'Connection error';
        break;
    }

    return AppException(
      type: type,
      messageAr: messageAr,
      messageEn: messageEn,
      hintAr: hintAr,
      hintEn: hintEn,
      userActionAr: userActionAr,
      userActionEn: userActionEn,
      statusCode: error.response?.statusCode,
      originalError: error,
    );
  }

  /// Factory Constructor من Exception عام
  factory AppException.fromException(dynamic error) {
    if (error is DioException) {
      return AppException.fromDioException(error);
    }
    if (error is AppException) {
      return error;
    }

    return AppException(
      type: ExceptionType.unknown,
      messageAr: 'حدث خطأ ما',
      messageEn: 'An error occurred',
      hintAr: error.toString(),
      hintEn: error.toString(),
      originalError: error,
    );
  }

  /// الحصول على الرسالة بناءً على اللغة
  String getMessage(bool isArabic) {
    return isArabic ? messageAr ?? 'خطأ' : messageEn ?? 'Error';
  }

  /// الحصول على التلميح
  String? getHint(bool isArabic) {
    return isArabic ? hintAr : hintEn;
  }

  /// الحصول على إجراء المستخدم
  String? getUserAction(bool isArabic) {
    return isArabic ? userActionAr : userActionEn;
  }

  @override
  String toString() => '$messageAr | $messageEn';
}

/// Exception Handlers - مساعدات معالجة الأخطاء
class ExceptionHandler {
  /// التحقق من نوع الخطأ
  static bool isNetworkError(dynamic error) {
    return error is AppException &&
        (error.type == ExceptionType.network ||
            error.type == ExceptionType.noInternet);
  }

  /// التحقق من خطأ المصادقة
  static bool isAuthError(dynamic error) {
    return error is AppException && error.type == ExceptionType.unauthorized;
  }

  /// التحقق من انتهاء المهلة الزمنية
  static bool isTimeoutError(dynamic error) {
    return error is AppException && error.type == ExceptionType.timeout;
  }

  /// هل الخطأ قابل لإعادة المحاولة؟
  static bool isRetryable(dynamic error) {
    if (error is! AppException) return false;

    return error.type == ExceptionType.network ||
        error.type == ExceptionType.timeout ||
        error.type == ExceptionType.noInternet ||
        error.type == ExceptionType.serverError;
  }

  /// هل يجب عرض Dialog؟
  static bool shouldShowDialog(dynamic error) {
    if (error is! AppException) return true;

    return error.type != ExceptionType.validation;
  }
}
