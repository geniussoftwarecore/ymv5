// ============================================================================
// Error Dialog - Phase 19
// عرض الأخطاء بشكل احترافي مع نصائح وحلول
// ============================================================================

import 'package:flutter/material.dart';
import '../error/app_exception.dart';

/// Error Dialog - حوار الخطأ
class ErrorDialog extends StatelessWidget {
  final AppException exception;
  final bool isArabic;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  const ErrorDialog({
    required this.exception,
    this.isArabic = true,
    this.onRetry,
    this.onDismiss,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final canRetry = ExceptionHandler.isRetryable(exception);

    return Dialog(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    exception.type.iconEmoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Title
              Text(
                exception.type.titleAr,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              // Message
              Text(
                isArabic
                    ? exception.messageAr ?? 'حدث خطأ ما'
                    : exception.messageEn ?? 'An error occurred',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              // Hint
              if (exception.getHint(isArabic) != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('💡', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          exception.getHint(isArabic)!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // User Action
              if (exception.getUserAction(isArabic) != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📌', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          exception.getUserAction(isArabic)!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Cancel Button
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onDismiss?.call();
                    },
                    child: Text(isArabic ? 'إغلاق' : 'Close'),
                  ),

                  // Retry Button
                  if (canRetry)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onRetry?.call();
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.refresh, size: 18),
                          const SizedBox(width: 8),
                          Text(isArabic ? 'حاول مجددًا' : 'Retry'),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<bool?> show(
    BuildContext context,
    AppException exception, {
    bool isArabic = true,
    VoidCallback? onRetry,
    VoidCallback? onDismiss,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ErrorDialog(
        exception: exception,
        isArabic: isArabic,
        onRetry: onRetry,
        onDismiss: onDismiss,
      ),
    );
  }
}

/// Error SnackBar
class ErrorSnackBar {
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> show(
    BuildContext context,
    AppException exception, {
    bool isArabic = true,
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onRetry,
  }) {
    final canRetry = ExceptionHandler.isRetryable(exception);

    return ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(exception.type.iconEmoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArabic
                        ? exception.messageAr ?? 'خطأ'
                        : exception.messageEn ?? 'Error',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            if (exception.getHint(isArabic) != null) ...[
              const SizedBox(height: 4),
              Text(
                exception.getHint(isArabic)!,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: canRetry
            ? SnackBarAction(
                label: isArabic ? 'حاول' : 'Retry',
                textColor: Colors.white,
                onPressed: onRetry ?? () {},
              )
            : null,
        duration: duration,
      ),
    );
  }
}

/// Error Widget (للاستخدام في الشاشات)
class ErrorWidget extends StatelessWidget {
  final AppException exception;
  final bool isArabic;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final bool showFull;

  const ErrorWidget({
    required this.exception,
    this.isArabic = true,
    this.onRetry,
    this.onDismiss,
    this.showFull = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final canRetry = ExceptionHandler.isRetryable(exception);

    if (showFull) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Large Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    exception.type.iconEmoji,
                    style: const TextStyle(fontSize: 48),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                exception.type.titleAr,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              // Message
              Text(
                isArabic
                    ? exception.messageAr ?? 'حدث خطأ ما'
                    : exception.messageEn ?? 'An error occurred',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              // Hint
              if (exception.getHint(isArabic) != null) ...[
                const SizedBox(height: 16),
                Text(
                  exception.getHint(isArabic)!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: 32),

              // Retry Button
              if (canRetry)
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(isArabic ? 'حاول مجددًا' : 'Try Again'),
                ),

              if (!canRetry) ...[
                ElevatedButton.icon(
                  onPressed: onDismiss,
                  icon: const Icon(Icons.home),
                  label: Text(isArabic ? 'العودة للرئيسية' : 'Go Home'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // Compact view
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.error,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(exception.type.iconEmoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isArabic
                      ? exception.messageAr ?? 'خطأ'
                      : exception.messageEn ?? 'Error',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          if (canRetry) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(isArabic ? 'حاول مجددًا' : 'Try Again'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error State Display في FutureBuilder/StreamBuilder
class ErrorStateDisplay extends StatelessWidget {
  final Object? error;
  final StackTrace? stackTrace;
  final bool isArabic;
  final VoidCallback? onRetry;

  const ErrorStateDisplay({
    required this.error,
    this.stackTrace,
    this.isArabic = true,
    this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final appException = error is AppException
        ? error as AppException
        : AppException.fromException(error);

    return ErrorWidget(
      exception: appException,
      isArabic: isArabic,
      onRetry: onRetry,
      showFull: true,
    );
  }
}
