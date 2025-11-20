import 'package:flutter/material.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';

class DeliveryStatsWidget extends StatelessWidget {
  final DeliveryStats stats;
  final Map<NotificationChannel, int> sentCount;
  final Map<NotificationChannel, int> failedCount;

  const DeliveryStatsWidget({
    super.key,
    required this.stats,
    required this.sentCount,
    required this.failedCount,
  });

  String _getChannelName(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return 'البريد الإلكتروني';
      case NotificationChannel.sms:
        return 'الرسائل النصية';
      case NotificationChannel.whatsapp:
        return 'واتساب';
    }
  }

  Color _getChannelColor(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return Colors.blue;
      case NotificationChannel.sms:
        return Colors.orange;
      case NotificationChannel.whatsapp:
        return Colors.green;
    }
  }

  String _getSuccessRate(int sent, int failed) {
    final total = sent + failed;
    if (total == 0) return '0%';
    final rate = (sent / total * 100).toStringAsFixed(1);
    return '$rate%';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
            Row(
              children: [
                const Icon(Icons.show_chart, color: Colors.indigo, size: 20),
                const SizedBox(width: 8),
                Text(
                  'إحصائيات التسليم',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ملخص عام
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(
                    'الإجمالي',
                    '${stats.totalSent + stats.totalFailed}',
                    Colors.indigo,
                  ),
                  _buildSummaryItem(
                    'النجاح',
                    '${stats.totalSent}',
                    Colors.green,
                  ),
                  _buildSummaryItem(
                    'الفشل',
                    '${stats.totalFailed}',
                    Colors.red,
                  ),
                  _buildSummaryItem(
                    'نسبة النجاح',
                    '${stats.successRate.toStringAsFixed(1)}%',
                    Colors.blue,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // إحصائيات كل قناة
            ...NotificationChannel.values.map((channel) {
              final sent = sentCount[channel] ?? 0;
              final failed = failedCount[channel] ?? 0;
              final total = sent + failed;
              final percentage = total == 0 ? 0 : (sent / total * 100);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // رأس القناة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _getChannelName(channel),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getChannelColor(
                              channel,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            _getSuccessRate(sent, failed),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _getChannelColor(channel),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // شريط التقدم
                    Stack(
                      children: [
                        // الخلفية
                        Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        // التقدم
                        if (total > 0) ...[
                          Positioned.fill(
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: percentage / 100,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getChannelColor(channel),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 6),

                    // التفاصيل
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildDetailText('✅ مرسل: $sent', Colors.green),
                        _buildDetailText('❌ فشل: $failed', Colors.red),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailText(String text, Color color) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
    );
  }
}
