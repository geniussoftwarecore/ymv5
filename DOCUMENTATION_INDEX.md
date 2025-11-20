# 📚 فهرس التوثيق الكامل - نظام إدارة ورش يمن الهجين

**آخر تحديث:** 2025-01-20

---

## 🎯 اختر نقطة البداية التي تناسبك

### 🏃 **للمستعجلين** (دقيقتان)
👉 **اقرأ:** [`START_HERE.md`](./START_HERE.md)
- أسرع طريقة ممكنة
- 3 أوامر فقط
- للبدء الفوري

### 📖 **للفضوليين** (15 دقيقة)
👉 **اقرأ:** [`QUICKSTART_LOCAL_RUN.md`](./QUICKSTART_LOCAL_RUN.md)
- شرح شامل لكل خطوة
- مع التفاصيل والتوضيحات
- معالجة المشاكل الأساسية
- نصائح مفيدة

### 🔧 **للمطورين** (30 دقيقة)
👉 **اقرأ:** [`SETUP_MANUAL_AR.md`](./SETUP_MANUAL_AR.md)
- دليل يدوي كامل
- شرح لكل أمر
- قائمة أوامر مرجعية
- دورة التطوير
- أفضل الممارسات

### 🚨 **إذا واجهت مشكلة**
👉 **اقرأ:** [`TROUBLESHOOTING_GUIDE.md`](./TROUBLESHOOTING_GUIDE.md)
- حل المشاكل الشائعة
- فهرس منظم
- خطوات خطوة
- قائمة تحقق سريعة

### ✅ **ملخص شامل**
👉 **اقرأ:** [`LOCAL_DEPLOYMENT_COMPLETE.md`](./LOCAL_DEPLOYMENT_COMPLETE.md)
- جميع الملفات المتاحة
- بيانات الاختبار
- الهيكل الكامل
- خطوات البدء الموصى بها

---

## 🛠️ أدوات التشغيل التلقائية

### 1. **RUN_PROJECT.bat** - واجهة رسومية سهلة
```powershell
# افتح في PowerShell:
.\RUN_PROJECT.bat

# ستظهر قائمة بخيارات:
# 1. تشغيل كامل
# 2. Backend فقط
# 3. Flutter فقط
# 4. إيقاف
# 5. حذف وبدء جديد
```

### 2. **RUN_PROJECT_WINDOWS.ps1** - سكريبت ذكي
```powershell
# تشغيل كامل
powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1

# Backend فقط
powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -SkipFlutter

# بدء نظيف
powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -CleanStart

# إيقاف فقط
powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -StopOnly
```

---

## 📁 هيكل الملفات الجديدة

```
📂 yaman_workshop_system_updated/
├── 🟢 START_HERE.md                      ⭐ ابدأ من هنا!
├── 🔵 QUICKSTART_LOCAL_RUN.md            📋 الدليل الشامل
├── 🟣 SETUP_MANUAL_AR.md                 🔧 الدليل اليدوي
├── 🟠 TROUBLESHOOTING_GUIDE.md           🔨 حل المشاكل
├── 🔴 LOCAL_DEPLOYMENT_COMPLETE.md       ✅ ملخص شامل
├── 📚 DOCUMENTATION_INDEX.md             📖 هذا الملف
│
├── ⚙️ RUN_PROJECT.bat                    🎯 تشغيل سهل
├── ⚙️ RUN_PROJECT_WINDOWS.ps1            🔧 سكريبت ذكي
│
├── 📂 backend/
│   ├── docker-compose.yml
│   ├── .env
│   └── services/
│       ├── user_management/
│       ├── service_catalog/
│       ├── work_order_management/
│       ├── chat/
│       ├── ai_chatbot/
│       ├── reporting/
│       ├── inspection_service/
│       ├── notifications_service/
│       ├── delivery_service/
│       ├── guidance/
│       └── quotes_service/
│
├── 📂 frontend/
│   └── yaman_hybrid_flutter_app/
│       ├── lib/
│       ├── pubspec.yaml
│       └── assets/
│
└── 📂 database/
    ├── init-scripts/
    ├── migrations/
    └── backups/
```

---

## 🚀 سيناريوهات التشغيل المختلفة

### السيناريو 1: بدء كامل (موصى به)
```powershell
# استخدم السكريبت:
.\RUN_PROJECT.bat
# اختر: 1 (تشغيل كامل)
```

### السيناريو 2: تطوير Backend فقط
```powershell
cd backend
docker-compose up --build
# في نافذة أخرى: docker-compose logs -f
```

### السيناريو 3: تطوير Frontend فقط
```powershell
cd frontend\yaman_hybrid_flutter_app
flutter run
```

### السيناريو 4: بدء نظيف (حذف البيانات)
```powershell
.\RUN_PROJECT.bat
# اختر: 5 (حذف والبدء من جديد)
```

### السيناريو 5: إيقاف الخدمات
```powershell
cd backend
docker-compose down
# أو للحذف الكامل:
docker-compose down -v
```

---

## 📊 خارطة الطريق التعليمية

### المرحلة 1: التحضير (10 دقائق)
1. ✅ تثبيت Docker Desktop
2. ✅ تثبيت Flutter SDK
3. ✅ تحضير الجهاز

### المرحلة 2: التشغيل الأول (30 دقيقة)
1. ✅ تشغيل Backend
2. ✅ انتظار تهيئة قاعدة البيانات
3. ✅ تشغيل Flutter
4. ✅ اختبار بيانات الدخول

### المرحلة 3: الاستكشاف (60 دقيقة)
1. ✅ تسجيل الدخول
2. ✅ استكشاف الشاشات المختلفة
3. ✅ اختبار الميزات
4. ✅ قراءة الكود

### المرحلة 4: التطوير (مستمر)
1. ✅ عدّل الكود
2. ✅ hot reload
3. ✅ اختبر التغييرات
4. ✅ كرر

---

## 🎓 الملفات المرجعية

### توثيق النظام
- [`backend/README_DEPLOYMENT_GUIDE.md`](./backend/README_DEPLOYMENT_GUIDE.md) - دليل النشر
- [`backend/PROJECT_STATUS_REPORT.md`](./backend/PROJECT_STATUS_REPORT.md) - حالة المشروع
- [`.zencoder/rules/repo.md`](./.zencoder/rules/repo.md) - معلومات المستودع

### ملفات الإعداد
- [`backend/.env`](./backend/.env) - متغيرات البيئة
- [`backend/docker-compose.yml`](./backend/docker-compose.yml) - إعدادات Docker
- [`frontend/yaman_hybrid_flutter_app/pubspec.yaml`](./frontend/yaman_hybrid_flutter_app/pubspec.yaml) - حزم Flutter

---

## 🔐 بيانات الاختبار

### بيانات الدخول الافتراضية

| الدور | المستخدم | كلمة المرور |
|------|---------|-----------|
| مسؤول | admin | admin123 |
| مهندس | engineer | engineer123 |
| موظف مبيعات | sales | sales123 |
| مراقب | supervisor | supervisor123 |

---

## 🌐 نقاط الوصول المتاحة

| الخدمة | المنفذ | الرابط |
|------|-------|------|
| User Management API | 8001 | http://localhost:8001/api/v1/docs |
| Service Catalog API | 8002 | http://localhost:8002/api/v1/docs |
| Work Orders API | 8003 | http://localhost:8003/api/v1/docs |
| Chat API | 8004 | http://localhost:8004/api/v1/docs |
| AI Chatbot API | 8005 | http://localhost:8005/api/v1/docs |
| Reporting API | 8006 | http://localhost:8006/api/v1/docs |
| PostgreSQL DB | 5433 | localhost:5433 |
| Redis Cache | 6379 | localhost:6379 |

---

## ✅ قائمة تحقق ما قبل البدء

- [ ] Docker Desktop مثبت
- [ ] Flutter SDK مثبت
- [ ] Android Studio مع محاكي (أو جهاز متصل)
- [ ] RAM: 8GB على الأقل
- [ ] مساحة تخزين: 20GB على الأقل
- [ ] اتصال إنترنت جيد

---

## 🆘 الدعم السريع

### إذا كان البدء بطيئًا:
```powershell
# استخدم جهاز حقيقي بدلاً من المحاكي (أسرع بـ 5-10 مرات)
flutter run -d <device_id>
```

### إذا حدث خطأ:
```powershell
# اقرأ السجلات
docker-compose logs -f

# أعد التشغيل
docker-compose down -v
docker-compose up --build
```

### للمزيد من المساعدة:
👉 اقرأ [`TROUBLESHOOTING_GUIDE.md`](./TROUBLESHOOTING_GUIDE.md)

---

## 📚 مراجع خارجية

- [Flutter Documentation](https://flutter.dev/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Docker Documentation](https://docs.docker.com/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Riverpod Documentation](https://riverpod.dev/)

---

## 🎯 الخطوات التالية

بعد تشغيل المشروع بنجاح:

1. **استكشاف الواجهة:** جرّب جميع الشاشات والميزات
2. **قراءة الكود:** اقرأ البنية وفهم المعمارية
3. **محاولة التطوير:** عدّل بعض الأشياء البسيطة
4. **التعمق:** اقرأ التوثيق الكاملة للـ frameworks

---

## 💾 أوامر مفيدة سريعة

### Docker:
```powershell
docker-compose ps              # شاهد الحاويات
docker-compose logs -f         # شاهد السجلات
docker-compose up --build      # ابدأ مع البناء
docker-compose down            # أوقف
docker-compose down -v         # أوقف وامسح البيانات
```

### Flutter:
```powershell
flutter doctor                 # فحص التثبيت
flutter devices                # اعرض الأجهزة
flutter run                    # شغّل التطبيق
flutter clean                  # نظّف
flutter pub get                # حمّل المتطلبات
```

### PostgreSQL:
```powershell
# دخول قاعدة البيانات
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# من داخل psql:
\dt                            # اعرض الجداول
\l                             # اعرض قواعس البيانات
SELECT * FROM users;           # استعلام
\q                             # خروج
```

---

## 📋 الملفات المتاحة في مشروعك

### الملفات الرئيسية للتوثيق (جديدة):
- ✅ `START_HERE.md` - البدء السريع
- ✅ `QUICKSTART_LOCAL_RUN.md` - دليل شامل
- ✅ `SETUP_MANUAL_AR.md` - دليل يدوي
- ✅ `TROUBLESHOOTING_GUIDE.md` - حل المشاكل
- ✅ `LOCAL_DEPLOYMENT_COMPLETE.md` - ملخص شامل
- ✅ `DOCUMENTATION_INDEX.md` - هذا الملف

### أدوات التشغيل (جديدة):
- ✅ `RUN_PROJECT.bat` - واجهة سهلة
- ✅ `RUN_PROJECT_WINDOWS.ps1` - سكريبت ذكي

---

## 🎉 مبروك!

لقد أعددنا كل شيء لتشغيل المشروع محليًا!

### ابدأ الآن:

**الخطوة 1:** افتح PowerShell في مجلد المشروع
```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated
```

**الخطوة 2:** شغّل السكريبت
```powershell
.\RUN_PROJECT.bat
```

**الخطوة 3:** اختر الخيار الأول وانتظر!

---

**التحديث الأخير:** 2025-01-20  
**الحالة:** ✅ جاهز للاستخدام  
**الإصدار:** v1.0.0

---

> **ملاحظة:** جميع الملفات توثيقية شاملة وجاهزة للاستخدام. إذا واجهت أي استفسار، استرجع الملف المناسب من القائمة أعلاه.
