import 'package:flutter/material.dart';
import 'package:yaman_hybrid_flutter_app/features/admin/data/models/notification_model.dart';

class ChannelSelector extends StatefulWidget {
  final Set<NotificationChannel> selectedChannels;
  final ValueChanged<Set<NotificationChannel>> onChannelsChanged;
  final String? errorMessage;

  const ChannelSelector({
    super.key,
    required this.selectedChannels,
    required this.onChannelsChanged,
    this.errorMessage,
  });

  @override
  State<ChannelSelector> createState() => _ChannelSelectorState();
}

class _ChannelSelectorState extends State<ChannelSelector> {
  late Set<NotificationChannel> _selectedChannels;

  @override
  void initState() {
    super.initState();
    _selectedChannels = Set.from(widget.selectedChannels);
  }

  void _toggleChannel(NotificationChannel channel) {
    setState(() {
      if (_selectedChannels.contains(channel)) {
        _selectedChannels.remove(channel);
      } else {
        _selectedChannels.add(channel);
      }
      widget.onChannelsChanged(_selectedChannels);
    });
  }

  String _getChannelName(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return 'البريد الإلكتروني';
      case NotificationChannel.sms:
        return 'الرسائل النصية (SMS)';
      case NotificationChannel.whatsapp:
        return 'واتساب';
    }
  }

  String _getChannelDescription(NotificationChannel channel) {
    switch (channel) {
      case NotificationChannel.email:
        return 'إرسال عبر البريد الإلكتروني';
      case NotificationChannel.sms:
        return 'إرسال رسائل نصية قصيرة';
      case NotificationChannel.whatsapp:
        return 'إرسال رسائل واتساب';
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // العنوان
        Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            children: [
              const Icon(Icons.send, color: Colors.blue),
              const SizedBox(width: 8),
              Text(
                'اختر قنوات الإرسال',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        // قائمة القنوات
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: widget.errorMessage != null
                  ? Colors.red
                  : Colors.grey.shade300,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: NotificationChannel.values.map((channel) {
              final isSelected = _selectedChannels.contains(channel);
              final color = _getChannelColor(channel);

              return CheckboxListTile(
                title: Text(
                  _getChannelName(channel),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                subtitle: Text(
                  _getChannelDescription(channel),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                secondary: Icon(
                  _getChannelIcon(channel),
                  color: isSelected ? color : Colors.grey.shade400,
                ),
                value: isSelected,
                onChanged: (_) => _toggleChannel(channel),
                activeColor: color,
                checkColor: Colors.white,
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        ),

        // رسالة الخطأ
        if (widget.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

        // معلومة مساعدة
        Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.blue, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'اختر قناة واحدة على الأقل',
                    style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
