// صفحة التوقيع الإلكتروني
// Electronic Signature Page
// 2025-01-14

import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signature/signature.dart' as sig;

import '../models/delivery_models.dart';
import '../providers/delivery_providers.dart';

class SignaturePage extends ConsumerStatefulWidget {
  final DeliveryWorkOrder workOrder;

  const SignaturePage({super.key, required this.workOrder});

  @override
  ConsumerState<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends ConsumerState<SignaturePage> {
  late final sig.SignatureController _signatureController;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _signatureController = sig.SignatureController(
      penStrokeWidth: 3,
      penColor: Colors.black,
      exportBackgroundColor: Colors.white,
    );
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('توقيع العميل'),
        backgroundColor: Colors.deepOrange,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // معلومات أمر العمل
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[100],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أمر العمل: ${widget.workOrder.orderNumber}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'العميل: ${widget.workOrder.customerName}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.workOrder.vehicleMake} ${widget.workOrder.vehicleModel} (${widget.workOrder.vehicleLicensePlate})',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),

            // منطقة التوقيع
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'يرجى التوقيع أدناه:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[400]!, width: 2),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                    ),
                    child: sig.Signature(
                      controller: _signatureController,
                      width: double.infinity,
                      height: 300,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          _signatureController.clear();
                          setState(() => _errorMessage = null);
                        },
                        icon: const Icon(Icons.clear),
                        label: const Text('مسح'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : _saveSignature,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check),
                        label: const Text('حفظ التوقيع'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // رسالة الخطأ
            if (_errorMessage != null)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[400]!),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveSignature() async {
    if (_signatureController.isEmpty) {
      setState(() => _errorMessage = 'يرجى التوقيع قبل الحفظ');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // الحصول على صورة التوقيع
      final signatureBytes = await _signatureController.toPngBytes();

      if (signatureBytes == null) {
        throw Exception('فشل في إنشاء صورة التوقيع');
      }

      // تحويل إلى Base64
      final base64Data = _uint8ListToBase64(signatureBytes);

      // إنشاء طلب التوقيع
      final request = SignatureRequest(
        workOrderId: widget.workOrder.workOrderId,
        customerId: widget.workOrder.customerId,
        signatureData: 'data:image/png;base64,$base64Data',
        deviceType: 'mobile',
        ipAddress: '192.168.1.1', // في الواقع يجب الحصول على IP الفعلي
      );

      // إرسال التوقيع
      final deliveryService = ref.read(deliveryServiceProvider);
      final response = await deliveryService.uploadSignature(request);

      if (response.success) {
        // إظهار رسالة النجاح
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ التوقيع بنجاح'),
            backgroundColor: Colors.green,
          ),
        );

        // الانتقال إلى الخطوة التالية
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pop(context, true);
          }
        });
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      setState(() => _errorMessage = 'خطأ: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _uint8ListToBase64(Uint8List data) {
    // تحويل Uint8List إلى Base64
    // يتم استخدام مكتبة convert
    return base64Encode(data);
  }
}
