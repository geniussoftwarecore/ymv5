# 🎯 ابدأ من هنا - START HERE

## مرحباً بك في نظام يمن الهجين! 👋

تم تحضير **كل شيء** لتشغيل التطبيق ببيانات وهمية فوراً.

---

## ⚡ الخيار الأسرع (2 دقيقة)

### اضغط على هذه الأزرار بالترتيب:

```powershell
# 1️⃣ افتح PowerShell وانسخ هذا الأمر:
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated
.\START_FULL_TESTING.ps1

# 2️⃣ انتظر 1-2 دقيقة ثم افتح المتصفح على:
http://localhost:8001/docs

# 3️⃣ جرب تسجيل الدخول:
البريد: admin@yaman.com
كلمة المرور: password123
```

**خلاص! 🎉 التطبيق يعمل الآن!**

---

## 📚 تريد معرفة المزيد؟

### 👉 اختر واحدة من هذه:

| الملف | المدة | الوصف |
|------|-------|--------|
| [QUICK_START_TESTING.md](./QUICK_START_TESTING.md) | 10 دقائق | بدء سريع مع 3 طرق تشغيل |
| [RUN_WITH_DUMMY_DATA.md](./RUN_WITH_DUMMY_DATA.md) | 20 دقيقة | دليل شامل وتفصيلي جداً |
| [TESTING_FILES_SUMMARY.md](./TESTING_FILES_SUMMARY.md) | 5 دقائق | ملخص الملفات والبيانات |

---

## 🚀 الطرق الثلاث لتشغيل التطبيق

### الطريقة 1️⃣: Docker (الموصى به)
**أسهل + أسرع + الأكثر أماناً**

```powershell
cd backend
docker-compose up -d
# انتظر 30 ثانية ثم افتح: http://localhost:8001/docs
```

### الطريقة 2️⃣: تشغيل محلي
**إذا كان لديك Python و PostgreSQL مثبتة**

```powershell
# شغّل كل خدمة في نافذة منفصلة
uvicorn main:app --port 8001 --reload
uvicorn main:app --port 8002 --reload
# ... إلخ
```

### الطريقة 3️⃣: Frontend فقط
**لاختبار الواجهة بدون Backend**

```powershell
cd frontend\yaman_hybrid_flutter_app
flutter run -d web
```

---

## 📊 ماذا تحتوي البيانات الوهمية؟

```
✅ 10 مستخدمين (Admin, Manager, Engineers, Customers)
✅ 10 خدمات مختلفة
✅ 6 أوامر عمل
✅ 4 سيارات
✅ 3 محادثات + 7 رسائل
✅ 3 محادثات مع AI + 6 رسائل
✅ تقييمات وإحصائيات
```

---

## 🔑 حسابات الاختبار

قم بتسجيل الدخول باستخدام أي من هذه:

```json
{
  "Admin": {
    "email": "admin@yaman.com",
    "password": "password123",
    "role": "مدير النظام"
  },
  "Customer": {
    "email": "customer1@email.com",
    "password": "password123",
    "role": "عميل"
  },
  "Engineer": {
    "email": "engineer1@workshop.com",
    "password": "password123",
    "role": "فني"
  },
  "Sales": {
    "email": "sales@workshop.com",
    "password": "password123",
    "role": "مبيعات"
  }
}
```

---

## 🎯 ماذا بعد التشغيل؟

### 1️⃣ اختبر الواجهات
```
http://localhost:8001/docs    # User Service
http://localhost:8002/docs    # Service Catalog
http://localhost:8003/docs    # Work Orders
http://localhost:8004/docs    # Chat
http://localhost:8005/docs    # AI Chatbot
http://localhost:8006/docs    # Reporting
```

### 2️⃣ جرب تسجيل الدخول
```
استخدم حساب Admin لاستكشاف كل الميزات
```

### 3️⃣ اختبر الميزات
```
✅ عرض أوامر العمل
✅ الرسائل بين المستخدمين
✅ الاستفسار من الروبوت الذكي
✅ التقارير والإحصائيات
```

---

## ⚠️ المتطلبات

### للطريقة الأولى (Docker) - ✅ الموصى به
```
✅ Docker Desktop
✅ 4GB RAM متاح
✅ Windows 10 أو أحدث
```

### للطريقة الثانية (محلي)
```
✅ Python 3.11+
✅ PostgreSQL 13+
✅ Flutter SDK (اختياري)
```

### للطريقة الثالثة (Frontend)
```
✅ Flutter SDK
```

---

## 🐛 أول مشكلة؟

### Docker لا يعمل؟
```powershell
# تأكد من أن Docker Desktop يعمل
docker --version

# إعادة تشغيل:
docker-compose down
docker-compose up -d
```

### Port مستخدم؟
```powershell
# البحث عن العملية:
netstat -ano | findstr :8001

# إيقاف العملية:
taskkill /PID <رقم> /F
```

### مزيد من المشاكل؟
اقرأ قسم "استكشاف الأخطاء" في:
- [QUICK_START_TESTING.md](./QUICK_START_TESTING.md)
- [RUN_WITH_DUMMY_DATA.md](./RUN_WITH_DUMMY_DATA.md)

---

## 📁 الملفات المهمة

| الملف | الغرض |
|------|-------|
| `START_FULL_TESTING.ps1` | سكريبت التشغيل التلقائي |
| `database/init-scripts/99-dummy-data.sql` | البيانات الوهمية |
| `.env.example` | إعدادات البيئة |
| `QUICK_START_TESTING.md` | دليل بدء سريع |
| `RUN_WITH_DUMMY_DATA.md` | دليل شامل |

---

## ✅ قائمة تحقق سريعة

قبل البدء:
- [ ] Docker مثبت (للطريقة الأولى)
- [ ] Ports فارغة (5433, 6379, 8001-8007)
- [ ] 4GB RAM متاح

بعد التشغيل:
- [ ] لا توجد أخطاء في السجلات
- [ ] يمكن الوصول إلى http://localhost:8001/docs
- [ ] تسجيل الدخول ينجح

---

## 🎉 هذا كل شيء!

أنت الآن جاهز تماماً لتشغيل واختبار التطبيق.

### البداية الآن:

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated
.\START_FULL_TESTING.ps1
```

**أو اقرأ أحد الأدلة:**
- ⚡ [دليل سريع (10 دقائق)](./QUICK_START_TESTING.md)
- 📖 [دليل شامل (20 دقيقة)](./RUN_WITH_DUMMY_DATA.md)
- 📋 [ملخص الملفات](./TESTING_FILES_SUMMARY.md)

---

## 💬 أسئلة؟

كل الإجابات في:
- السجلات: `docker-compose logs -f`
- التوثيق: أدلة README في المشروع
- الأمثلة: استخدم Swagger UI للاختبار المباشر

---

**آخر تحديث:** 2025-01-15  
**الحالة:** ✅ جاهز تماماً للبدء

**🎊 استمتع باستخدام النظام! 🎊**