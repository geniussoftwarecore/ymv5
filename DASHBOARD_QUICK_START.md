# 🚀 لوحة التحكم - البدء السريع (30 ثانية)

## 📦 التثبيت والتشغيل

### 1️⃣ **إعداد قاعدة البيانات** (5 دقائق)

```bash
# أضف الملف الجديد إلى docker initialization
docker exec -i yaman_postgres psql -U postgres -d yaman_workshop < database/init-scripts/06-dashboard-analytics.sql

# أو يدويًا:
psql -U postgres -h localhost -p 5433 -d yaman_workshop -f database/init-scripts/06-dashboard-analytics.sql
```

### 2️⃣ **تشغيل Backend** (2 دقيقة)

```bash
# الذهاب إلى مجلد الخدمة
cd backend/services/user_management

# تشغيل الخادم
python -m uvicorn main:app --host 0.0.0.0 --port 8001 --reload
```

✅ الـ API جاهز على: `http://localhost:8001`  
📚 الـ Docs على: `http://localhost:8001/v1/docs`

### 3️⃣ **تشغيل Flutter App** (2 دقيقة)

```bash
# الذهاب إلى مجلد التطبيق
cd frontend/yaman_hybrid_flutter_app

# تشغيل التطبيق
flutter run
```

---

## 🔑 حسابات الاختبار

### Admin Account
```
Username: admin
Password: AdminPassword123
Role: Admin
```

### Technician Account
```
Username: engineer1
Password: EngineerPassword123
Role: Engineer
```

### Customer Account
```
Username: customer1
Password: CustomerPassword123
Role: Customer
```

---

## ✅ اختبار الـ Endpoints

### 1. تسجيل الدخول
```bash
curl -X POST http://localhost:8001/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "AdminPassword123"
  }'
```

**الرد:**
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "...",
  "user": {
    "id": 1,
    "email": "admin@yaman.com",
    "role": "Admin"
  }
}
```

---

### 2. جلب Admin Dashboard
```bash
curl -X GET http://localhost:8001/v1/dashboard/admin \
  -H "Authorization: Bearer {access_token}"
```

**الرد:**
```json
{
  "statistics": [
    {
      "title": "المستخدمون النشطون",
      "value": 5,
      "icon": "👥",
      "color": "success",
      "trend": "up",
      "trend_value": 5.2
    },
    ...
  ],
  "recent_activities": [...],
  "technician_performance": [...],
  "daily_work_orders_chart": {...},
  ...
}
```

---

### 3. جلب Technician Dashboard
```bash
curl -X GET http://localhost:8001/v1/dashboard/technician \
  -H "Authorization: Bearer {tech_token}"
```

---

### 4. جلب Customer Dashboard
```bash
curl -X GET http://localhost:8001/v1/dashboard/customer \
  -H "Authorization: Bearer {customer_token}"
```

---

## 📱 اختبار الواجهة الأمامية

### المسار:
1. شغل التطبيق
2. سجل دخولك (تلقائياً يذهب إلى Dashboard)
3. اختر دورك:
   - **Admin**: شاشة شاملة بكل الإحصائيات
   - **Engineer**: مهام اليوم وأدائك
   - **Customer**: أوامرك والفواتير

---

## 🎨 ما تراه في كل لوحة

### Admin Dashboard:
```
┌────────────────────────────────────────┐
│  مرحباً بعودتك 👋                    │
├────────────────────────────────────────┤
│  الإحصائيات الرئيسية:                 │
│  ┌──────┬──────┬──────┬──────┐       │
│  │👥 5  │📋 12 │🔍 3  │💰 ...│       │
│  └──────┴──────┴──────┴──────┘       │
├────────────────────────────────────────┤
│  أداء الفنيين:                       │
│  1. علي حسن    92.5%  ████████░      │
│  2. محمد أحمد  85.0%  ████████░      │
├────────────────────────────────────────┤
│  الأنشطة الحديثة:                    │
│  📋 أمر عمل جديد - منذ 5 دقائق      │
│  ✅ عملية دفع - منذ 1 ساعة          │
├────────────────────────────────────────┤
│  إجراءات سريعة:                      │
│  [أمر جديد] [مستخدمين] [تقارير]    │
└────────────────────────────────────────┘
```

### Technician Dashboard:
```
┌────────────────────────────────────────┐
│  صباح الخير 👋                       │
├────────────────────────────────────────┤
│  ملخص أدائك:                         │
│  المهام: 12 | مكتملة: 8 | معلقة: 4   │
├────────────────────────────────────────┤
│  مهام اليوم:                         │
│  1. صيانة محرك - الساعة 10 صباحاً   │
│  2. فحص نظام البطارية - 2 مساءً      │
├────────────────────────────────────────┤
│  المهام المعلقة:                     │
│  [⚠️ High] الإصلاح السريع - غد       │
└────────────────────────────────────────┘
```

### Customer Dashboard:
```
┌────────────────────────────────────────┐
│  أهلاً وسهلاً 👋                     │
├────────────────────────────────────────┤
│  ملخص حسابك:                         │
│  الطلبات: 5 | مكتملة: 3 | النفقات: .. │
├────────────────────────────────────────┤
│  الطلبات النشطة:                     │
│  WO-2025-001 - صيانة دورية   [في]  │
│  WO-2025-002 - إصلاح محرك    [قيد]  │
├────────────────────────────────────────┤
│  الطلبات المكتملة:                  │
│  ✅ WO-2024-050 - اكتمل أمس         │
└────────────────────────────────────────┘
```

---

## 🔍 Debugging

### Problem: No data showing up
```
✅ الحل:
1. تحقق من حالة الـ API: curl http://localhost:8001/v1/dashboard/admin
2. تحقق من التوكن: هل انتهت صلاحيته؟
3. اعد تحميل البيانات: زر الـ Refresh
4. تحقق من console logs في Flutter
```

### Problem: API returns 403 Forbidden
```
✅ الحل:
1. تأكد من login صحيح
2. تأكد من الدور (مثلاً Admin فقط يرى admin dashboard)
3. تحقق من التوكن
4. إذا لم ينجح، logout و login مجدداً
```

### Problem: Database tables not created
```
✅ الحل:
1. تحقق من ملف Migration:
   cat database/init-scripts/06-dashboard-analytics.sql

2. طبق يدويًا:
   psql -U postgres -d yaman_workshop -f database/init-scripts/06-dashboard-analytics.sql

3. تحقق من الجداول:
   psql -U postgres -d yaman_workshop -c "\dt analytics.*"
```

---

## 📊 البيانات المتوفرة الآن

✅ تتبع 7 جداول تحليلية جديدة  
✅ 4 dashboards مختلفة حسب الدور  
✅ رسوم بيانية ومخططات متقدمة  
✅ أداء الفنيين والإيرادات  
✅ الأنشطة الحديثة والإشعارات  

---

## 📈 الخطوات التالية

1. ✅ **تطبيق البيانات الحقيقية:**
   - أضف بيانات في جداول work_orders و users
   - الإحصائيات ستظهر تلقائياً

2. ✅ **تخصيص اللوحات:**
   - عدل الألوان والرسوم البيانية
   - أضف إحصائيات جديدة

3. ✅ **تطبيق الرسائل:**
   - ربط notification_logs جداول
   - عرض عدد الرسائل المرسلة

---

## 🎯 ملخص سريع

| الخطوة | الوقت | الوصف |
|------|-------|--------|
| 1. Database | 5 دقائق | تطبيق الملف الجديد |
| 2. Backend | 2 دقيقة | تشغيل الخادم |
| 3. Frontend | 2 دقيقة | تشغيل التطبيق |
| 4. Test | 5 دقائق | اختبار الـ Endpoints |
| **المجموع** | **~15 دقيقة** | |

---

## 💡 نصائح سريعة

1. **في حالة الأخطاء:** قم بـ refresh من الزر أو pull down
2. **لتحديث البيانات:** اضغط على Refresh icon في AppBar
3. **لمشاهدة جميع الأنشطة:** اضغط على "عرض الكل"
4. **للتنقل:** استخدم الأزرار السريعة في الإجراءات

---

## 📞 المزيد من المساعدة

- 📚 الدليل الكامل: `DASHBOARD_IMPLEMENTATION_COMPLETE.md`
- 🔧 المعمارية: `AUTH_SYSTEM_ARCHITECTURE.md`
- 💬 الكود معلّق بالكامل بالعربية والإنجليزية

---

**جاهز للبدء؟ 🚀**

```bash
# اتبع هذه الخطوات:
1. cd backend/services/user_management && python -m uvicorn main:app --reload
2. cd frontend/yaman_hybrid_flutter_app && flutter run
3. سجل الدخول واستمتع! 😊
```

---

✅ **النظام جاهز للاستخدام الفوري!**