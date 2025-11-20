# 🚀 Quick Start - Docker Setup (5 Minutes)

## المتطلبات الأساسية

- ✅ Docker Desktop مثبت
- ✅ PowerShell (Windows)
- ✅ المشروع متاح على الكمبيوتر

---

## الخطوات السريعة

### 1️⃣ افتح PowerShell في المشروع

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated
```

### 2️⃣ شغّل السكريبت التفاعلي

```powershell
# تشغيل السكريبت الرئيسي
.\START_DOCKER_PROJECT.ps1
```

### 3️⃣ اختر من القائمة

```
اختر: 1️⃣  🚀 Start all services
```

### 4️⃣ انتظر 3-5 دقائق 

السكريبت سيقوم بـ:
- ✅ بناء جميع صور Docker
- ✅ تشغيل جميع الحاويات
- ✅ تهيئة قاعدة البيانات
- ✅ تشغيل 8 خدمات FastAPI

---

## ✅ التحقق من أن كل شيء يعمل

```powershell
# من القائمة نفسها اختر: 4️⃣ View service status
# أو شغّل مباشرة:
docker-compose -f backend/docker-compose.yml ps
```

### أو زر هذه الروابط في المتصفح:

| الخدمة | الرابط |
|-------|--------|
| User Management | http://localhost:8001/docs |
| Service Catalog | http://localhost:8002/docs |
| Work Orders | http://localhost:8003/docs |
| Chat | http://localhost:8004/docs |
| AI Chatbot | http://localhost:8005/docs |
| Reporting | http://localhost:8006/docs |
| Notifications | http://localhost:8007/docs |

---

## 📱 تشغيل Frontend

### الخيار 1: من السكريبت
```powershell
# اختر: 9️⃣ Start Flutter Frontend
# ثم اختر الجهاز (web/android/ios)
```

### الخيار 2: يدوي
```powershell
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run
```

---

## 🛑 إيقاف المشروع

```powershell
.\START_DOCKER_PROJECT.ps1
# اختر: 2️⃣ Stop all services
```

---

## 🐛 استكشاف الأخطاء

### المشكلة: المنافذ مشغولة

```powershell
# البحث عن العملية:
netstat -ano | findstr :8001

# إيقاف العملية:
taskkill /PID <PID> /F
```

### المشكلة: الخدمات لا تستجيب

```powershell
# عرض السجلات:
.\START_DOCKER_PROJECT.ps1
# اختر: 5️⃣ View logs

# إعادة التشغيل:
.\START_DOCKER_PROJECT.ps1
# اختر: 3️⃣ Restart services
```

### المشكلة: Docker لا يعمل

```powershell
# تأكد من تشغيل Docker Desktop
docker --version
docker ps
```

---

## 📊 معلومات قاعدة البيانات

```
Host: localhost
Port: 5433
Database: yaman_workshop_db
Username: yaman_user
Password: yaman_password123
```

---

## 📚 للمزيد من المعلومات

- 📖 **دليل شامل**: `DOCKER_FULL_SETUP_GUIDE.md`
- 📖 **دليل النشر**: `backend/README_DEPLOYMENT_GUIDE.md`
- 📖 **Flutter**: `frontend/QUICK_START.md`

---

## 🆘 محتاج مساعدة؟

1. شغّل فحص الصحة:
   ```powershell
   cd backend
   ..\health-check.ps1
   ```

2. تحقق من السجلات:
   ```powershell
   docker-compose -f backend/docker-compose.yml logs -f
   ```

3. اقرأ `DOCKER_FULL_SETUP_GUIDE.md` للمزيد من الخيارات

---

**🎉 تم! النظام جاهز للاستخدام**