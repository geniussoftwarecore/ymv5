import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';

/// Disable User Confirmation Dialog
class DisableUserConfirmationDialog extends StatelessWidget {
  final UserModel user;
  final VoidCallback onConfirm;
  final bool isLoading;

  const DisableUserConfirmationDialog({
    super.key,
    required this.user,
    required this.onConfirm,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final action = user.isActive ? 'تعطيل' : 'تفعيل';
    final title = '$action المستخدم';
    final message = user.isActive
        ? 'هل أنت متأكد من رغبتك في تعطيل هذا المستخدم؟\n\nلن يتمكن المستخدم من الدخول بعد التعطيل.'
        : 'هل أنت متأكد من رغبتك في تفعيل هذا المستخدم؟';

    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: ListBody(
          children: [
            Text(message),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'معلومات المستخدم:',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'الاسم:', value: user.fullName),
                  _InfoRow(label: 'البريد:', value: user.email),
                  _InfoRow(label: 'الدور:', value: user.role.displayName),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : onConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: user.isActive ? Colors.orange : Colors.green,
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(action),
        ),
      ],
    );
  }
}

/// Delete User Permanently Confirmation Dialog
class DeleteUserConfirmationDialog extends StatefulWidget {
  final UserModel user;
  final VoidCallback onConfirm;
  final bool isLoading;
  final bool isSuperAdminOnly;

  const DeleteUserConfirmationDialog({
    super.key,
    required this.user,
    required this.onConfirm,
    this.isLoading = false,
    this.isSuperAdminOnly = false,
  });

  @override
  State<DeleteUserConfirmationDialog> createState() =>
      _DeleteUserConfirmationDialogState();
}

class _DeleteUserConfirmationDialogState
    extends State<DeleteUserConfirmationDialog> {
  late TextEditingController _confirmController;
  bool _agreeToDelete = false;

  @override
  void initState() {
    super.initState();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  bool get _canDelete =>
      _agreeToDelete &&
      _confirmController.text.toLowerCase() ==
          'حذف ${widget.user.fullName}'.toLowerCase();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('حذف المستخدم نهائياً'),
      content: SingleChildScrollView(
        child: ListBody(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'هذا الإجراء لا يمكن التراجع عنه!',
                      style: TextStyle(
                        color: Colors.red[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'سيتم حذف المستخدم "${widget.user.fullName}" بشكل دائم مع جميع بيانات حسابه.',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'معلومات المستخدم:',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(label: 'الاسم:', value: widget.user.fullName),
                  _InfoRow(label: 'البريد:', value: widget.user.email),
                  _InfoRow(
                    label: 'الدور:',
                    value: widget.user.role.displayName,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CheckboxListTile(
              title: const Text('أوافق على حذف هذا المستخدم نهائياً'),
              value: _agreeToDelete,
              onChanged: widget.isLoading
                  ? null
                  : (value) {
                      setState(() => _agreeToDelete = value ?? false);
                    },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              enabled: !widget.isLoading && _agreeToDelete,
              decoration: InputDecoration(
                labelText: 'اكتب: حذف ${widget.user.fullName}',
                hintText: 'حذف ${widget.user.fullName}',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (_) {
                setState(() {});
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.isLoading ? null : () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: (widget.isLoading || !_canDelete)
              ? null
              : widget.onConfirm,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: widget.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('حذف نهائياً'),
        ),
      ],
    );
  }
}

/// Info Row Widget for dialogs
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Success Dialog
class SuccessDialog extends StatelessWidget {
  final String title;
  final String message;

  const SuccessDialog({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(Icons.check_circle, color: Colors.green[700], size: 48),
      title: Text(title),
      content: Text(message),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('حسناً'),
        ),
      ],
    );
  }
}

/// Error Dialog
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;

  const ErrorDialog({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(Icons.error_outline, color: Colors.red[700], size: 48),
      title: Text(title),
      content: Text(message),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('حسناً'),
        ),
      ],
    );
  }
}
