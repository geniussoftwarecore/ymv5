# البدء السريع - المرحلة السابعة
# Phase 7: Quick Start Guide

## ⚡ البدء السريع (5 دقائق)
### Quick Start - 5 Minutes

---

## 📝 قائمة المراجعة السريعة
### Quick Checklist

```
☐ تثبيت المتطلبات
☐ إعداد متغيرات البيئة
☐ إعداد قاعدة البيانات
☐ تشغيل الخدمة
☐ اختبار الاتصال
☐ اختبار API
```

---

## 🚀 الخطوات السريعة

### 1. التحضير (دقيقة واحدة)

```bash
# انتقل إلى مجلد الخدمة
cd backend/services/ai_chatbot_service

# نسخ ملف البيئة
cp .env.example .env

# تعديل سريع (غيّر هذه المتغيرات فقط):
# - OPENAI_API_KEY: أدخل مفتاح OpenAI
# - DATABASE_URL: تأكد من صحة رابط القاعدة
nano .env
```

### 2. إعداد قاعدة البيانات (دقيقة واحدة)

```bash
# قم بتشغيل السكريبت
psql -h localhost -U yaman_user -d yaman_workshop \
  -f ../../init-scripts/10-ai-chatbot-complete.sql

# أو من داخل Docker
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop \
  -f /init-scripts/10-ai-chatbot-complete.sql
```

### 3. تشغيل الخدمة (دقيقة واحدة)

#### الطريقة الأولى: Docker (الأسهل)

```bash
cd backend

# ضيف الخدمة إلى docker-compose (انظر PHASE7_DEPLOYMENT_GUIDE.md)

# شغّل الخدمات
docker-compose up -d ai_chatbot

# تحقق
docker logs -f yaman_ai_chatbot
```

#### الطريقة الثانية: بدون Docker

```bash
cd backend/services/ai_chatbot_service

# إنشاء البيئة
python3.11 -m venv venv
source venv/bin/activate  # Linux/Mac
# أو: venv\Scripts\activate  # Windows

# تثبيت المكتبات
pip install -r requirements.txt

# تشغيل الخدمة
uvicorn main:app --host 0.0.0.0 --port 8009 --reload
```

### 4. اختبار الاتصال (دقيقة واحدة)

```bash
# اختبر Health Check
curl http://localhost:8009/health

# النتيجة المتوقعة:
# {"status": "ok", "timestamp": "..."}

# إذا نجح ✅ فأنت جاهز!
```

### 5. أول رسالة! (دقيقة واحدة)

```bash
# أرسل رسالة تجريبية
curl -X POST http://localhost:8009/api/v1/chat/send \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "message_text": "السلام عليكم، كيفك؟",
    "language": "ar",
    "role": "customer"
  }'

# يجب أن تحصل على رد من ChatGPT! 🎉
```

---

## 📱 استخدام من التطبيق Flutter

### الخطوة 1: تحديث الـ URL

**ملف**: `frontend/yaman_hybrid_flutter_app/lib/features/ai_chat/services/ai_chat_service.dart`

```dart
final aiChatDioProvider = Provider(
  (ref) => Dio(
    BaseOptions(
      baseUrl: 'http://your-server:8009/api/v1',  // ✏️ غيّر هنا
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  ),
);
```

### الخطوة 2: استخدام الصفحة

```dart
// في main.dart أو أي صفحة
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

// في صفحة معينة
class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: AIChatPage(
        userId: 1,
        orderId: 123,
      ),
    );
  }
}
```

---

## 🧪 اختبارات سريعة

### اختبر Backend

```bash
cd backend/services/ai_chatbot_service

# تشغيل الاختبارات
pytest test_ai_chatbot_api.py -v

# اختبر وحدة معينة
pytest test_ai_chatbot_api.py::TestHealthEndpoint -v

# مع التغطية
pytest test_ai_chatbot_api.py --cov
```

### اختبر API Manual

```bash
# 1. Check Health
curl http://localhost:8009/health

# 2. Send Message
curl -X POST http://localhost:8009/api/v1/chat/send \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "order_id": null,
    "message_text": "ما هي أسعار الصيانة؟",
    "language": "ar",
    "role": "customer"
  }'

# 3. Get Chat History
curl "http://localhost:8009/api/v1/chat/user/1/history?limit=10&offset=0"

# 4. Get Sessions
curl "http://localhost:8009/api/v1/sessions/1"

# 5. Send Notification
curl -X POST http://localhost:8009/api/v1/chat/notify \
  -H "Content-Type: application/json" \
  -d '{
    "chat_id": 1,
    "channels": ["email"],
    "email": "test@example.com"
  }'
```

---

## 🔍 استكشاف سريع للأخطاء

### المشكلة: فشل الاتصال بـ 8009

```bash
# تحقق من أن الخدمة تعمل
netstat -an | grep 8009

# أو
ss -tulpn | grep 8009

# إذا لم تكن تعمل، تحقق من السجلات
docker logs yaman_ai_chatbot
```

### المشكلة: خطأ "No module named 'openai'"

```bash
# أعد تثبيت المكتبات
pip install --force-reinstall -r requirements.txt
```

### المشكلة: خطأ في قاعدة البيانات

```bash
# تحقق من الاتصال
psql -h localhost -U yaman_user -d yaman_workshop -c "SELECT NOW();"

# تحقق من الجداول
psql -h localhost -U yaman_user -d yaman_workshop -c \
  "SELECT table_name FROM information_schema.tables WHERE table_schema='public';"
```

### المشكلة: خطأ OpenAI API

```bash
# تحقق من المفتاح
echo $OPENAI_API_KEY

# جرّب الاتصال مباشرة
python -c "
from openai import OpenAI
import os
client = OpenAI(api_key=os.getenv('OPENAI_API_KEY'))
print(client.models.list())
"
```

---

## 📊 مثال كامل

### سيناريو: عميل يسأل عن السيارة

```bash
# 1️⃣ يرسل العميل رسالة
curl -X POST http://localhost:8009/api/v1/chat/send \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 42,
    "order_id": 789,
    "message_text": "السيارة جاهزة الآن؟",
    "language": "ar",
    "role": "customer"
  }' | jq .

# ✅ النتيجة:
# {
#   "success": true,
#   "chatId": 456,
#   "messageText": "السيارة جاهزة الآن؟",
#   "replyText": "نعم، السيارة جاهزة وتحت الصيانة...",
#   "tokensUsed": 145,
#   "responseTimeMs": 1250,
#   "modelUsed": "gpt-3.5-turbo",
#   "createdAt": "2025-01-14T10:30:00Z"
# }

# 2️⃣ إرسال الرد عبر القنوات
curl -X POST http://localhost:8009/api/v1/chat/notify \
  -H "Content-Type: application/json" \
  -d '{
    "chat_id": 456,
    "channels": ["email", "whatsapp"],
    "email": "customer@example.com",
    "phone": "+966501234567"
  }' | jq .

# ✅ النتيجة:
# {
#   "success": true,
#   "notifications": [
#     {"channel": "email", "status": "sent"},
#     {"channel": "whatsapp", "status": "sent"}
#   ]
# }

# 3️⃣ الحصول على السجل
curl "http://localhost:8009/api/v1/chat/user/42/history" | jq .

# ✅ النتيجة:
# {
#   "total": 5,
#   "chats": [
#     {
#       "chatId": 456,
#       "userId": 42,
#       "messageText": "السيارة جاهزة الآن؟",
#       "replyText": "نعم، السيارة جاهزة...",
#       "createdAt": "2025-01-14T10:30:00Z"
#     },
#     ...
#   ]
# }
```

---

## 🎯 الخطوات التالية

بعد البدء السريع، يمكنك:

1. **اقرأ التفاصيل**
   - `PHASE7_AI_CHATBOT_COMPLETE.md` - الدليل الشامل
   - `PHASE7_DEPLOYMENT_GUIDE.md` - نشر في الإنتاج
   - `PHASE7_FILES_INDEX.md` - فهرس الملفات

2. **إعدادات متقدمة**
   - تفعيل الإشعارات عبر SMS
   - ضبط نموذج OpenAI
   - إضافة قوالب نظام مخصصة
   - تكوين الأمان والمصادقة

3. **المراقبة والصيانة**
   - مراقبة الأداء
   - تحليل السجلات
   - نسخ احتياطية منتظمة

---

## ❓ أسئلة شائعة

### س: كيف أغيّر النموذج من gpt-3.5-turbo إلى gpt-4؟

**ج:** عدّل ملف `.env`:
```env
OPENAI_MODEL=gpt-4
```

### س: كيف أضيف قالب نظام مخصص؟

**ج:** أدرج في قاعدة البيانات:
```sql
INSERT INTO ai_system_prompts (
  name, content_ar, content_en, tone, context, recommended_model
) VALUES (
  'sales_support_ar',
  'أنت متخصص مبيعات...',
  'You are a sales specialist...',
  'friendly',
  'sales',
  'gpt-3.5-turbo'
);
```

### س: كيف أختبر الإشعارات بدون مفاتيح حقيقية؟

**ج:** استخدم بيئة `development` واختبر محلياً:
```python
# في test_ai_chatbot_api.py
from notification_handler import MockNotificationHandler
handler = MockNotificationHandler()
# سيطبع الرسائل بدلاً من إرسالها
```

### س: ما هو المنفذ الافتراضي؟

**ج:** `8009` - يمكنك تغييره في `.env`:
```env
SERVICE_PORT=8009
```

---

## 🆘 الدعم

إذا واجهت مشاكل:

1. **تحقق من السجلات** 📋
   ```bash
   docker logs -f yaman_ai_chatbot
   # أو
   tail -f /var/log/yaman-ai-chatbot.log
   ```

2. **اقرأ الأخطاء** 🔍
   - ابحث عن الخطأ في `PHASE7_DEPLOYMENT_GUIDE.md`

3. **تشغيل الاختبارات** 🧪
   ```bash
   pytest test_ai_chatbot_api.py -v
   ```

4. **تحقق من المتطلبات** ✅
   - OpenAI API Key
   - قاعدة البيانات جاهزة
   - جميع المكتبات مثبتة

---

## 📞 معلومات سريعة

| العنصر | القيمة |
|--------|--------|
| **المنفذ** | 8009 |
| **Health Check** | `GET /health` |
| **API Base** | `http://localhost:8009/api/v1` |
| **قاعدة البيانات** | PostgreSQL 13+ |
| **ملف Config** | `.env` |
| **التوثيق** | `PHASE7_AI_CHATBOT_COMPLETE.md` |

---

**استمتع بـ AI Chatbot! 🤖✨**

By Zencoder