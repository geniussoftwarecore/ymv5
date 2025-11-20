# 🎯 Phase 4: نظام الإشعارات والتنبيهات - دليل التطبيق الشامل

**Status**: ✅ **قيد الإنشاء - In Progress**
**التاريخ**: يناير 2025
**الإصدار**: 1.0.0

---

## 📋 جدول المحتويات

1. [نظرة عامة](#نظرة-عامة)
2. [البنية المعمارية](#البنية-المعمارية)
3. [قاعدة البيانات](#قاعدة-البيانات)
4. [الخلفية (Backend)](#الخلفية-backend)
5. [الواجهة الأمامية (Frontend)](#الواجهة-الأمامية-frontend)
6. [التكامل والإعدادات](#التكامل-والإعدادات)
7. [الاختبار](#الاختبار)
8. [استكشاف الأخطاء](#استكشاف-الأخطاء)

---

## نظرة عامة

### ✨ المميزات الرئيسية

- ✅ **إرسال متعدد القنوات**:
  - البريد الإلكتروني (Email/SMTP)
  - الرسائل النصية (SMS/Twilio)
  - واتساب (WhatsApp/Twilio)

- ✅ **إدارة المستقبلين**:
  - جميع المستخدمين
  - تصفية حسب الدور
  - مستخدمون محددون

- ✅ **تتبع مفصل**:
  - تتبع لكل مستقبل
  - تتبع لكل قناة
  - سجل الأخطاء

- ✅ **واجهة إدارية**:
  - نموذج إرسال شامل
  - سجل الإشعارات
  - إحصائيات التسليم

---

## البنية المعمارية

```
                          ┌─────────────────────────┐
                          │   Flutter Frontend      │
                          │  (Notifications Page)   │
                          └────────────┬────────────┘
                                       │
                                       ▼
                          ┌─────────────────────────┐
                          │   Dio HTTP Client       │
                          │  (API Communication)    │
                          └────────────┬────────────┘
                                       │
            ┌──────────────────────────┼──────────────────────────┐
            │                          │                          │
            ▼                          ▼                          ▼
    ┌───────────────┐        ┌───────────────┐        ┌───────────────┐
    │ POST /send    │        │ GET /list     │        │ GET /details  │
    └───────┬───────┘        └───────┬───────┘        └───────┬───────┘
            │                        │                        │
            └────────────────┬───────┴────────────────────────┘
                             │
                  ┌──────────▼──────────┐
                  │ Notifications API   │
                  │ (FastAPI/Port 8007) │
                  └──────────┬──────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
    ┌────────┐          ┌────────┐          ┌────────┐
    │ SMTP   │          │ Twilio │          │ Redis  │
    │(Email) │          │(SMS/WA)│          │(Cache) │
    └────┬───┘          └────┬───┘          └────┬───┘
         │                   │                   │
         └───────────────┬───┴───────────────┬───┘
                         │                   │
                  ┌──────▼─────────────────▼──┐
                  │   PostgreSQL Database      │
                  │ (notifications tables)     │
                  └────────────────────────────┘
```

---

## قاعدة البيانات

### ملف SQL الإنشاء

**الموقع**: `database/init-scripts/07-notifications-system.sql`

### الجداول الرئيسية

#### 1. جدول `notifications`
```sql
CREATE TABLE notifications (
  id SERIAL PRIMARY KEY,
  title VARCHAR(255),           -- عنوان الإشعار
  content TEXT,                 -- محتوى الإشعار
  channels VARCHAR(100),        -- القنوات المستخدمة
  email_channel BOOLEAN,        -- هل تم استخدام البريد
  whatsapp_channel BOOLEAN,     -- هل تم استخدام واتساب
  sms_channel BOOLEAN,          -- هل تم استخدام SMS
  
  audience_type VARCHAR(50),    -- نوع الجمهور
  audience_description VARCHAR(255), -- وصف الجمهور
  
  -- الإحصائيات
  total_recipients INTEGER,
  email_sent INTEGER,
  email_failed INTEGER,
  whatsapp_sent INTEGER,
  whatsapp_failed INTEGER,
  sms_sent INTEGER,
  sms_failed INTEGER,
  
  sent_by INTEGER,              -- معرف المشرف الذي أرسل
  sent_at TIMESTAMP,            -- وقت الإرسال
  status VARCHAR(50),           -- الحالة
  error_message TEXT
);
```

#### 2. جدول `notification_recipients`
```sql
CREATE TABLE notification_recipients (
  id SERIAL PRIMARY KEY,
  notification_id INTEGER,      -- المرجع للإشعار
  recipient_id INTEGER,         -- معرف المستقبل
  
  recipient_email VARCHAR(255), -- البريد الإلكتروني (مخزن مؤقتاً)
  recipient_phone VARCHAR(20),  -- رقم الهاتف (مخزن مؤقتاً)
  recipient_name VARCHAR(255),  -- الاسم (مخزن مؤقتاً)
  
  -- حالة البريد الإلكتروني
  email_status VARCHAR(50),
  email_error VARCHAR(255),
  email_sent_at TIMESTAMP,
  
  -- حالة واتساب
  whatsapp_status VARCHAR(50),
  whatsapp_error VARCHAR(255),
  whatsapp_sent_at TIMESTAMP,
  
  -- حالة الرسائل النصية
  sms_status VARCHAR(50),
  sms_error VARCHAR(255),
  sms_sent_at TIMESTAMP,
  
  created_at TIMESTAMP
);
```

---

## الخلفية (Backend)

### مسار الخدمة

**الموقع**: `backend/services/notifications_service/`

### الملفات الرئيسية

```
notifications_service/
├── main.py                    # تطبيق FastAPI الرئيسي
├── config.py                  # إعدادات الخدمة
├── models.py                  # نماذج SQLAlchemy
├── schemas.py                 # Pydantic schemas
├── api_routes.py              # API endpoints
├── notification_service.py    # خدمة الإرسال
├── crud.py                    # عمليات CRUD
├── database.py                # إدارة قاعدة البيانات
├── requirements.txt           # المكتبات المطلوبة
└── Dockerfile                 # إعدادات Docker
```

### API Endpoints

#### 1. إرسال إشعار
```
POST /api/v1/notifications/send
Content-Type: application/json

{
  "title": "عنوان الإشعار",
  "content": "محتوى الإشعار",
  "channels": ["Email", "SMS", "WhatsApp"],
  "audience_type": "all",
  "audience_ids": [1, 2, 3],
  "target_roles": ["Admin", "Supervisor"]
}

Response (201):
{
  "id": 1,
  "message": "تم إرسال الإشعار بنجاح",
  "total_recipients": 50,
  "statistics": [
    {"channel": "Email", "sent": 50, "failed": 0},
    {"channel": "SMS", "sent": 48, "failed": 2},
    {"channel": "WhatsApp", "sent": 45, "failed": 5}
  ],
  "status": "completed",
  "sent_at": "2025-01-14T10:30:00"
}
```

#### 2. جلب قائمة الإشعارات
```
GET /api/v1/notifications?page=1&page_size=10

Response (200):
{
  "total": 50,
  "page": 1,
  "page_size": 10,
  "items": [...]
}
```

#### 3. جلب تفاصيل الإشعار
```
GET /api/v1/notifications/{id}

Response (200):
{
  "id": 1,
  "title": "...",
  "content": "...",
  ...
}
```

#### 4. جلب بيانات المستقبلين
```
GET /api/v1/notifications/{id}/recipients

Response (200):
[
  {
    "id": 1,
    "notification_id": 1,
    "recipient_id": 5,
    "recipient_name": "أحمد علي",
    "email_status": "sent",
    "sms_status": "sent",
    "whatsapp_status": "failed"
  },
  ...
]
```

### تكوين Twilio

#### المتطلبات
```
TWILIO_ACCOUNT_SID=your-sid
TWILIO_AUTH_TOKEN=your-token
TWILIO_PHONE_NUMBER=+1234567890
TWILIO_WHATSAPP_NUMBER=+1234567890
```

#### استخدام Twilio Python SDK
```python
from twilio.rest import Client

client = Client(account_sid, auth_token)

# إرسال SMS
sms = client.messages.create(
    body="Hello!",
    from_="+1234567890",
    to="+966501234567"
)

# إرسال واتساب
msg = client.messages.create(
    body="Hello!",
    from_="whatsapp:+1234567890",
    to="whatsapp:+966501234567"
)
```

---

## الواجهة الأمامية (Frontend)

### الملفات المطلوبة

```
lib/features/admin/
├── data/
│   ├── models/
│   │   └── notification_model.dart
│   └── repositories/
│       └── notification_repository.dart
├── presentation/
│   ├── pages/
│   │   └── notifications_page.dart
│   ├── providers/
│   │   └── notification_providers.dart
│   └── widgets/
│       ├── send_notification_form.dart
│       ├── notifications_list.dart
│       ├── notification_card.dart
│       ├── delivery_stats_widget.dart
│       ├── channel_selector.dart
│       └── audience_selector.dart
```

### النماذج (Models)

#### Notification
```dart
class Notification {
  final int id;
  final String title;
  final String content;
  final String channels;
  final int totalRecipients;
  final int emailSent;
  final int smsSent;
  final int whatsappSent;
  // ...
}
```

#### NotificationRecipient
```dart
class NotificationRecipient {
  final int id;
  final int recipientId;
  final String recipientName;
  final String emailStatus;
  final String smsStatus;
  final String whatsappStatus;
  // ...
}
```

### State Management (Riverpod)

```dart
// قائمة الإشعارات
final notificationsProvider = 
  StateNotifierProvider<NotificationsNotifier, List<Notification>>();

// نموذج الإرسال
final notificationFormProvider = 
  StateNotifierProvider<NotificationFormNotifier, NotificationFormState>();

// بيانات المستقبلين
final notificationRecipientsProvider = 
  FutureProvider.family<List<NotificationRecipient>, int>();
```

---

## التكامل والإعدادات

### الخطوة 1: تحديث ملف .env

```bash
# Twilio
TWILIO_ACCOUNT_SID=your-account-sid
TWILIO_AUTH_TOKEN=your-auth-token
TWILIO_PHONE_NUMBER=+1234567890
TWILIO_WHATSAPP_NUMBER=+1234567890

# SMTP (Gmail Example)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_FROM_EMAIL=your-email@gmail.com
```

### الخطوة 2: تشغيل قاعدة البيانات

```bash
# تشغيل Docker Compose
docker-compose up -d

# سيقوم بتنفيذ جميع ملفات SQL في init-scripts
```

### الخطوة 3: التحقق من الخدمات

```bash
# Check notifications service
curl http://localhost:8007/health

# Check API documentation
http://localhost:8007/docs
```

---

## الاختبار

### اختبار Manual في Postman

#### 1. إرسال إشعار بسيط

```
POST http://localhost:8007/api/v1/notifications/send
Authorization: Bearer {token}
Content-Type: application/json

{
  "title": "اختبار الإشعارات",
  "content": "هذا اختبار لنظام الإشعارات المتعدد القنوات",
  "channels": ["Email"],
  "audience_type": "all"
}
```

#### 2. جلب الإشعارات

```
GET http://localhost:8007/api/v1/notifications?page=1&page_size=10
Authorization: Bearer {token}
```

#### 3. جلب بيانات المستقبلين

```
GET http://localhost:8007/api/v1/notifications/1/recipients
Authorization: Bearer {token}
```

---

## استكشاف الأخطاء

### الخطأ: "Invalid Twilio credentials"

**الحل**:
- تحقق من `TWILIO_ACCOUNT_SID` و `TWILIO_AUTH_TOKEN`
- تأكد من صحة أرقام الهاتف

### الخطأ: "SMTP authentication failed"

**الحل**:
- تحقق من `SMTP_USER` و `SMTP_PASSWORD`
- للـ Gmail: استخدم "App Password" بدلاً من كلمة المرور العادية

### الخطأ: "No recipients found"

**الحل**:
- تحقق من أن المستخدمين موجودون في قاعدة البيانات
- تأكد من أن لديهم بريد إلكتروني وأرقام هاتف

---

## الخطوات التالية

1. ✅ إنشاء قاعدة البيانات والجداول
2. ✅ بناء Backend service
3. 🔄 بناء Frontend components
4. 🔄 التكامل الكامل والاختبار
5. 🔄 نشر الإنتاج

---

**آخر تحديث**: يناير 2025
**المسئول**: فريق التطوير
**الحالة**: قيد الإنجاز ✅