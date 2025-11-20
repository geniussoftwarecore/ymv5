# 🎯 المرحلة 5: نظام الفحص الأولي - دليل التنفيذ الشامل
## Inspection Service - Complete Implementation Guide

**التاريخ**: 2025
**الحالة**: ✅ مكتمل (Phase 5)
**المدة الكلية**: ~5 ساعات

---

## 📋 جدول المحتويات
1. [نظرة عامة](#نظرة-عامة)
2. [البنية المعمارية](#البنية-المعمارية)
3. [التثبيت والإعداد](#التثبيت-والإعداد)
4. [دليل الاستخدام](#دليل-الاستخدام)
5. [مرجع API](#مرجع-api)
6. [الاختبارات](#الاختبارات)
7. [استكشاف الأخطاء](#استكشاف-الأخطاء)

---

## 🎯 نظرة عامة

### الأهداف الرئيسية
✅ **نموذج فحص شامل** - جمع كل بيانات الفحص الأولي
✅ **إدارة الخدمات** - ربط الخدمات بالمهندسين
✅ **تحميل الملفات** - دعم الصور والمستندات
✅ **نقل البيانات** - نقل إلى المبيعات بسهولة
✅ **واجهة عربية 100%** - دعم RTL كامل

### المكونات
- **Backend**: FastAPI (Python 3.11+)
- **Frontend**: Flutter 3.x (Dart)
- **Database**: PostgreSQL 13+
- **State Management**: Riverpod
- **API**: RESTful with JWT Auth

---

## 🏗️ البنية المعمارية

### Backend Structure
```
inspection_service/
├── main.py                 # نقاط النهاية الرئيسية (API Routes)
├── models.py              # نماذج قاعدة البيانات (SQLAlchemy)
├── schemas.py             # مخططات التحقق (Pydantic)
├── crud.py                # عمليات قاعدة البيانات
├── database.py            # إدارة الاتصال
├── auth.py                # المصادقة والتفويض (RBAC)
├── file_handler.py        # معالجة الملفات
├── requirements.txt       # المكتبات المطلوبة
├── Dockerfile             # صورة Docker
└── test_inspection_api.py # الاختبارات
```

### Frontend Structure
```
lib/features/inspection/
├── models/
│   └── inspection_models.dart          # نماذج البيانات
├── services/
│   └── inspection_service.dart         # خدمة الاتصال بـ API
├── pages/
│   ├── inspection_page.dart            # صفحة القائمة الرئيسية
│   └── inspection_details_page.dart    # صفحة التفاصيل
└── widgets/
    ├── inspection_form_widget.dart     # نموذج إنشاء فحص
    ├── inspection_list_widget.dart     # قائمة الفحوصات
    ├── file_upload_widget.dart         # تحميل الملفات
    └── service_selection_widget.dart   # اختيار الخدمات
```

### Database Schema
```sql
├── roles                  -- الأدوار والصلاحيات
├── users                  -- المستخدمين
├── customers              -- العملاء
├── vehicles              -- المركبات
├── vehicle_brands        -- ماركات المركبات
├── vehicle_models        -- موديلات المركبات
├── services              -- الخدمات المقدمة
├── service_categories    -- فئات الخدمات
├── inspections           -- الفحوصات الرئيسية
├── inspection_services   -- ربط الفحوصات بالخدمات
├── activity_logs         -- سجل الأنشطة
└── notifications         -- الإشعارات
```

---

## 🚀 التثبيت والإعداد

### المتطلبات
- Python 3.11+
- PostgreSQL 13+
- Docker & Docker Compose
- Flutter 3.x
- Dart SDK

### خطوات التثبيت

#### 1️⃣ Backend Setup

```bash
# الدخول إلى مجلد الخدمة
cd backend/services/inspection_service

# إنشاء بيئة افتراضية
python -m venv venv
source venv/bin/activate  # Linux/Mac
venv\Scripts\activate     # Windows

# تثبيت المكتبات
pip install -r requirements.txt

# تعيين متغيرات البيئة
echo "DATABASE_URL=postgresql://user:pass@localhost:5433/yaman_workshop" > .env
echo "SECRET_KEY=your-secret-key" >> .env
echo "ALGORITHM=HS256" >> .env
```

#### 2️⃣ Database Setup

```bash
# تشغيل قاعدة البيانات
docker-compose up -d postgres

# تطبيق المخطط
psql -U yaman_user -d yaman_workshop -f database/init-scripts/08-inspection-service-complete.sql
```

#### 3️⃣ Start Backend Service

```bash
# من مجلد inspection_service
uvicorn main:app --host 0.0.0.0 --port 8008 --reload
```

#### 4️⃣ Flutter Setup

```bash
# الدخول إلى مجلد الـ Frontend
cd frontend/yaman_hybrid_flutter_app

# تحديث المكتبات
flutter pub get

# تشغيل التطبيق
flutter run

# أو بناء الـ APK
flutter build apk --release
```

---

## 📖 دليل الاستخدام

### استخدام الواجهة الرسومية (Flutter)

#### 1. فتح صفحة الفحوصات
```dart
Navigator.pushNamed(context, '/inspections');
```

#### 2. إنشاء فحص جديد
- اضغط على زر "فحص جديد" 📋
- أدخل بيانات العميل ورمز المركبة
- اختر نوع الفحص (عادي/مخصص)
- أضف الملاحظات والتوصيات
- اضغط "إنشاء الفحص" ✅

#### 3. إضافة خدمات
- اضغط على "إضافة خدمة" 🔧
- اختر الخدمة من القائمة
- حدد المهندس المسؤول
- أدخل الكمية والسعر
- اضغط "إضافة" ➕

#### 4. تحميل الملفات
- اضغط على "إضافة ملفات" 📎
- اختر الصور أو المستندات
- اضغط "تحميل الملفات" ☁️

#### 5. نقل الفحص
- اضغط على "نقل إلى المبيعات" 🚀
- تأكيد العملية
- سيتم الحفظ والنقل ✅

---

## 🔌 مرجع API

### نقاط النهاية الرئيسية

#### الفحوصات

**إنشاء فحص جديد**
```bash
POST /api/v1/inspections
Authorization: Bearer TOKEN

{
  "customer_id": 1,
  "vehicle_id": 1,
  "inspection_type": "standard",
  "priority_level": 2,
  "findings": "نتائج أولية",
  "recommendations": "التوصيات"
}

Response: 201 Created
{
  "id": 1,
  "inspection_code": "INS-20250114-00001",
  "status": "in_progress",
  "created_at": "2025-01-14T10:30:00Z"
}
```

**الحصول على قائمة الفحوصات**
```bash
GET /api/v1/inspections?status=in_progress&customer_id=1
Authorization: Bearer TOKEN

Response: 200 OK
[
  {
    "id": 1,
    "inspection_code": "INS-20250114-00001",
    "customer": {...},
    "vehicle": {...},
    "status": "in_progress"
  }
]
```

**الحصول على تفاصيل فحص**
```bash
GET /api/v1/inspections/{id}
Authorization: Bearer TOKEN

Response: 200 OK
{
  "id": 1,
  "inspection_code": "INS-20250114-00001",
  "customer": {...},
  "vehicle": {...},
  "services": [...],
  "attachments": [...]
}
```

#### الخدمات

**الحصول على قائمة الخدمات**
```bash
GET /api/v1/services?category_id=1
Authorization: Bearer TOKEN

Response: 200 OK
[
  {
    "id": 1,
    "name": "تغيير الزيت والمرشح",
    "base_price": 150,
    "estimated_duration": 30
  }
]
```

**إضافة خدمة للفحص**
```bash
POST /api/v1/inspections/{inspection_id}/services
Authorization: Bearer TOKEN

{
  "service_id": 1,
  "assigned_engineer_id": 2,
  "quantity": 1,
  "unit_price": 150
}

Response: 201 Created
```

#### الملفات

**تحميل ملف**
```bash
POST /api/v1/inspections/{inspection_id}/upload
Authorization: Bearer TOKEN
Content-Type: multipart/form-data

file: [binary file data]

Response: 200 OK
{
  "filename": "uuid_timestamp_file.pdf",
  "path": "inspections/inspection_1/uuid_timestamp_file.pdf",
  "size": 102400,
  "uploaded_at": "2025-01-14T10:30:00Z"
}
```

#### النقل

**نقل الفحص إلى المبيعات**
```bash
PUT /api/v1/inspections/{inspection_id}/transfer
Authorization: Bearer TOKEN

Response: 200 OK
{
  "id": 1,
  "status": "transferred_to_sales",
  "transferred_at": "2025-01-14T10:35:00Z"
}
```

---

## 🧪 الاختبارات

### تشغيل الاختبارات

```bash
# تثبيت مكتبات الاختبار
pip install pytest pytest-asyncio

# تشغيل جميع الاختبارات
pytest test_inspection_api.py -v

# تشغيل اختبار محدد
pytest test_inspection_api.py::TestInspections::test_create_inspection -v

# مع تقرير التغطية
pytest test_inspection_api.py --cov=. --cov-report=html
```

### نتائج الاختبارات المتوقعة

```
test_inspection_api.py::TestInspections::test_create_inspection PASSED
test_inspection_api.py::TestInspections::test_get_inspection PASSED
test_inspection_api.py::TestInspections::test_list_inspections PASSED
test_inspection_api.py::TestServices::test_add_service_to_inspection PASSED
test_inspection_api.py::TestPerformance::test_create_multiple_inspections_performance PASSED

✅ 5 passed in 2.34s
```

---

## 🐛 استكشاف الأخطاء

### خطأ: فشل الاتصال بقاعدة البيانات

```
❌ Error: (psycopg2.OperationalError) could not connect to server

الحل:
1. تحقق من تشغيل PostgreSQL: docker ps
2. تحقق من بيانات الاتصال في .env
3. تأكد من صحة اسم المستخدم وكلمة المرور
```

### خطأ: Token غير صحيح

```
❌ Error: 401 Unauthorized - Invalid token

الحل:
1. تأكد من إرسال header Authorization
2. تحقق من صحة التوكن
3. جدد التوكن إذا انتهت صلاحيته
```

### خطأ: حجم الملف يتجاوز الحد

```
❌ Error: File size exceeds limit (10MB)

الحل:
1. اختر ملفات أصغر من 10MB
2. اضغط الملفات قبل التحميل
3. حمل ملفات متعددة بدلاً من ملف واحد كبير
```

### خطأ: عدم وجود خدمات

```
❌ Error: At least one service required before transfer

الحل:
1. أضف خدمة واحدة على الأقل
2. حدد المهندس للخدمة
3. ثم جرب النقل مجدداً
```

---

## 🌍 دعم اللغة العربية

### الميزات
✅ واجهة 100% عربية
✅ RTL (Right-to-Left) الكامل
✅ تواريخ وتنسيقات عربية
✅ رسائل الخطأ بالعربية
✅ الملاحظات والتوصيات بالعربية

### مثال

```dart
// في Flutter
Directionality(
  textDirection: TextDirection.rtl,
  child: Column(
    children: [
      Text('الفحص الأولي'),  // عربي
      TextField(
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          labelText: 'أدخل الملاحظات',
        ),
      ),
    ],
  ),
)
```

---

## 📊 الإحصائيات والتقارير

### الحصول على إحصائيات

```bash
GET /api/v1/inspections/stats/summary
Authorization: Bearer TOKEN

Response:
{
  "total_inspections": 150,
  "completed_inspections": 120,
  "in_progress_inspections": 25,
  "transferred_inspections": 110
}
```

### عبء المهندس

```bash
GET /api/v1/engineers/{engineer_id}/workload
Authorization: Bearer TOKEN

Response:
{
  "engineer": {
    "id": 2,
    "first_name": "محمد",
    "last_name": "المهندس"
  },
  "assigned_services": 45,
  "completed_services": 38,
  "pending_services": 7
}
```

---

## 🔐 الأمان والصلاحيات

### الأدوار المدعومة
- **admin**: صلاحيات كاملة
- **inspector**: إنشاء وتحديث الفحوصات ✅
- **engineer**: عرض وتحديث الخدمات
- **sales**: إدارة العروض والطلبات

### مثال على الحماية

```python
@app.post("/inspections/")
async def create_inspection(
    data: InspectionCreate,
    user = Depends(require_inspector),  # التحقق من دور المفتش
    db: Session = Depends(get_db),
):
    # العملية محمية - فقط المفتشين يمكنهم الإنشاء
    ...
```

---

## 📱 متطلبات الهاتف

### Android
- الإصدار: 5.0+
- الذاكرة: 2GB+
- المساحة: 100MB

### iOS
- الإصدار: 11.0+
- الذاكرة: 2GB+
- المساحة: 100MB

---

## 🎓 أمثلة عملية

### مثال 1: إنشاء فحص كامل

```dart
final service = ref.read(inspectionServiceProvider);

// 1. إنشاء فحص
final inspection = await service.createInspection(
  CreateInspectionRequest(
    customerId: 1,
    vehicleId: 1,
    inspectionType: 'standard',
    priorityLevel: 2,
    findings: 'الزيت بحاجة لتغيير',
    recommendations: 'تغيير الزيت والمرشح',
  ),
);

// 2. إضافة خدمة
await service.addServiceToInspection(
  inspection.id,
  AddServiceRequest(
    serviceId: 1,
    assignedEngineerId: 2,
    quantity: 1,
  ),
);

// 3. تحميل ملف
await service.uploadFile(inspection.id, '/path/to/file.pdf');

// 4. نقل إلى المبيعات
await service.transferToSales(inspection.id);
```

### مثال 2: البحث والفلترة

```dart
// البحث عن فحوصات معلقة
final pending = await service.listInspections(
  status: 'in_progress',
  customerId: 1,
);

// البحث عن خدمات محددة
final services = await service.listServices(
  categoryId: 1,
);
```

---

## 📞 الدعم والمساعدة

### المشاكل الشائعة

| المشكلة | الحل |
|--------|------|
| لا توجد خدمات | تحقق من قاعدة البيانات - أضف خدمات |
| فشل التحميل | تحقق من صحة المسار والصلاحيات |
| خطأ في المصادقة | جدد الـ token أو أعد تسجيل الدخول |
| بطء الأداء | تحقق من قاعدة البيانات والفهارس |

---

## ✅ قائمة التحقق للإطلاق

- ✅ جميع الجداول مُنشأة
- ✅ API متاح على http://localhost:8008
- ✅ Flutter تطبيق يعمل
- ✅ المصادقة تعمل بشكل صحيح
- ✅ الملفات يمكن تحميلها
- ✅ الاختبارات تمر
- ✅ توثيق مكتمل
- ✅ دعم اللغة العربية 100%

---

## 🎉 الخلاصة

تم بنجاح تطوير **نظام الفحص الأولي الشامل** بـ:

✅ **Backend محترف**: FastAPI مع قاعدة بيانات قوية
✅ **Frontend سهل الاستخدام**: Flutter بـ 100% عربي
✅ **API آمن**: بمصادقة وتفويض كامل
✅ **اختبارات شاملة**: لضمان جودة العمل
✅ **توثيق كامل**: باللغة العربية والإنجليزية

---

**آخر تحديث**: 2025-01-14
**الإصدار**: 1.0.0
**الحالة**: 🟢 جاهز للإنتاج