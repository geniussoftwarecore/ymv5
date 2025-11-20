import 'package:flutter/material.dart';
import '../../services/models/service_models_phase13.dart';
import '../../../shared/models/user_model.dart';

// ===================================================================
// نموذج خدمة الفحص
// ===================================================================

class InspectionService {
  final int id;
  final Service service;
  final UserModel? assignedEngineer;
  final int quantity;
  final double? unitPrice;
  final double? totalPrice;
  final String? notes;
  final bool isApproved;

  const InspectionService({
    required this.id,
    required this.service,
    this.assignedEngineer,
    required this.quantity,
    this.unitPrice,
    this.totalPrice,
    this.notes,
    this.isApproved = false,
  });
}

// ===================================================================
// نموذج اختيار الخدمات
// ===================================================================

class ServiceSelectionWidget extends StatefulWidget {
  final List<Service> services;
  final List<UserModel> engineers;
  final List<InspectionService> selectedServices;
  final Function(InspectionService) onServiceAdded;
  final Function(int) onServiceRemoved;

  const ServiceSelectionWidget({
    required this.services,
    required this.engineers,
    required this.selectedServices,
    required this.onServiceAdded,
    required this.onServiceRemoved,
    super.key,
  });

  @override
  State<ServiceSelectionWidget> createState() => _ServiceSelectionWidgetState();
}

class _ServiceSelectionWidgetState extends State<ServiceSelectionWidget> {
  late TextEditingController _searchController;
  bool _showAddForm = false;

  Service? _selectedService;
  UserModel? _selectedEngineer;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredServices = _filterServices();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // العنوان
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
                const Spacer(),
                Chip(
                  label: Text('${widget.selectedServices.length}'),
                  backgroundColor: Theme.of(context).primaryColor,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // البحث
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث عن خدمة...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),

            // الخدمات المختارة
            if (widget.selectedServices.isNotEmpty) ...[
              Text(
                'الخدمات المختارة',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.selectedServices.length,
                itemBuilder: (context, index) {
                  final service = widget.selectedServices[index];
                  return _buildSelectedServiceItem(context, service);
                },
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
            ],

            // نموذج إضافة خدمة
            if (!_showAddForm) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_circle),
                  label: const Text('إضافة خدمة'),
                  onPressed: () {
                    setState(() => _showAddForm = true);
                  },
                ),
              ),
            ] else ...[
              _buildAddServiceForm(context, filteredServices),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedServiceItem(
    BuildContext context,
    InspectionService service,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.service.displayName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الكمية: ${service.quantity}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  widget.onServiceRemoved(service.id);
                },
              ),
            ],
          ),
          if (service.assignedEngineer != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.person, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'المهندس: ${service.assignedEngineer!.fullName}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddServiceForm(BuildContext context, List<Service> services) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اختيار الخدمة
        DropdownButtonFormField<Service>(
          initialValue: _selectedService,
          onChanged: (value) {
            setState(() => _selectedService = value);
          },
          items: services.map((service) {
            return DropdownMenuItem(
              value: service,
              child: Text(
                service.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          decoration: InputDecoration(
            labelText: 'اختر الخدمة',
            prefixIcon: const Icon(Icons.build),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 12),

        // اختيار المهندس
        DropdownButtonFormField<UserModel>(
          initialValue: _selectedEngineer,
          onChanged: (value) {
            setState(() => _selectedEngineer = value);
          },
          items: widget.engineers.map((engineer) {
            return DropdownMenuItem(
              value: engineer,
              child: Text(engineer.fullName),
            );
          }).toList(),
          decoration: InputDecoration(
            labelText: 'اختر المهندس (اختياري)',
            prefixIcon: const Icon(Icons.person),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 12),

        // الكمية
        TextFormField(
          initialValue: '1',
          keyboardType: TextInputType.number,
          onChanged: (value) {
            if (value.isNotEmpty) {
              setState(() => _quantity = int.tryParse(value) ?? 1);
            }
          },
          decoration: InputDecoration(
            labelText: 'الكمية',
            prefixIcon: const Icon(Icons.numbers),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        const SizedBox(height: 16),

        // أزرار الإجراء
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() => _showAddForm = false);
                },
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
                onPressed: _selectedService != null ? _addService : null,
                child: const Text('إضافة'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Service> _filterServices() {
    var filtered = widget.services;

    // البحث
    final query = _searchController.text.toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((service) {
        return service.displayName.toLowerCase().contains(query) ||
            (service.category?.displayName.toLowerCase().contains(query) ??
                false);
      }).toList();
    }

    return filtered;
  }

  void _addService() {
    if (_selectedService == null) return;

    final newService = InspectionService(
      id: DateTime.now().millisecondsSinceEpoch,
      service: _selectedService!,
      assignedEngineer: _selectedEngineer,
      quantity: _quantity,
      unitPrice: _selectedService!.basePrice.toDouble(),
      totalPrice: (_selectedService!.basePrice * _quantity).toDouble(),
      notes: null,
      isApproved: false,
    );

    widget.onServiceAdded(newService);

    setState(() {
      _selectedService = null;
      _selectedEngineer = null;
      _quantity = 1;
      _showAddForm = false;
    });
  }
}
