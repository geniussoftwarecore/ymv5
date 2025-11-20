# استخدام صورة Python 3.11 الرسمية
FROM python:3.11-slim

# تعيين متغير البيئة لـ Python
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# تعيين مجلد العمل
WORKDIR /app

# تثبيت المتطلبات النظامية
RUN apt-get update && apt-get install -y \
    gcc \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# نسخ requirements.txt وتثبيت المتطلبات
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# نسخ الكود
COPY . .

# إنشاء مجلد uploads
RUN mkdir -p uploads/inspections

# تعيين المنفذ
EXPOSE 8008

# الأمر للتشغيل
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8008", "--reload"]