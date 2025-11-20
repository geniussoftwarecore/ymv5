# ================================
# Dockerfile - خدمة الدردشة الذكية
# AI Chatbot Service Container
# ================================

FROM python:3.11-slim

# تعيين متغير البيئة
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

# تثبيت المتطلبات النظام
RUN apt-get update && apt-get install -y \
    postgresql-client \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# تعيين مجلد العمل
WORKDIR /app

# نسخ متطلبات Python
COPY requirements.txt .

# تثبيت متطلبات Python
RUN pip install --upgrade pip && \
    pip install -r requirements.txt

# نسخ الملفات
COPY . .

# إنشاء مجلد السجلات
RUN mkdir -p /app/logs

# تعريض المنفذ
EXPOSE 8009

# فحص الصحة
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:8009/health')" || exit 1

# أمر البدء
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8009", "--log-level", "info"]