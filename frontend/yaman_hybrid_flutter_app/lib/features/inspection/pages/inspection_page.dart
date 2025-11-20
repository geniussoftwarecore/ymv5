/// صفحة الفحص الأولي الرئيسية
/// Main Inspection Page
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inspection_models.dart';
import '../services/inspection_service.dart';
import '../widgets/inspection_form_widget.dart';

// ===================================================================
// Riverpod State Notifiers & Providers
// ===================================================================

final inspectionServiceProvider = Provider<InspectionService>((ref) {
  return InspectionService();
});

class InspectionsNotifier extends StateNotifier<AsyncValue<List<Inspection>>> {
  final InspectionService _service;

  InspectionsNotifier(this._service) : super(const AsyncValue.loading());

  Future<void> loadInspections({String? status, int? customerId}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final (inspections, _) = await _service.listInspections(
        status: status,
        customerId: customerId,
      );
      return inspections;
    });
  }

  Future<void> createInspection(CreateInspectionRequest request) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Convert CreateInspectionRequest to the service method parameters
      final inspection = await _service.createInspection(
        1, // typeId - default to standard inspection
        request.customerId,
        request.vehicleId,
        internalNotes: request.findings,
        customerNotes: request.recommendations,
        priorityLevel: request.priorityLevel,
      );
      final current = state.value ?? [];
      return [inspection, ...current];
    });
  }

  Future<void> refresh() async {
    await loadInspections();
  }
}

final inspectionsProvider =
    StateNotifierProvider<InspectionsNotifier, AsyncValue<List<Inspection>>>((
      ref,
    ) {
      final service = ref.watch(inspectionServiceProvider);
      return InspectionsNotifier(service)..loadInspections();
    });

// ===================================================================
// الصفحة الرئيسية للفحوصات
// ===================================================================

class InspectionPage extends ConsumerWidget {
  const InspectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspectionsAsync = ref.watch(inspectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الفحص الأولي'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('قائمة التنقل')));
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              unawaited(ref.read(inspectionsProvider.notifier).refresh());
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // فتح بحث
            },
          ),
        ],
      ),
      body: inspectionsAsync.when(
        data: (inspections) => InspectionListView(
          inspections: inspections,
          onRefresh: () async {
            await ref.read(inspectionsProvider.notifier).refresh();
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                'حدث خطأ: ${error.toString()}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('حاول مجدداً'),
                onPressed: () {
                  ref.read(inspectionsProvider.notifier).refresh();
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showNewInspectionDialog(context, ref);
        },
        icon: const Icon(Icons.add),
        label: const Text('فحص جديد'),
      ),
    );
  }

  void _showNewInspectionDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: InspectionFormWidget(
          onSubmit: (request) async {
            try {
              final notifier = ref.read(inspectionsProvider.notifier);
              await notifier.createInspection(request);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم إنشاء الفحص بنجاح')),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
              }
            }
          },
        ),
      ),
    );
  }
}

// ===================================================================
// قائمة الفحوصات
// ===================================================================

class InspectionListView extends StatelessWidget {
  final List<Inspection> inspections;
  final Future<void> Function() onRefresh;

  const InspectionListView({
    required this.inspections,
    required this.onRefresh,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (inspections.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.document_scanner_outlined,
              size: 64,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد فحوصات',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'ابدأ بإنشاء فحص أولي جديد',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: inspections.length,
        itemBuilder: (context, index) {
          final inspection = inspections[index];
          return InspectionCardWidget(inspection: inspection);
        },
      ),
    );
  }
}

// ===================================================================
// بطاقة الفحص
// ===================================================================

class InspectionCardWidget extends ConsumerWidget {
  final Inspection inspection;

  const InspectionCardWidget({required this.inspection, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/inspection-details',
            arguments: inspection.id,
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رأس الكارت
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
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
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  _buildStatusBadge(context, inspection.status.displayName),
                ],
              ),
              const SizedBox(height: 12),

              // بيانات المركبة
              Row(
                children: [
                  Icon(Icons.directions_car, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${inspection.vehicle?.make ?? 'غير محدد'} ${inspection.vehicle?.model ?? ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // رقم اللوحة
              Row(
                children: [
                  Icon(
                    Icons.confirmation_number,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    inspection.vehicle?.licensePlate ?? 'غير محدد',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // التاريخ والخدمات
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${inspection.recommendedServices?.length ?? 0} خدمات',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    inspection.createdAt.toString().split(' ')[0],
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final colors = {
      'in_progress': Colors.orange,
      'completed': Colors.green,
      'transferred_to_sales': Colors.blue,
    };

    final labels = {
      'in_progress': 'جاري',
      'completed': 'مكتمل',
      'transferred_to_sales': 'تم النقل',
    };

    final color = colors[status] ?? Colors.grey;
    final label = labels[status] ?? status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
