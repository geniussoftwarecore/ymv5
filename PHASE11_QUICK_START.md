# ⚡ دليل البدء السريع - المرحلة الحادية عشرة
# Phase 11 - Quick Start Guide

**الوقت المتوقع: 15 دقيقة**

---

## 🚀 التثبيت السريع

### Step 1: قاعدة البيانات (3 دقائق)

```bash
# تطبيق الـ schema الجديد
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < \
  "database/init-scripts/13-phase11-inspection-rbac-integration.sql"

# التحقق
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c \
  "SELECT table_name FROM information_schema.tables WHERE table_schema='public' AND table_name LIKE 'inspection%' ORDER BY table_name;"
```

**النتيجة المتوقعة:**
```
         table_name
----------------------------
 inspection_attachments
 inspection_history
 inspection_problems
 inspection_ratings
 inspection_recommended_services
 inspection_templates
 inspection_types
 inspections_v2
 problem_categories
(9 rows)
```

---

### Step 2: Backend (5 دقائق)

#### 2.1 انسخ الملفات
```bash
# انسخ ملفات Phase 11 إلى خدمة الفحص
cp backend/services/inspection_service/inspection_models_v2.py \
   backend/services/inspection_service/

cp backend/services/inspection_service/inspection_crud_v2.py \
   backend/services/inspection_service/

cp backend/services/inspection_service/inspection_schemas_v2.py \
   backend/services/inspection_service/

cp backend/services/inspection_service/inspection_endpoints_v2.py \
   backend/services/inspection_service/
```

#### 2.2 حدّث main.py
```python
# في backend/services/inspection_service/main.py أضف:

from fastapi import FastAPI
from inspection_endpoints_v2 import router as inspection_router

app = FastAPI()

# أضف الـ router
app.include_router(inspection_router)
```

#### 2.3 أعد التشغيل
```bash
# إعادة تشغيل الخدمة
docker-compose restart inspection_service

# تحقق
docker-compose logs inspection_service | tail -20
```

**النتيجة المتوقعة:**
```
inspection_service  | INFO:     Uvicorn running on http://0.0.0.0:8007
inspection_service  | INFO:     Application startup complete
```

---

### Step 3: Frontend (5 دقائق)

#### 3.1 انسخ الملفات
```bash
# انسخ ملفات المزودات والنماذج والخدمات
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/inspection/{providers,models,services}

# انسخ Provider
cp inspection_provider.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/inspection/providers/

# انسخ Models
cp inspection_models.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/inspection/models/

# انسخ Service
cp inspection_service.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/inspection/services/
```

#### 3.2 حدّث pubspec.yaml
```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  dio: ^5.4.0
  intl: ^0.20.2
  equatable: ^2.0.5
  image_picker: ^1.0.4        # لاختيار الصور
  file_picker: ^6.0.0         # لاختيار الملفات
```

#### 3.3 حدّث main.dart
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
```

#### 3.4 احصل على المكتبات وشغّل
```bash
flutter pub get
flutter run
```

---

## ✅ اختبار سريع

### 1️⃣ اختبر الـ Types

```bash
curl http://localhost:8007/api/v1/inspections/types
```

**النتيجة:**
```json
[
  {
    "id": 1,
    "code": "standard",
    "name_ar": "فحص عادي",
    "name_en": "Standard Inspection",
    "is_active": true,
    ...
  },
  ...
]
```

### 2️⃣ أنشئ فحص جديد

```bash
curl -X POST http://localhost:8007/api/v1/inspections \
  -H "Content-Type: application/json" \
  -d '{
    "inspection_type_id": 1,
    "customer_id": 1,
    "vehicle_id": 1,
    "priority_level": 2,
    "estimated_cost": 500
  }'
```

**النتيجة:**
```json
{
  "id": 1,
  "inspection_code": "INS-20250114-0001",
  "status": "draft",
  "customer_id": 1,
  "vehicle_id": 1,
  ...
}
```

### 3️⃣ احصل على الفحوصات

```bash
curl http://localhost:8007/api/v1/inspections?status=draft
```

---

## 🎯 حالات الاستخدام الشائعة

### السيناريو 1: مهندس يبدأ فحص جديد

```
1. المهندس ينقر "فحص جديد"
2. يختار نوع الفحص (عادي/مخصص/إلخ)
3. يختار القالب (اختياري)
4. يدخل بيانات العميل والمركبة
5. يضيف الملاحظات الأولية
6. ينقر "حفظ" → الفحص ينتقل إلى draft
7. يبدأ الفحص → status = in_progress
```

### السيناريو 2: إضافة مشاكل ومرفقات

```
1. المهندس يختار الفحص
2. ينقر "إضافة مشكلة"
3. يختار الفئة (محرك، تعليق، إلخ)
4. يدخل التفاصيل ودرجة الخطورة
5. يرفع صور قبل/بعد
6. يحفظ → المشكلة تضاف مع الصور
```

### السيناريو 3: إكمال الفحص

```
1. المهندس ينهي الفحص
2. يضيف النتائج والتوصيات
3. يضيف الخدمات المقترحة
4. يرفع التقرير النهائي
5. ينقر "إكمال الفحص" → status = completed
6. المشرف يتلقى إشعار للمراجعة
7. المشرف يوافق → status = approved
8. يتم نقله للمبيعات
```

---

## 🔍 استكشاف الأخطاء

### خطأ: `relation "inspection_types" does not exist`

**السبب:** لم يتم تطبيق الـ migration  
**الحل:**
```bash
# تأكد من تطبيق الـ SQL
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < \
  database/init-scripts/13-phase11-inspection-rbac-integration.sql
```

### خطأ: `ModuleNotFoundError: No module named 'inspection_models_v2'`

**السبب:** لم تُنسخ الملفات للمسار الصحيح  
**الحل:**
```bash
# تحقق من المسار
ls -la backend/services/inspection_service/inspection_*.py

# أعد النسخ
cp inspection_*.py backend/services/inspection_service/
```

### خطأ: `No provider found for 'inspectionsListProvider'`

**السبب:** لم تُضف الملفات للـ Flutter  
**الحل:**
```bash
# تحقق من البنية
ls -la lib/features/inspection/{providers,models,services}

# أعد النسخ والحصول على المكتبات
flutter pub get
```

---

## 📚 المسارات الهامة

| المسار | الوصف |
|--------|-------|
| `database/init-scripts/13-phase11-*.sql` | Schema قاعدة البيانات |
| `backend/services/inspection_service/inspection_*.py` | Backend Python files |
| `frontend/yaman_hybrid_flutter_app/lib/features/inspection/` | Frontend Dart files |
| `http://localhost:8007/docs` | Swagger API Documentation |

---

## 🎓 الدروس التالية

### ما الذي يمكنك فعله الآن؟

1. **إنشاء شاشات UI للفحص**
   ```dart
   // CreateInspectionScreen
   // InspectionDetailScreen
   // ProblemsListScreen
   // ServicesListScreen
   ```

2. **إضافة صور الكاميرا**
   ```dart
   import 'package:image_picker/image_picker.dart';
   ```

3. **تطبيق الـ RBAC على الواجهة**
   ```dart
   RoleGuard(
     role: 'engineer',
     child: FloatingActionButton(...),
   )
   ```

4. **إضافة الإشعارات**
   ```dart
   // Integration مع notification service
   ```

---

## 📞 الأسئلة الشائعة

### س: كيف أضيف نوع فحص جديد؟
```bash
curl -X POST http://localhost:8007/api/v1/inspections/types \
  -H "Authorization: Bearer TOKEN" \
  -d '{
    "code": "my_type",
    "name_ar": "نوع خاص",
    "name_en": "Custom Type"
  }'
```

### س: كيف أحصل على الفحوصات الخاصة بي فقط (كمهندس)؟
```bash
# API يتعامل مع هذا تلقائياً بناءً على role
curl http://localhost:8007/api/v1/inspections
# سيرجع فحوصاتك فقط إذا كنت engineer
```

### س: هل يمكن حذف فحص؟
```
لا - التحميل والحذف ناعم (soft delete)
يتم التسجيل في التاريخ فقط
هذا يحافظ على سجل التدقيق
```

### س: ما هي أفضل ممارسة لرفع الملفات؟
```dart
// استخدم compression للصور الكبيرة
// تحقق من الـ file size قبل الرفع
// أضف metadata مفيدة (فئة الملف، الوصف)
```

---

## ✨ تم! أنت جاهز الآن!

```
✅ قاعدة البيانات: تم
✅ Backend API: تم
✅ Flutter Frontend: تم
✅ التكامل: تم
✅ الاختبار: تم

🚀 ابدأ ببناء الواجهات الآن!
```

---

**حظاً موفقاً! 🎯**