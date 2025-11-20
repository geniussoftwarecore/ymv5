import 'package:flutter/material.dart' hide Notification;
import 'package:intl/intl.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';

class NotificationCard extends StatelessWidget {
  final Notification notification;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSharePressed;

  const NotificationCard({
    super.key,
    required this.notification,
    this.onTap,
    this.onLongPress,
    this.onSharePressed,
  });

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'للتو';
    } else if (difference.inHours < 1) {
      return 'قبل ${difference.inMinutes} دقيقة';
    } else if (difference.inDays < 1) {
      return 'قبل ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'قبل ${difference.inDays} أيام';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm', 'ar').format(dateTime);
    }
  }

  String _getTruncatedContent(String content, {int length = 100}) {
    if (content.length <= length) return content;
    return '${content.substring(0, length)}...';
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

  String _getChannelDisplayName(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return 'البريد';
      case NotificationChannel.sms:
        return 'SMS';
      case NotificationChannel.whatsapp:
        return 'واتساب';
    }
  }

  IconData _getChannelIcon(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return Icons.email;
      case NotificationChannel.sms:
        return Icons.sms;
      case NotificationChannel.whatsapp:
        return Icons.message;
    }
  }

  String _getStatusText(DeliveryStats stats) {
    if (stats.totalFailed == 0) {
      return 'تم التسليم بنجاح';
    } else if (stats.totalSent > 0) {
      return 'تم جزئياً (${stats.totalFailed} فشل)';
    } else {
      return 'فشل الإرسال';
    }
  }

  Color _getStatusColor(DeliveryStats stats) {
    if (stats.totalFailed == 0) {
      return Colors.green;
    } else if (stats.totalSent > 0) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس البطاقة - العنوان والتاريخ
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDateTime(notification.sentAt),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // زر المشاركة
                  if (onSharePressed != null)
                    IconButton(
                      icon: const Icon(Icons.share, size: 18),
                      onPressed: onSharePressed,
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),

              const SizedBox(height: 8),

              // المحتوى
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getTruncatedContent(notification.content),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 10),

              // القنوات والمستقبلون
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // القنوات
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      children: notification.channels.map((channel) {
                        return Chip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getChannelIcon(channel),
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getChannelDisplayName(channel),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: _getChannelColor(channel),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 0,
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        );
                      }).toList(),
                    ),
                  ),
                  // عدد المستقبلين
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '👥 ${notification.totalRecipients}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.indigo.shade700,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // إحصائيات الإرسال
              if (notification.statistics != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(
                      notification.statistics!,
                    ).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getStatusColor(notification.statistics!) ==
                                    Colors.green
                                ? Icons.check_circle
                                : _getStatusColor(notification.statistics!) ==
                                      Colors.orange
                                ? Icons.warning_amber
                                : Icons.error,
                            size: 14,
                            color: _getStatusColor(notification.statistics!),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getStatusText(notification.statistics!),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _getStatusColor(notification.statistics!),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '✅ ${notification.statistics!.totalSent} / ❌ ${notification.statistics!.totalFailed}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
