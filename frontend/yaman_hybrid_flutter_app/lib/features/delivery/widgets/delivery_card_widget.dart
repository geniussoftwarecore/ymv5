// Widget بطاقة التسليم
// Delivery Card Widget
// 2025-01-14

import 'package:flutter/material.dart';
import '../models/delivery_models.dart';

class DeliveryCardWidget extends StatelessWidget {
  final DeliveryWorkOrder order;
  final VoidCallback onTap;

  const DeliveryCardWidget({super.key, required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رقم الطلب والحالة
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'أمر #${order.orderNumber}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  _buildStatusChip(order.deliveryStatus),
                ],
              ),
              const SizedBox(height: 12),

              // بيانات العميل
              Row(
                children: [
                  Icon(Icons.person, size: 20, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.customerName,
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // بيانات السيارة
              Row(
                children: [
                  Icon(Icons.directions_car, size: 20, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${order.vehicleMake} ${order.vehicleModel}',
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // رقم اللوحة
              Row(
                children: [
                  Icon(
                    Icons.directions_car_filled,
                    size: 20,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.vehicleLicensePlate,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Courier',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // الإجمالي
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.deepOrange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الإجمالي:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${order.totalAmount.toStringAsFixed(2)} ${order.currency}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange[700],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // الخدمات
              if (order.services.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'الخدمات (${order.services.length}):',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: order.services.take(3).map((service) {
                    return Chip(
                      label: Text(
                        service.nameAr,
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: Colors.blue[100],
                    );
                  }).toList(),
                ),
                if (order.services.length > 3)
                  Text(
                    'و${order.services.length - 3} خدمات أخرى',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'قيد الانتظار';
        statusIcon = Icons.schedule;
        break;
      case 'notified':
        statusColor = Colors.blue;
        statusText = 'تم الإشعار';
        statusIcon = Icons.notifications_active;
        break;
      case 'signed':
        statusColor = Colors.green;
        statusText = 'موقع';
        statusIcon = Icons.done_outline;
        break;
      case 'closed':
        statusColor = Colors.grey;
        statusText = 'مغلق';
        statusIcon = Icons.check_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
        statusIcon = Icons.info;
    }

    return Chip(
      avatar: Icon(statusIcon, size: 18, color: Colors.white),
      label: Text(
        statusText,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: statusColor,
    );
  }
}
