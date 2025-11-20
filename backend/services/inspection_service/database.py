"""
إدارة قاعدة البيانات لخدمة الفحص الأولي
Database connection management and session handling
"""

import os
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, Session
from sqlalchemy.pool import QueuePool
from dotenv import load_dotenv

load_dotenv()

# ===================================================================
# إعدادات قاعدة البيانات
# ===================================================================

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://yaman_user:yaman_pass@db:5432/yaman_workshop"
)

# تكوين محرك SQLAlchemy
engine = create_engine(
    DATABASE_URL,
    poolclass=QueuePool,
    pool_size=20,
    max_overflow=40,
    pool_pre_ping=True,  # اختبار الاتصال قبل الاستخدام
    echo=os.getenv("SQL_ECHO", "false").lower() == "true",
)

# إنشاء session factory
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
    expire_on_commit=False,
)

# ===================================================================
# دالة الحصول على جلسة قاعدة البيانات
# ===================================================================

async def get_db() -> Session:
    """
    الحصول على جلسة قاعدة البيانات
    استخدامها في Depends() لـ FastAPI
    
    مثال:
        async def create_item(db: Session = Depends(get_db)):
            ...
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def get_db_sync() -> Session:
    """
    الحصول على جلسة قاعدة البيانات بشكل متزامن (للاستخدام الخارج عن FastAPI)
    """
    db = SessionLocal()
    try:
        return db
    finally:
        db.close()

# ===================================================================
# دوال المساعدة
# ===================================================================

def init_db():
    """
    تهيئة قاعدة البيانات - إنشاء جميع الجداول
    """
    from models import Base
    Base.metadata.create_all(bind=engine)
    print("✅ تم تهيئة قاعدة البيانات بنجاح")

def close_db():
    """
    إغلاق الاتصال بقاعدة البيانات
    """
    engine.dispose()
    print("✅ تم إغلاق اتصال قاعدة البيانات")

async def check_db_connection() -> bool:
    """
    فحص اتصال قاعدة البيانات
    """
    try:
        db = SessionLocal()
        await db.execute("SELECT 1")
        db.close()
        return True
    except Exception as e:
        print(f"❌ خطأ في الاتصال بقاعدة البيانات: {e}")
        return False