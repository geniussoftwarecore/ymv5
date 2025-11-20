# 📑 فهرس ملفات الاختبار والتشغيل
# Testing & Deployment Files Index

## 🌟 ابدأ من هنا (START HERE)

```
📄 START_HERE_TESTING.md              ← اقرأ هذا أولاً!
   └─ أسرع طريقة للبدء (2 دقيقة)
   └─ شرح الخيارات الثلاث
   └─ حسابات الاختبار الفوري
```

---

## 📚 أدلة التشغيل

### 1. الدليل السريع ⚡
```
📄 QUICK_START_TESTING.md              (10 دقائق)
   ├─ ملخص سريع 3 أسطر
   ├─ الطرق الثلاث مع أمثلة
   ├─ جدول البيانات الوهمية
   ├─ اختبار الخدمات
   ├─ استكشاف المشاكل السريع
   └─ نصائح ومعلومات إضافية
```

### 2. الدليل الشامل 📖
```
📄 RUN_WITH_DUMMY_DATA.md              (20 دقيقة)
   ├─ الخيار الأول: Docker Compose (موصى به)
   ├─ الخيار الثاني: التشغيل المحلي
   ├─ الخيار الثالث: Frontend فقط
   ├─ تفاصيل البيانات الوهمية كاملة
   ├─ بيانات تسجيل الدخول الكاملة
   ├─ استكشاف الأخطاء الشامل
   ├─ قائمة تحقق نهائية
   └─ موارد إضافية
```

### 3. ملخص الملفات 📋
```
📄 TESTING_FILES_SUMMARY.md            (5 دقائق)
   ├─ قائمة الملفات المنشأة
   ├─ ملخص البيانات المضافة
   ├─ مسارات الملفات الكاملة
   ├─ ترتيب القراءة الموصى به
   ├─ قوائم التحقق
   └─ معلومات الملفات
```

---

## 🚀 ملفات التشغيل (Startup Files)

### سكريبت PowerShell التلقائي
```
📄 START_FULL_TESTING.ps1              (~8 KB)
   ├─ تشغيل Docker Compose (الافتراضي)
   ├─ تشغيل محلي
   ├─ تشغيل Frontend فقط
   ├─ التحقق التلقائي من المتطلبات
   ├─ واجهة ملونة وسهلة
   └─ رسائل خطأ واضحة

استخدام:
  .\START_FULL_TESTING.ps1                # Docker
  .\START_FULL_TESTING.ps1 -Mode local    # محلي
  .\START_FULL_TESTING.ps1 -Mode frontend # Frontend
  .\START_FULL_TESTING.ps1 -Help          # مساعدة
```

---

## ⚙️ ملفات الإعدادات (Configuration Files)

### متغيرات البيئة
```
📄 .env.example                         (~2 KB)
   ├─ إعدادات قاعدة البيانات
   ├─ إعدادات Redis
   ├─ مفاتيح الأمان والـ JWT
   ├─ إعدادات الـ API
   ├─ مفاتيح الخدمات الخارجية
   └─ إعدادات الـ Frontend

ملاحظة: سيتم نسخها تلقائياً إلى backend/.env
```

---

## 📊 ملفات البيانات الوهمية (Dummy Data Files)

### ملف SQL شامل
```
📄 database/init-scripts/99-dummy-data.sql    (~35 KB)
   ├─ 10 مستخدمين
   │  ├─ Admin, Manager, Supervisor
   │  ├─ 3 Engineers, 1 Sales
   │  └─ 3 Customers
   │
   ├─ 10 خدمات
   │  ├─ 3 خدمات صيانة
   │  ├─ 3 خدمات إصلاح
   │  ├─ 2 خدمات غسيل
   │  └─ 2 خدمات ملحقات
   │
   ├─ 6 أوامر عمل
   │  ├─ 2 قيد التنفيذ
   │  ├─ 2 مكتملة
   │  └─ 2 قيد الانتظار
   │
   ├─ 4 سيارات
   ├─ 3 محادثات بشرية + 7 رسائل
   ├─ 3 محادثات مع AI + 6 رسائل
   ├─ 2 فحوصات
   ├─ 2 تقييمات
   ├─ 4 إحصائيات
   ├─ 4 إشعارات
   ├─ 3 أدلة رقمية
   └─ 3 عروض سعر

يتم تحميل هذا الملف تلقائياً عند بدء قاعدة البيانات
```

---

## 📍 خريطة المشروع

```
d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\
│
├── 📄 START_HERE_TESTING.md              ← ابدأ هنا!
├── 📄 QUICK_START_TESTING.md
├── 📄 RUN_WITH_DUMMY_DATA.md
├── 📄 TESTING_FILES_SUMMARY.md
├── 📄 TESTING_INDEX.md                   ← أنت هنا
│
├── 📄 .env.example                       إعدادات البيئة
├── 🔧 START_FULL_TESTING.ps1             سكريبت التشغيل
│
├── 📁 backend/
│   ├── .env                              (نسخة من .env.example)
│   ├── docker-compose.yml
│   └── services/
│       ├── user_management/
│       ├── service_catalog/
│       ├── work_order_management/
│       ├── chat/
│       ├── ai_chatbot/
│       ├── reporting/
│       ├── notifications_service/
│       └── ...
│
├── 📁 frontend/
│   └── yaman_hybrid_flutter_app/
│       ├── lib/
│       ├── pubspec.yaml
│       └── ...
│
├── 📁 database/
│   └── init-scripts/
│       ├── 01-init-database.sql
│       ├── ...
│       └── 99-dummy-data.sql             ← البيانات الوهمية!
│
└── 📁 docs/
    └── ...
```

---

## 🔄 ترتيب القراءة الموصى به

### للمستخدمين العجول (5 دقائق)
```
1. اقرأ: START_HERE_TESTING.md (2 دقيقة)
2. شغّل: START_FULL_TESTING.ps1 (3 دقائق)
3. اختبر: http://localhost:8001/docs
```

### للمستخدمين العاديين (15 دقيقة)
```
1. اقرأ: START_HERE_TESTING.md (2 دقيقة)
2. اقرأ: QUICK_START_TESTING.md (10 دقائق)
3. شغّل: START_FULL_TESTING.ps1 (3 دقائق)
```

### للمطورين والفنيين (30 دقيقة)
```
1. اقرأ: START_HERE_TESTING.md (2 دقيقة)
2. اقرأ: QUICK_START_TESTING.md (10 دقائق)
3. اقرأ: RUN_WITH_DUMMY_DATA.md (15 دقيقة)
4. اقرأ: TESTING_FILES_SUMMARY.md (5 دقائق)
5. شغّل واختبر بناءً على احتياجاتك
```

---

## 🎯 الأهداف السريعة

### إذا كنت تريد...

**... تشغيل التطبيق بأسرع وقت ⚡**
→ اقرأ: START_HERE_TESTING.md + ثم شغّل: START_FULL_TESTING.ps1

**... فهم كيفية التشغيل 🤔**
→ اقرأ: QUICK_START_TESTING.md

**... معرفة كل التفاصيل 🔍**
→ اقرأ: RUN_WITH_DUMMY_DATA.md

**... معرفة ما تم إضافته 📊**
→ اقرأ: TESTING_FILES_SUMMARY.md

**... اختبار واجهات الـ API مباشرة 🧪**
→ افتح: http://localhost:8001/docs بعد التشغيل

**... استكشاف الأخطاء 🐛**
→ اقرأ: قسم Troubleshooting في RUN_WITH_DUMMY_DATA.md

---

## 📞 حسابات الاختبار المتاحة

```
┌─────────────────────────────────────────┐
│ الحساب الأساسي (Admin)                  │
├─────────────────────────────────────────┤
│ Email: admin@yaman.com                  │
│ Password: password123                    │
│ يمكنك من: إدارة كاملة للنظام              │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ حساب عميل للاختبار                      │
├─────────────────────────────────────────┤
│ Email: customer1@email.com              │
│ Password: password123                    │
│ يمكنك من: عرض الأوامر والرسائل          │
└─────────────────────────────────────────┘

┌─────────────────────────────────────────┐
│ حساب فني للاختبار                       │
├─────────────────────────────────────────┤
│ Email: engineer1@workshop.com           │
│ Password: password123                    │
│ يمكنك من: تنفيذ أوامر العمل             │
└─────────────────────────────────────────┘

المزيد من الحسابات:
→ اقرأ: QUICK_START_TESTING.md
→ أو: RUN_WITH_DUMMY_DATA.md
```

---

## ✅ قائمة التحقق النهائية

### قبل البدء
```
☐ نسخة Windows 10 أو أحدث
☐ Docker Desktop مثبت (للطريقة الأولى)
☐ تم فتح PowerShell في مجلد المشروع الجذر
☐ الـ Ports فارغة: 5433, 6379, 8001-8007
☐ 4GB RAM متاح على الأقل
```

### بعد التشغيل
```
☐ لا توجد أخطاء في السجلات
☐ docker-compose ps تعرض جميع الخدمات كـ "Up"
☐ يمكن الوصول إلى http://localhost:8001/docs
☐ تسجيل الدخول ينجح بـ admin@yaman.com
☐ عرض قائمة المستخدمين ينجح
```

### الاختبار الشامل
```
☐ تسجيل الدخول بأدوار مختلفة
☐ عرض أوامر العمل والخدمات
☐ إرسال رسالة بين مستخدمين
☐ الاستفسار من الروبوت الذكي
☐ عرض التقارير والإحصائيات
```

---

## 🔗 الروابط السريعة

### الخدمات الأساسية
```
API Gateway:        http://localhost:80
User Service:       http://localhost:8001/docs
Service Catalog:    http://localhost:8002/docs
Work Orders:        http://localhost:8003/docs
Chat Service:       http://localhost:8004/docs
AI Chatbot:         http://localhost:8005/docs
Reporting:          http://localhost:8006/docs
Notifications:      http://localhost:8007/docs
```

### قاعدة البيانات والـ Cache
```
PostgreSQL:         localhost:5433
Redis:              localhost:6379
Database Name:      yaman_workshop_db
Database User:      yaman_user
```

---

## 📚 الملفات الأخرى ذات الصلة

في مجلد المشروع الجذر:
```
README.md                               التوثيق الرئيسي
.zencoder/rules/repo.md                معلومات الريبو
```

في مجلد Backend:
```
docker-compose.yml                     إعدادات Docker
.env                                   متغيرات البيئة (محلي)
```

في مجلد Frontend:
```
pubspec.yaml                           تكوين Flutter
lib/                                   كود الـ Frontend
```

في مجلد Database:
```
init-scripts/                          سكريبتات التهيئة
migrations/                            عمليات الـ Migration
```

---

## 💡 نصائح مهمة

1. **استخدم Docker للتطوير** - أسهل وأسرع
2. **استخدم Swagger UI للاختبار** - أفضل تجربة
3. **احفظ البيانات الوهمية** - معرّفة جيداً بـ الـ IDs
4. **استخدم نفس الحسابات دائماً** - لتسهيل الاختبار
5. **اقرأ السجلات عند المشاكل** - `docker-compose logs -f`

---

## 🎉 الآن أنت جاهز!

### الخطوة التالية:

اختر واحدة من هذه:

```
👉 الأسرع:        اقرأ START_HERE_TESTING.md ثم شغّل السكريبت
👉 السريع:        اقرأ QUICK_START_TESTING.md ثم شغّل
👉 الشامل:        اقرأ RUN_WITH_DUMMY_DATA.md ثم شغّل
👉 الفني:         اقرأ كل شيء ثم شغّل حسب احتياجاتك
```

---

**آخر تحديث:** 2025-01-15  
**الإصدار:** 1.0.0  
**الحالة:** ✅ جاهز للاستخدام الفوري  
**اللغة:** العربية + English

**🚀 ابدأ الآن! استمتع باستخدام نظام يمن الهجين! 🎊**