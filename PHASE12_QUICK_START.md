# 🚀 Phase 12: البدء السريع
# Quick Start Guide - Work Orders System

## ⚡ 5 دقائق فقط للبدء!

---

## 1️⃣ قاعدة البيانات (1 دقيقة)

```bash
# تطبيق Schema
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < \
  database/init-scripts/14-phase12-work-orders-enhanced.sql

# التحقق
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c \
  "SELECT table_name FROM information_schema.tables WHERE table_schema='work_orders_phase12';"
```

✅ يجب أن ترى 5 جداول: `subtasks`, `signatures`, `subtask_status_history`, `work_order_state_history`, `work_order_inspections`

---

## 2️⃣ Backend Setup (2 دقيقة)

### نسخ الملفات:
```bash
cp backend/services/work_order_management/work_order_models_phase12.py \
   backend/services/work_order_management/
cp backend/services/work_order_management/work_order_crud_phase12.py \
   backend/services/work_order_management/
cp backend/services/work_order_management/work_order_schemas_phase12.py \
   backend/services/work_order_management/
cp backend/services/work_order_management/work_order_endpoints_phase12.py \
   backend/services/work_order_management/
```

### تحديث `main.py`:
```python
# في main.py (work_order_management service)
from work_order_endpoints_phase12 import router as phase12_router

app.include_router(phase12_router)
```

### إعادة تشغيل:
```bash
docker-compose restart work_order_management
```

✅ تحقق من: `http://localhost:8003/docs`

---

## 3️⃣ Frontend Setup (1 دقيقة)

### نسخ الملفات:
```bash
# Models
cp frontend/yaman_hybrid_flutter_app/lib/features/work_orders/models/work_order_models_phase12.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/work_orders/models/

# Providers
cp frontend/yaman_hybrid_flutter_app/lib/features/work_orders/providers/work_order_providers_phase12.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/work_orders/providers/

# Services
cp frontend/yaman_hybrid_flutter_app/lib/features/work_orders/services/work_order_service_phase12.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/work_orders/services/
```

### تحديث في `pubspec.yaml`:
```yaml
dependencies:
  equatable: ^2.0.0
  web_socket_channel: ^2.4.0  # للـ WebSocket
```

### تشغيل:
```bash
flutter pub get
flutter clean && flutter pub get
flutter run
```

---

## 🧪 اختبار سريع

### 1. إنشاء مهمة فرعية

```bash
curl -X POST http://localhost:8003/api/v1/work-orders/1/subtasks \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "title": "فحص المحرك",
    "description": "فحص شامل للمحرك",
    "assigned_to": 5,
    "due_date": "2025-02-15T17:00:00Z",
    "priority": "High",
    "estimated_duration": 120
  }'
```

### 2. الحصول على المهام:

```bash
curl http://localhost:8003/api/v1/work-orders/1/subtasks \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### 3. تحديث الحالة:

```bash
curl -X PATCH http://localhost:8003/api/v1/work-orders/subtasks/1/status \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "new_status": "Completed",
    "reason": "تم الانتهاء",
    "actual_duration": 90
  }'
```

### 4. إنشاء توقيع:

```bash
curl -X POST http://localhost:8003/api/v1/work-orders/1/signatures \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "signer_role": "Supervisor",
    "signature_type": "Completion",
    "signature_image_url": "base64_encoded_image_here"
  }'
```

---

## 📱 استخدام في Flutter

### الحصول على المهام:
```dart
final subtasks = await ref.read(workOrderSubtasksProvider(workOrderId).future);
```

### إنشاء مهمة:
```dart
final newSubtask = await ref.read(
  createSubtaskActionProvider((workOrderId, data)).future
);
```

### تحديث الحالة:
```dart
final updated = await ref.read(
  updateSubtaskStatusActionProvider((subtaskId, data)).future
);
```

### الاستماع للتحديثات الحية:
```dart
final wsStream = workOrderService.connectToWebSocket(workOrderId, userId);
wsStream.listen((message) {
  print('Update: ${message.type} - ${message.action}');
});
```

---

## 🔐 الصلاحيات المطلوبة (RBAC)

تأكد من أن المستخدم لديه هذه الصلاحيات:

```
✓ view_work_orders      - لعرض أوامر العمل
✓ manage_subtasks       - لإنشاء وتحديث المهام
✓ sign_work_orders      - لإنشاء التوقيعات
✓ view_signatures       - لعرض التوقيعات
```

---

## 📊 التحقق من التثبيت

```python
# في Backend (اختياري)
python -c "
from work_order_models_phase12 import Subtask, Signature
from work_order_crud_phase12 import SubtasksCRUD, SignaturesCRUD
print('✅ Models imported successfully')
print('✅ CRUD classes loaded')
"
```

---

## 🆘 Troubleshooting

### خطأ في قاعدة البيانات:
```bash
# تحقق من الجداول
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c \
  "SELECT * FROM work_orders_phase12.subtasks LIMIT 1;"
```

### خطأ في API:
```bash
# تحقق من الـ logs
docker-compose logs work_order_management | tail -50
```

### مشكلة في WebSocket:
```dart
// في Flutter
final wsStream = workOrderService.connectToWebSocket(workOrderId, userId);
wsStream.onError((error) => print('WS Error: $error'));
```

---

## 📚 الملفات المهمة

| الملف | الوصف |
|-----|-------|
| `14-phase12-work-orders-enhanced.sql` | قاعدة البيانات |
| `work_order_models_phase12.py` | نماذج SQLAlchemy |
| `work_order_crud_phase12.py` | عمليات CRUD |
| `work_order_endpoints_phase12.py` | API Endpoints |
| `work_order_models_phase12.dart` | نماذج Dart |
| `work_order_providers_phase12.dart` | Riverpod Providers |
| `work_order_service_phase12.dart` | HTTP & WebSocket |

---

## ✅ النقاط الرئيسية

1. **المهام الفرعية**: تقسيم أمر العمل إلى مهام مع تتبع كامل
2. **التوقيعات**: التوقيع الرقمي من الإشراف والعميل
3. **WebSocket**: تحديثات فورية لجميع المستخدمين
4. **RBAC**: تحكم كامل بالصلاحيات
5. **الفحوصات**: ربط نتائج الفحص بأوامر العمل

---

## 🎯 الخطوات التالية

- [ ] اختبار جميع الـ endpoints
- [ ] تطبيق الواجهة الأمامية (UI)
- [ ] اختبار WebSocket في الإنتاج
- [ ] تدريب المستخدمين
- [ ] الانتقال للمرحلة 13

---

**🎉 هذا كل ما تحتاجه للبدء! استمتع! 🎉**