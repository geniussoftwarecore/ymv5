# 🔧 دليل استكشاف الأخطاء وحلولها

## الفهرس السريع

- [مشاكل Docker](#docker)
- [مشاكل قاعدة البيانات](#database)
- [مشاكل FastAPI Backend](#backend)
- [مشاكل Flutter Frontend](#flutter)
- [مشاكل الاتصال بين الطبقات](#connectivity)
- [مشاكل الأداء](#performance)

---

## 🐳 مشاكل Docker {#docker}

### ❌ خطأ: "Docker is not installed"

**الأعراض:**
```
docker: command not found
Docker is not installed or not in PATH
```

**الحل:**
```powershell
# 1. تحميل Docker Desktop
# من: https://www.docker.com/products/docker-desktop/

# 2. تثبيت Docker Desktop
# - انقر على ملف التثبيت
# - اتبع الخطوات

# 3. أعد تشغيل الكمبيوتر

# 4. تحقق من التثبيت
docker --version
# يجب أن ترى: Docker version 24.x.x
```

---

### ❌ خطأ: "Docker daemon is not running"

**الأعراض:**
```
Cannot connect to the Docker daemon
Is the docker daemon running?
```

**الحل:**
```powershell
# 1. افتح Docker Desktop من قائمة البرامج

# 2. أو من PowerShell:
Start-Process "C:\Program Files\Docker\Docker\Docker.exe"

# 3. انتظر حتى يكتمل التحميل (شاهد الرمز في Taskbar)

# 4. تحقق من التشغيل
docker ps
# إذا كان يعمل، ستحصل على قائمة الحاويات
```

---

### ❌ خطأ: "Port already in use"

**الأعراض:**
```
bind: address already in use
Error response from daemon: bind: address already in use
```

**المنافذ الشائعة:**
- 5433 (PostgreSQL)
- 6379 (Redis)
- 8001-8007 (الخدمات)

**الحل:**
```powershell
# 1. اكتشف العملية التي تستخدم المنفذ
$port = 5433
netstat -ano | findstr ":$port"

# 2. احصل على PID (الرقم الأخير)
# مثال: TCP 127.0.0.1:5433 0.0.0.0:0 LISTENING 1234

# 3. قتل العملية
$pid = 1234
taskkill /PID $pid /F

# أو قتل كل شيء يستخدم المنفذ:
Get-Process | Where-Object { $_.ProcessName -like "*docker*" } | Stop-Process -Force

# 4. أعد تشغيل Docker
docker-compose up --build
```

**الحل البديل: غيّر المنفذ**

```yaml
# في backend/docker-compose.yml
postgres:
  ports:
    - "5434:5432"  # 5434 بدلاً من 5433
```

---

### ❌ خطأ: "Docker image build failed"

**الأعراض:**
```
ERROR: Service 'user_management' failed to build
failed to solve with frontend dockerfile.v0
```

**الحل:**
```powershell
# 1. نظّف الصور القديمة
docker system prune -a --volumes

# 2. إعادة البناء
cd backend
docker-compose up --build --no-cache

# 3. إذا فشل لا يزال:
# - تحقق من اتصال الإنترنت
# - تحقق من مساحة التخزين (احتاج 20GB+)
# - جرّب إعادة تشغيل Docker
```

---

## 💾 مشاكل قاعدة البيانات {#database}

### ❌ خطأ: "Connection refused" (قاعدة البيانات)

**الأعراض:**
```
PostgreSQL Connection refused (111)
Database connection timeout
```

**الحل:**
```powershell
# 1. تحقق من حالة PostgreSQL
docker-compose ps postgres

# يجب أن تكون "Up (healthy)"

# 2. إذا لم تكن تعمل:
docker-compose up postgres

# 3. اعطها وقت لتبدأ (30 ثانية)
Start-Sleep -Seconds 30

# 4. تحقق من السجلات
docker-compose logs postgres

# 5. إذا فشلت:
docker-compose down -v
docker-compose up --build postgres
```

---

### ❌ خطأ: "Database initialization failed"

**الأعراض:**
```
ERROR: could not connect to server
psql: error: invalid connection option "d"
```

**الحل:**
```powershell
# 1. حذف البيانات القديمة
docker-compose down -v

# 2. حذف صورة PostgreSQL
docker rmi postgres:13-alpine

# 3. إعادة البناء
docker-compose up --build postgres

# 4. انتظر التهيئة الكاملة
Start-Sleep -Seconds 60

# 5. تحقق
docker exec yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT 1;"
```

---

### ❌ خطأ: "No such database"

**الأعراض:**
```
database "yaman_workshop_db" does not exist
FATAL: database "yaman_workshop_db" does not exist
```

**الحل:**
```powershell
# 1. دخول PostgreSQL
docker exec -it yaman_postgres psql -U yaman_user

# 2. من داخل psql:
# اعرض قواعد البيانات الموجودة
\l

# 3. إنشاء قاعدة البيانات يدويًا:
CREATE DATABASE yaman_workshop_db;

# 4. الخروج
\q

# 5. تطبيق السكريبتات
docker exec -i yaman_postgres psql -U yaman_user -d yaman_workshop_db < ../database/init-scripts/01-init-database.sql
```

---

### ❌ خطأ: "Timeout while waiting for database"

**الأعراض:**
```
Timeout waiting for database to be ready
Healthcheck failed
```

**الحل:**
```powershell
# 1. أعطِ المزيد من الوقت
Start-Sleep -Seconds 120

# 2. تحقق من الذاكرة المتاحة
Get-ComputerInfo | Select-Object CsTotalPhysicalMemory

# 3. أعد تشغيل Docker مع مزيد من الموارد:
# - Docker Settings > Resources
# - زد CPU و Memory

# 4. أعد محاولة:
docker-compose down -v
docker-compose up --build
```

---

## ⚙️ مشاكل FastAPI Backend {#backend}

### ❌ خطأ: "Service failed to start"

**الأعراض:**
```
ERROR: Service 'user_management' exited with code 1
Application startup failed
```

**الحل:**
```powershell
# 1. اعرض السجلات
docker-compose logs user_management

# 2. تحقق من الأخطاء الشائعة:
# - Missing environment variables
# - Database connection error
# - Python import error

# 3. اعرض كل السجلات
docker-compose logs

# 4. أعد بناء الخدمة
docker-compose up --build user_management

# 5. أو ابدأ من جديد
docker-compose down -v
docker-compose up --build
```

---

### ❌ خطأ: "Import error in service"

**الأعراض:**
```
ModuleNotFoundError: No module named 'fastapi'
ImportError: cannot import name 'database'
```

**الحل:**
```powershell
# 1. دخول الحاوية
docker exec -it yaman_user_management bash

# 2. من داخل الحاوية:
# إعادة تثبيت المتطلبات
pip install -r requirements.txt

# 3. الخروج
exit

# 4. أعد تشغيل الخدمة
docker-compose restart user_management

# أو حل أفضل: إعادة بناء الصورة
docker-compose up --build user_management
```

---

### ❌ خطأ: "CORS error"

**الأعراض:**
```
Cross-Origin Request Blocked
CORS policy: No 'Access-Control-Allow-Origin' header
```

**الحل:**
```powershell
# 1. تحقق من .env
cat backend\.env | findstr CORS

# يجب أن تراه:
# BACKEND_CORS_ORIGINS=["http://localhost:3000","http://10.0.2.2:8000"]

# 2. إذا لم يكن صحيحًا، عدّله:
notepad backend\.env

# أضف:
BACKEND_CORS_ORIGINS=["http://localhost:8080","http://10.0.2.2:8080","http://localhost:3000"]

# 3. أعد بناء الخدمات:
docker-compose down
docker-compose up --build
```

---

### ❌ خطأ: "API endpoint returns 500"

**الأعراض:**
```
HTTP 500 Internal Server Error
{
  "detail": "Internal server error"
}
```

**الحل:**
```powershell
# 1. اعرض السجلات التفصيلية
docker-compose logs -f user_management

# ابحث عن الخطأ الفعلي

# 2. الأخطاء الشائعة:
# - Database query error
# - Missing validation
# - Unhandled exception

# 3. تحقق من استعلام قاعدة البيانات
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT * FROM users LIMIT 1;"

# 4. جرّب اختبار endpoint مباشرة:
curl http://localhost:8001/api/v1/docs
```

---

## 📱 مشاكل Flutter Frontend {#flutter}

### ❌ خطأ: "Flutter command not found"

**الأعراض:**
```
flutter: command not found
'flutter' is not recognized as an internal or external command
```

**الحل:**
```powershell
# 1. تحميل Flutter
# من: https://flutter.dev/docs/get-started/install/windows

# 2. فك الضغط إلى مجلد (مثل C:\src\flutter)

# 3. أضف Flutter إلى PATH:
# Settings > Environment Variables > System Variables > Path > Edit

# أضف: C:\src\flutter\bin

# 4. أعد تشغيل PowerShell

# 5. تحقق:
flutter --version
```

---

### ❌ خطأ: "Pub get failed"

**الأعراض:**
```
pub get failed
ERROR: PubspecParseException
```

**الحل:**
```powershell
cd frontend\yaman_hybrid_flutter_app

# 1. نظّف المشروع
flutter clean

# 2. حذف ملفات القفل
rm pubspec.lock

# 3. إعادة التحميل
flutter pub get

# 4. إذا فشل بسبب الشبكة:
# استخدم Flutter offline
flutter pub get --offline

# 5. أو جرّب Pub server بديل
set PUB_HOSTED_URL=https://pub.dartlang.org
flutter pub get
```

---

### ❌ خطأ: "Build runner errors"

**الأعراض:**
```
failed to run build_runner
Error: could not find file
```

**الحل:**
```powershell
cd frontend\yaman_hybrid_flutter_app

# 1. نظّف build_runner
dart run build_runner clean

# 2. إعادة البناء
dart run build_runner build --delete-conflicting-outputs

# 3. إذا فشل:
# حذف مجلد build
rm -r build

# 4. إعادة المحاولة:
dart run build_runner build
```

---

### ❌ خطأ: "Emulator won't start"

**الأعراض:**
```
error: unable to find 'emulator' executable
emulator: ERROR: ANDROID_SDK_ROOT not found
```

**الحل:**
```powershell
# 1. تثبيت Android Studio
# من: https://developer.android.com/studio

# 2. فتح Android Studio وتحميل emulator

# 3. من PowerShell:
flutter emulators

# 4. إذا لم تر محاكي، أنشِ واحدًا:
# File > Settings > Virtual Devices > Create Virtual Device

# 5. أو من سطر الأوامر:
flutter emulators --launch "emulator"

# 6. في حالة عدم العمل، تحقق من ANDROID_SDK_ROOT:
$env:ANDROID_SDK_ROOT = "C:\Users\YourUsername\AppData\Local\Android\sdk"
flutter emulators --launch "emulator"
```

---

### ❌ خطأ: "Hot reload not working"

**الأعراض:**
```
DevFS sync failed
hot reload failed to compile
```

**الحل:**
```powershell
# 1. أعد تشغيل التطبيق
# اضغط Ctrl+C

# 2. نظّف
flutter clean

# 3. أعد التشغيل
flutter run

# 4. أو استخدم hot restart:
# في Console، اضغط 'R' لبدء جديد
# أو 'r' للـ hot reload فقط

# 5. إذا فشل بسبب أخطاء الكود:
flutter run -v  # لرؤية الأخطاء
```

---

### ❌ خطأ: "Generated files not found"

**الأعراض:**
```
error: missing files
could not find file 'lib/generated/l10n.dart'
```

**الحل:**
```powershell
cd frontend\yaman_hybrid_flutter_app

# 1. تشغيل flutter_intl
flutter pub get

# 2. إعادة بناء الملفات المولدة
dart run build_runner build --delete-conflicting-outputs

# 3. تنظيف مجلد build
rm -r build

# 4. أعد التشغيل
flutter run
```

---

## 🔌 مشاكل الاتصال بين الطبقات {#connectivity}

### ❌ خطأ: "API connection refused"

**الأعراض:**
```
Failed to connect to http://localhost:8001
Connection refused
Network is unreachable
```

**الحل:**
```powershell
# 1. تحقق من أن الخدمة تعمل
docker-compose ps

# 2. اختبر الاتصال المباشر
Test-Connection localhost -Port 8001

# 3. جرّب curl
curl http://localhost:8001/

# 4. إذا لم تعمل:
# - تحقق من Docker يعمل
# - تحقق من الخدمة لم تعطل: docker-compose restart user_management
# - اعرض السجلات: docker-compose logs user_management
```

---

### ❌ خطأ: "Timeout connecting to database"

**الأعراض:**
```
psycopg2.OperationalError: could not connect to server
connection timeout expired
```

**الحل:**
```powershell
# 1. تحقق من PostgreSQL
docker-compose ps postgres

# 2. جرّب الاتصال:
docker exec -it yaman_postgres psql -U yaman_user -c "SELECT 1;"

# 3. تحقق من معامل DATABASE_URL:
docker-compose logs user_management | findstr DATABASE_URL

# 4. إذا كانت الخدمة تبدأ قبل قاعدة البيانات:
# انتظر قليلاً:
Start-Sleep -Seconds 30
docker-compose up -d

# 5. أو أعد البدء:
docker-compose down -v
docker-compose up --build
```

---

### ❌ خطأ: "Flutter can't reach Backend from emulator"

**الأعراض:**
```
SocketException: Failed to connect to 127.0.0.1:8001
```

**الحل:**
```dart
// في lib/core/constants/api_constants.dart

// ❌ غير صحيح:
const String API_BASE_URL = 'http://localhost:8001';

// ✅ صحيح للمحاكي:
const String API_BASE_URL = 'http://10.0.2.2:8001';

// ✅ صحيح لجهاز فعلي (استخدم IP الجهاز):
// احصل على IP:
// Windows: ipconfig | findstr "IPv4"
// Linux: ifconfig | grep "inet "
const String API_BASE_URL = 'http://192.168.1.100:8001';
```

---

### ❌ خطأ: "WebSocket connection failed"

**الأعراض:**
```
WebSocket handshake error
ws://localhost:8004 connection refused
```

**الحل:**
```dart
// في lib/core/constants/api_constants.dart

// تأكد من أن WebSocket URL صحيح:
const String WS_BASE_URL = 'ws://10.0.2.2:8004';  // للمحاكي

// لجهاز فعلي:
const String WS_BASE_URL = 'ws://192.168.1.100:8004';
```

```powershell
# تحقق من خدمة Chat تعمل:
docker-compose ps chat

# اختبر الاتصال:
Test-Connection localhost -Port 8004
```

---

## 🚀 مشاكل الأداء {#performance}

### 🐢 المشكلة: "Application is slow"

**الأسباب المحتملة:**
- RAM قليل
- CPU مشغول
- المحاكي بطيء
- قاعدة البيانات تحتاج تحسين

**الحل:**
```powershell
# 1. اعرض استخدام الموارد
Get-Process docker* | Select-Object Name, CPU, Memory

# 2. زيادة موارد Docker:
# Docker Settings > Resources
# - CPU: 4 cores
# - Memory: 8GB
# - Disk: 60GB

# 3. استخدم جهاز فعلي بدلاً من المحاكي
flutter devices
flutter run -d [real_device_id]

# 4. عطّل التصحيح:
flutter run --release

# 5. نظّف الملفات المؤقتة:
flutter clean
docker system prune -a
```

---

### 🐢 المشكلة: "Database queries are slow"

**الحل:**
```powershell
# 1. اعرض الاستعلامات البطيئة:
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# من داخل psql:
# تفعيل تسجيل الاستعلامات البطيئة
ALTER SYSTEM SET log_min_duration_statement = 1000;

# أعد التحميل:
SELECT pg_reload_conf();

# 2. تحليل استعلام:
EXPLAIN ANALYZE SELECT * FROM users WHERE id = 1;

# 3. أضف indexes إذا لزم:
CREATE INDEX idx_users_id ON users(id);
```

---

## 📋 قائمة تحقق سريعة

- [ ] Docker مثبت وتشغيل
- [ ] جميع المنافذ متاحة
- [ ] البيانات محملة في قاعدة البيانات
- [ ] جميع خدمات Backend تعمل
- [ ] Flutter مثبت
- [ ] محاكي أو جهاز متصل
- [ ] التطبيق يتصل بـ API بنجاح
- [ ] بيانات اعتبار تسجيل الدخول صحيحة

---

## 🆘 إذا لم يساعد شيء

```powershell
# 1. ابدأ من نقطة الصفر:
docker-compose down -v
docker system prune -a --volumes

# 2. أعد التشغيل:
docker-compose up --build

# 3. نظّف Flutter:
flutter clean
flutter pub get

# 4. جرّب التطبيق:
flutter run -v

# 5. إذا لا يزال عدم العمل، اجمع معلومات:
docker-compose logs > logs.txt
flutter doctor -v > flutter_info.txt
# شارك الملفات مع فريق الدعم
```

---

**آخر تحديث:** 2025-01-20
