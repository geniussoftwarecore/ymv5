# 🚀 دليل البدء السريع - نظام التقييمات
## Phase 8: Quick Start Guide

---

## ✅ ما تم إنجازه

تم تطوير نظام تقييم العملاء متكامل يتضمن:

### 1️⃣ قاعدة البيانات
- ✅ جدول `customer_ratings` الرئيسي
- ✅ جداول الفئات والربط
- ✅ عروض (Views) متقدمة للإحصائيات
- ✅ دوال مساعدة وحساب إحصائي تلقائي

### 2️⃣ API Endpoints (Delivery Service)
- ✅ `POST /api/v1/work-orders/{id}/ratings` - إضافة تقييم
- ✅ `GET /api/v1/work-orders/{id}/ratings` - جلب تقييم
- ✅ `PUT /api/v1/ratings/{id}` - تحديث التقييم
- ✅ `DELETE /api/v1/ratings/{id}` - حذف التقييم
- ✅ `GET /api/v1/customers/{id}/ratings` - تقييمات العميل
- ✅ `GET /api/v1/ratings/statistics` - الإحصائيات

### 3️⃣ تقارير (Reporting Service)
- ✅ `GET /api/v1/reports/customer-ratings` - التقرير الشامل (التقرير السادس)
- ✅ `GET /api/v1/reports/daily-ratings` - التقارير اليومية
- ✅ `GET /api/v1/reports/monthly-ratings` - التقارير الشهرية

---

## 🛠️ خطوات التطبيق الفورية

### الخطوة 1: تطبيق الـ SQL

```bash
# افتح PostgreSQL واستخدم الأمر:
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid

# ثم انسخ وأعد محتوى الملف:
# database/init-scripts/11-customer-ratings-system.sql

# أو مباشرة:
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -f /docker-entrypoint-initdb.d/11-customer-ratings-system.sql
```

### الخطوة 2: إعادة تشغيل الخدمات

```bash
# توقف الخدمات الحالية
cd backend
docker-compose down

# أعد البناء
docker-compose build

# ابدأ من جديد
docker-compose up -d

# تحقق من الحالة
docker-compose ps
```

### الخطوة 3: اختبر الـ API

```bash
# 1. أضف تقييم جديد
curl -X POST http://localhost:8008/api/v1/work-orders/1/ratings \
  -H "Content-Type: application/json" \
  -d '{
    "work_order_id": 1,
    "customer_id": 1,
    "overall_rating": 5,
    "rating_level": "excellent",
    "service_quality_rating": 5,
    "staff_behavior_rating": 4,
    "time_efficiency_rating": 5,
    "price_value_rating": 4,
    "comments": "خدمة ممتازة جداً!",
    "rating_source": "mobile_app"
  }'

# 2. جلب التقييم
curl -X GET http://localhost:8008/api/v1/work-orders/1/ratings

# 3. جلب التقرير
curl -X GET "http://localhost:8006/api/v1/reports/customer-ratings"
```

---

## 📊 أمثلة على الاستخدام

### مثال 1: إضافة تقييم عند استلام السيارة

**الطلب**:
```bash
POST /api/v1/work-orders/123/ratings
{
  "work_order_id": 123,
  "customer_id": 45,
  "overall_rating": 4,
  "rating_level": "good",
  "service_quality_rating": 4,
  "staff_behavior_rating": 3,
  "time_efficiency_rating": 4,
  "price_value_rating": 4,
  "comments": "خدمة جيدة لكن الانتظار كان طويلاً قليلاً",
  "rating_source": "mobile_app",
  "device_type": "mobile",
  "ip_address": "192.168.1.100"
}
```

**الاستجابة**:
```json
{
  "id": 1,
  "uuid": "550e8400-e29b-41d4-a716-446655440000",
  "work_order_id": 123,
  "customer_id": 45,
  "overall_rating": 4,
  "rating_level": "good",
  "comments": "خدمة جيدة لكن الانتظار كان طويلاً قليلاً",
  "is_verified": true,
  "created_at": "2025-01-14T10:30:00",
  "updated_at": "2025-01-14T10:30:00"
}
```

---

### مثال 2: جلب التقرير الشامل

**الطلب**:
```bash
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
    {"rating_level": "excellent", "count": 80, "percentage": 53.33},
    {"rating_level": "good", "count": 50, "percentage": 33.33},
    {"rating_level": "fair", "count": 15, "percentage": 10.0},
    {"rating_level": "poor", "count": 4, "percentage": 2.67},
    {"rating_level": "very_poor", "count": 1, "percentage": 0.67}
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

### مثال 3: التقارير اليومية

**الطلب**:
```bash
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

## 🎯 الخطوات التالية في الواجهة الأمامية

### 1. شاشة التقييم في Flutter

```dart
// lib/features/delivery/screens/rating_screen.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class RatingScreen extends StatefulWidget {
  final int workOrderId;
  final int customerId;
  
  const RatingScreen({
    required this.workOrderId,
    required this.customerId,
  });

  @override
  _RatingScreenState createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int overallRating = 0;
  int serviceQualityRating = 0;
  int staffBehaviorRating = 0;
  int timeEfficiencyRating = 0;
  int priceValueRating = 0;
  String comments = '';
  bool isLoading = false;

  Future<void> submitRating() async {
    if (overallRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار تقييم كلي')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final dio = Dio();
      final response = await dio.post(
        'http://localhost:8008/api/v1/work-orders/${widget.workOrderId}/ratings',
        data: {
          'work_order_id': widget.workOrderId,
          'customer_id': widget.customerId,
          'overall_rating': overallRating,
          'rating_level': _getRatingLevel(overallRating),
          'service_quality_rating': serviceQualityRating > 0 ? serviceQualityRating : null,
          'staff_behavior_rating': staffBehaviorRating > 0 ? staffBehaviorRating : null,
          'time_efficiency_rating': timeEfficiencyRating > 0 ? timeEfficiencyRating : null,
          'price_value_rating': priceValueRating > 0 ? priceValueRating : null,
          'comments': comments.isEmpty ? null : comments,
          'rating_source': 'mobile_app',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('شكراً على تقييمك! سيساعدنا في تحسين خدماتنا'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: ${e.toString()}')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _getRatingLevel(int rating) {
    switch (rating) {
      case 5: return 'excellent';
      case 4: return 'good';
      case 3: return 'fair';
      case 2: return 'poor';
      case 1: return 'very_poor';
      default: return 'fair';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قيّم الخدمة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // التقييم الكلي
            const Text('التقييم الكلي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final rating = index + 1;
                return IconButton(
                  icon: Icon(
                    Icons.star,
                    color: rating <= overallRating ? Colors.amber : Colors.grey,
                    size: 40,
                  ),
                  onPressed: () => setState(() => overallRating = rating),
                );
              }),
            ),
            const SizedBox(height: 24),
            // التقييمات التفصيلية
            _buildRatingSection('جودة الخدمة', serviceQualityRating, (val) {
              setState(() => serviceQualityRating = val);
            }),
            _buildRatingSection('سلوك الموظفين', staffBehaviorRating, (val) {
              setState(() => staffBehaviorRating = val);
            }),
            _buildRatingSection('كفاءة الوقت', timeEfficiencyRating, (val) {
              setState(() => timeEfficiencyRating = val);
            }),
            _buildRatingSection('القيمة مقابل السعر', priceValueRating, (val) {
              setState(() => priceValueRating = val);
            }),
            const SizedBox(height: 24),
            // التعليقات
            const Text('التعليقات (اختياري)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              maxLines: 4,
              onChanged: (val) => setState(() => comments = val),
              decoration: InputDecoration(
                hintText: 'شارك رأيك وملاحظاتك...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // الزر
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitRating,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('إرسال التقييم'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSection(String label, int rating, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        Row(
          children: List.generate(5, (index) {
            final r = index + 1;
            return Expanded(
              child: IconButton(
                icon: Icon(
                  Icons.star,
                  color: r <= rating ? Colors.amber : Colors.grey,
                ),
                onPressed: () => onChanged(r),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
```

---

## ✨ الملخص

| العنصر | الحالة | الملف |
|-------|-------|------|
| قاعدة البيانات | ✅ | `11-customer-ratings-system.sql` |
| Models | ✅ | `delivery_service/models.py` |
| CRUD Operations | ✅ | `delivery_service/crud.py` |
| API Endpoints | ✅ | `delivery_service/main.py` |
| Reporting API | ✅ | `reporting/main.py` |
| التوثيق | ✅ | `PHASE8_CUSTOMER_RATINGS_IMPLEMENTATION.md` |

---

## 🔍 التحقق من الحالة

```bash
# تحقق من أن الجداول تم إنشاؤها
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "\dt work_orders.*"

# تحقق من الـ endpoints
curl http://localhost:8008/health
curl http://localhost:8006/health

# جرب إضافة تقييم
curl -X POST http://localhost:8008/api/v1/work-orders/1/ratings \
  -H "Content-Type: application/json" \
  -d '{"work_order_id":1,"customer_id":1,"overall_rating":5,"rating_level":"excellent"}'
```

---

## 📞 استكشاف الأخطاء

### الخطأ: جدول غير موجود

```
ERROR: relation "work_orders.customer_ratings" does not exist
```

**الحل**: تأكد من تطبيق ملف SQL:
```bash
docker exec yaman_postgres psql -U postgres -d yaman_hybrid < 11-customer-ratings-system.sql
```

### الخطأ: CORS

```
Access to XMLHttpRequest has been blocked by CORS policy
```

**الحل**: CORS مفعل بالفعل في كل الخدمات.

### الخطأ: 404 Not Found

تأكد من أن الخدمات تعمل:
```bash
docker-compose ps
docker-compose logs delivery_service
```

---

**تم إنشاء هذا الملف**: 14 يناير 2025  
**الحالة**: جاهز للاستخدام الفوري ✅