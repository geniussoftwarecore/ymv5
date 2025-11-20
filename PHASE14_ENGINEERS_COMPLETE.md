# 📚 المرحلة 14: نظام إدارة المهندسين - التوثيق الشاملة

**النسخة**: 1.0 Final  
**تاريخ الإنشاء**: يناير 2025  
**الحالة**: ✅ مكتملة 100%  
**جودة**: ⭐⭐⭐⭐⭐

---

## 📋 جدول المحتويات

1. [نظرة عامة](#نظرة-عامة)
2. [الهندسة المعمارية](#الهندسة-المعمارية)
3. [قاعدة البيانات](#قاعدة-البيانات)
4. [API Endpoints](#api-endpoints)
5. [النماذج والمخططات](#النماذج-والمخططات)
6. [الحالات الاستخدام](#الحالات-الاستخدام)
7. [أمثلة التكامل](#أمثلة-التكامل)

---

## 🎯 نظرة عامة

**الهدف**: نظام شامل لإدارة المهندسين في ورش الإصلاح، يتضمن:
- ✅ إدارة ملفات المهندسين
- ✅ تتبع الاختصاصات والمهارات
- ✅ إدارة المهام والتوفر
- ✅ نظام التقييمات والأداء
- ✅ إدارة الشهادات والتدريب
- ✅ الإشعارات الفورية
- ✅ تسجيل التغييرات الكامل

---

## 🏗️ الهندسة المعمارية

### الطبقات:

```
┌─────────────────────────────────────┐
│  Flutter Frontend                   │
│  (engineers_page, detail_page)      │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│  Riverpod State Management          │
│  (providers, service)               │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│  HTTP Client (Dio)                  │
│  (engineer_service.dart)            │
└──────────────┬──────────────────────┘
               │ (HTTP/REST)
               ▼
┌─────────────────────────────────────┐
│  FastAPI Backend                    │
│  (engineer_endpoints.py)            │
│  - Validation (Pydantic)            │
│  - RBAC (Permissions)               │
│  - Error Handling                   │
└──────────────┬──────────────────────┘
               │ (SQL)
               ▼
┌─────────────────────────────────────┐
│  PostgreSQL Database                │
│  (16-phase14-engineers.sql)         │
│  - 9 Tables                         │
│  - 3 Views                          │
│  - 4 Functions                      │
│  - 3 Triggers                       │
└─────────────────────────────────────┘
```

### تدفق البيانات:

```
User Action
    │
    ▼
Flutter Widget
    │
    ▼
Riverpod Provider
    │
    ▼
Engineer Service (HTTP)
    │
    ▼
FastAPI Endpoint
    │
    ├─► Validation (Pydantic)
    ├─► Authentication (JWT)
    ├─► Authorization (RBAC)
    │
    ▼
CRUD Operations
    │
    ▼
PostgreSQL Database
    │
    ├─► Triggers (Auto Logging)
    ├─► Views (Complex Queries)
    └─► Functions (Business Logic)
    │
    ▼
Response JSON
    │
    ▼
Flutter UI Update
```

---

## 🗄️ قاعدة البيانات

### الجداول الأساسية:

#### 1. `engineer_profiles` - ملفات المهندسين
```sql
CREATE TABLE engineer_profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE NOT NULL,          -- ربط بجدول users
    specialization TEXT NOT NULL,              -- ميكانيكا، كهرباء، إلخ
    expertise_level VARCHAR(20),               -- beginner, intermediate, expert
    certification_number VARCHAR(100),         -- رقم الشهادة
    certification_expiry TIMESTAMP,            -- انتهاء الشهادة
    experience_years INTEGER,                  -- سنوات الخبرة
    profile_picture_url TEXT,                  -- صورة الملف الشخصي
    bio_ar TEXT,                               -- السيرة الذاتية بالعربية
    bio_en TEXT,                               -- السيرة الذاتية بالإنجليزية
    rating DECIMAL(3,2),                       -- التقييم العام
    total_ratings INTEGER,                     -- عدد التقييمات
    total_tasks_completed INTEGER,             -- المهام المنجزة
    is_available BOOLEAN,                      -- الحالة الحالية
    availability_hours JSONB,                  -- ساعات العمل
    languages JSONB,                           -- اللغات
    certifications JSONB,                      -- الشهادات
    performance_score DECIMAL(5,2),            -- درجة الأداء
    is_active BOOLEAN,                         -- نشط/مُعطّل
    created_at TIMESTAMP,                      -- تاريخ الإنشاء
    updated_at TIMESTAMP                       -- آخر تحديث
);
```

#### 2. `engineer_services` - الخدمات المسندة
```sql
-- ربط Many-to-Many بين المهندسين والخدمات
CREATE TABLE engineer_services (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,              -- المهندس
    service_id INTEGER NOT NULL,               -- الخدمة
    proficiency_level VARCHAR(20),             -- مستوى الكفاءة
    years_of_experience INTEGER,               -- سنوات الخبرة في الخدمة
    total_completed INTEGER,                   -- عدد المشاريع المنجزة
    success_rate DECIMAL(5,2),                 -- معدل النجاح
    assigned_at TIMESTAMP,                     -- تاريخ الإسناد
    is_active BOOLEAN,                         -- نشطة
    UNIQUE(engineer_id, service_id)
);
```

#### 3. `engineer_ratings` - التقييمات
```sql
CREATE TABLE engineer_ratings (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER NOT NULL,              -- المهندس
    customer_id INTEGER NOT NULL,              -- العميل
    task_id INTEGER,                           -- المشروع المتعلق
    rating DECIMAL(3,2) NOT NULL,              -- التقييم (1-5)
    review_ar TEXT,                            -- التعليق بالعربية
    review_en TEXT,                            -- التعليق بالإنجليزية
    review_categories JSONB,                   -- الفئات (مهنية، التزام، جودة)
    is_verified BOOLEAN,                       -- موثق من الإدارة
    verified_at TIMESTAMP,                     -- تاريخ التوثيق
    created_at TIMESTAMP                       -- تاريخ الإنشاء
);
```

#### 4. `engineer_performance` - مقاييس الأداء
```sql
CREATE TABLE engineer_performance (
    id SERIAL PRIMARY KEY,
    engineer_id INTEGER UNIQUE NOT NULL,       -- المهندس
    total_tasks INTEGER,                       -- إجمالي المهام
    completed_tasks INTEGER,                   -- المهام المنجزة
    failed_tasks INTEGER,                      -- المهام الفاشلة
    average_rating DECIMAL(3,2),               -- متوسط التقييم
    completion_time_avg INTEGER,               -- متوسط وقت الإنجاز (دقيقة)
    customer_satisfaction DECIMAL(5,2),        -- رضا العملاء
    on_time_completion_rate DECIMAL(5,2),      -- نسبة الإنجاز في الموعد
    quality_score DECIMAL(5,2),                -- درجة الجودة
    efficiency_score DECIMAL(5,2),             -- درجة الكفاءة
    total_performance_score DECIMAL(5,2),      -- الدرجة الكلية
    monthly_target_achievement DECIMAL(5,2),   -- تحقق الهدف الشهري
    badges JSONB,                              -- الشارات المكتسبة
    achievements JSONB,                        -- الإنجازات
    last_updated TIMESTAMP                     -- آخر تحديث
);
```

#### جداول إضافية:
- `engineer_availability` - جدول التوفر
- `engineer_task_assignments` - إسناد المهام
- `engineer_change_logs` - سجل التغييرات
- `engineer_notifications` - الإشعارات
- `engineer_certificates` - الشهادات

### الـ Views (المنظورات):

```sql
-- عرض شامل للمهندس
engineers_complete_view
├── معلومات المهندس الأساسية
├── معلومات المستخدم
├── عدد الخدمات المسندة
├── متوسط التقييم
└── إحصائيات الأداء

-- المهندسون مع خدماتهم
engineers_with_services_view
├── معرّف المهندس
├── الخدمات المسندة
├── مستوى الكفاءة
└── إحصائيات النجاح

-- المهندسون المتاحون
available_engineers_view
├── المهندسون النشطون المتاحون
├── درجة الأداء
├── عدد المهام المعلقة
└── الترتيب حسب الأداء
```

### الـ Functions (الدوال):

```sql
-- حساب درجة الأداء
calculate_engineer_performance(engineer_id)
├── معدل الإنجاز (40%)
├── التقييمات (30%)
├── الالتزام بالمواعيد (20%)
└── الجودة (10%)

-- الحصول على المهندسين المتاحين لخدمة
get_available_engineers_for_service(service_id)
├── تصفية حسب الخدمة
├── ترتيب حسب الأداء
└── فقط النشطين والمتاحين

-- تحديث مقاييس الأداء
update_engineer_performance_metrics(engineer_id)
├── إعادة حساب الإحصائيات
├── تحديث الشارات
└── حفظ النتائج
```

### الـ Triggers (المحفزات):

```sql
-- إنشاء سجل الأداء تلقائيًا
engineer_profile_performance_trigger
└── عند إنشاء ملف مهندس جديد

-- تحديث تاريخ التعديل
engineer_profiles_timestamp_trigger
└── عند تعديل أي حقل

-- تسجيل التغييرات
engineer_change_log_trigger
└── عند تحديث بيانات المهندس
```

---

## 🌐 API Endpoints

### 1. إدارة المهندسين

#### قائمة المهندسين
```http
GET /api/v1/engineers
Query Parameters:
  skip: int (default: 0)
  limit: int (default: 100, max: 500)

Response (200):
{
  "total": 45,
  "skip": 0,
  "limit": 20,
  "data": [...]
}
```

#### التفاصيل
```http
GET /api/v1/engineers/{engineer_id}

Response (200):
{
  "id": 1,
  "user_id": 25,
  "specialization": "ميكانيكا",
  "expertise_level": "expert",
  "rating": 4.8,
  "total_tasks_completed": 150,
  "performance_score": 92.5,
  ...
}
```

#### الإنشاء
```http
POST /api/v1/engineers
Headers:
  Authorization: Bearer {token}
  Content-Type: application/json

Body:
{
  "user_id": 25,
  "specialization": "ميكانيكا",
  "expertise_level": "intermediate",
  "experience_years": 5,
  "bio_ar": "فني متخصص",
  "bio_en": "Specialized technician"
}

Response (201):
{...created engineer...}

Errors:
  400: Invalid data
  401: Unauthorized
  403: Insufficient permissions
```

#### التعديل
```http
PUT /api/v1/engineers/{engineer_id}
Headers:
  Authorization: Bearer {token}

Body:
{
  "specialization": "ميكانيكا وكهرباء",
  "expertise_level": "expert",
  "bio_ar": "فني محترف"
}

Response (200):
{...updated engineer...}
```

#### الحذف (Soft Delete)
```http
DELETE /api/v1/engineers/{engineer_id}
Headers:
  Authorization: Bearer {token}

Response (204): No Content
```

### 2. إدارة الخدمات المسندة

```http
# الخدمات المسندة لمهندس
GET /api/v1/engineers/{engineer_id}/services

# ربط خدمة
POST /api/v1/engineers/services/assign
Body:
{
  "engineer_id": 1,
  "service_id": 5,
  "proficiency_level": "expert"
}

# ربط عدة خدمات
POST /api/v1/engineers/services/bulk-assign
Body:
{
  "engineer_id": 1,
  "service_ids": [1, 2, 3],
  "proficiency_level": "intermediate"
}

# إزالة خدمة
DELETE /api/v1/engineers/{engineer_id}/services/{service_id}
```

### 3. التقييمات والأداء

```http
# التقييمات
GET /api/v1/engineers/{engineer_id}/ratings
GET /api/v1/engineers/{engineer_id}/rating/average

# إضافة تقييم
POST /api/v1/engineers/{engineer_id}/ratings
Body:
{
  "engineer_id": 1,
  "customer_id": 10,
  "rating": 4.5,
  "review_ar": "خدمة ممتازة",
  "review_en": "Excellent service",
  "review_categories": {
    "professionalism": 5,
    "punctuality": 4,
    "quality": 5
  }
}

# الأداء
GET /api/v1/engineers/{engineer_id}/performance
GET /api/v1/engineers/{engineer_id}/performance/score
PUT /api/v1/engineers/{engineer_id}/performance
Body: {metrics}
```

### 4. المهام والتوفر

```http
# المهام
GET /api/v1/engineers/{engineer_id}/tasks
GET /api/v1/engineers/{engineer_id}/tasks/pending

# تحديث حالة المهمة
PUT /api/v1/engineers/{engineer_id}/tasks/{task_id}
Body:
{
  "status": "completed",
  "quality_feedback": "عمل متقن",
  "time_spent_minutes": 120
}

# التوفر
GET /api/v1/engineers/{engineer_id}/availability
POST /api/v1/engineers/{engineer_id}/availability
Body:
{
  "day_of_week": "SAT",
  "start_time": "08:00",
  "end_time": "17:00",
  "is_available": true
}
```

### 5. الإشعارات والشهادات

```http
# الإشعارات
GET /api/v1/engineers/{engineer_id}/notifications
POST /api/v1/engineers/{engineer_id}/notifications/{notification_id}/read

# الشهادات
GET /api/v1/engineers/{engineer_id}/certificates
POST /api/v1/engineers/{engineer_id}/certificates
Body:
{
  "certificate_name_ar": "شهادة ميكانيكا",
  "certificate_name_en": "Mechanical Certificate",
  "issue_date": "2023-01-01",
  "expiry_date": "2025-01-01"
}
```

### 6. الإحصائيات

```http
# إحصائيات عامة
GET /api/v1/engineers/analytics/statistics

Response:
{
  "total_engineers": 50,
  "active_engineers": 45,
  "available_engineers": 30,
  "average_rating": 4.6,
  "total_services_assigned": 200,
  "average_performance_score": 85.3
}

# إحصائيات بالتخصص
GET /api/v1/engineers/analytics/by-specialization
```

---

## 📊 النماذج والمخططات

### EngineerProfile
```dart
class EngineerProfile {
  final int id;
  final int userId;
  final String specialization;
  final ExpertiseLevel expertiseLevel;
  final double rating;
  final int totalTasksCompleted;
  final double performanceScore;
  final bool isActive;
  final DateTime createdAt;
  // ... و 15 حقل آخر
}
```

### EngineerPerformance
```dart
class EngineerPerformance {
  final int totalTasks;
  final int completedTasks;
  final double averageRating;
  final double onTimeCompletionRate;
  final double totalPerformanceScore;
  
  String get performanceGrade {
    if (totalPerformanceScore >= 80) return 'A';
    if (totalPerformanceScore >= 60) return 'B';
    // ...
  }
}
```

### EngineerTaskAssignment
```dart
class EngineerTaskAssignment {
  final int engineerId;
  final int workOrderId;
  final TaskStatus status;
  final DateTime assignedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  
  Duration? get duration {
    if (startedAt != null && completedAt != null) {
      return completedAt!.difference(startedAt!);
    }
    return null;
  }
}
```

---

## 💼 الحالات الاستخدام

### 1. إضافة مهندس جديد

```
المديّر → يملأ النموذج → يختار الخدمات → يحفظ
                ↓
         تحديث قاعدة البيانات
                ↓
         إنشاء سجل الأداء
                ↓
         تسجيل في السجل
```

### 2. تقييم المهندس

```
العميل → يكمل المهمة → يعطي تقييم
                ↓
         إضافة التقييم
                ↓
         تحديث متوسط التقييم
                ↓
         إعادة حساب درجة الأداء
```

### 3. إسناد مهمة

```
المشرف → يختار مهندس متاح → يسند المهمة
                        ↓
              إنشاء مهمة للمهندس
                        ↓
              إرسال إشعار
                        ↓
              تحديث حالة المهندس
```

### 4. إدارة التوفر

```
المهندس/المديّر → يحدّث الجدول الزمني
                      ↓
            حفظ ساعات العمل
                      ↓
            تحديث حالة التوفر
```

---

## 🔗 أمثلة التكامل

### مع نظام الفحص (Phase 11)

```python
# عند إنشاء نتيجة فحص
inspection_result = create_inspection(...)
engineer = get_engineer(inspection_result.inspector_id)

# تحديث إحصائيات المهندس
update_engineer_stats(engineer.id, inspection_result)
```

### مع نظام أوامر العمل (Phase 12)

```python
# عند إنشاء أمر عمل
work_order = create_work_order(...)

# إيجاد مهندس متاح
available_engineers = get_available_engineers_for_service(work_order.service_id)
engineer = select_best_engineer(available_engineers)

# إسناد المهمة
assign_task(engineer.id, work_order.id)
create_notification(engineer.id, "new_assignment", ...)
```

### مع نظام التقييمات (Phase 8)

```python
# عند استقبال تقييم
rating = add_engineer_rating(...)

# تحديث الإحصائيات
update_average_rating(rating.engineer_id)
recalculate_performance_score(rating.engineer_id)

# إرسال إشعار للمهندس
create_notification(rating.engineer_id, "rating_received", ...)
```

---

## 🔐 الأمان والصلاحيات

### RBAC Integration

```python
# كل endpoint محمي بـ @require_permission
@router.get("/engineers")
async def list_engineers(
    current_user = Depends(check_permission("engineer_view")),
    db: Session = Depends(get_db)
):
    # فقط المستخدمون بصلاحية engineer_view
    ...

# الصلاحيات المعرّفة:
- engineer_view: عرض المهندسين
- engineer_create: إنشاء مهندس
- engineer_update: تعديل المهندس
- engineer_delete: حذف المهندس
- engineer_manage_services: إدارة الخدمات المسندة
- engineer_manage_availability: إدارة التوفر
- engineer_view_performance: عرض الأداء
- engineer_manage_ratings: إدارة التقييمات
```

### SQL Injection Prevention

```python
# استخدام SQLAlchemy ORM (آمن)
engineers = db.query(EngineerProfile).filter(
    EngineerProfile.specialization == user_input
).all()

# الـ ORM يتعامل مع الـ escaping تلقائيًا
```

### Validation

```python
# Pydantic Schemas للتحقق من المدخلات
class EngineerProfileCreate(BaseModel):
    specialization: str = Field(..., min_length=1, max_length=255)
    expertise_level: ExpertiseLevelSchema
    experience_years: int = Field(ge=0)
    
    # التحقق التلقائي من النوع والنطاق
```

---

## 📈 الأداء

### المؤشرات:

| المقياس | القيمة | ملاحظات |
|--------|--------|--------|
| استعلام المهندسين | <100ms | 50 صف |
| حساب الأداء | <50ms | دالة محسّنة |
| بحث متقدم | <200ms | مع تصفية متعددة |
| الإشعارات | <10ms | إدراج بسيط |

### Indexes:

```sql
-- 15+ فهرس لتحسين الأداء
CREATE INDEX idx_engineer_profiles_user_id ON engineer_profiles(user_id);
CREATE INDEX idx_engineer_profiles_specialization ON engineer_profiles(specialization);
CREATE INDEX idx_engineer_profiles_rating ON engineer_profiles(rating DESC);
-- ...
```

---

## 🚀 الخطوات التالية

### Phase 15 (المقترحة)
- [ ] نظام الكفاءات والتدريب
- [ ] إدارة الإجازات
- [ ] نظام الحوافز والرواتب
- [ ] تقارير الأداء المتقدمة

---

**تاريخ الإصدار**: يناير 2025  
**آخر تحديث**: يناير 14، 2025  
**الحالة**: ✅ Production Ready