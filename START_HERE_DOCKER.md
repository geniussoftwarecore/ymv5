# 🎯 ابدأ هنا - تشغيل Docker

## 👋 مرحباً بك!

تم إعداد نظام **Yaman Hybrid** بالكامل لتشغيله عبر **Docker**. اختر الطريقة التي تفضلها:

---

## 🚀 الخيار 1: الطريقة الأسهل (موصى به) ⭐

```powershell
# افتح PowerShell في المجلد الجذري:
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# شغّل السكريبت:
.\START_DOCKER_PROJECT.ps1

# ثم اختر: 1️⃣ Start all services
```

✅ **مميزات:**
- قائمة سهلة جداً
- إدارة كاملة للخدمات
- عرض السجلات والأخطاء
- تشغيل Flutter مباشرة

⏱️ **الوقت**: 3-5 دقائق

---

## 🎓 الخيار 2: البدء السريع (Quick Start)

اقرأ: **`QUICK_START_DOCKER.md`**

في 5 دقائق ستكون كل الخدمات تعمل!

---

## 📖 الخيار 3: الدليل الشامل

اقرأ: **`SETUP_INSTRUCTIONS.md`** أو **`DOCKER_FULL_SETUP_GUIDE.md`**

للإعدادات المتقدمة والشرح المفصل.

---

## ✅ التحقق من أن كل شيء يعمل

### الطريقة 1: عبر السكريبت
```powershell
.\START_DOCKER_PROJECT.ps1
# اختر: 4️⃣ View service status
```

### الطريقة 2: عبر المتصفح

زر هذه الروابط:
- http://localhost:8001/docs (User Management)
- http://localhost:8002/docs (Service Catalog)
- http://localhost:8003/docs (Work Orders)

### الطريقة 3: فحص الصحة
```powershell
.\health-check.ps1
```

---

## 🌐 الخدمات المتاحة

| الخدمة | المنفذ | الرابط |
|-------|--------|--------|
| 👤 User Management | 8001 | http://localhost:8001/docs |
| 🛍️ Service Catalog | 8002 | http://localhost:8002/docs |
| 📋 Work Orders | 8003 | http://localhost:8003/docs |
| 💬 Chat | 8004 | http://localhost:8004/docs |
| 🤖 AI Chatbot | 8005 | http://localhost:8005/docs |
| 📊 Reporting | 8006 | http://localhost:8006/docs |
| 🔔 Notifications | 8007 | http://localhost:8007/docs |

---

## 📱 تشغيل Flutter Frontend

```powershell
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run
```

أو من السكريبت التفاعلي:
```powershell
.\START_DOCKER_PROJECT.ps1
# اختر: 9️⃣ Start Flutter Frontend
```

---

## 🛑 إيقاف المشروع

```powershell
.\START_DOCKER_PROJECT.ps1
# اختر: 2️⃣ Stop all services
```

أو يدويّاً:
```powershell
cd backend
docker-compose down
```

---

## 🆘 في حال وجود مشكلة

### المشكلة: لا أعرف من أين أبدأ
👉 اقرأ: **QUICK_START_DOCKER.md**

### المشكلة: Docker لا يعمل
👉 شغّل: **`.\health-check.ps1`**

### المشكلة: الخدمات لا تستجيب
👉 اقرأ قسم **"استكشاف الأخطاء"** في **SETUP_INSTRUCTIONS.md**

### المشكلة: تريد معلومات تفصيلية
👉 اقرأ: **DOCKER_FULL_SETUP_GUIDE.md**

---

## 📁 الملفات المهمة

| الملف | الوصف |
|-----|-------|
| **START_DOCKER_PROJECT.ps1** | السكريبت التفاعلي (استخدمه!) |
| **QUICK_START_DOCKER.md** | بدء سريع (5 دقائق) |
| **SETUP_INSTRUCTIONS.md** | تعليمات إعداد شاملة |
| **DOCKER_FULL_SETUP_GUIDE.md** | دليل مفصل جداً |
| **health-check.ps1** | فحص صحة النظام |

---

## 🎯 خطواتك القادمة

### الآن:
```powershell
.\START_DOCKER_PROJECT.ps1
```

### بعدها:
1. اختبر الخدمات: http://localhost:8001/docs
2. شغّل Frontend: `flutter run`
3. جرّب تسجيل مستخدم جديد
4. اختبر ميزة من الميزات

---

## 💡 نصائح سريعة

- 🔄 **إعادة تشغيل خدمة**: `docker-compose restart service-name`
- 📝 **عرض السجلات**: `docker-compose logs -f`
- 🗄️ **الدخول لـ DB**: `docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db`
- ❌ **حذف الكل**: `docker-compose down -v`

---

## ✨ بعد التشغيل الناجح

- ✅ لديك 8 خدمات FastAPI تعمل
- ✅ قاعدة بيانات PostgreSQL جاهزة
- ✅ Redis cache يعمل
- ✅ API Gateway (Nginx) يعمل
- ✅ أنت جاهز للبدء في التطوير!

---

## 🎉 هذا كل شيء!

**الآن:**
```powershell
.\START_DOCKER_PROJECT.ps1
```

**ثم:**
```
اختر: 1️⃣ Start all services
```

**انتظر:** 3-5 دقائق

**استمتع!** 🚀

---

**المساعدة:**
- 📖 للأسئلة → اقرأ `SETUP_INSTRUCTIONS.md`
- 🔧 للمشاكل → شغّل `.\health-check.ps1`
- 📞 للدعم → اقرأ `DOCKER_FULL_SETUP_GUIDE.md`

---

### تم الإعداد بنجاح! ✅

ابدأ الآن:
```powershell
.\START_DOCKER_PROJECT.ps1
```