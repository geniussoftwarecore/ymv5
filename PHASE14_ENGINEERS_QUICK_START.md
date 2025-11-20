# 🔧 المرحلة 14: نظام إدارة المهندسين - دليل البدء السريع

**تاريخ الإنشاء**: يناير 2025  
**الإصدار**: Phase 14 - Complete  
**الحالة**: ✅ جاهز للاستخدام الفوري

---

## ⚡ البدء في 5 دقائق

### 1️⃣ **قاعدة البيانات** (1 دقيقة)

```bash
# تشغيل السكريبت
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < \
  database/init-scripts/16-phase14-engineers-management.sql

# التحقق من الإنشاء
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c \
  "SELECT table_name FROM information_schema.tables WHERE table_schema='public' AND table_name LIKE 'engineer%';"
```

**النتيجة المتوقعة**: 9 جداول:
- `engineer_profiles`
- `engineer_services`
- `engineer_ratings`
- `engineer_performance`
- `engineer_availability`
- `engineer_task_assignments`
- `engineer_change_logs`
- `engineer_notifications`
- `engineer_certificates`

---

### 2️⃣ **Backend - Python** (2 دقيقة)

#### التثبيت:
```bash
# نسخ الملفات إلى مجلد service_catalog
cp backend/services/service_catalog/engineer_*.py \
   backend/services/service_catalog/

# أو يدويًا انسخ:
# - engineer_models_phase14.py
# - engineer_crud_phase14.py
# - engineer_schemas_phase14.py
# - engineer_endpoints_phase14.py
```

#### تحديث `main.py`:
```python
# أضف في main.py:
from engineer_endpoints_phase14 import router as engineers_router

# سجل الـ router
app.include_router(engineers_router, prefix="/api/v1", tags=["Engineers"])
```

#### إعادة التشغيل:
```bash
docker-compose restart service_catalog

# تحقق من الصحة
docker-compose logs service_catalog | tail -20
```

---

### 3️⃣ **Frontend - Flutter** (2 دقيقة)

#### إنشاء المجلدات:
```bash
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/engineers/{
  models,
  providers,
  services,
  pages,
  widgets
}
```

#### نسخ الملفات:
```bash
# نسخ الملفات الأساسية
cp engineer_models_phase14.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/engineers/models/

cp engineer_providers_phase14.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/engineers/providers/

cp engineer_service_phase14.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/engineers/services/
```

#### تشغيل:
```bash
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run
```

---

## 📚 API الرئيسية

### استعراض المهندسين
```bash
# كل المهندسين
GET /api/v1/engineers?skip=0&limit=20

# المهندسين المتاحين
GET /api/v1/engineers/available

# أفضل الأداء
GET /api/v1/engineers/top-performers?limit=10

# بحث متقدم
GET /api/v1/engineers/search?specialization=ميكانيكا&expertise_level=expert&min_rating=4.0
```

### إنشاء مهندس
```bash
POST /api/v1/engineers
Content-Type: application/json

{
  "user_id": 1,
  "specialization": "ميكانيكا",
  "expertise_level": "intermediate",
  "experience_years": 5,
  "bio_ar": "فني ميكانيكا محترف",
  "bio_en": "Professional Mechanic"
}
```

### إدارة الخدمات
```bash
# ربط خدمة
POST /api/v1/engineers/services/assign
{
  "engineer_id": 1,
  "service_id": 5,
  "proficiency_level": "expert"
}

# ربط عدة خدمات
POST /api/v1/engineers/services/bulk-assign
{
  "engineer_id": 1,
  "service_ids": [1, 2, 3],
  "proficiency_level": "intermediate"
}

# إزالة خدمة
DELETE /api/v1/engineers/1/services/5
```

### التقييمات والأداء
```bash
# إضافة تقييم
POST /api/v1/engineers/1/ratings
{
  "engineer_id": 1,
  "customer_id": 10,
  "rating": 4.5,
  "review_ar": "خدمة ممتازة",
  "review_en": "Excellent service"
}

# الأداء
GET /api/v1/engineers/1/performance
GET /api/v1/engineers/1/performance/score
```

### المهام والتوافرية
```bash
# المهام المعينة
GET /api/v1/engineers/1/tasks
GET /api/v1/engineers/1/tasks/pending

# تحديث حالة المهمة
PUT /api/v1/engineers/1/tasks/5
{
  "status": "completed",
  "quality_feedback": "عمل متقن"
}

# الجدول الزمني
GET /api/v1/engineers/1/availability
POST /api/v1/engineers/1/availability
{
  "day_of_week": "SAT",
  "start_time": "08:00",
  "end_time": "17:00",
  "is_available": true
}
```

### الإشعارات والشهادات
```bash
# الإشعارات
GET /api/v1/engineers/1/notifications
GET /api/v1/engineers/1/notifications/unread
POST /api/v1/engineers/1/notifications/5/read

# الشهادات
GET /api/v1/engineers/1/certificates
POST /api/v1/engineers/1/certificates
{
  "engineer_id": 1,
  "certificate_name_ar": "شهادة الميكانيكا",
  "certificate_name_en": "Mechanical Certificate",
  "issue_date": "2023-01-01",
  "expiry_date": "2025-01-01"
}
```

### الإحصائيات
```bash
# إحصائيات عامة
GET /api/v1/engineers/analytics/statistics

# إحصائيات حسب التخصص
GET /api/v1/engineers/analytics/by-specialization
```

---

## 🔐 الصلاحيات (RBAC)

| الدور | الصلاحيات |
|------|---------|
| **Admin** | إنشاء/تعديل/حذف المهندسين + إدارة كاملة |
| **Supervisor** | عرض + تعديل البيانات + إدارة الخدمات |
| **Engineer** | عرض الملف الشخصي فقط |
| **Customer** | عرض وإضافة تقييمات |

---

## 📊 البيانات النموذجية

### إضافة مهندس (مثال كامل)

```bash
# الخطوة 1: إنشاء مستخدم (في خدمة المستخدمين)
POST /api/v1/auth/register
{
  "email": "ahmed@example.com",
  "full_name": "أحمد محمد",
  "password": "secure_password",
  "phone_number": "966501234567"
}
# النتيجة: {"id": 25, "user_id": 25}

# الخطوة 2: إنشاء ملف المهندس
POST /api/v1/engineers
{
  "user_id": 25,
  "specialization": "ميكانيكا محركات",
  "expertise_level": "expert",
  "experience_years": 8,
  "bio_ar": "متخصص في إصلاح محركات السيارات",
  "bio_en": "Engine repair specialist"
}

# الخطوة 3: ربط الخدمات
POST /api/v1/engineers/services/bulk-assign
{
  "engineer_id": 1,
  "service_ids": [1, 2, 3],
  "proficiency_level": "expert"
}

# الخطوة 4: ضبط التوفر
POST /api/v1/engineers/1/availability
{
  "day_of_week": "SAT",
  "start_time": "08:00",
  "end_time": "18:00",
  "is_available": true
}
```

---

## 🧪 اختبار سريع

### Curl Test:
```bash
# 1. الحصول على كل المهندسين
curl http://localhost:8001/api/v1/engineers

# 2. المهندسين المتاحين
curl http://localhost:8001/api/v1/engineers/available

# 3. البحث
curl "http://localhost:8001/api/v1/engineers/search?specialization=ميكانيكا"

# 4. الإحصائيات
curl http://localhost:8001/api/v1/engineers/analytics/statistics
```

### Postman Collection:
[تحميل مجموعة Postman →](./POSTMAN_ENGINEERS_PHASE14.json)

---

## 🔧 استكشاف الأخطاء

### "Engineer not found"
✅ تحقق من معرّف المهندس  
✅ تأكد من أن المهندس نشط (`is_active = true`)

### "Insufficient permissions"
✅ تحقق من صلاحيات المستخدم  
✅ تأكد من أن الدور له الصلاحيات المطلوبة

### خطأ في الاتصال
✅ تأكد من أن السيرفر يعمل: `docker-compose ps`  
✅ افحص السجلات: `docker-compose logs service_catalog`

### خطأ في قاعدة البيانات
✅ تحقق من الاتصال: `docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "SELECT 1"`  
✅ تأكد من تشغيل السكريبت بنجاح

---

## 📱 واجهة المستخدم (UI) - الخطوة التالية

الملفات المطلوبة لإنشاء الواجهات:
- `engineers_list_page.dart` - قائمة المهندسين
- `engineer_detail_page.dart` - تفاصيل المهندس
- `engineer_form_page.dart` - نموذج الإضافة/التعديل
- `engineer_widgets.dart` - مكونات مشتركة

---

## 📞 الدعم والمساعدة

### المستندات الإضافية:
- 📖 `PHASE14_ENGINEERS_COMPLETE.md` - التوثيق الشاملة
- 🎯 `🎯_PHASE14_FINAL_REPORT.md` - التقرير النهائي
- ✅ `✅_PHASE14_COMPLETE_SUMMARY.md` - ملخص التنفيذ

### القنوات:
- 📧 البريد الإلكتروني: support@yaman.local
- 💬 Slack: #engineers-support
- 🐛 GitHub Issues: [Create Issue](https://github.com/yaman/issues)

---

## ✨ الميزات المكتملة

✅ **إدارة المهندسين الكاملة**  
✅ **نظام التقييمات والأداء**  
✅ **إدارة المهام والتوفر**  
✅ **إدارة الشهادات**  
✅ **الإشعارات الفورية**  
✅ **تسجيل التغييرات (Audit Log)**  
✅ **الإحصائيات والتحليلات**  
✅ **دعم عربي كامل (RTL)**  
✅ **تكامل RBAC**  
✅ **معالجة الأخطاء الشاملة**

---

**🎉 المرحلة 14 جاهزة 100% للاستخدام!**

آخر تحديث: يناير 2025  
الحالة: ✅ Production Ready