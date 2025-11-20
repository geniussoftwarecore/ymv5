/// قائمة الفحوصات
/// Inspections List Widget
library;

import 'package:flutter/material.dart';
import '../models/inspection_models.dart';

// ===================================================================
// قائمة الفحوصات
// ===================================================================

class InspectionListWidget extends StatelessWidget {
  final List<Inspection> inspections;
  final Function(int) onTap;
  final VoidCallback? onRefresh;

  const InspectionListWidget({
    required this.inspections,
    required this.onTap,
    this.onRefresh,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (inspections.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('لا توجد فحوصات'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        onRefresh?.call();
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: inspections.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final inspection = inspections[index];
          return _buildInspectionCard(context, inspection);
        },
      ),
    );
  }

  Widget _buildInspectionCard(BuildContext context, Inspection inspection) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => onTap(inspection.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس الكارت
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inspection.inspectionCode,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          inspection.customer?.companyName ??
                              inspection.customer?.name ??
                              'غير محدد',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(context, inspection.status.displayName),
                ],
              ),
              const SizedBox(height: 12),

              // بيانات المركبة
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car,
                      size: 18,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${inspection.vehicle?.make ?? 'غير محدد'} ${inspection.vehicle?.model ?? ''}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'اللوحة: ${inspection.vehicle?.licensePlate ?? 'غير محدد'}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // تفاصيل إضافية
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.build, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        '${inspection.recommendedServices?.length ?? 0} خدمات',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        inspection.createdAt.toString().split(' ')[0],
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (inspection.priorityLevel > 1)
                    Row(
                      children: [
                        Icon(
                          Icons.priority_high,
                          size: 16,
                          color: _getPriorityColor(inspection.priorityLevel),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'أولوية ${inspection.priorityLevel}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: _getPriorityColor(
                                  inspection.priorityLevel,
                                ),
                              ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    final statusConfig = {
      'in_progress': ('جاري', Colors.orange),
      'completed': ('مكتمل', Colors.green),
      'transferred_to_sales': ('نُقِل', Colors.blue),
    };

    final (label, color) = statusConfig[status] ?? ('غير معروف', Colors.grey);

    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color, width: 0.5),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  Color _getPriorityColor(int priority) {
    return {
          1: Colors.green,
          2: Colors.blue,
          3: Colors.orange,
          4: Colors.red,
          5: Colors.red[900] ?? Colors.red,
        }[priority] ??
        Colors.grey;
  }
}
