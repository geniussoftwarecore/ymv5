/// نموذج إنشاء الفحص الأولي
/// Inspection Creation Form Widget
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inspection_models.dart';

// ===================================================================
// نموذج إنشاء الفحص
// ===================================================================

class InspectionFormWidget extends ConsumerStatefulWidget {
  final Function(CreateInspectionRequest) onSubmit;

  const InspectionFormWidget({required this.onSubmit, super.key});

  @override
  ConsumerState<InspectionFormWidget> createState() =>
      _InspectionFormWidgetState();
}

class _InspectionFormWidgetState extends ConsumerState<InspectionFormWidget> {
  late TextEditingController _customerIdController;
  late TextEditingController _vehicleIdController;
  late TextEditingController _findingsController;
  late TextEditingController _recommendationsController;

  String _inspectionType = 'standard';
  int _priorityLevel = 1;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _customerIdController = TextEditingController();
    _vehicleIdController = TextEditingController();
    _findingsController = TextEditingController();
    _recommendationsController = TextEditingController();
  }

  @override
  void dispose() {
    _customerIdController.dispose();
    _vehicleIdController.dispose();
    _findingsController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
            Text(
              'فحص أولي جديد',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // معرف العميل
            TextField(
              controller: _customerIdController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'معرف العميل',
                hintText: 'أدخل معرف العميل',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // معرف المركبة
            TextField(
              controller: _vehicleIdController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'معرف المركبة',
                hintText: 'أدخل معرف المركبة',
                prefixIcon: const Icon(Icons.directions_car),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // نوع الفحص
            DropdownButtonFormField<String>(
              initialValue: _inspectionType,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _inspectionType = value);
                }
              },
              items: const [
                DropdownMenuItem(value: 'standard', child: Text('فحص عادي')),
                DropdownMenuItem(value: 'custom', child: Text('فحص مخصص')),
              ],
              decoration: InputDecoration(
                labelText: 'نوع الفحص',
                prefixIcon: const Icon(Icons.category),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // مستوى الأولوية
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مستوى الأولوية: $_priorityLevel',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Slider(
                  value: _priorityLevel.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: _priorityLevel.toString(),
                  onChanged: (value) {
                    setState(() => _priorityLevel = value.toInt());
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // الملاحظات
            TextField(
              controller: _findingsController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'الملاحظات والنتائج',
                hintText: 'أدخل الملاحظات والنتائج الأولية',
                prefixIcon: const Icon(Icons.notes),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // التوصيات
            TextField(
              controller: _recommendationsController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'التوصيات',
                hintText: 'أدخل التوصيات والاقتراحات',
                prefixIcon: const Icon(Icons.lightbulb),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // أزرار الإجراء
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.grey[700],
                    ),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('إنشاء الفحص'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submitForm() async {
    // التحقق من البيانات
    if (_customerIdController.text.isEmpty ||
        _vehicleIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء ملء جميع الحقول المطلوبة')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final request = CreateInspectionRequest(
        customerId: int.parse(_customerIdController.text),
        vehicleId: int.parse(_vehicleIdController.text),
        inspectionType: _inspectionType,
        priorityLevel: _priorityLevel,
        findings: _findingsController.text.isEmpty
            ? null
            : _findingsController.text,
        recommendations: _recommendationsController.text.isEmpty
            ? null
            : _recommendationsController.text,
      );

      await widget.onSubmit(request);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
