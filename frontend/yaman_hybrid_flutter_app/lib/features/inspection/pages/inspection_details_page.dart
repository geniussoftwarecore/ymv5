/// صفحة تفاصيل الفحص
/// Inspection Details Page
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inspection_models.dart';
import '../providers/inspection_provider.dart';

// ===================================================================
// State Notifiers للتفاصيل
// ===================================================================

final inspectionDetailsProvider = FutureProvider.family<Inspection, int>((
  ref,
  inspectionId,
) async {
  final service = ref.watch(inspectionServiceProvider);
  return service.getInspection(inspectionId);
});

// ===================================================================
// صفحة التفاصيل
// ===================================================================

class InspectionDetailsPage extends ConsumerWidget {
  final int inspectionId;

  const InspectionDetailsPage({required this.inspectionId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspectionAsync = ref.watch(inspectionDetailsProvider(inspectionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الفحص'),
        centerTitle: true,
        elevation: 0,
      ),
      body: inspectionAsync.when(
        data: (inspection) => _buildInspectionDetails(context, ref, inspection),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text('حدث خطأ: ${error.toString()}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(inspectionDetailsProvider);
                },
                child: const Text('حاول مجدداً'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInspectionDetails(
    BuildContext context,
    WidgetRef ref,
    Inspection inspection,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // البطاقة الرئيسية
          _buildHeaderCard(context, inspection),
          const SizedBox(height: 16),

          // بيانات العميل
          _buildCustomerSection(context, inspection),
          const SizedBox(height: 12),

          // بيانات المركبة
          _buildVehicleSection(context, inspection),
          const SizedBox(height: 12),

          // الخدمات
          _buildServicesSection(context, inspection),
          const SizedBox(height: 12),

          // الملاحظات والتوصيات
          _buildNotesSection(context, inspection),
          const SizedBox(height: 12),

          // الملفات المرفقة
          if (inspection.attachments?.isNotEmpty ?? false)
            _buildAttachmentsSection(context, inspection),

          const SizedBox(height: 24),

          // الأزرار
          _buildActionsSection(context, ref, inspection),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, Inspection inspection) {
    return Container(
      color: Theme.of(context).primaryColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inspection.inspectionCode,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    inspection.inspectionType?.isDynamic == true
                        ? 'فحص مخصص'
                        : 'فحص عادي',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusLabel(inspection.status.displayName),
                  style: TextStyle(
                    color: _getStatusColor(inspection.status.displayName),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    inspection.createdAt.toString().split(' ')[0],
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(
                    Icons.priority_high,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'أولوية ${inspection.priorityLevel}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSection(BuildContext context, Inspection inspection) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.person, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'بيانات العميل',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'اسم الشركة:',
              inspection.customer?.companyName ??
                  inspection.customer?.name ??
                  'غير محدد',
            ),
            _buildDetailRow(
              'رمز العميل:',
              inspection.customer?.id?.toString() ?? 'غير محدد',
            ),
            if (inspection.customer?.city != null)
              _buildDetailRow('المدينة:', inspection.customer!.city!),
            if (inspection.customer?.companyTaxId != null)
              _buildDetailRow(
                'الرقم الضريبي:',
                inspection.customer!.companyTaxId!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleSection(BuildContext context, Inspection inspection) {
    final vehicle = inspection.vehicle;
    if (vehicle == null) {
      return const Card(
        margin: EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('لا توجد بيانات مركبة'),
        ),
      );
    }
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.directions_car,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                Text(
                  'بيانات المركبة',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
              'الماركة والموديل:',
              '${vehicle.make} ${vehicle.model}',
            ),
            _buildDetailRow('لوحة الترخيص:', vehicle.licensePlate),
            _buildDetailRow('السنة:', vehicle.year.toString()),
            _buildDetailRow('اللون:', vehicle.color),
            if (vehicle.mileage != null)
              _buildDetailRow('المسافة المقطوعة:', '${vehicle.mileage} كم'),
            _buildDetailRow('VIN:', vehicle.vin),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(BuildContext context, Inspection inspection) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.build, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 12),
                    Text(
                      'الخدمات',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Chip(
                  label: Text('${inspection.recommendedServices?.length ?? 0}'),
                  backgroundColor: Theme.of(context).primaryColor,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if ((inspection.recommendedServices?.isEmpty ?? true))
              Center(
                child: Text(
                  'لا توجد خدمات مضافة',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: inspection.recommendedServices?.length ?? 0,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final service = inspection.recommendedServices![index];
                  return _buildServiceItem(context, service);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(BuildContext context, RecommendedService service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          service.serviceName,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('الكمية: ${service.quantity}'),
            Text(
              'المجموع: ${service.totalPrice} ر.ي',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context, Inspection inspection) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (inspection.findings != null &&
                inspection.findings!.isNotEmpty) ...[
              Text(
                'الملاحظات',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _mapToString(inspection.findings!),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (inspection.recommendations != null &&
                inspection.recommendations!.isNotEmpty) ...[
              Text(
                'التوصيات',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _mapToString(inspection.recommendations!),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentsSection(BuildContext context, Inspection inspection) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.attach_file, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'الملفات المرفقة (${inspection.attachments?.length ?? 0})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (inspection.attachments != null &&
                inspection.attachments!.isNotEmpty)
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: inspection.attachments!.length,
                itemBuilder: (context, index) {
                  final attachment = inspection.attachments![index];
                  return ListTile(
                    leading: Icon(_getFileIcon(attachment.fileName)),
                    title: Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${(attachment.fileSize ?? 0 / 1024).toStringAsFixed(1)} KB',
                    ),
                  );
                },
              )
            else
              Center(
                child: Text(
                  'لا توجد ملفات مرفقة',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(
    BuildContext context,
    WidgetRef ref,
    Inspection inspection,
  ) {
    if (inspection.status == InspectionStatusEnum.transferredToSales) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 24),
              const SizedBox(width: 12),
              Text(
                'تم نقل الفحص إلى المبيعات',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (inspection.status != InspectionStatusEnum.completed)
            ElevatedButton.icon(
              icon: const Icon(Icons.edit),
              label: const Text('تعديل الفحص'),
              onPressed: () {
                // فتح صفحة التعديل
              },
            ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            icon: const Icon(Icons.send),
            label: const Text('نقل إلى المبيعات'),
            onPressed:
                inspection.recommendedServices != null &&
                    inspection.recommendedServices!.isNotEmpty
                ? () {
                    _showTransferConfirmation(context, ref, inspection.id);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  void _showTransferConfirmation(
    BuildContext context,
    WidgetRef ref,
    int inspectionId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد النقل'),
        content: const Text('هل تريد نقل هذا الفحص إلى المبيعات؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final service = ref.read(inspectionServiceProvider);
                await service.transferToSales(inspectionId);

                if (context.mounted) {
                  ref.invalidate(inspectionDetailsProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم النقل بنجاح')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('خطأ: ${e.toString()}')),
                  );
                }
              }
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _getStatusLabel(String status) {
    return {
          'in_progress': 'جاري',
          'completed': 'مكتمل',
          'transferred_to_sales': 'تم النقل',
        }[status] ??
        'غير معروف';
  }

  Color _getStatusColor(String status) {
    return {
          'in_progress': Colors.orange,
          'completed': Colors.green,
          'transferred_to_sales': Colors.blue,
        }[status] ??
        Colors.grey;
  }

  IconData _getFileIcon(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return {
          'pdf': Icons.picture_as_pdf,
          'doc': Icons.description,
          'docx': Icons.description,
          'jpg': Icons.image,
          'jpeg': Icons.image,
          'png': Icons.image,
        }[ext] ??
        Icons.attachment;
  }

  String _mapToString(Map<String, dynamic> data) {
    if (data.isEmpty) return 'لا توجد بيانات';
    final entries = data.entries.map((e) => '${e.key}: ${e.value}').toList();
    return entries.join('\n');
  }
}
