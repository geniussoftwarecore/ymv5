// صفحة قائمة التسليم
// Delivery List Page
// 2025-01-14

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/navigation_service.dart';
import '../models/delivery_models.dart';
import '../providers/delivery_providers.dart';
import '../widgets/delivery_card_widget.dart';

class DeliveryListPage extends ConsumerWidget {
  const DeliveryListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveryOrders = ref.watch(
      deliveryOrdersProvider((page: 1, pageSize: 20)),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('أوامر التسليم الجاهزة'),
        titleTextStyle: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(color: Colors.white),
        elevation: 4,
        backgroundColor: Colors.deepOrange,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(deliveryOrdersProvider);
            },
          ),
        ],
      ),
      body: deliveryOrders.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد أوامر جاهزة للتسليم',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(deliveryOrdersProvider);
              // Wait a bit to allow the new data to load
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return DeliveryCardWidget(
                  order: order,
                  onTap: () => _showDeliveryDetailsDialog(context, ref, order),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                'خطأ: ${error.toString()}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(
                  deliveryOrdersProvider((page: 1, pageSize: 20)),
                ),
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeliveryDetailsDialog(
    BuildContext context,
    WidgetRef ref,
    DeliveryWorkOrder order,
  ) {
    showDialog(
      context: context,
      builder: (context) => DeliveryDetailsDialog(order: order),
    );
  }
}

/// حوار تفاصيل التسليم
class DeliveryDetailsDialog extends ConsumerStatefulWidget {
  final DeliveryWorkOrder order;

  const DeliveryDetailsDialog({super.key, required this.order});

  @override
  ConsumerState<DeliveryDetailsDialog> createState() =>
      _DeliveryDetailsDialogState();
}

class _DeliveryDetailsDialogState extends ConsumerState<DeliveryDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('أمر #${widget.order.orderNumber}'),
      titleTextStyle: Theme.of(context).textTheme.headlineSmall,
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('العميل:', widget.order.customerName),
            _buildInfoRow('البريد الإلكتروني:', widget.order.customerEmail),
            _buildInfoRow('الهاتف:', widget.order.customerPhone),
            const SizedBox(height: 12),
            _buildInfoRow(
              'السيارة:',
              '${widget.order.vehicleMake} ${widget.order.vehicleModel}',
            ),
            _buildInfoRow('اللوحة:', widget.order.vehicleLicensePlate),
            const SizedBox(height: 12),
            _buildInfoRow(
              'الإجمالي:',
              '${widget.order.totalAmount} ${widget.order.currency}',
            ),
            _buildStatusChip('الحالة:', widget.order.deliveryStatus),
            if (widget.order.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('الملاحظات:', style: Theme.of(context).textTheme.labelLarge),
              Text(widget.order.notes),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            _navigateToSignature(context, widget.order);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
          child: const Text(
            'متابعة التسليم',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, String status) {
    Color statusColor;
    String statusText;

    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'قيد الانتظار';
        break;
      case 'notified':
        statusColor = Colors.blue;
        statusText = 'تم الإشعار';
        break;
      case 'signed':
        statusColor = Colors.green;
        statusText = 'موقع';
        break;
      case 'closed':
        statusColor = Colors.grey;
        statusText = 'مغلق';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Chip(
            label: Text(
              statusText,
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: statusColor,
          ),
        ],
      ),
    );
  }

  void _navigateToSignature(BuildContext context, DeliveryWorkOrder order) {
    NavigationService.goToDeliverySignature(workOrder: order);
  }
}
