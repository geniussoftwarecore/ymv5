# دليل النشر - المرحلة السابعة
# Phase 7: Deployment & Integration Guide

## 🚀 دليل النشر الشامل
### Complete Deployment Guide

---

## المحتويات
1. [التحضيرات الأولية](#التحضيرات-الأولية)
2. [إعداد متغيرات البيئة](#إعداد-متغيرات-البيئة)
3. [إعداد قاعدة البيانات](#إعداد-قاعدة-البيانات)
4. [النشر مع Docker](#النشر-مع-docker)
5. [النشر بدون Docker](#النشر-بدون-docker)
6. [التحقق من النشر](#التحقق-من-النشر)
7. [استكشاف الأخطاء](#استكشاف-الأخطاء)

---

## التحضيرات الأولية
### Prerequisites

### المتطلبات المطلوبة
```bash
✓ Docker & Docker Compose (للنشر مع Docker)
✓ Python 3.11+
✓ PostgreSQL 13+
✓ OpenAI API Key
✓ Twilio Account (للإشعارات)
✓ SendGrid API Key (للبريد - اختياري)
✓ Git
```

### المنافذ المطلوبة
```
المنفذ 5432: قاعدة البيانات PostgreSQL
المنفذ 8001-8006: الخدمات الأخرى
المنفذ 8009: خدمة AI Chatbot (الجديد)
```

---

## إعداد متغيرات البيئة
### Environment Configuration

### الخطوة 1: نسخ ملف .env.example

```bash
cd backend/services/ai_chatbot_service
cp .env.example .env
```

### الخطوة 2: تعديل ملف .env

```env
# ================================
# قاعدة البيانات
# ================================
DATABASE_URL=postgresql://yaman_user:yaman_password@localhost:5432/yaman_workshop
DATABASE_POOL_SIZE=20
DATABASE_MAX_OVERFLOW=40
DATABASE_POOL_RECYCLE=3600

# ================================
# OpenAI Configuration
# ================================
OPENAI_API_KEY=sk-xxx...xxx
OPENAI_MODEL=gpt-3.5-turbo
OPENAI_TEMPERATURE=0.7
OPENAI_MAX_TOKENS=2000

# ================================
# Twilio Configuration
# ================================
TWILIO_ACCOUNT_SID=ACxxx...xxx
TWILIO_AUTH_TOKEN=xxx...xxx
TWILIO_WHATSAPP_NUMBER=+1234567890
TWILIO_SMS_NUMBER=+1234567890

# ================================
# SendGrid Configuration (إذا كان مفعلاً)
# ================================
SENDGRID_API_KEY=SG.xxx...xxx
SENDGRID_FROM_EMAIL=noreply@yaman-workshop.com

# ================================
# SMTP Configuration (البديل)
# ================================
SMTP_SERVER=smtp.gmail.com
SMTP_PORT=587
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_FROM_EMAIL=noreply@yaman-workshop.com

# ================================
# تكوين الخدمة
# ================================
SERVICE_PORT=8009
SERVICE_HOST=0.0.0.0
LOG_LEVEL=INFO
ENVIRONMENT=production

# ================================
# الأمان
# ================================
JWT_SECRET_KEY=your-super-secret-key-change-this
JWT_ALGORITHM=HS256
JWT_EXPIRATION_HOURS=24
```

### ⚠️ تحذيرات أمنية

```bash
❌ لا تضع مفاتيح API في الكود أبداً
❌ لا تشارك ملف .env مع أحد
❌ غيّر جميع المفاتيح الافتراضية
❌ استخدم متغيرات البيئة في الخادم
✅ استخدم أدوات إدارة المفاتيح (مثل HashiCorp Vault)
✅ قم بتدوير المفاتيح بانتظام
✅ استخدم HTTPS فقط في الإنتاج
```

---

## إعداد قاعدة البيانات
### Database Setup

### الخطوة 1: التحقق من اتصال قاعدة البيانات

```bash
# اختبر الاتصال
psql -h localhost -U yaman_user -d yaman_workshop -c "SELECT NOW();"
```

### الخطوة 2: تشغيل سكريبت التهيئة

```bash
# الطريقة 1: مباشر
psql -h localhost -U yaman_user -d yaman_workshop \
  -f database/init-scripts/10-ai-chatbot-complete.sql

# الطريقة 2: من داخل psql
psql -h localhost -U yaman_user -d yaman_workshop
\i database/init-scripts/10-ai-chatbot-complete.sql

# الطريقة 3: في حاوية Docker
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop \
  -f /init-scripts/10-ai-chatbot-complete.sql
```

### الخطوة 3: التحقق من الجداول

```sql
-- تحقق من الجداول
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name LIKE 'chat%' OR table_name LIKE 'ai_%';

-- النتيجة المتوقعة:
-- chat_logs
-- chat_sessions
-- ai_system_prompts
-- chat_notifications_log
-- ai_analytics
```

### الخطوة 4: إدراج البيانات الأولية

```sql
-- تحقق من قوالب النظام
SELECT * FROM ai_system_prompts;

-- إذا كانت فارغة، أدرج قوالب افتراضية:
INSERT INTO ai_system_prompts (
  name, content_ar, content_en, tone, context, recommended_model
) VALUES (
  'customer_support_ar',
  'أنت مساعد خدمة عملاء محترف...',
  'You are a professional customer service assistant...',
  'professional',
  'customer_support',
  'gpt-3.5-turbo'
);
```

---

## النشر مع Docker
### Docker Deployment

### الخطوة 1: بناء الصورة

```bash
cd backend/services/ai_chatbot_service

# بناء الصورة
docker build -t yaman/ai-chatbot:latest .

# اختبر الصورة محلياً (اختياري)
docker run -it --rm yaman/ai-chatbot:latest python -m pytest
```

### الخطوة 2: دفع الصورة إلى السجل (Registry)

```bash
# إذا كنت تستخدم Docker Hub
docker tag yaman/ai-chatbot:latest your-registry/yaman-ai-chatbot:latest
docker push your-registry/yaman-ai-chatbot:latest

# أو للسجل المحلي:
docker tag yaman/ai-chatbot:latest localhost:5000/yaman-ai-chatbot:latest
docker push localhost:5000/yaman-ai-chatbot:latest
```

### الخطوة 3: تحديث docker-compose.yml

**ملف**: `backend/docker-compose.yml`

```yaml
version: '3.8'

services:
  # الخدمات الأخرى...
  
  # ✨ خدمة AI Chatbot (الجديدة)
  ai_chatbot:
    build:
      context: ./services/ai_chatbot_service
      dockerfile: Dockerfile
    container_name: yaman_ai_chatbot
    ports:
      - "8009:8009"
    environment:
      # قاعدة البيانات
      DATABASE_URL: postgresql://${DB_USER}:${DB_PASSWORD}@db:5432/${DB_NAME}
      DATABASE_POOL_SIZE: 20
      DATABASE_MAX_OVERFLOW: 40
      
      # OpenAI
      OPENAI_API_KEY: ${OPENAI_API_KEY}
      OPENAI_MODEL: gpt-3.5-turbo
      
      # Twilio
      TWILIO_ACCOUNT_SID: ${TWILIO_ACCOUNT_SID}
      TWILIO_AUTH_TOKEN: ${TWILIO_AUTH_TOKEN}
      
      # SendGrid (اختياري)
      SENDGRID_API_KEY: ${SENDGRID_API_KEY:-}
      
      # SMTP
      SMTP_SERVER: ${SMTP_SERVER}
      SMTP_PORT: ${SMTP_PORT}
      SMTP_USERNAME: ${SMTP_USERNAME}
      SMTP_PASSWORD: ${SMTP_PASSWORD}
      
      # الخدمة
      SERVICE_PORT: 8009
      LOG_LEVEL: ${LOG_LEVEL:-INFO}
      ENVIRONMENT: ${ENVIRONMENT:-development}
    
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_healthy
    
    networks:
      - yaman_network
    
    volumes:
      - ai-chatbot-logs:/app/logs
    
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8009/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
    
    restart: unless-stopped

volumes:
  ai-chatbot-logs:
    driver: local

networks:
  yaman_network:
    external: true
```

### الخطوة 4: تشغيل docker-compose

```bash
cd backend

# تشغيل الخدمات بما فيها AI Chatbot
docker-compose up -d

# تحقق من الخدمات
docker-compose ps

# عرض السجلات
docker-compose logs -f ai_chatbot

# أوقف الخدمات
docker-compose down
```

### الخطوة 5: التحقق من الحاوية

```bash
# تحقق من الحالة
docker ps | grep ai_chatbot

# عرض السجلات التفصيلية
docker logs -f yaman_ai_chatbot

# دخول الحاوية (للتصحيح)
docker exec -it yaman_ai_chatbot bash

# تشغيل الاختبارات داخل الحاوية
docker exec yaman_ai_chatbot pytest test_ai_chatbot_api.py -v
```

---

## النشر بدون Docker
### Manual Deployment

### الخطوة 1: نسخ المشروع

```bash
cd /opt/yaman_workshop
git clone <repo-url> .
cd backend/services/ai_chatbot_service
```

### الخطوة 2: إنشاء بيئة افتراضية

```bash
# إنشاء البيئة
python3.11 -m venv venv

# تفعيل البيئة
source venv/bin/activate  # Linux/Mac
# أو
venv\Scripts\activate  # Windows
```

### الخطوة 3: تثبيت المكتبات

```bash
pip install --upgrade pip setuptools wheel
pip install -r requirements.txt
```

### الخطوة 4: إعداد ملف .env

```bash
cp .env.example .env
# عدّل .env بمفاتيحك
nano .env
```

### الخطوة 5: تشغيل الخدمة

#### الطريقة 1: Uvicorn مباشر

```bash
uvicorn main:app --host 0.0.0.0 --port 8009
```

#### الطريقة 2: Gunicorn (الإنتاج)

```bash
pip install gunicorn

gunicorn main:app \
  --workers 4 \
  --worker-class uvicorn.workers.UvicornWorker \
  --bind 0.0.0.0:8009 \
  --timeout 120 \
  --access-logfile - \
  --error-logfile -
```

#### الطريقة 3: Supervisor (للعمل في الخلفية)

**ملف**: `/etc/supervisor/conf.d/yaman-ai-chatbot.conf`

```ini
[program:yaman-ai-chatbot]
process_name=%(program_name)s_%(process_num)02d
command=/opt/yaman_workshop/backend/services/ai_chatbot_service/venv/bin/gunicorn \
  main:app \
  --workers=4 \
  --worker-class=uvicorn.workers.UvicornWorker \
  --bind=0.0.0.0:8009
directory=/opt/yaman_workshop/backend/services/ai_chatbot_service
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/yaman-ai-chatbot.log
environment=DATABASE_URL="postgresql://user:pass@localhost:5432/db",OPENAI_API_KEY="sk-xxx"
```

```bash
# تحديث Supervisor
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start yaman-ai-chatbot
```

#### الطريقة 4: Systemd

**ملف**: `/etc/systemd/system/yaman-ai-chatbot.service`

```ini
[Unit]
Description=Yaman AI Chatbot Service
After=network.target

[Service]
Type=notify
User=www-data
WorkingDirectory=/opt/yaman_workshop/backend/services/ai_chatbot_service
Environment="PATH=/opt/yaman_workshop/backend/services/ai_chatbot_service/venv/bin"
ExecStart=/opt/yaman_workshop/backend/services/ai_chatbot_service/venv/bin/gunicorn \
  main:app \
  --workers=4 \
  --worker-class=uvicorn.workers.UvicornWorker \
  --bind=0.0.0.0:8009
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
# تفعيل الخدمة
sudo systemctl daemon-reload
sudo systemctl enable yaman-ai-chatbot
sudo systemctl start yaman-ai-chatbot
sudo systemctl status yaman-ai-chatbot
```

---

## التحقق من النشر
### Deployment Verification

### الخطوة 1: فحص صحة الخدمة

```bash
# اختبر Health Endpoint
curl http://localhost:8009/health

# النتيجة المتوقعة:
# {"status": "ok", "timestamp": "2025-01-14T10:30:00Z", "version": "1.0.0"}
```

### الخطوة 2: اختبارات الاتصال بالقاعدة

```bash
# اختبر اتصال قاعدة البيانات
curl -X POST http://localhost:8009/api/v1/chat/send \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "message_text": "مرحبا",
    "language": "ar",
    "role": "customer"
  }'
```

### الخطوة 3: تشغيل الاختبارات

```bash
# اختبر جميع الوحدات
pytest test_ai_chatbot_api.py -v

# اختبر وحدة معينة
pytest test_ai_chatbot_api.py::TestHealthEndpoint -v

# مع التغطية
pytest test_ai_chatbot_api.py --cov=. --cov-report=html
```

### الخطوة 4: فحص السجلات

```bash
# إذا كنت تستخدم Supervisor
tail -f /var/log/yaman-ai-chatbot.log

# إذا كنت تستخدم Systemd
journalctl -u yaman-ai-chatbot -f

# إذا كنت تستخدم Docker
docker logs -f yaman_ai_chatbot

# من Python مباشرة
python -c "
from main import app
import logging
logging.basicConfig(level=logging.DEBUG)
# سيطبع جميع السجلات
"
```

---

## استكشاف الأخطاء
### Troubleshooting

### المشكلة 1: فشل الاتصال بقاعدة البيانات

```bash
# التحقق من رابط قاعدة البيانات
python -c "
from database import engine
try:
    with engine.connect() as conn:
        print('✅ الاتصال ناجح')
except Exception as e:
    print(f'❌ خطأ: {e}')
"

# عرض رسائل الخطأ المفصلة
grep -i "database\|connection\|psycopg" /var/log/yaman-ai-chatbot.log
```

### المشكلة 2: فشل OpenAI API

```bash
# التحقق من مفتاح API
python -c "
import os
from openai import OpenAI
client = OpenAI(api_key=os.getenv('OPENAI_API_KEY'))
try:
    client.models.list()
    print('✅ مفتاح OpenAI صحيح')
except Exception as e:
    print(f'❌ خطأ OpenAI: {e}')
"
```

### المشكلة 3: بطء الاستجابة

```python
# تحليل الأداء
import time
from main import app
from fastapi.testclient import TestClient

client = TestClient(app)

start = time.time()
response = client.post(
    "/api/v1/chat/send",
    json={
        "user_id": 1,
        "message_text": "مرحبا",
        "language": "ar"
    }
)
elapsed = time.time() - start

print(f"⏱️ وقت الاستجابة: {elapsed:.2f} ثانية")
print(f"🔢 الحالة: {response.status_code}")
```

### المشكلة 4: مشاكل الذاكرة

```bash
# مراقبة استخدام الذاكرة
watch -n 1 "docker stats yaman_ai_chatbot"

# أو
ps aux | grep gunicorn

# تحديد عدد العمال المناسب
# Workers = (2 x CPU cores) + 1
# مثال: 4 أنوية = (2 x 4) + 1 = 9 عمال
```

### المشكلة 5: مشاكل في إرسال الإشعارات

```bash
# اختبر Twilio
python -c "
from notification_handler import WhatsAppNotificationHandler
handler = WhatsAppNotificationHandler()
result = handler.send('رسالة اختبار', '+966501234567')
print(f'النتيجة: {result}')
"

# اختبر SendGrid
python -c "
from notification_handler import EmailNotificationHandler
handler = EmailNotificationHandler()
result = handler.send_with_sendgrid('test@example.com', 'الموضوع', 'المحتوى')
print(f'النتيجة: {result}')
"
```

---

## نصائح الأداء والأمان
### Performance & Security Tips

### تحسين الأداء
```python
# 1. استخدم Connection Pooling
DATABASE_POOL_SIZE = 20
DATABASE_MAX_OVERFLOW = 40

# 2. فعّل Caching
from functools import lru_cache
@lru_cache(maxsize=128)
def get_system_prompt(context):
    ...

# 3. استخدم Async حيثما أمكن
async def send_notifications(...):
    tasks = [
        send_email(...),
        send_whatsapp(...),
        send_sms(...)
    ]
    results = await asyncio.gather(*tasks)

# 4. راقب الأداء
import time
start = time.time()
# أداء العملية
print(f"الوقت: {time.time() - start:.2f}s")
```

### تحسين الأمان
```bash
# 1. استخدم HTTPS دائماً في الإنتاج
# 2. ثبّت جدار الحماية (Firewall)
# 3. استخدم معرفات قوية وفريدة
# 4. فعّل مصادقة اثنين (2FA)
# 5. قم بتدوير المفاتيح بانتظام
# 6. راقب الوصول غير المصرح
# 7. قم بعمل نسخ احتياطي منتظمة
# 8. استخدم SSL/TLS للقاعدة
```

---

## الخلاصة
### Summary

✅ تم إعداد الخدمة بنجاح
✅ الاختبارات تمرت
✅ الأداء محسّن
✅ الأمان معزز

🚀 الخدمة جاهزة للإنتاج!

---

**دليل النشر الكامل - انتهى**

By Zencoder