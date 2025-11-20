# 🚀 دليل تشغيل التطبيق ببيانات وهمية
# Run Application with Dummy Data Guide

## 📋 جدول المحتويات
- [الخيار الأول: Docker Compose (موصى به)](#option-1-docker-compose)
- [الخيار الثاني: تشغيل محلي](#option-2-local-setup)
- [الخيار الثالث: اختبار Frontend فقط](#option-3-frontend-only)
- [بيانات الاختبار المرفقة](#test-data)
- [استكشاف الأخطاء](#troubleshooting)

---

## 🐳 الخيار الأول: Docker Compose (موصى به)

### المتطلبات
- ✅ Docker Desktop (تثبيت كامل)
- ✅ Docker Compose
- ✅ 4GB RAM متاح على الأقل
- ✅ Ports الحرة: 80, 443, 5433, 6379, 8001-8007

### خطوات التشغيل

#### 1️⃣ تحضير الملفات
```bash
# انتقل إلى مجلد الـ Backend
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend

# انسخ ملف البيئة
copy .env.example .env
# أو على Windows PowerShell:
Copy-Item -Path "..\\.env.example" -Destination ".\.env"
```

#### 2️⃣ بناء وتشغيل الحاويات
```bash
# إنشاء الحاويات (قد يستغرق 5-10 دقائق في أول مرة)
docker-compose build

# تشغيل جميع الخدمات
docker-compose up -d

# التحقق من حالة الخدمات
docker-compose ps
```

**الناتج المتوقع:**
```
NAME                      STATUS
yaman_postgres           Up (healthy)
yaman_redis              Up (healthy)
yaman_user_management    Up
yaman_service_catalog    Up
yaman_work_orders        Up
yaman_chat               Up
yaman_ai_chatbot         Up
yaman_reporting          Up
yaman_notifications      Up
yaman_api_gateway        Up
```

#### 3️⃣ التحقق من الخدمات

```bash
# عرض السجلات (Logs)
docker-compose logs -f postgres     # سجلات قاعدة البيانات
docker-compose logs -f user_management  # سجلات خدمة المستخدمين
docker-compose logs -f ai_chatbot   # سجلات الـ AI

# التوقف عند الانتهاء: Ctrl + C
```

#### 4️⃣ اختبار الاتصالات

```bash
# اختبار PostgreSQL
docker exec yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT COUNT(*) FROM public.user;"

# اختبار Redis
docker exec yaman_redis redis-cli ping

# اختبار API Gateway
curl http://localhost:80/health
curl http://localhost:8001/api/v1/health  # User Service
```

#### 5️⃣ الوصول إلى الخدمات

| الخدمة | الرابط | الوصف |
|--------|--------|--------|
| **API Gateway** | http://localhost:80 | بوابة API الرئيسية |
| **User Service** | http://localhost:8001/docs | خدمة المستخدمين |
| **Service Catalog** | http://localhost:8002/docs | كتالوج الخدمات |
| **Work Orders** | http://localhost:8003/docs | أوامر العمل |
| **Chat** | http://localhost:8004/docs | الدردشة |
| **AI Chatbot** | http://localhost:8005/docs | الروبوت الذكي |
| **Reporting** | http://localhost:8006/docs | التقارير |
| **Database** | localhost:5433 | قاعدة البيانات |
| **Redis** | localhost:6379 | ذاكرة التخزين المؤقت |

---

## 💻 الخيار الثاني: تشغيل محلي (Local Setup)

### المتطلبات
- ✅ Python 3.11+
- ✅ PostgreSQL 13+
- ✅ Redis (اختياري للتطوير المحلي)
- ✅ Flutter SDK
- ✅ Node.js (اختياري)

### خطوات التشغيل

#### أ) تثبيت وتشغيل PostgreSQL

```powershell
# تحميل وتثبيت PostgreSQL من:
# https://www.postgresql.org/download/windows/

# أو استخدام Chocolatey:
choco install postgresql -y

# إنشاء قاعدة البيانات
psql -U postgres -c "CREATE DATABASE yaman_workshop_db;"
psql -U postgres -c "CREATE USER yaman_user WITH PASSWORD 'YamanSecure123!@#';"
psql -U postgres -c "ALTER ROLE yaman_user WITH CREATEDB;"

# تشغيل السكريبتات الأولية
psql -U yaman_user -d yaman_workshop_db -f database\init-scripts\01-init-database.sql
# ... تشغيل باقي السكريبتات
```

#### ب) تشغيل خدمات Backend

```powershell
# الخدمة 1: User Management
cd backend\services\user_management
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8001 --reload

# في نافذة PowerShell جديدة:
# الخدمة 2: Service Catalog
cd backend\services\service_catalog
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8002 --reload

# استكمل بنفس الطريقة للخدمات الأخرى (8003-8007)
```

#### ج) تشغيل Flutter Frontend

```powershell
cd frontend\yaman_hybrid_flutter_app

# تحديث الحزم
flutter pub get

# بناء الكود المولّد
dart run build_runner build

# تشغيل التطبيق
flutter run -d web    # Web
flutter run -d windows  # Windows Desktop
flutter run           # اختيار الجهاز تلقائياً
```

---

## 📱 الخيار الثالث: اختبار Frontend فقط

إذا كنت تريد اختبار الـ Frontend فقط بدون Backend:

```powershell
cd frontend\yaman_hybrid_flutter_app

# إضافة mock data للـ Frontend
flutter pub get
dart run build_runner build
flutter run -d web
```

**ملاحظة:** يمكنك تعديل ملف `lib/shared/services/api_service.dart` لاستخدام بيانات وهمية محلية.

---

## 📊 بيانات الاختبار المرفقة

تم إدراج البيانات الوهمية التالية في قاعدة البيانات:

### 👥 المستخدمون (10)
```
1. Admin: admin@yaman.com / password123
2. Manager: manager@workshop.com / password123
3. Supervisor: supervisor@workshop.com / password123
4. Engineer 1: engineer1@workshop.com / password123
5. Engineer 2: engineer2@workshop.com / password123
6. Engineer 3: engineer3@workshop.com / password123
7. Sales: sales@workshop.com / password123
8. Customer 1: customer1@email.com / password123
9. Customer 2: customer2@email.com / password123
10. Customer 3: customer3@email.com / password123
```

### 🔧 الخدمات (10)
- صيانة دورية شاملة (150 ريال)
- تغيير الزيت (50 ريال)
- فحص الفرامل (80 ريال)
- إصلاح المحرك (300 ريال)
- إصلاح الناقل الحركي (250 ريال)
- غسيل سيارة عادي (30 ريال)
- تركيب إطارات جديدة (120 ريال)
- وغيرها...

### 📋 أوامر العمل (6)
- 2 قيد التنفيذ
- 2 مكتملة
- 2 قيد الانتظار

### 🚗 السيارات (4)
- Toyota Camry 2020
- BMW 320i 2021
- Honda Civic 2019
- Nissan Altima 2022

### 💬 الرسائل والمحادثات
- 3 محادثات بشرية (7 رسائل)
- 3 محادثات مع الروبوت الذكي (6 رسائل)

### ⭐ التقييمات والمراجعات
- تقييم 5 نجوم
- تقييم 4 نجوم

### 📈 إحصائيات
- إجمالي أوامر مكتملة: 245
- إجمالي الإيرادات: 18,750.50 ريال
- درجة رضا العملاء: 4.5/5

---

## 🔑 بيانات تسجيل الدخول للاختبار

### حساب Admin
```
البريد: admin@yaman.com
كلمة المرور: password123
الصلاحيات: إدارة كاملة للنظام
```

### حساب مدير الورشة
```
البريد: manager@workshop.com
كلمة المرور: password123
الصلاحيات: إدارة الأوامر والموظفين
```

### حساب فني
```
البريد: engineer1@workshop.com
كلمة المرور: password123
الصلاحيات: تنفيذ وإدارة الأوامر
```

### حساب عميل
```
البريل: customer1@email.com
كلمة المرور: password123
الصلاحيات: عرض أوامره والتواصل مع الورشة
```

---

## 🐛 استكشاف الأخطاء والمشاكل

### المشكلة: Docker لا يستجيب
```powershell
# إعادة تشغيل Docker
docker-compose down
docker system prune -a
docker-compose up -d
```

### المشكلة: خطأ الاتصال بقاعدة البيانات
```powershell
# التحقق من صحة البيانات في .env
cat backend\.env

# إعادة تشغيل قاعدة البيانات
docker-compose restart postgres
```

### المشكلة: الـ Port مستخدم بالفعل
```powershell
# البحث عن العملية التي تستخدم الـ Port
netstat -ano | findstr :8001

# إيقاف العملية (استبدل PID برقم العملية)
taskkill /PID <PID> /F
```

### المشكلة: Flutter pub get فشل
```powershell
cd frontend\yaman_hybrid_flutter_app
flutter clean
flutter pub get
```

### المشكلة: خطأ في build_runner
```powershell
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

---

## ✅ قائمة التحقق النهائية

قبل البدء في الاختبار:

- [ ] تم تشغيل Docker أو PostgreSQL + Python
- [ ] تم نسخ ملف .env
- [ ] تم التحقق من توفر جميع الـ Ports المطلوبة
- [ ] تم تشغيل جميع الخدمات بنجاح
- [ ] تم التحقق من قاعدة البيانات (SELECT COUNT(*) FROM public.user;)
- [ ] تم تشغيل Flutter بنجاح
- [ ] تم تسجيل الدخول باستخدام البيانات الوهمية

---

## 📚 موارد إضافية

- **المستندات الكاملة:** `README.md`
- **معلومات الريبو:** `.zencoder/rules/repo.md`
- **دليل Docker:** `DOCKER_FULL_SETUP_GUIDE.md`
- **دليل Flutter:** `frontend/yaman_hybrid_flutter_app/README.md`

---

## 💡 نصائح مهمة

1. **للتطوير السريع:** استخدم Docker Compose (الخيار الأول)
2. **للاختبار الشامل:** استخدم التشغيل المحلي (الخيار الثاني)
3. **للعمل على Frontend فقط:** استخدم الخيار الثالث
4. **البيانات الوهمية تُحدّث تلقائياً عند إعادة تشغيل قاعدة البيانات**
5. **احفظ كلمات المرور في مكان آمن للاختبار**

---

**آخر تحديث:** 2025-01-15
**الإصدار:** 1.0.0
**الحالة:** ✅ جاهز للاختبار الفوري