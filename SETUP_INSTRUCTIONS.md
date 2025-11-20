# 📋 تعليمات الإعداد - نظام Yaman Hybrid

## 🎯 الخيارات المتاحة

لديك 3 طرق لتشغيل المشروع:

### ✅ الطريقة 1: السكريبت التفاعلي (الأسهل) ⭐

```powershell
# افتح PowerShell من المشروع الجذري:
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# شغّل:
.\START_DOCKER_PROJECT.ps1
```

**المميزات:**
- ✅ قائمة تفاعلية سهلة
- ✅ فحص صحة تلقائي
- ✅ عرض السجلات
- ✅ بدء Flutter مباشرة
- ✅ يعمل على Windows/Mac/Linux

---

### ✅ الطريقة 2: أوامر يدوية

```powershell
# الانتقال للـ Backend
cd backend

# بدء جميع الخدمات
docker-compose up -d --build

# عرض الحالة
docker-compose ps

# عرض السجلات
docker-compose logs -f
```

**الأوامر المهمة:**
```powershell
# إيقاف الخدمات
docker-compose down

# إعادة تشغيل
docker-compose restart

# حذف كل شيء (بما في ذلك البيانات)
docker-compose down -v
```

---

### ✅ الطريقة 3: VS Code Docker Extension

1. افتح VS Code
2. ثبّت: `Docker` Extension من Microsoft
3. اختر `backend` → اضغط Right-click على `docker-compose.yml`
4. اختر: `Compose Up`

---

## 🌐 الوصول إلى الخدمات

### API Services (Swagger Documentation)

| الخدمة | المنفذ | الرابط |
|-------|--------|--------|
| 👤 User Management | 8001 | http://localhost:8001/docs |
| 🛍️ Service Catalog | 8002 | http://localhost:8002/docs |
| 📋 Work Orders | 8003 | http://localhost:8003/docs |
| 💬 Chat | 8004 | http://localhost:8004/docs |
| 🤖 AI Chatbot | 8005 | http://localhost:8005/docs |
| 📊 Reporting | 8006 | http://localhost:8006/docs |
| 🔔 Notifications | 8007 | http://localhost:8007/docs |

### Infrastructure

| الخدمة | المنفذ | الوصول |
|-------|--------|--------|
| 🚪 API Gateway | 80 | http://localhost |
| 🗄️ PostgreSQL | 5433 | localhost:5433 |
| ⚡ Redis | 6379 | localhost:6379 |

---

## 📱 تشغيل Frontend

### الخيار 1: Flutter Development

```powershell
cd frontend/yaman_hybrid_flutter_app

# تحديث التبعيات
flutter pub get

# تشغيل على الويب
flutter run -d web-server --web-port=8080

# أو على Android Emulator
flutter run -d emulator

# أو على iOS Simulator (Mac فقط)
flutter run -d iphone
```

### الخيار 2: Docker (بناء إنتاجي)

```powershell
cd backend

# إضافة خدمة Frontend
docker-compose -f docker-compose.yml -f docker-compose.frontend.yml up -d --build

# الوصول:
# http://localhost:8080
```

---

## 🗄️ إدارة قاعدة البيانات

### الدخول إلى PostgreSQL

```powershell
# دخول مباشر
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# بعض الأوامر المفيدة:
\dt              # عرض الجداول
\d table_name    # وصف جدول
SELECT * FROM users;

# الخروج:
\q
```

### النسخ الاحتياطي والاستعادة

```powershell
# النسخ الاحتياطي
docker exec yaman_postgres pg_dump -U yaman_user -d yaman_workshop_db > backup.sql

# الاستعادة
docker exec -i yaman_postgres psql -U yaman_user -d yaman_workshop_db < backup.sql
```

---

## ⚙️ تعديل الإعدادات

الملف: `backend/.env`

```env
# قاعدة البيانات
POSTGRES_DB=yaman_workshop_db
POSTGRES_USER=yaman_user
POSTGRES_PASSWORD=yaman_password123

# الأمان
SECRET_KEY=your-secret-key-32-chars-minimum
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# APIs الخارجية
OPENAI_API_KEY=sk-...
TWILIO_ACCOUNT_SID=AC...

# CORS
BACKEND_CORS_ORIGINS=["http://localhost:3000", "http://localhost:8080"]
```

**بعد التعديل:**
```powershell
docker-compose restart
```

---

## 🏥 فحص الصحة

```powershell
# من المجلد الجذري:
.\health-check.ps1

# أو يدوياً:
docker-compose -f backend/docker-compose.yml ps
curl http://localhost:8001/docs
```

---

## 🐛 استكشاف الأخطاء

### المشكلة: Error: port 8001 is already in use

```powershell
# ابحث عن العملية:
netstat -ano | findstr :8001

# أوقفها:
taskkill /PID <PID> /F

# أو غيّر المنفذ في docker-compose.yml
```

### المشكلة: Docker daemon not running

```powershell
# شغّل Docker Desktop يدويّاً
# أو على الـ CLI:
docker ps
```

### المشكلة: Containers won't start

```powershell
# تحقق من السجلات:
docker-compose logs -f

# أعد البناء:
docker-compose build --no-cache

# أو من جديد تماماً:
docker-compose down -v
docker-compose up -d --build
```

### المشكلة: خدمة معينة بطيئة

```powershell
# عرض موارد الخدمة:
docker stats yaman_user_management

# زيادة الموارد المخصصة في Docker Desktop:
# Settings → Resources → Increase CPU/Memory
```

---

## 📚 الملفات المهمة

- **🔧 Script تفاعلي**: `START_DOCKER_PROJECT.ps1`
- **🏥 فحص الصحة**: `health-check.ps1`
- **📖 دليل شامل**: `DOCKER_FULL_SETUP_GUIDE.md`
- **📖 دليل النشر**: `backend/README_DEPLOYMENT_GUIDE.md`
- **🐳 Docker Compose**: `backend/docker-compose.yml`
- **⚙️ البيئة**: `backend/.env`

---

## 🚀 الخطوات التالية

1. ✅ شغّل المشروع بـ `.\START_DOCKER_PROJECT.ps1`
2. ✅ اختبر الخدمات على http://localhost:8001/docs
3. ✅ شغّل Flutter Frontend
4. ✅ اختبر التكامل بين الواجهة والخلفية
5. ✅ ابدأ التطوير!

---

## 📞 المساعدة السريعة

| المشكلة | الحل |
|-------|------|
| لا تعرف من أين تبدأ؟ | اقرأ `QUICK_START_DOCKER.md` |
| تريد تفاصيل أكثر؟ | اقرأ `DOCKER_FULL_SETUP_GUIDE.md` |
| تريد نشر على السيرفر؟ | اقرأ `backend/README_DEPLOYMENT_GUIDE.md` |
| مشكلة في Flutter؟ | اقرأ `frontend/QUICK_START.md` |
| Docker لا يعمل؟ | شغّل `health-check.ps1` |

---

**🎉 تم الإعداد! ابدأ البدء السريع الآن!**

```powershell
.\START_DOCKER_PROJECT.ps1
```