import 'package:flutter/material.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';

class RecipientStatusTable extends StatefulWidget {
  final List<NotificationRecipient> recipients;
  final int totalCount;
  final int currentPage;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  const RecipientStatusTable({
    super.key,
    required this.recipients,
    required this.totalCount,
    required this.currentPage,
    required this.pageSize,
    required this.onPageChanged,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  @override
  State<RecipientStatusTable> createState() => _RecipientStatusTableState();
}

class _RecipientStatusTableState extends State<RecipientStatusTable> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getDeliveryStatusIcon(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.sent:
        return '✅';
      case DeliveryStatus.failed:
        return '❌';
      case DeliveryStatus.pending:
        return '⏳';
    }
  }

  String _getStatusText(DeliveryStatus status) {
    switch (status) {
      case DeliveryStatus.sent:
        return 'تم';
      case DeliveryStatus.failed:
        return 'فشل';
      case DeliveryStatus.pending:
        return 'قيد الانتظار';
    }
  }

  int get _totalPages => (_widget.totalCount / _widget.pageSize).ceil();

  RecipientStatusTable get _widget => widget;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // عنوان وبحث
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            children: [
              const Icon(Icons.people_outline, color: Colors.teal),
              const SizedBox(width: 8),
              Text(
                'حالة المستقبلين',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${widget.recipients.length} من ${widget.totalCount}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),

        // حقل البحث
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'ابحث عن اسم أو بريد...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              suffixIcon: widget.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        widget.onSearchChanged('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            onChanged: widget.onSearchChanged,
          ),
        ),

        // الجدول
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(
                label: Text(
                  'الاسم',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'البريد الإلكتروني',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'البريد',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'SMS',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'واتساب',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  'الحالة',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: widget.recipients.map((recipient) {
              // تحديد الحالة الكلية
              final statuses = [
                recipient.emailStatus,
                recipient.smsStatus,
                recipient.whatsappStatus,
              ];
              final failedCount = statuses
                  .where((s) => s == DeliveryStatus.failed)
                  .length;
              String overallStatus;
              Color statusColor;

              if (failedCount == 3) {
                overallStatus = 'فشل كامل';
                statusColor = Colors.red;
              } else if (failedCount > 0) {
                overallStatus = 'جزئي ($failedCount فشل)';
                statusColor = Colors.orange;
              } else {
                overallStatus = 'مكتمل';
                statusColor = Colors.green;
              }

              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      recipient.recipientName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  DataCell(
                    Tooltip(
                      message: recipient.email,
                      child: Text(
                        recipient.email.length > 20
                            ? '${recipient.email.substring(0, 20)}...'
                            : recipient.email,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                  DataCell(
                    Tooltip(
                      message: recipient.emailStatus == DeliveryStatus.failed
                          ? (recipient.emailError ?? 'خطأ غير معروف')
                          : _getStatusText(recipient.emailStatus),
                      child: Text(
                        _getDeliveryStatusIcon(recipient.emailStatus),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  DataCell(
                    Tooltip(
                      message: recipient.smsStatus == DeliveryStatus.failed
                          ? (recipient.smsError ?? 'خطأ غير معروف')
                          : _getStatusText(recipient.smsStatus),
                      child: Text(
                        _getDeliveryStatusIcon(recipient.smsStatus),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  DataCell(
                    Tooltip(
                      message: recipient.whatsappStatus == DeliveryStatus.failed
                          ? (recipient.whatsappError ?? 'خطأ غير معروف')
                          : _getStatusText(recipient.whatsappStatus),
                      child: Text(
                        _getDeliveryStatusIcon(recipient.whatsappStatus),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        overallStatus,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
            horizontalMargin: 8,
            columnSpacing: 16,
            headingRowColor: WidgetStateColor.resolveWith(
              (states) => Colors.grey.shade100,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // التصفح (Pagination)
        if (_totalPages > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: widget.currentPage > 0
                    ? () => widget.onPageChanged(widget.currentPage - 1)
                    : null,
              ),
              ...List.generate(_totalPages, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: GestureDetector(
                    onTap: () => widget.onPageChanged(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.currentPage == index
                            ? Colors.teal
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: widget.currentPage == index
                              ? Colors.teal
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: widget.currentPage == index
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: widget.currentPage < _totalPages - 1
                    ? () => widget.onPageChanged(widget.currentPage + 1)
                    : null,
              ),
            ],
          ),
      ],
    );
  }
}
