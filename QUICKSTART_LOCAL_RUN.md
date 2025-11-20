# 🚀 دليل تشغيل نظام إدارة ورش يمن الهجين محليًا

**نسخة شاملة لتشغيل المشروع بجميع طبقاته على جهازك المحلي**

---

## 📋 المتطلبات الأساسية

### البرامج المطلوبة:

- **Docker Desktop** (ويتضمن Docker Compose)
  - [تحميل Docker Desktop](https://www.docker.com/products/docker-desktop/)
  - **المتطلبات**: Windows 10/11 Professional أو أعلى

- **Git** (لتنزيل المشروع)
  - [تحميل Git](https://git-scm.com/download/win)

- **Flutter SDK** (لتشغيل الواجهة الأمامية)
  - [دليل تثبيت Flutter](https://flutter.dev/docs/get-started/install)
  - Dart SDK يتم تثبيته تلقائيًا مع Flutter

- **Android Studio** أو **VS Code** (للتطوير)
  - مع محاكي Android أو جهاز فعلي

### متطلبات النظام:

- ✅ RAM: على الأقل 8GB (يفضل 16GB)
- ✅ مساحة تخزين: 20GB على الأقل
- ✅ الإتصال بالإنترنت (للتحميل والمكتبات)

---

## 🏗️ خطوات البدء السريع

### المرحلة الأولى: التحضير والإعداد

#### 1️⃣ استخراج المشروع أو نسخ المشروع

```powershell
# في حالة أن المشروع موجود بالفعل
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# تحقق من أن المجلدات الأساسية موجودة
ls -Name backend, frontend, database
```

#### 2️⃣ التحقق من تثبيت Docker

```powershell
# تحقق من أن Docker مثبت
docker --version
docker-compose --version

# يجب أن تحصل على إصدار مشابه لـ:
# Docker version 24.0.0 or higher
# Docker Compose version 2.20.0 or higher
```

**إذا لم يكن Docker مثبتًا:**
- قم بتحميل [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- أعد تشغيل الكمبيوتر بعد التثبيت

---

### المرحلة الثانية: تشغيل Backend (FastAPI)

#### 3️⃣ إعداد متغيرات البيئة

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend

# تحقق من وجود ملف .env
ls .env

# سيجب أن تراه بالفعل مع هذه المحتويات:
# POSTGRES_DB=yaman_workshop_db
# POSTGRES_USER=yaman_user
# POSTGRES_PASSWORD=yaman_password123
```

**تعديل .env إذا لزم الأمر:**

```powershell
# استخدم أي محرر نصوص
notepad .env

# تأكد من هذه القيم:
# DATABASE_URL=postgresql://yaman_user:yaman_password123@localhost:5433/yaman_workshop_db
# BACKEND_CORS_ORIGINS=["http://localhost:3000","http://localhost:8080","http://10.0.2.2:8080"]
# ENVIRONMENT=development
# DEBUG=true
```

#### 4️⃣ تشغيل Docker Compose

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend

# إيقاف أي حاويات موجودة
docker-compose down

# حذف البيانات القديمة (اختياري - لبدء جديد)
docker-compose down -v

# بناء وتشغيل جميع الخدمات
docker-compose up --build

# في نافذة PowerShell أخرى، راقب حالة الخدمات:
docker-compose ps
```

**ستستغرق العملية 5-10 دقائق في المرة الأولى**

#### معاينة النتيجة المتوقعة:

```
CONTAINER ID    IMAGE                        STATUS
xxxx             yaman_postgres              Up (healthy)
xxxx             yaman_redis                 Up (healthy)
xxxx             yaman_user_management       Up (running)
xxxx             yaman_service_catalog       Up (running)
xxxx             yaman_work_orders           Up (running)
xxxx             yaman_chat                  Up (running)
xxxx             yaman_ai_chatbot            Up (running)
xxxx             yaman_reporting             Up (running)
```

#### 5️⃣ التحقق من الخدمات

في متصفح أو استخدم PowerShell:

```powershell
# اختبر مكان كل خدمة
$services = @(
    "http://localhost:8001/api/v1/docs",  # User Management
    "http://localhost:8002/api/v1/docs",  # Service Catalog
    "http://localhost:8003/api/v1/docs",  # Work Orders
    "http://localhost:8004/api/v1/docs",  # Chat
    "http://localhost:8005/api/v1/docs",  # AI Chatbot
    "http://localhost:8006/api/v1/docs"   # Reporting
)

foreach ($url in $services) {
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        Write-Host "✓ $url - OK"
    } catch {
        Write-Host "✗ $url - Failed"
    }
}
```

---

### المرحلة الثالثة: إعداد قاعدة البيانات

#### 6️⃣ التحقق من إنشاء قاعدة البيانات

```powershell
# الاتصال بـ PostgreSQL داخل الحاوية
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "\dt"

# يجب أن ترى جداول مثل:
# users, roles, permissions, services, work_orders, etc.
```

#### 7️⃣ إذا احتجت إلى إعادة تهيئة قاعدة البيانات

```powershell
# توقف الحاويات
docker-compose down -v

# أعد التشغيل
docker-compose up --build

# ستعاد تشغيل سكريبتات البداية تلقائيًا
```

#### 8️⃣ اختبر الاتصال من Python

```powershell
# أنشئ ملف اختبار مؤقت
notepad test_db.py

# أضف هذا الكود:
"""
import psycopg2

try:
    conn = psycopg2.connect(
        host="localhost",
        port=5433,
        database="yaman_workshop_db",
        user="yaman_user",
        password="yaman_password123"
    )
    cur = conn.cursor()
    cur.execute("SELECT COUNT(*) FROM users;")
    count = cur.fetchone()[0]
    print(f"✓ Database connected! Users count: {count}")
    conn.close()
except Exception as e:
    print(f"✗ Connection failed: {e}")
"""

# شغل الاختبار
python test_db.py
```

---

### المرحلة الرابعة: تشغيل Frontend (Flutter)

#### 9️⃣ التحقق من تثبيت Flutter

```powershell
flutter --version
dart --version

# يجب أن تحصل على:
# Flutter 3.20.0 or higher
# Dart 3.3.0 or higher
```

**إذا لم يكن Flutter مثبتًا:**

```powershell
# تحميل Flutter
# 1. انتقل إلى https://flutter.dev/docs/get-started/install/windows
# 2. حمل Flutter SDK
# 3. أضفه إلى PATH
# 4. أعد تشغيل PowerShell

flutter doctor
```

#### 🔟 التحضير للتطبيق

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app

# تحديث Flutter
flutter upgrade

# تنظيف المشروع
flutter clean

# تحميل المتطلبات
flutter pub get

# تشغيل build_runner (لإنشاء الملفات المولدة)
dart run build_runner build --delete-conflicting-outputs
```

#### 1️⃣1️⃣ إعداد أجهزة الاختبار

**للمحاكي:**

```powershell
# فعّل جهاز Android Virtual Device
flutter emulators --launch <emulator_id>

# أو قم بإنشاء واحد جديد:
flutter emulators --launch "emulator"

# قائمة الأجهزة المتاحة:
flutter devices
```

**لجهاز حقيقي:**

```powershell
# فعّل USB Debugging على الجهاز
# قم بتوصيل الجهاز بالكمبيوتر

# تحقق من الاتصال:
flutter devices
```

#### 1️⃣2️⃣ تشغيل التطبيق

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app

# شغّل التطبيق
flutter run

# أو مع تحديد الجهاز:
flutter run -d emulator-5554

# أو لتطبيق الويب (محلي):
flutter run -d chrome
```

#### إذا واجهت أخطاء:

```powershell
# تحقق من المشاكل
flutter doctor -v

# نظف واعد المحاولة
flutter clean
flutter pub get
flutter run

# شاهد السجلات بالتفصيل
flutter run -v
```

---

### المرحلة الخامسة: اختبار الاتصال الكامل

#### 1️⃣3️⃣ اختبر تسجيل الدخول

عندما يبدأ التطبيق:

```
بيانات اعتبار الاختبار:
========================
Username: admin
Password: admin123

Role: Administrator
```

#### 1️⃣4️⃣ اختبر الميزات الأساسية

- ✅ تسجيل الدخول والمصادقة
- ✅ عرض لوحة التحكم
- ✅ إدارة الخدمات
- ✅ أوامر العمل والفحوصات
- ✅ نظام المحادثة
- ✅ المساعد الذكي AI

#### 1️⃣5️⃣ عرض السجلات

```powershell
# شاهد سجلات كل خدمة
docker-compose logs -f user_management
docker-compose logs -f service_catalog
docker-compose logs -f work_order_management

# استخدم Ctrl+C للإيقاف
```

---

## 🔧 مشاكل شائعة والحلول

### المشكلة: "Docker is not installed"

```powershell
# الحل:
# 1. قم بتحميل Docker Desktop من https://www.docker.com/
# 2. أعد تشغيل الكمبيوتر
# 3. أعد تشغيل PowerShell
docker --version  # تحقق
```

### المشكلة: "Port is already in use"

```powershell
# اكتشف العملية التي تستخدم المنفذ
netstat -ano | findstr :5433  # لقاعدة البيانات
netstat -ano | findstr :8001  # لخدمة المستخدمين

# قتل العملية
taskkill /PID <PID> /F

# أو غيّر المنفذ في docker-compose.yml
```

### المشكلة: "Database connection refused"

```powershell
# تحقق من حالة PostgreSQL
docker-compose ps postgres

# أعد تشغيل الخدمة
docker-compose down
docker-compose up --build postgres
```

### المشكلة: "Flutter: Command not found"

```powershell
# أضف Flutter إلى PATH يدويًا
$env:Path += ";C:\src\flutter\bin"

# تحقق من التثبيت
flutter --version
```

### المشكلة: "API Connection Error in Flutter App"

```dart
// تأكد من أن API_BASE_URL صحيح في:
// lib/core/constants/api_constants.dart

// للمحاكي:
const API_BASE_URL = 'http://10.0.2.2:8001';  // 10.0.2.2 بدلاً من localhost

// لجهاز فعلي:
const API_BASE_URL = 'http://<YOUR_PC_IP>:8001';
```

---

## 🎯 خطوات اختبار الأداء

### اختبر كل microservice:

```bash
# في PowerShell

# 1. التحقق من صحة الاتصال
curl http://localhost:8001/api/v1/docs
curl http://localhost:8002/api/v1/docs

# 2. اختبر مكان تسجيل الدخول
$body = @{
    "username" = "admin"
    "password" = "admin123"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:8001/api/v1/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body
```

---

## 📱 تكوين الاتصال بقاعدة البيانات

### إذا كنت تستخدم PostgreSQL محليًا (بدون Docker):

```powershell
# 1. ثبّت PostgreSQL 13+
# 2. أنشئ قاعدة بيانات
psql -U postgres -c "CREATE DATABASE yaman_workshop_db;"

# 3. عدّل متغيرات البيئة في .env
POSTGRES_DB=yaman_workshop_db
POSTGRES_USER=postgres
POSTGRES_PASSWORD=<your_password>
DATABASE_URL=postgresql://postgres:<your_password>@localhost:5432/yaman_workshop_db

# 4. قم بتشغيل سكريبتات التهيئة
psql -U postgres -d yaman_workshop_db -f database/init-scripts/01-init-database.sql
```

---

## 🌐 إعدادات CORS

تأكد من أن CORS مفعّل للسماح لـ Flutter بالوصول:

**في backend/.env:**

```env
# للمحاكي:
BACKEND_CORS_ORIGINS=["http://localhost:8000","http://10.0.2.2:8000"]

# لجهاز فعلي:
BACKEND_CORS_ORIGINS=["http://localhost:8000","http://<YOUR_PC_IP>:8000"]

# للإنتاج:
BACKEND_CORS_ORIGINS=["https://your-domain.com"]
```

---

## 🚀 نصائح للأداء

### 1. استخدم محاكي سريع

```powershell
# محاكي تسريع الأجهزة (أسرع)
flutter emulators --launch --chrome  # لاختبار الويب

# أو جهاز فعلي (الأسرع)
```

### 2. عطّل Refresh عند التطوير

```powershell
flutter run --no-fast-start
```

### 3. عطّل الذاكرة المؤقتة للتطوير

```powershell
flutter run --profile
```

---

## ✅ قائمة تحقق نهائية

- [ ] Docker Desktop مثبت وتشغيل
- [ ] جميع خدمات Docker تعمل (check: `docker-compose ps`)
- [ ] قاعدة البيانات تحتوي على البيانات (check: `docker exec`)
- [ ] جميع واجهات API متاحة (check: http://localhost:PORT/api/v1/docs)
- [ ] Flutter مثبت (`flutter --version`)
- [ ] محاكي أو جهاز متصل (`flutter devices`)
- [ ] تطبيق Flutter يعمل بنجاح
- [ ] تسجيل الدخول ناجح (admin/admin123)
- [ ] جميع الشاشات تعمل بلا مشاكل
- [ ] الاتصال بالـ API يعمل بشكل صحيح

---

## 📞 الدعم والمساعدة

### إذا واجهت مشاكل:

1. **تحقق من السجلات:**
   ```powershell
   docker-compose logs -f [service_name]
   flutter run -v  # للتطبيق
   ```

2. **أعد تشغيل الخدمات:**
   ```powershell
   docker-compose down -v
   docker-compose up --build
   ```

3. **اختبر الاتصال:**
   ```powershell
   Test-Connection localhost -Port 5433  # PostgreSQL
   Test-Connection localhost -Port 8001  # User Service
   ```

---

**آخر تحديث:** 2025-01-20

نتمنى لك تجربة تطوير سعيدة! 🎉
