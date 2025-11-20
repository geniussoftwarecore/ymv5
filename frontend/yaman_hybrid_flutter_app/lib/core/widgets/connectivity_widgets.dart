// ============================================================================
// Connectivity Widgets - Phase 19
// واجهات الاتصال بالإنترنت مع الرسائل التفاعلية
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connectivity_service.dart';

/// Connection Status Banner - شريط حالة الاتصال
class ConnectionStatusBanner extends ConsumerWidget {
  final bool showWhenConnected;

  const ConnectionStatusBanner({this.showWhenConnected = false, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectivityStatusProvider);
    final duration = ref.watch(disconnectionDurationProvider);

    // عدم الظهور إذا كان متصلاً ولا نريد عرضه
    if (status.isConnected && !showWhenConnected) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      color: status.isConnected
          ? const Color(0xFF4CAF50)
          : status.isRestoring
          ? const Color(0xFFFFC107)
          : const Color(0xFFE53935),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Icon
            if (status.isConnected)
              const Icon(Icons.check_circle, color: Colors.white, size: 20)
            else if (status.isRestoring)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              )
            else
              const Icon(Icons.error, color: Colors.white, size: 20),

            const SizedBox(width: 12),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (!status.isConnected && duration.inSeconds > 0)
                    Text(
                      'منذ ${_formatDuration(duration)} | offline for ${_formatDuration(duration)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),

            // Action Button
            if (!status.isConnected)
              TextButton(
                onPressed: () {
                  ref.read(connectivityProvider.notifier).manualRefresh();
                },
                child: const Text(
                  'تحديث',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    } else if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
  }
}

/// Offline Indicator - مؤشر بسيط في الزاوية
class OfflineIndicator extends ConsumerWidget {
  const OfflineIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isConnected = ref.watch(isConnectedProvider);

    if (isConnected) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE53935),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text(
              'بدون إنترنت',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
