# 🐳 دليل شامل لتشغيل نظام Yaman Hybrid بـ Docker

## المتطلبات الأساسية

✅ **تثبيت المتطلبات:**
- **Docker Desktop** (Windows/Mac): https://www.docker.com/products/docker-desktop
- **Git** (اختياري): https://git-scm.com/downloads
- متصفح حديث للوصول إلى الواجهات

### التحقق من التثبيت:
```powershell
docker --version
docker-compose --version
```

---

## 📁 بنية المشروع

```
yaman_workshop_system_updated/
├── backend/
│   ├── docker-compose.yml           # الملف الرئيسي
│   ├── docker-compose.override.yml  # إعدادات التطوير
│   ├── .env                         # متغيرات البيئة
│   ├── database/                    # سكريبتات قاعدة البيانات
│   ├── services/                    # 8 خدمات FastAPI
│   │   ├── user_management/         # 8001
│   │   ├── service_catalog/         # 8002
│   │   ├── work_order_management/   # 8003
│   │   ├── chat/                    # 8004
│   │   ├── ai_chatbot/              # 8005
│   │   ├── reporting/               # 8006
│   │   ├── notifications_service/   # 8007
│   │   └── ...
│   └── nginx/                       # API Gateway على Port 80
├── frontend/
│   └── yaman_hybrid_flutter_app/    # Flutter App
└── database/
    └── init-scripts/                # SQL Scripts
```

---

## 🚀 البدء السريع (Quick Start)

### الخطوة 1: فتح المشروع من الجذر

```powershell
# افتح PowerShell في المشروع الجذري
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# أو في VS Code:
# File → Open Folder → اختر المسار أعلاه
```

### الخطوة 2: الانتقال إلى مجلد Backend

```powershell
cd backend
```

### الخطوة 3: تشغيل جميع الخدمات

```powershell
# تشغيل جميع الحاويات في الخلفية
docker-compose up -d --build

# عرض الحالة
docker-compose ps

# عرض السجلات
docker-compose logs -f
```

---

## ✅ التحقق من أن جميع الخدمات تعمل

### الخدمات والمنافذ:

| الخدمة | المنفذ | الرابط |
|-------|--------|--------|
| **User Management** | 8001 | http://localhost:8001/docs |
| **Service Catalog** | 8002 | http://localhost:8002/docs |
| **Work Orders** | 8003 | http://localhost:8003/docs |
| **Chat** | 8004 | http://localhost:8004/docs |
| **AI Chatbot** | 8005 | http://localhost:8005/docs |
| **Reporting** | 8006 | http://localhost:8006/docs |
| **Notifications** | 8007 | http://localhost:8007/docs |
| **API Gateway (Nginx)** | 80 | http://localhost |
| **PostgreSQL** | 5433 | localhost:5433 |
| **Redis** | 6379 | localhost:6379 |

### الفحص السريع:

```powershell
# تحقق من الحاويات
docker-compose ps

# اختبر خدمة User Management
Invoke-WebRequest -Uri "http://localhost:8001/docs"

# اختبر PostgreSQL
docker exec yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT 1;"
```

---

## 🔧 الإعدادات البيئية (.env)

المسار: `backend/.env`

الإعدادات الحالية:
```env
# قاعدة البيانات
POSTGRES_DB=yaman_workshop_db
POSTGRES_USER=yaman_user
POSTGRES_PASSWORD=yaman_password123

# الأمان
SECRET_KEY=your-super-secret-key-change-in-production-minimum-32-characters-long
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# CORS
BACKEND_CORS_ORIGINS=["http://localhost:3000", "http://localhost:8080", "http://127.0.0.1:3000", "http://localhost:5173"]

# APIs الخارجية
OPENAI_API_KEY=your-openai-api-key-here
```

### لتعديل الإعدادات:
1. افتح `backend/.env`
2. عدّل القيم حسب احتياجاتك
3. أعد تشغيل الخدمات:
   ```powershell
   docker-compose down
   docker-compose up -d --build
   ```

---

## 📱 تشغيل Frontend (Flutter)

### الخيار 1: تشغيل Flutter عبر VS Code

```powershell
# في مجلد Flutter
cd frontend/yaman_hybrid_flutter_app

# تحديث التبعيات
flutter pub get

# تشغيل التطبيق (اختر الجهاز)
flutter run

# للويب:
flutter run -d web-server --web-port=8080
```

### الخيار 2: Android Emulator

```powershell
# في pubspec.yaml، تأكد أن BASE_URL صحيح:
# http://10.0.2.2:8001  (عنوان الـ host من Emulator)

flutter run -d emulator
```

### الخيار 3: Docker للـ Frontend (اختياري)

إنشاء `Dockerfile` في `frontend/yaman_hybrid_flutter_app/`:

```dockerfile
# بناء المشحوب
FROM cirrusci/flutter:stable AS builder
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web

# تقديم التطبيق
FROM nginx:alpine
COPY --from=builder /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/nginx.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

---

## 📊 إدارة البيانات

### الوصول إلى قاعدة البيانات:

```powershell
# الدخول المباشر
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# في PSQL:
\dt              # عرض الجداول
SELECT * FROM users;  # استعلام
\q               # الخروج
```

### النسخ الاحتياطي والاستعادة:

```powershell
# النسخ الاحتياطي
docker exec yaman_postgres pg_dump -U yaman_user -d yaman_workshop_db > backup.sql

# الاستعادة
docker exec -i yaman_postgres psql -U yaman_user -d yaman_workshop_db < backup.sql
```

---

## 📝 الأوامر المهمة

### عرض الحالة والسجلات:

```powershell
# حالة جميع الحاويات
docker-compose ps

# عرض سجلات خدمة محددة
docker-compose logs -f user_management
docker-compose logs -f work_order_management

# عرض آخر 50 سطر من السجلات
docker-compose logs -f --tail=50
```

### إعادة تشغيل الخدمات:

```powershell
# إعادة تشغيل خدمة واحدة
docker-compose restart user_management

# إعادة تشغيل جميع الخدمات
docker-compose restart

# إيقاف واحدة
docker-compose stop user_management

# إيقاف جميع الخدمات
docker-compose stop

# حذف جميع الحاويات
docker-compose down

# حذف كل شيء (بما في ذلك البيانات!)
docker-compose down -v
```

---

## 🐛 استكشاف الأخطاء

### المشكلة: الحاويات لا تبدأ

```powershell
# تحقق من السجلات
docker-compose logs

# أعد البناء بدون التخزين المؤقت
docker-compose build --no-cache
docker-compose up -d
```

### المشكلة: منفذ مستخدم بالفعل

```powershell
# ابحث عن العملية تحت المنفذ 8001
netstat -ano | findstr :8001

# أوقف العملية (استبدل PID)
taskkill /PID <PID> /F
```

### المشكلة: قاعدة البيانات لا تتصل

```powershell
# تحقق من صحة PostgreSQL
docker-compose exec postgres pg_isready

# أعد إنشاء قاعدة البيانات
docker-compose down -v
docker-compose up -d postgres
# انتظر 30 ثانية حتى تبدأ
```

### المشكلة: الذاكرة أو CPU عالية

```powershell
# عرض استهلاك الموارد
docker stats

# أوقف جميع الخدمات غير المستخدمة
docker-compose stop service_name
```

---

## 🔒 الأمان في الإنتاج

### تعديل الإعدادات قبل الإطلاق:

```env
# 1. غيّر كلمة السر
POSTGRES_PASSWORD=your-strong-random-password

# 2. غيّر SECRET_KEY (32+ حرف)
SECRET_KEY=your-unique-production-secret-key-minimum-32-chars

# 3. عدّل CORS للنطاقات المسموحة
BACKEND_CORS_ORIGINS=["https://yourdomain.com"]

# 4. فعّل HTTPS في Nginx
# 5. أضف متغيرات الـ API الفعلية
OPENAI_API_KEY=sk-...
TWILIO_ACCOUNT_SID=AC...
```

### بناء docker-compose للإنتاج:

```powershell
# استخدم الأوامر بدون --reload
docker-compose -f docker-compose.yml up -d

# تحقق من التحديثات الأمنية
docker images --digests

# استخدم شهادات SSL موثوقة
# اقرأ: backend/README_DEPLOYMENT_GUIDE.md
```

---

## 📚 ملفات إضافية مفيدة

- **`backend/README_DEPLOYMENT_GUIDE.md`** - دليل الإطلاق المتقدم
- **`backend/docker-compose.override.yml`** - إعدادات التطوير
- **`frontend/QUICK_START.md`** - بدء سريع للـ Flutter
- **`database/init-scripts/`** - سكريبتات التهيئة

---

## 🎯 الخطوات التالية

### بعد التشغيل:

1. ✅ زر http://localhost:8001/docs لاختبار الخدمات
2. ✅ سجّل حساب جديد عبر User Management API
3. ✅ شغّل Flutter Frontend
4. ✅ اختبر تكامل الواجهة الأمامية والخلفية

### للتطوير:

- أضف خدمات جديدة في مجلد `services/`
- أنسخ ملف `Dockerfile` من خدمة أخرى
- أضفها إلى `docker-compose.yml`
- أعد تشغيل: `docker-compose up -d --build`

---

## 📞 الدعم

إذا واجهت مشكلة:

1. تحقق من السجلات: `docker-compose logs -f`
2. أعد تشغيل الخدمة: `docker-compose restart service-name`
3. أعد البناء: `docker-compose build --no-cache`
4. افحص الإعدادات في `.env`

---

**آخر تحديث**: 2025-01-14
**الإصدار**: 1.0