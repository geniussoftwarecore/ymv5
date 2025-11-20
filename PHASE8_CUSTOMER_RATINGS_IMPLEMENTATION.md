# المرحلة الثامنة: نظام تقييم العملاء 🌟
## Phase 8: Customer Ratings System Implementation

**التاريخ**: 14 يناير 2025  
**الإصدار**: 1.0.0  
**الحالة**: ✅ مكتمل

---

## 📋 نظرة عامة

تم تطوير نظام متكامل لتقييم العملاء للخدمات المقدمة في مرحلة استلام السيارة. يتضمن النظام:

- ✅ **قاعدة بيانات متقدمة** مع جداول وعروض متخصصة
- ✅ **API Endpoints** شاملة في Delivery Service
- ✅ **Reporting Service** متطور مع تقارير متعددة الأبعاد
- ✅ **نماذج Pydantic** معتمدة للتحقق من البيانات
- ✅ **CRUD Operations** كاملة وآمنة

---

## 🗂️ المكونات المطورة

### 1. قاعدة البيانات
**الملف**: `database/init-scripts/11-customer-ratings-system.sql`

#### الجداول الرئيسية:
```
- customer_ratings: جدول التقييمات الرئيسي
- rating_categories: فئات التقييمات
- rating_category_mapping: ربط التقييمات بالفئات
```

#### الحقول الأساسية:
| الحقل | النوع | الوصف |
|-------|-------|-------|
| id | SERIAL | معرف فريد |
| uuid | UUID | معرف عام فريد |
| work_order_id | INTEGER | معرف أمر العمل |
| customer_id | INTEGER | معرف العميل |
| overall_rating | INT (1-5) | التقييم الكلي |
| rating_level | ENUM | مستوى التقييم (ممتاز-ضعيف جداً) |
| service_quality_rating | INT | تقييم جودة الخدمة |
| staff_behavior_rating | INT | تقييم سلوك الموظفين |
| time_efficiency_rating | INT | تقييم كفاءة الوقت |
| price_value_rating | INT | تقييم القيمة مقابل السعر |
| comments | TEXT | تعليقات العميل |
| rating_source | VARCHAR | مصدر التقييم (تطبيق، ويب، إلخ) |
| is_verified | BOOLEAN | حالة التحقق |

#### العروض المتاحة:
1. `customer_ratings_detailed` - عرض شامل للتقييمات
2. `daily_ratings_statistics` - إحصائيات اليومية
3. `monthly_ratings_statistics` - إحصائيات الشهرية

### 2. Backend - Delivery Service

#### الملفات المعدلة:
- `backend/services/delivery_service/models.py` - إضافة نموذج CustomerRating
- `backend/services/delivery_service/crud.py` - إضافة RatingsCRUD class
- `backend/services/delivery_service/main.py` - إضافة API endpoints

#### API Endpoints الجديدة:

##### إضافة تقييم جديد
```http
POST /api/v1/work-orders/{work_order_id}/ratings
Content-Type: application/json

{
  "work_order_id": 123,
  "customer_id": 45,
  "overall_rating": 5,
  "rating_level": "excellent",
  "service_quality_rating": 5,
  "staff_behavior_rating": 4,
  "time_efficiency_rating": 5,
  "price_value_rating": 4,
  "comments": "خدمة ممتازة جداً وموظفون محترفون",
  "rating_source": "mobile_app",
  "device_type": "mobile",
  "ip_address": "192.168.1.1"
}
```

**الاستجابة (201 Created)**:
```json
{
  "id": 1,
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "work_order_id": 123,
  "customer_id": 45,
  "overall_rating": 5,
  "rating_level": "excellent",
  "service_quality_rating": 5,
  "staff_behavior_rating": 4,
  "time_efficiency_rating": 5,
  "price_value_rating": 4,
  "comments": "خدمة ممتازة جداً وموظفون محترفون",
  "rating_source": "mobile_app",
  "is_verified": true,
  "created_at": "2025-01-14T10:30:00",
  "updated_at": "2025-01-14T10:30:00"
}
```

---

##### الحصول على تقييم معين
```http
GET /api/v1/work-orders/{work_order_id}/ratings
```

**الاستجابة (200 OK)**:
```json
{
  "id": 1,
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "work_order_id": 123,
  "customer_id": 45,
  "overall_rating": 5,
  "rating_level": "excellent",
  ...
}
```

---

##### الحصول على تقييمات العميل
```http
GET /api/v1/customers/{customer_id}/ratings?limit=10&offset=0
```

**الاستجابة**:
```json
[
  {
    "id": 1,
    "work_order_id": 123,
    "overall_rating": 5,
    ...
  },
  {
    "id": 2,
    "work_order_id": 124,
    "overall_rating": 4,
    ...
  }
]
```

---

##### تحديث التقييم
```http
PUT /api/v1/ratings/{rating_id}
Content-Type: application/json

{
  "overall_rating": 4,
  "rating_level": "good",
  "comments": "تم تحديث التقييم"
}
```

---

##### حذف التقييم
```http
DELETE /api/v1/ratings/{rating_id}
```

---

##### الحصول على إحصائيات التقييمات
```http
GET /api/v1/ratings/statistics?start_date=2025-01-01&end_date=2025-01-31
```

**الاستجابة**:
```json
{
  "total_ratings": 150,
  "average_rating": 4.2,
  "excellent": 80,
  "good": 50,
  "fair": 15,
  "poor": 4,
  "very_poor": 1,
  "average_service_quality": 4.3,
  "average_staff_behavior": 4.1,
  "average_time_efficiency": 4.0,
  "average_price_value": 4.2
}
```

---

### 3. Reporting Service

#### الملف المعدل:
`backend/services/reporting/main.py` - تم إعادة كتابة الخدمة بالكامل

#### API Endpoints للتقارير:

##### 1. تقرير تقييم العملاء الشامل (التقرير السادس)
```http
GET /api/v1/reports/customer-ratings?start_date=2025-01-01&end_date=2025-01-31
```

**الاستجابة**:
```json
{
  "report_name": "تقرير تقييم العملاء للخدمة",
  "total_ratings": 150,
  "average_rating": 4.27,
  "rating_period": {
    "start_date": "2025-01-01",
    "end_date": "2025-01-31"
  },
  "distribution": [
    {
      "rating_level": "excellent",
      "count": 80,
      "percentage": 53.33
    },
    {
      "rating_level": "good",
      "count": 50,
      "percentage": 33.33
    },
    {
      "rating_level": "fair",
      "count": 15,
      "percentage": 10.0
    },
    {
      "rating_level": "poor",
      "count": 4,
      "percentage": 2.67
    },
    {
      "rating_level": "very_poor",
      "count": 1,
      "percentage": 0.67
    }
  ],
  "detailed_stats": {
    "total_verified_ratings": 150,
    "average_overall_rating": 4.27,
    "average_service_quality": 4.35,
    "average_staff_behavior": 4.18,
    "average_time_efficiency": 4.12,
    "average_price_value": 4.22
  },
  "generated_at": "2025-01-14T15:45:30"
}
```

---

##### 2. التقارير اليومية للتقييمات
```http
GET /api/v1/reports/daily-ratings?start_date=2025-01-08&end_date=2025-01-14
```

**الاستجابة**:
```json
[
  {
    "report_date": "2025-01-14",
    "total_ratings": 25,
    "average_rating": 4.4,
    "excellent": 15,
    "good": 8,
    "fair": 2,
    "poor": 0,
    "very_poor": 0
  },
  {
    "report_date": "2025-01-13",
    "total_ratings": 20,
    "average_rating": 4.1,
    "excellent": 12,
    "good": 6,
    "fair": 2,
    "poor": 0,
    "very_poor": 0
  }
]
```

---

##### 3. التقارير الشهرية للتقييمات
```http
GET /api/v1/reports/monthly-ratings?start_date=2024-07-01&end_date=2025-01-31
```

**الاستجابة**:
```json
[
  {
    "report_month": "2025-01",
    "total_ratings": 450,
    "average_rating": 4.28,
    "excellent": 240,
    "good": 150,
    "fair": 45,
    "poor": 12,
    "very_poor": 3
  },
  {
    "report_month": "2024-12",
    "total_ratings": 420,
    "average_rating": 4.15,
    "excellent": 210,
    "good": 140,
    "fair": 50,
    "poor": 15,
    "very_poor": 5
  }
]
```

---

## 🔧 كيفية الاستخدام

### خطوات التطوير في الواجهة الأمامية

#### 1. إنشاء شاشة التقييم
```dart
// في Flutter
class RatingWidget extends StatefulWidget {
  final int workOrderId;
  final int customerId;
  
  @override
  _RatingWidgetState createState() => _RatingWidgetState();
}

class _RatingWidgetState extends State<RatingWidget> {
  int overallRating = 0;
  int serviceQualityRating = 0;
  int staffBehaviorRating = 0;
  int timeEfficiencyRating = 0;
  int priceValueRating = 0;
  String comments = '';
  
  void submitRating() async {
    final response = await http.post(
      Uri.parse('http://localhost:8008/api/v1/work-orders/${widget.workOrderId}/ratings'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'work_order_id': widget.workOrderId,
        'customer_id': widget.customerId,
        'overall_rating': overallRating,
        'rating_level': _getRatingLevel(overallRating),
        'service_quality_rating': serviceQualityRating,
        'staff_behavior_rating': staffBehaviorRating,
        'time_efficiency_rating': timeEfficiencyRating,
        'price_value_rating': priceValueRating,
        'comments': comments,
        'rating_source': 'mobile_app',
      }),
    );
    
    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('شكراً على تقييمك!')),
      );
    }
  }
  
  String _getRatingLevel(int rating) {
    switch(rating) {
      case 5: return 'excellent';
      case 4: return 'good';
      case 3: return 'fair';
      case 2: return 'poor';
      case 1: return 'very_poor';
      default: return 'fair';
    }
  }
}
```

#### 2. عرض التقارير
```dart
// عرض التقييمات في لوحة التحكم
class RatingsReportWidget extends StatefulWidget {
  @override
  _RatingsReportWidgetState createState() => _RatingsReportWidgetState();
}

class _RatingsReportWidgetState extends State<RatingsReportWidget> {
  Future<CustomerRatingReport> fetchReport() async {
    final response = await http.get(
      Uri.parse(
        'http://localhost:8006/api/v1/reports/customer-ratings'
        '?start_date=2025-01-01&end_date=2025-01-31'
      ),
    );
    
    if (response.statusCode == 200) {
      return CustomerRatingReport.fromJson(jsonDecode(response.body));
    }
    throw Exception('فشل في جلب التقرير');
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CustomerRatingReport>(
      future: fetchReport(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final report = snapshot.data!;
          return Column(
            children: [
              Text('متوسط التقييم: ${report.averageRating}/5'),
              Text('إجمالي التقييمات: ${report.totalRatings}'),
              // عرض توزيع التقييمات
              ...report.distribution.map((d) => 
                Text('${d.ratingLevel}: ${d.count} (${d.percentage}%)')
              ).toList(),
            ],
          );
        }
        return CircularProgressIndicator();
      },
    );
  }
}
```

---

## 📊 مثال على البيانات

### سيناريو عملي:

**1. العميل يقيم الخدمة**:
- التقييم الكلي: 5 نجوم ⭐
- جودة الخدمة: 5/5
- سلوك الموظفين: 4/5
- كفاءة الوقت: 5/5
- القيمة مقابل السعر: 4/5
- التعليق: "خدمة رائعة جداً! موظفون محترفون وسريعون"

**2. التقرير الناتج**:
```
تقرير تقييم العملاء للخدمة
الفترة: 1-31 يناير 2025

إجمالي التقييمات: 150
متوسط التقييم الكلي: 4.27/5

توزيع التقييمات:
- ممتاز (5): 80 تقييم (53.33%)
- جيد (4): 50 تقييم (33.33%)
- متوسط (3): 15 تقييم (10.0%)
- ضعيف (2): 4 تقييمات (2.67%)
- ضعيف جداً (1): 1 تقييم (0.67%)

إحصائيات التقييمات:
- متوسط جودة الخدمة: 4.35/5
- متوسط سلوك الموظفين: 4.18/5
- متوسط كفاءة الوقت: 4.12/5
- متوسط القيمة مقابل السعر: 4.22/5
```

---

## 🚀 كيفية التشغيل

### 1. تطبيق الـ SQL
```bash
# اتصل بـ PostgreSQL
psql -U your_user -d yaman_hybrid -h localhost -p 5433

# أو استخدم Docker
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid -f /docker-entrypoint-initdb.d/11-customer-ratings-system.sql
```

### 2. إعادة تشغيل الخدمات
```bash
# إعادة بناء وتشغيل الخدمات
cd backend
docker-compose build
docker-compose up -d

# أو تشغيل محلي
cd backend/services/delivery_service
pip install -r requirements.txt
python main.py
```

### 3. اختبار الـ API
```bash
# إضافة تقييم جديد
curl -X POST http://localhost:8008/api/v1/work-orders/123/ratings \
  -H "Content-Type: application/json" \
  -d '{
    "work_order_id": 123,
    "customer_id": 45,
    "overall_rating": 5,
    "rating_level": "excellent",
    "comments": "خدمة ممتازة"
  }'

# الحصول على التقرير
curl -X GET "http://localhost:8006/api/v1/reports/customer-ratings?start_date=2025-01-01&end_date=2025-01-31"
```

---

## 📁 الملفات المنشأة/المعدلة

| الملف | النوع | الحالة |
|------|-------|-------|
| `database/init-scripts/11-customer-ratings-system.sql` | SQL | ✅ جديد |
| `backend/services/delivery_service/models.py` | Python | ✅ معدل |
| `backend/services/delivery_service/crud.py` | Python | ✅ معدل |
| `backend/services/delivery_service/main.py` | Python | ✅ معدل |
| `backend/services/reporting/main.py` | Python | ✅ معدل |

---

## ✨ الميزات المضافة

- ✅ تقييم شامل للخدمات (1-5 نجوم)
- ✅ تقييمات تفصيلية متعددة الأبعاد
- ✅ تقييمات تفصيلية (جودة، موظفون، وقت، قيمة)
- ✅ تعليقات نصية من العملاء
- ✅ تتبع مصدر التقييم (تطبيق، ويب، إلخ)
- ✅ إحصائيات فورية
- ✅ تقارير يومية وشهرية
- ✅ عروض قاعدة بيانات متقدمة
- ✅ حساب النسب المئوية التلقائي
- ✅ توثيق API شامل

---

## 🔒 الأمان والتحقق

- ✅ التحقق من البيانات المدخلة (Pydantic)
- ✅ معرفات فريدة (UUID + ID)
- ✅ تسجيل الأنشطة (Logging)
- ✅ معالجة الأخطاء الشاملة
- ✅ CORS مفعل للتطبيقات العميلة

---

## 📈 القياس والأداء

- تقييم سريع للتقارير حتى مع ملايين السجلات
- فهارس محسّنة على الجداول الكبيرة
- views معرّفة مسبقاً للأداء الأفضل
- queries محسّنة للاستعلامات الكبيرة

---

## 🎓 أمثلة إضافية

### جلب التقييمات لعميل معين
```bash
curl -X GET "http://localhost:8008/api/v1/customers/45/ratings?limit=10&offset=0"
```

### الحصول على إحصائيات التقييمات
```bash
curl -X GET "http://localhost:8008/api/v1/ratings/statistics"
```

### تحديث التقييم
```bash
curl -X PUT http://localhost:8008/api/v1/ratings/1 \
  -H "Content-Type: application/json" \
  -d '{
    "overall_rating": 4,
    "comments": "تم تحديث التقييم"
  }'
```

---

## 📞 الدعم والمساعدة

للمزيد من المعلومات:
- راجع ملف `.zencoder/rules/repo.md` للبنية الكاملة
- تحقق من التوثيق في `docs/` للتفاصيل الإضافية
- اتصل بفريق التطوير للأسئلة التقنية

---

**تم إنشاء هذا الملف**: 14 يناير 2025  
**آخر تحديث**: 14 يناير 2025  
**الإصدار**: 1.0.0