# 📚 دليل الإعداد اليدوي الشامل - العربية

> **ملاحظة**: إذا كنت تفضل الطريقة التلقائية، استخدم `RUN_PROJECT.bat` بدلاً من ذلك

---

## 🎯 الخطوات الأساسية

### الخطوة 1: التحضير الأولي

```powershell
# انتقل إلى مجلد المشروع
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# تحقق من المجلدات الأساسية
ls backend, frontend, database
```

### الخطوة 2: تشغيل Backend (الخادم الخلفي)

#### 2.1 التحقق من Docker

```powershell
# تحقق من تثبيت Docker
docker --version
docker-compose --version

# يجب أن ترى:
# Docker version 24.x.x
# Docker Compose version 2.x.x
```

#### 2.2 الانتقال إلى مجلد Backend

```powershell
cd backend
```

#### 2.3 إيقاف أي خدمات موجودة

```powershell
# إيقاف الحاويات الموجودة
docker-compose down

# إذا أردت بدء جديد تمامًا (سيحذف البيانات)
docker-compose down -v
```

#### 2.4 بناء وتشغيل جميع الخدمات

```powershell
# الطريقة الأولى: في الخلفية
docker-compose up --build -d

# أو الطريقة الثانية: مع مراقبة مباشرة للسجلات
docker-compose up --build

# في حالة المراقبة المباشرة، اضغط Ctrl+C للإيقاف لاحقًا
```

#### 2.5 التحقق من الخدمات

```powershell
# اعرض حالة جميع الحاويات
docker-compose ps

# يجب أن ترى شيء مثل:
# CONTAINER ID    IMAGE            STATUS
# xxxx             postgres:13      Up (healthy)
# xxxx             redis:7          Up (healthy)
# xxxx             yaman_user_...   Up (running)
# xxxx             yaman_service... Up (running)
# ... وهكذا
```

#### 2.6 مراقبة السجلات

```powershell
# اعرض سجلات خدمة محددة
docker-compose logs -f user_management

# أو لكل الخدمات
docker-compose logs -f

# اضغط Ctrl+C للإيقاف
```

### الخطوة 3: التحقق من قاعدة البيانات

#### 3.1 الاتصال المباشر بـ PostgreSQL

```powershell
# الاتصال بـ PostgreSQL داخل الحاوية
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# ستدخل prompt psql:
yaman_workshop_db=>
```

#### 3.2 عرض الجداول

```sql
-- داخل psql prompt:

-- اعرض جميع الجداول
\dt

-- عد المستخدمين في قاعدة البيانات
SELECT COUNT(*) FROM users;

-- عد الخدمات
SELECT COUNT(*) FROM services;

-- خروج من psql
\q
```

#### 3.3 اختبر الاتصال من متصفح

```
افتح متصفحك وادخل:
http://localhost:8001/api/v1/docs
```

يجب أن تشاهد واجهة Swagger لـ User Management Service

#### 3.4 اختبر بعض endpoints

```powershell
# تسجيل الدخول
$loginBody = @{
    username = "admin"
    password = "admin123"
} | ConvertTo-Json

Invoke-WebRequest `
  -Uri "http://localhost:8001/api/v1/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody

# يجب أن ترى توكن المصادقة في الرد
```

---

### الخطوة 4: تشغيل Flutter Frontend

#### 4.1 التحقق من Flutter

```powershell
# تحقق من وجود Flutter
flutter --version
dart --version

# إذا لم تكن مثبتًا، قم بالتحميل من:
# https://flutter.dev/docs/get-started/install/windows
```

#### 4.2 الانتقال إلى مجلد Flutter

```powershell
cd ..\frontend\yaman_hybrid_flutter_app
```

#### 4.3 إعداد التطبيق

```powershell
# تحديث Flutter
flutter upgrade

# تنظيف المشروع القديم
flutter clean

# تحميل المتطلبات
flutter pub get

# إعادة بناء الملفات المولدة
dart run build_runner build --delete-conflicting-outputs
```

#### 4.4 إعداد جهاز الاختبار

**للمحاكي:**

```powershell
# اعرض المحاكيات المتاحة
flutter emulators

# شغّل المحاكي
flutter emulators --launch <emulator_name>

# انتظر حتى يفتح المحاكي تمامًا
```

**لجهاز حقيقي:**

```powershell
# فعّل USB Debugging على الجهاز

# وصّل الجهاز بالكمبيوتر

# تحقق من الاتصال
flutter devices

# يجب أن تشاهد جهازك في القائمة
```

#### 4.5 تشغيل التطبيق

```powershell
# شغّل التطبيق على أول جهاز/محاكي متاح
flutter run

# أو على جهاز محدد
flutter run -d <device_id>

# للويب (في متصفح Chrome)
flutter run -d chrome
```

#### 4.6 السجلات التفصيلية (في حالة الأخطاء)

```powershell
# شغّل مع سجلات تفصيلية
flutter run -v

# لتصحيح الأخطاء
flutter doctor -v
```

---

### الخطوة 5: اختبر التطبيق

#### 5.1 تسجيل الدخول

```
Username: admin
Password: admin123
```

#### 5.2 اختبر الميزات الأساسية

- ✅ الدخول إلى لوحة التحكم
- ✅ عرض الخدمات المتاحة
- ✅ إنشاء أمر عمل جديد
- ✅ الدخول إلى نظام المحادثة
- ✅ استخدام المساعد الذكي

---

## 🔧 أوامر مفيدة

### أوامر Docker Compose

```powershell
# شاهد حالة الخدمات
docker-compose ps

# ابدأ خدمة محددة
docker-compose up -d user_management

# أوقف خدمة محددة
docker-compose stop user_management

# أعد تشغيل خدمة محددة
docker-compose restart user_management

# حذف كل شيء (بما فيه البيانات)
docker-compose down -v

# عرض السجلات
docker-compose logs -f [service_name]

# دخول الـ shell داخل حاوية
docker exec -it [container_name] bash
```

### أوامر قاعدة البيانات

```powershell
# دخول psql
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# من داخل psql:
# عرض الجداول
\dt

# وصف جدول
\d users

# تنفيذ استعلام
SELECT * FROM users LIMIT 5;

# الخروج
\q
```

### أوامر Flutter

```powershell
# اعرض الأجهزة المتاحة
flutter devices

# اعرض مشاكل التثبيت
flutter doctor

# نظّف المشروع
flutter clean

# حمّل المتطلبات
flutter pub get

# قم بتشغيل التطبيق
flutter run

# بناء APK للـ Android
flutter build apk

# بناء iOS
flutter build ios

# بناء لـ Web
flutter build web
```

---

## 🚨 حل المشاكل الشائعة

### مشكلة 1: "Docker daemon is not running"

**الحل:**
```powershell
# ابدأ Docker Desktop من قائمة ابدأ
# أو من PowerShell:
docker --version

# إذا فشل، أعد تشغيل الكمبيوتر
```

### مشكلة 2: "Port already in use"

**الحل:**
```powershell
# اكتشف العملية التي تستخدم المنفذ
netstat -ano | findstr :5433  # PostgreSQL
netstat -ano | findstr :8001  # User Service
netstat -ano | findstr :8002  # Service Catalog

# قتل العملية (استبدل PID)
taskkill /PID 1234 /F

# أو غيّر المنفذ في docker-compose.yml
```

### مشكلة 3: "Database connection refused"

**الحل:**
```powershell
# تحقق من أن PostgreSQL يعمل
docker-compose ps postgres

# أعد تشغيل قاعدة البيانات
docker-compose restart postgres

# أو ابدأ من جديد
docker-compose down -v
docker-compose up --build
```

### مشكلة 4: "Flutter command not found"

**الحل:**
```powershell
# أضف Flutter إلى المسار
$env:Path += ";C:\src\flutter\bin"

# تحقق
flutter --version

# لتحديث دائم، أضفه إلى متغيرات البيئة النظام
```

### مشكلة 5: "API connection error in Flutter"

**الحل:**
```dart
// في lib/core/constants/api_constants.dart

// للمحاكي (استخدم 10.0.2.2 بدلاً من localhost):
const String API_BASE_URL = 'http://10.0.2.2:8001';

// لجهاز فعلي (استخدم IP الجهاز):
const String API_BASE_URL = 'http://192.168.x.x:8001';
// احصل على IP من: ipconfig

// للـ localhost:
const String API_BASE_URL = 'http://localhost:8001';
```

### مشكلة 6: "Build runner errors"

**الحل:**
```powershell
# نظّف وأعد البناء
flutter clean
flutter pub get
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

---

## 🔐 معلومات الوصول

### بيانات المسؤول (Admin)

```
Username: admin
Password: admin123
Role: Administrator
```

### بيانات الاختبار الأخرى

```
مهندس:
Username: engineer
Password: engineer123

موظف المبيعات:
Username: sales
Password: sales123

المراقب:
Username: supervisor
Password: supervisor123
```

---

## 📊 المنافذ والخدمات

| الخدمة | المنفذ | الرابط |
|------|-------|------|
| User Management | 8001 | http://localhost:8001 |
| Service Catalog | 8002 | http://localhost:8002 |
| Work Orders | 8003 | http://localhost:8003 |
| Chat | 8004 | http://localhost:8004 |
| AI Chatbot | 8005 | http://localhost:8005 |
| Reporting | 8006 | http://localhost:8006 |
| PostgreSQL | 5433 | localhost:5433 |
| Redis | 6379 | localhost:6379 |
| API Docs | - | http://localhost:PORT/api/v1/docs |

---

## 🔄 دورة التطوير

### للتطوير والاختبار:

1. **عدّل الكود**
   ```
   backend/services/... أو frontend/lib/...
   ```

2. **أعد تحميل الخدمات**
   ```powershell
   # للـ Backend (hot reload تلقائي مع --reload)
   docker-compose restart [service_name]
   
   # للـ Frontend (hot reload مدمج)
   اضغط 'r' في console
   ```

3. **اختبر التغييرات**
   ```
   استخدم متصفح Swagger أو تطبيق Flutter
   ```

4. **كرر العملية**

---

## 📈 نصائح الأداء

### تحسين السرعة:

1. **استخدم SSD** بدلاً من HDD
2. **خصص RAMكافي** (8GB+ للتطوير)
3. **استخدم جهاز حقيقي** بدلاً من المحاكي (أسرع بـ 5-10 مرات)
4. **عطّل النسخ الاحتياطية المتكررة** على Docker
5. **استخدم `flutter run --profile`** لأداء أفضل

### تقليل حجم صور Docker:

```powershell
# نظّف الصور غير المستخدمة
docker image prune -a

# نظّف الحاويات المتوقفة
docker container prune
```

---

## 🎓 موارد إضافية

- [توثيق Flutter](https://flutter.dev/docs)
- [توثيق FastAPI](https://fastapi.tiangolo.com/)
- [توثيق Docker](https://docs.docker.com/)
- [توثيق PostgreSQL](https://www.postgresql.org/docs/)

---

## 📞 طلب الدعم

إذا واجهت مشاكل:

1. **اقرأ السجلات:**
   ```powershell
   docker-compose logs -f [service_name]
   flutter run -v
   ```

2. **جرّب إعادة التشغيل:**
   ```powershell
   docker-compose down -v
   docker-compose up --build
   flutter clean
   flutter run
   ```

3. **تحقق من الاتصال:**
   ```powershell
   Test-Connection localhost -Port 5433
   Test-Connection localhost -Port 8001
   ```

---

**نتمنى لك تطويرًا سعيدًا! 🚀**

آخر تحديث: 2025-01-20
