# 🚀 Phase 18 - Digital Guidance System - Quick Start Guide

## ⚡ 5-Minute Setup

### 1️⃣ **Database Migration (1 minute)**

```bash
# Copy SQL file to database container
docker cp database/init-scripts/20-phase18-digital-guidance.sql yaman_postgres:/tmp/

# Execute in PostgreSQL
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid -f /tmp/20-phase18-digital-guidance.sql

# Verify tables were created
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid -c "\dt" | grep guidance
```

**Expected output:**
```
 public | guidance_instructions
 public | guidance_steps
 public | guidance_media
 public | guidance_sessions
 public | guidance_step_executions
 public | guidance_digital_signatures
 public | guidance_audit_logs
 public | guidance_notifications
 public | guidance_ai_recommendations
```

---

### 2️⃣ **Backend Setup (1 minute)**

```bash
# Navigate to guidance service
cd backend/services/guidance

# Copy Python files
cp guidance_models_phase18.py models.py
cp guidance_crud_phase18.py crud.py
cp guidance_schemas_phase18.py schemas.py
cp guidance_endpoints_phase18.py endpoints.py

# Update main.py to include router
# Add this to your main FastAPI app:
```

**Add to `backend/services/guidance/main.py`:**
```python
from guidance_endpoints_phase18 import router as guidance_router

app = FastAPI()

# Include guidance routes
app.include_router(guidance_router)
```

**Restart service:**
```bash
# Using Docker Compose
docker-compose restart guidance_service

# Or manually
cd backend/services/guidance && uvicorn main:app --host 0.0.0.0 --port 8007
```

---

### 3️⃣ **Frontend Setup (1 minute)**

```bash
# Navigate to Flutter project
cd frontend/yaman_hybrid_flutter_app

# Copy Dart files
cp lib/features/guidance/models/guidance_models_phase18.dart lib/features/guidance/models/models.dart
cp lib/features/guidance/services/guidance_service_phase18.dart lib/features/guidance/services/service.dart
cp lib/features/guidance/providers/guidance_providers_phase18.dart lib/features/guidance/providers/providers.dart

# Get dependencies
flutter pub get

# Rebuild
flutter pub get && flutter build
```

---

### 4️⃣ **Verification (1 minute)**

```bash
# Test Backend API
curl -X GET "http://localhost:8007/api/v1/guidance/health" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Expected response:
# {
#   "status": "healthy",
#   "service": "guidance",
#   "timestamp": "2025-01-14T...",
#   "version": "1.0.0"
# }

# Create test guidance (admin user)
curl -X POST "http://localhost:8007/api/v1/guidance/instructions" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "تنظيف المحرك",
    "description": "دليل شامل لتنظيف وفحص المحرك",
    "priority": "high",
    "work_order_id": 1,
    "target_roles": ["Engineer", "Supervisor"]
  }'
```

---

## 📋 Quick Reference

### Permission Requirements

| الإجراء | الصلاحية المطلوبة |
|--------|-----------------|
| عرض التوجيهات | `guidance:view` |
| إنشاء تعليمات | `guidance:create` |
| تعيين تعليمات | `guidance:assign` |
| تنفيذ خطوات | `guidance:execute` |
| التحقق من التنفيذ | `guidance:validate` |
| توليد AI | `guidance:ai_generate` |
| تحميل PDF | `guidance:download_pdf` |
| عرض السجلات | `guidance:view_audit` |

### Role Permissions Matrix

| الدور | الصلاحيات |
|------|----------|
| **Admin** | جميع الصلاحيات ✅ |
| **Supervisor** | view, create, assign, validate, audit |
| **Engineer** | view, execute, download |
| **Customer** | view فقط |

---

## 🔌 Key API Endpoints

### Guidance Instructions
- `POST /api/v1/guidance/instructions` - إنشاء تعليمات جديدة
- `GET /api/v1/guidance/instructions/{id}` - الحصول على التعليمات
- `GET /api/v1/guidance/instructions/work-order/{id}` - التعليمات حسب أمر عمل
- `PATCH /api/v1/guidance/instructions/{id}` - تحديث
- `POST /api/v1/guidance/instructions/{id}/archive` - أرشفة

### Guidance Sessions
- `POST /api/v1/guidance/sessions/assign` - تعيين جلسة جديدة
- `GET /api/v1/guidance/sessions/{id}` - الحصول على جلسة
- `GET /api/v1/guidance/sessions/user/active` - الجلسات النشطة للمستخدم
- `GET /api/v1/guidance/sessions/overdue` - الجلسات المتأخرة

### Step Execution
- `POST /api/v1/guidance/steps/start` - بدء خطوة
- `POST /api/v1/guidance/steps/complete` - إكمال خطوة
- `POST /api/v1/guidance/steps/fail` - فشل خطوة
- `POST /api/v1/guidance/steps/skip` - تخطي خطوة
- `POST /api/v1/guidance/steps/validate` - التحقق من الخطوة

### Notifications
- `GET /api/v1/guidance/notifications/unread` - الإشعارات غير المقروءة
- `POST /api/v1/guidance/notifications/{id}/read` - وضع علامة كمقروءة

---

## 🐛 Troubleshooting

### مشكلة: "جداول غير موجودة"
```bash
# تحقق من تنفيذ الـ SQL
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid -c "SELECT * FROM guidance_instructions;"

# إذا فشل، أعد تنفيذ السكريبت
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid -f /tmp/20-phase18-digital-guidance.sql
```

### مشكلة: "خطأ في الصلاحيات"
```bash
# تأكد من إضافة الصلاحيات للأدوار
# في database في جدول role_permissions
INSERT INTO role_permissions (role_name, permission_name) VALUES 
('Engineer', 'guidance:execute'),
('Supervisor', 'guidance:validate'),
('Admin', 'guidance:create');
```

### مشكلة: "الخدمة لا تستجيب"
```bash
# تحقق من الحاوية
docker ps | grep guidance_service

# تحقق من السجلات
docker logs guidance_service

# أعد التشغيل
docker-compose restart guidance_service
```

---

## 🧪 Testing Checklist

- [ ] Health check endpoint يعمل
- [ ] يمكن إنشاء تعليمات جديدة
- [ ] يمكن تعيين تعليمات للمستخدمين
- [ ] يمكن بدء تنفيذ خطوات
- [ ] يمكن إكمال الخطوات مع الأدلة
- [ ] الإشعارات تصل للمشرفين
- [ ] السجل يحتوي على جميع العمليات
- [ ] التوقيعات الرقمية تُحفظ بشكل آمن

---

## 📞 Support

للمساعدة أو الأسئلة:
- 📧 التوثيق الكاملة: `🎯_PHASE18_FINAL_REPORT.md`
- 📊 ملخص التنفيذ: `✅_PHASE18_COMPLETE_SUMMARY.md`
- 🔧 استكشاف الأخطاء: راجع قسم الاستكشاف أعلاه

---

**✅ Phase 18 - Ready for Production!** 🎉