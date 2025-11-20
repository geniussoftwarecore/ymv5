# ⚡ دليل البدء السريع - Quick Start Testing Guide

## 🎯 ملخص سريع

لديك 3 طرق لتشغيل التطبيق ببيانات وهمية:

### ✅ الطريقة الأسرع والأسهل (Docker - موصى به)

```powershell
# 1. فتح PowerShell في مجلد المشروع الجذر
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated

# 2. تشغيل السكريبت التلقائي
.\START_FULL_TESTING.ps1

# 3. انتظر 30 ثانية ثم افتح المتصفح على:
http://localhost:8001/docs
```

**الوقت المتوقع:** 5-10 دقائق الأول مرة، 30 ثانية للمرات التالية

---

## 🚀 الطرق الثلاث التفصيلية

### الطريقة 1️⃣: Docker Compose (الموصى به)

**المميزات:**
- ✅ أسهل وأسرع
- ✅ لا حاجة لتثبيت PostgreSQL أو Python محلياً
- ✅ بيئة معزولة وآمنة
- ✅ يعمل على Windows بدون مشاكل

**الخطوات:**

```powershell
# الخطوة 1: انتقل إلى مجلد Backend
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend

# الخطوة 2: تشغيل الخدمات
docker-compose up -d

# الخطوة 3: انتظر 30 ثانية ثم تحقق من الحالة
docker-compose ps

# الخطوة 4: اختبر الاتصال
docker exec yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT COUNT(*) FROM public.user;"
```

**النتيجة المتوقعة:**
```
 count
-------
    10
(1 row)
```

**الوصول إلى الخدمات:**
```
http://localhost:8001/docs         # Swagger UI للـ APIs
http://localhost:5433              # PostgreSQL
http://localhost:6379              # Redis
```

---

### الطريقة 2️⃣: تشغيل محلي (Local)

**المتطلبات:**
- Python 3.11+
- PostgreSQL 13+
- Flutter SDK

**الخطوات:**

#### أ) إعداد قاعدة البيانات

```powershell
# تشغيل PostgreSQL
psql -U postgres

# داخل psql:
CREATE DATABASE yaman_workshop_db;
CREATE USER yaman_user WITH PASSWORD 'YamanSecure123!@#';
ALTER ROLE yaman_user WITH CREATEDB;
GRANT ALL PRIVILEGES ON DATABASE yaman_workshop_db TO yaman_user;
\q

# تشغيل السكريبتات الأولية
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated
for %F in (database\init-scripts\*.sql) do (
    psql -U yaman_user -d yaman_workshop_db -f %F
)
```

#### ب) تشغيل خدمة User Management

```powershell
cd backend\services\user_management
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8001 --reload
```

#### ج) تشغيل خدمات إضافية (في نوافذ منفصلة)

```powershell
# Service Catalog (Port 8002)
cd backend\services\service_catalog
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8002 --reload

# ... كرر للخدمات الأخرى (8003-8007)
```

#### د) تشغيل Frontend

```powershell
cd frontend\yaman_hybrid_flutter_app
flutter pub get
dart run build_runner build
flutter run -d web
```

---

### الطريقة 3️⃣: اختبار Frontend فقط

**بدون الحاجة لـ Backend:**

```powershell
cd frontend\yaman_hybrid_flutter_app
flutter pub get
dart run build_runner build
flutter run -d web
```

---

## 📊 البيانات الوهمية المرفقة

### 👥 المستخدمون

| الدور | البريد | كلمة المرور | الوصلاحيات |
|------|-------|-----------|----------|
| **Admin** | admin@yaman.com | password123 | إدارة كاملة |
| **Manager** | manager@workshop.com | password123 | إدارة الأوامر |
| **Supervisor** | supervisor@workshop.com | password123 | إشراف العمليات |
| **Engineer** | engineer1@workshop.com | password123 | تنفيذ الأوامر |
| **Customer** | customer1@email.com | password123 | عرض الأوامر |
| **Sales** | sales@workshop.com | password123 | إدارة المبيعات |

### 🔧 الخدمات
- 10 خدمات مختلفة (صيانة، إصلاح، غسيل، إلخ)
- أسعار من 30 إلى 300 ريال

### 📋 أوامر العمل
- 6 أوامر (2 قيد التنفيذ، 2 مكتملة، 2 قيد الانتظار)

### 💬 الرسائل
- 3 محادثات بشرية
- 3 محادثات مع الروبوت الذكي

### ⭐ التقييمات
- 2 تقييم من العملاء

### 📈 الإحصائيات
- إجمالي الأوامر المكتملة: 245
- إجمالي الإيرادات: 18,750.50 ريال

---

## 🔍 اختبار الخدمات

### اختبار API Gateway

```powershell
# Ping
curl http://localhost:80/health

# أو باستخدام Windows PowerShell
Invoke-WebRequest -Uri http://localhost:80/health
```

### اختبار User Service

```powershell
# الدخول إلى Swagger UI
http://localhost:8001/docs

# أو الدخول مباشرة إلى الـ API:
curl -X GET "http://localhost:8001/api/v1/users" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### تسجيل الدخول (Login)

```bash
curl -X POST "http://localhost:8001/api/v1/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@yaman.com",
    "password": "password123"
  }'
```

**الرد المتوقع:**
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "token_type": "bearer",
  "user": {
    "id": "admin-001",
    "email": "admin@yaman.com",
    "full_name": "مدير النظام",
    "role": "admin"
  }
}
```

---

## ⚙️ التشغيل والإيقاف

### تشغيل الخدمات

```powershell
# Docker
cd backend
docker-compose up -d

# المحلي (في نوافذ منفصلة)
uvicorn main:app --host 0.0.0.0 --port 8001 --reload
```

### إيقاف الخدمات

```powershell
# Docker
docker-compose down

# المحلي
# Ctrl + C في كل نافذة PowerShell
```

### عرض السجلات

```powershell
# جميع الخدمات
docker-compose logs

# خدمة واحدة فقط
docker-compose logs -f user_management
docker-compose logs -f postgres
```

---

## 🐛 استكشاف المشاكل

### مشكلة: Docker لا يعمل

```powershell
# التحقق من التثبيت
docker --version
docker-compose --version

# إعادة تشغيل Docker Desktop
# أو استخدام Windows Terminal كـ Admin
```

### مشكلة: Port مستخدم

```powershell
# البحث عن العملية
netstat -ano | findstr :8001

# إيقاف العملية
taskkill /PID <PID> /F
```

### مشكلة: خطأ قاعدة البيانات

```powershell
# إعادة تشغيل PostgreSQL
docker-compose restart postgres

# أو تنظيف البيانات وإعادة البدء
docker-compose down -v
docker-compose up -d
```

### مشكلة: خطأ Flutter

```powershell
cd frontend\yaman_hybrid_flutter_app
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d web
```

---

## 📝 الخطوات الموصى به للاختبار

### 1️⃣ اختبار المصادقة
```
✅ تسجيل الدخول بحساب admin
✅ تسجيل الدخول بحساب customer
✅ تسجيل الدخول بحساب engineer
✅ اختبار تسجيل الخروج
```

### 2️⃣ اختبار أوامر العمل
```
✅ عرض قائمة الأوامر
✅ عرض تفاصيل أمر واحد
✅ تحديث حالة الأمر
✅ إضافة أمر جديد
```

### 3️⃣ اختبار الرسائل والدردشة
```
✅ إرسال رسالة بين مستخدمين
✅ محادثة مع الروبوت الذكي
✅ عرض السجل السابق
```

### 4️⃣ اختبار الخدمات الأخرى
```
✅ عرض قائمة الخدمات
✅ عرض تفاصيل الخدمة
✅ حساب السعر
```

### 5️⃣ اختبار التقارير والإحصائيات
```
✅ عرض إجمالي الأوامر
✅ عرض الإيرادات
✅ عرض رضا العملاء
```

---

## 📚 الملفات المهمة

| الملف | الوصف |
|------|--------|
| `RUN_WITH_DUMMY_DATA.md` | دليل شامل بكل التفاصيل |
| `START_FULL_TESTING.ps1` | سكريبت التشغيل التلقائي |
| `database/init-scripts/99-dummy-data.sql` | بيانات وهمية SQL |
| `.env.example` | متغيرات البيئة |
| `README.md` | التوثيق الرئيسي |

---

## ✅ قائمة التحقق

قبل البدء:

- [ ] Docker مثبت (للطريقة الأولى)
- [ ] الـ Ports مجانية (5433, 6379, 8001-8007)
- [ ] PowerShell مفتوح في المجلد الصحيح
- [ ] ملف .env موجود وصحيح

بعد التشغيل:

- [ ] الخدمات تعمل بدون أخطاء
- [ ] قاعدة البيانات تحتوي على 10 مستخدمين
- [ ] يمكن الدخول عبر Swagger UI
- [ ] تسجيل الدخول ينجح

---

## 💡 نصائح

1. **للبدء السريع:** استخدم `START_FULL_TESTING.ps1`
2. **للقراءة الشاملة:** اقرأ `RUN_WITH_DUMMY_DATA.md`
3. **للاختبار اليدوي:** استخدم Swagger UI في `http://localhost:8001/docs`
4. **للتطوير:** استخدم Docker مع `--reload` flag
5. **للعمل على Frontend:** استخدم الطريقة الثالثة

---

## 🎉 ماذا الآن؟

بعد التشغيل الناجح:

1. 📱 **اختبر Frontend:**
   ```
   http://localhost:3000  (إذا كنت تشغل Flutter Web)
   ```

2. 🔧 **جرب الـ APIs:**
   ```
   http://localhost:8001/docs  (Swagger UI)
   ```

3. 💬 **اختبر الرسائل:**
   ```
   قم بتسجيل الدخول كمستخدمين مختلفين والرسل بينهم
   ```

4. 🤖 **اختبر الروبوت الذكي:**
   ```
   جرب طرح الأسئلة على الـ AI Chatbot
   ```

---

**آخر تحديث:** 2025-01-15
**الإصدار:** 1.0.0
**الحالة:** ✅ جاهز للاختبار الفوري