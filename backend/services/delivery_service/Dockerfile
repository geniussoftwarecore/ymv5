# Dockerfile خدمة التسليم
# Delivery Service Dockerfile
# 2025-01-14

FROM python:3.11-slim

# تعيين مجلد العمل
WORKDIR /app

# تثبيت المكتبات النظام المطلوبة
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# نسخ ملف المتطلبات
COPY requirements.txt .

# تثبيت مكتبات Python
RUN pip install --no-cache-dir -r requirements.txt

# نسخ كود التطبيق
COPY . .

# إنشاء مجلد للتوقيعات
RUN mkdir -p /app/uploads/signatures

# تعريض المنفذ
EXPOSE 8008

# متغيرات البيئة
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# بدء التطبيق
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8008"]