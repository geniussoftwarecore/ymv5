// ============================================================================
// Retry Handler - Phase 19
// معالج إعادة المحاولة الذكي مع Exponential Backoff
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import '../error/app_exception.dart';

/// Retry Configuration
class RetryConfig {
  final int maxRetries; // عدد المحاولات القصوى
  final Duration initialDelay; // التأخير الأولي
  final Duration maxDelay; // أقصى تأخير
  final double backoffMultiplier; // مضروب الـ Exponential Backoff
  final bool retryOnTimeout; // إعادة محاولة عند انتهاء المهلة
  final bool retryOnNetworkError; // إعادة محاولة عند خطأ الشبكة

  const RetryConfig({
    this.maxRetries = 3,
    this.initialDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
    this.backoffMultiplier = 2.0,
    this.retryOnTimeout = true,
    this.retryOnNetworkError = true,
  });

  /// Default config
  static const RetryConfig defaultConfig = RetryConfig();

  /// Aggressive config (أكثر عدوانية للعمليات الحرجة)
  static const RetryConfig aggressive = RetryConfig(
    maxRetries: 5,
    initialDelay: Duration(milliseconds: 200),
    backoffMultiplier: 1.5,
  );

  /// Conservative config (محافظ للعمليات غير الحرجة)
  static const RetryConfig conservative = RetryConfig(
    maxRetries: 2,
    initialDelay: Duration(seconds: 1),
    backoffMultiplier: 2.0,
  );
}

/// Retry State
enum RetryState {
  idle, // لم تبدأ المحاولة بعد
  retrying, // جارية المحاولة
  succeeded, // نجحت
  failed, // فشلت
}

class RetryStatus {
  final RetryState state;
  final int attemptCount;
  final Duration nextRetryDelay;
  final AppException? lastError;

  RetryStatus({
    required this.state,
    required this.attemptCount,
    required this.nextRetryDelay,
    this.lastError,
  });

  RetryStatus copyWith({
    RetryState? state,
    int? attemptCount,
    Duration? nextRetryDelay,
    AppException? lastError,
  }) {
    return RetryStatus(
      state: state ?? this.state,
      attemptCount: attemptCount ?? this.attemptCount,
      nextRetryDelay: nextRetryDelay ?? this.nextRetryDelay,
      lastError: lastError ?? this.lastError,
    );
  }
}

// ============================================================================
// NOTIFIER
// ============================================================================

class RetryHandlerNotifier extends StateNotifier<RetryStatus> {
  final RetryConfig config;

  RetryHandlerNotifier(this.config)
    : super(
        RetryStatus(
          state: RetryState.idle,
          attemptCount: 0,
          nextRetryDelay: config.initialDelay,
        ),
      );

  /// محاولة تنفيذ دالة مع إعادة محاولة تلقائية
  Future<T> execute<T>(
    Future<T> Function() fn, {
    void Function(int attemptCount)? onRetry,
    void Function(AppException error)? onFailed,
  }) async {
    int attempt = 0;

    while (attempt < config.maxRetries) {
      try {
        state = state.copyWith(
          state: RetryState.retrying,
          attemptCount: attempt + 1,
        );

        final result = await fn();

        state = state.copyWith(
          state: RetryState.succeeded,
          attemptCount: attempt + 1,
        );

        return result;
      } catch (error) {
        final appException = error is AppException
            ? error
            : AppException.fromException(error);

        attempt++;

        // التحقق من قابلية إعادة المحاولة
        if (!_shouldRetry(appException, attempt)) {
          state = state.copyWith(
            state: RetryState.failed,
            lastError: appException,
            attemptCount: attempt,
          );

          onFailed?.call(appException);
          throw appException;
        }

        // حساب التأخير التالي (Exponential Backoff)
        final delay = _calculateDelay(attempt);
        state = state.copyWith(
          nextRetryDelay: delay,
          lastError: appException,
          attemptCount: attempt,
        );

        onRetry?.call(attempt);

        if (kDebugMode) {
          print(
            '🔄 Retrying... (Attempt $attempt/$maxAttempts after ${delay.inMilliseconds}ms)',
          );
        }

        // الانتظار قبل إعادة المحاولة
        await Future.delayed(delay);
      }
    }

    throw state.lastError ??
        AppException(
          type: ExceptionType.unknown,
          messageAr: 'فشلت جميع المحاولات',
          messageEn: 'All attempts failed',
        );
  }

  /// التحقق من قابلية إعادة المحاولة
  bool _shouldRetry(AppException error, int attemptCount) {
    if (attemptCount >= config.maxRetries) {
      return false;
    }

    if (error.type == ExceptionType.unauthorized ||
        error.type == ExceptionType.forbidden ||
        error.type == ExceptionType.notFound) {
      return false; // لا نعيد محاولة هذه الأخطاء
    }

    if (!config.retryOnTimeout && error.type == ExceptionType.timeout) {
      return false;
    }

    if (!config.retryOnNetworkError && error.type == ExceptionType.network) {
      return false;
    }

    return ExceptionHandler.isRetryable(error);
  }

  /// حساب التأخير مع Exponential Backoff
  Duration _calculateDelay(int attemptCount) {
    final exponentialDelay =
        config.initialDelay.inMilliseconds *
        (config.backoffMultiplier * (attemptCount - 1)).toInt();

    final cappedDelay = exponentialDelay.clamp(
      config.initialDelay.inMilliseconds,
      config.maxDelay.inMilliseconds,
    );

    return Duration(milliseconds: cappedDelay);
  }

  int get maxAttempts => config.maxRetries;
}

// ============================================================================
// PROVIDERS
// ============================================================================

final retryConfigProvider = Provider<RetryConfig>((ref) {
  return RetryConfig.defaultConfig;
});

final retryHandlerProvider =
    StateNotifierProvider.family<RetryHandlerNotifier, RetryStatus, String>((
      ref,
      key,
    ) {
      final config = ref.watch(retryConfigProvider);
      return RetryHandlerNotifier(config);
    });

// ============================================================================
// UTILITY FUNCTIONS
// ============================================================================

/// عم دالة مساعدة لإعادة المحاولة البسيطة
Future<T> retryAsync<T>(
  Future<T> Function() fn, {
  int maxRetries = 3,
  Duration initialDelay = const Duration(milliseconds: 500),
}) async {
  int attempt = 0;

  while (attempt < maxRetries) {
    try {
      return await fn();
    } catch (e) {
      attempt++;

      if (attempt >= maxRetries) {
        rethrow;
      }

      final delay = Duration(
        milliseconds: (initialDelay.inMilliseconds * (attempt)).toInt(),
      );

      await Future.delayed(delay);
    }
  }

  throw Exception('Max retries exceeded');
}

/// محاولة العملية مع عرض حوار للمستخدم
Future<T?> retryWithDialog<T>(
  Future<T> Function() fn,
  dynamic context, {
  int maxRetries = 3,
  String? titleAr,
  String? messageAr,
  String? retryButtonAr,
  String? cancelButtonAr,
}) async {
  // Ensure context is a valid BuildContext
  if (context is! BuildContext) {
    if (kDebugMode) {
      print('❌ Invalid context provided to retryWithDialog');
    }
    return null;
  }

  int attempt = 0;

  while (attempt < maxRetries) {
    try {
      return await fn();
    } catch (error) {
      attempt++;

      if (attempt >= maxRetries) {
        // All attempts exhausted
        if (context.mounted) {
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext dialogContext) => AlertDialog(
              title: Text(
                titleAr ?? 'خطأ في الاتصال',
                textDirection: TextDirection.rtl,
              ),
              content: Text(
                messageAr ??
                    'فشلت العملية بعد $attempt محاولات. يرجى المحاولة لاحقاً.',
                textDirection: TextDirection.rtl,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(cancelButtonAr ?? 'حسناً'),
                ),
              ],
            ),
          );
        }
        return null;
      }

      // Show retry dialog
      if (context.mounted) {
        final shouldRetry = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext dialogContext) => AlertDialog(
            title: Text(
              titleAr ?? 'خطأ في الاتصال',
              textDirection: TextDirection.rtl,
            ),
            content: Text(
              messageAr ??
                  'فشلت العملية. المحاولة $attempt من $maxRetries.\n\nهل تريد إعادة المحاولة؟',
              textDirection: TextDirection.rtl,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(cancelButtonAr ?? 'إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(retryButtonAr ?? 'إعادة المحاولة'),
              ),
            ],
          ),
        );

        if (shouldRetry != true) {
          return null;
        }
      } else {
        return null;
      }
    }
  }

  return null;
}
