# 🚀 Phase 15: نظام إدارة المبيعات - دليل البدء السريع

## ⚡ البدء في 5 دقائق

### 1️⃣ تطبيق قاعدة البيانات (1 دقيقة)

```bash
# قم بتشغيل السكريبت الخاص بقاعدة البيانات
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < \
  database/init-scripts/17-phase15-sales-management.sql
```

**ما سيتم إنشاؤه:**
- ✅ 8 جداول رئيسية للمبيعات والدفع
- ✅ 3 Views محسّنة للتحليلات
- ✅ 3 Functions برمجية متقدمة
- ✅ 3 Triggers تلقائية للتدقيق
- ✅ 15+ Indexes لتحسين الأداء

---

### 2️⃣ نسخ ملفات Backend (1 دقيقة)

```bash
# انتقل إلى مجلد الخدمات
cd backend/services/service_catalog/

# انسخ ملفات المرحلة 15
cp sales_models_phase15.py sales_crud_phase15.py \
   sales_schemas_phase15.py sales_endpoints_phase15.py ./

# تحديث main.py لتضمين الـ router الجديد
# أضف السطور التالية في main.py:
# from sales_endpoints_phase15 import router as sales_router
# app.include_router(sales_router)
```

---

### 3️⃣ تشغيل Backend (1 دقيقة)

```bash
# من مجلد المشروع الرئيسي
docker-compose restart service_catalog

# تحقق من الصحة
curl http://localhost:8002/api/v1/sales/health
```

**النتيجة المتوقعة:**
```json
{
  "status": "healthy",
  "service": "Sales Management Service Phase 15",
  "timestamp": "2025-01-14T10:30:00"
}
```

---

### 4️⃣ نسخ ملفات Frontend (1 دقيقة)

```bash
# انتقل إلى مجلد الميزات
cd frontend/yaman_hybrid_flutter_app/lib/features/

# أنشئ مجلد sales إذا لم يكن موجوداً
mkdir -p sales/{models,services,providers}

# انسخ الملفات
cp sales_models_phase15.dart sales/models/
cp sales_providers_phase15.dart sales/providers/
cp sales_service_phase15.dart sales/services/
```

---

### 5️⃣ تحديث Dependencies (1 دقيقة)

```bash
# تأكد من وجود الحزم المطلوبة في pubspec.yaml
flutter pub get

# تشغيل البرنامج
flutter run
```

---

## 📊 اختبار API السريع

### إنشاء عملية بيع

```bash
curl -X POST http://localhost:8001/api/v1/sales/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "customer_id": 1,
    "service_id": 1,
    "base_price": 500,
    "engineer_id": 1,
    "sale_priority": "normal",
    "description_ar": "خدمة إصلاح شاملة",
    "description_en": "Complete repair service"
  }'
```

### تطبيق خصم

```bash
curl -X POST http://localhost:8001/api/v1/sales/discounts/apply \
  -H "Content-Type: application/json" \
  -d '{
    "discount_code": "SUMMER20",
    "amount": 500,
    "quantity": 1
  }'
```

### تسجيل دفع

```bash
curl -X POST http://localhost:8001/api/v1/sales/orders/1/payments \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "payment_method_id": 1,
    "amount": 500,
    "reference_number": "TXN-12345"
  }'
```

### الحصول على التحليلات

```bash
curl -X GET http://localhost:8001/api/v1/sales/analytics/summary \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 🎯 الميزات الرئيسية

### 1. نظام الخصومات المتقدم
- ✅ خصومات بنسبة مئوية أو مبالغ ثابتة
- ✅ خصومات تدريجية حسب الكمية
- ✅ تحديد حد أقصى للخصم
- ✅ تتبع استخدام الخصومات

### 2. إدارة الدفع المرنة
- ✅ طرق دفع متعددة (نقد، بطاقات، تحويل بنكي)
- ✅ خطط تقسيط قابلة للتخصيص
- ✅ تتبع الدفعات الجزئية
- ✅ رسوم معاملات ديناميكية

### 3. إدارة أوامر المبيعات
- ✅ CRUD عمليات كاملة
- ✅ تغيير الحالة تلقائياً
- ✅ إلغاء آمن مع تتبع السبب
- ✅ تاريخ شامل للتغييرات

### 4. التحليلات والتقارير
- ✅ ملخص المبيعات اليومي
- ✅ إحصائيات بحسب المهندس
- ✅ إحصائيات بحسب الخدمة
- ✅ معدل التحويل والأداء

### 5. خط أنابيب المبيعات
- ✅ تتبع الفرص من العميل إلى البيع
- ✅ 6 مراحل للمبيعات
- ✅ احتمالية التحويل
- ✅ جدولة المتابعات

---

## 📋 API Endpoints الرئيسية

### 🛒 المبيعات
| الطريقة | المسار | الوصف |
|--------|-------|--------|
| POST | `/sales/orders` | إنشاء طلب جديد |
| GET | `/sales/orders` | قائمة الطلبات |
| GET | `/sales/orders/{id}` | تفاصيل الطلب |
| PUT | `/sales/orders/{id}` | تحديث الطلب |
| POST | `/sales/orders/{id}/cancel` | إلغاء الطلب |

### 💳 الدفع
| الطريقة | المسار | الوصف |
|--------|-------|--------|
| POST | `/sales/orders/{id}/payments` | تسجيل دفع |
| GET | `/sales/orders/{id}/payments` | الدفعات |
| GET | `/sales/orders/{id}/installments` | جدول التقسيط |

### 🎟️ الخصومات
| الطريقة | المسار | الوصف |
|--------|-------|--------|
| GET | `/sales/discounts` | الخصومات المتاحة |
| POST | `/sales/discounts/apply` | تطبيق خصم |

### 📊 التحليلات
| الطريقة | المسار | الوصف |
|--------|-------|--------|
| GET | `/sales/analytics/summary` | ملخص المبيعات |
| GET | `/sales/analytics/daily-metrics` | مقاييس يومية |
| GET | `/sales/analytics/by-engineer` | إحصائيات المهندسين |
| GET | `/sales/analytics/by-service` | إحصائيات الخدمات |

---

## 🔐 الصلاحيات المطلوبة

يجب أن يمتلك المستخدم الصلاحيات التالية:

| الصلاحية | الدور |
|---------|------|
| `sales_view` | Admin, Sales, Supervisor |
| `sales_create` | Admin, Sales |
| `sales_update` | Admin, Sales, Supervisor |
| `sales_delete` | Admin |
| `payment_view` | Admin, Sales, Supervisor |
| `payment_create` | Admin, Sales |
| `sales_view_analytics` | Admin, Supervisor |
| `discount_create` | Admin |

---

## 🌍 الدعم متعدد اللغات

جميع الرسائل والواجهات مترجمة:

- ✅ العربية (RTL كامل)
- ✅ الإنجليزية
- ✅ رسائل الأخطاء بكلا اللغتين
- ✅ تواريخ وأرقام بالصيغة المحلية

---

## ⚙️ إعدادات متقدمة

### تخصيص رسوم المعاملات

```python
# في sales_crud_phase15.py
# تحديث الدالة _record_payment لتعديل الرسوم
```

### إضافة طريقة دفع جديدة

```sql
INSERT INTO payment_methods (
  method_name_ar, method_name_en, method_code,
  transaction_fee_percentage
) VALUES (
  'محفظة أبل', 'Apple Pay', 'applepay', 1.5
);
```

### تحديث سعر الفائدة للتقسيط

```sql
UPDATE installment_plans 
SET interest_rate = 3.5 
WHERE id = 3;
```

---

## 🐛 استكشاف الأخطاء

### الخطأ: PERMISSION_DENIED

✅ **الحل:** تأكد من أن المستخدم لديه الصلاحيات المطلوبة في RBAC

### الخطأ: ORDER_NOT_FOUND

✅ **الحل:** تحقق من معرّف الطلب - تأكد من وجوده

### الخطأ: DISCOUNT_EXPIRED

✅ **الحل:** تحقق من تاريخ انتهاء صلاحية الخصم

### الخطأ: INSUFFICIENT_AMOUNT

✅ **الحل:** المبلغ أقل من الحد الأدنى للخصم

---

## ✅ قائمة التحقق

- [ ] تم تشغيل سكريبت قاعدة البيانات
- [ ] تم نسخ ملفات Backend
- [ ] تم تحديث main.py مع router جديد
- [ ] تم إعادة تشغيل الخدمة
- [ ] تم نسخ ملفات Frontend
- [ ] تم تشغيل `flutter pub get`
- [ ] تم التحقق من health check
- [ ] تم اختبار إنشاء طلب

---

## 📞 الدعم والمساعدة

للمزيد من المعلومات، راجع الملفات التالية:

- 📖 `PHASE15_SALES_COMPLETE.md` - التوثيق الشاملة
- 🎯 `PHASE15_SALES_FINAL_REPORT.md` - التقرير النهائي
- 💻 ملفات المصدر في المسارات المشار إليها أعلاه

---

**✨ تم إنجاز Phase 15 بنجاح! 🎉**

**التاريخ:** 2025-01-14  
**الإصدار:** 1.0.0  
**الحالة:** ✅ جاهز للإنتاج