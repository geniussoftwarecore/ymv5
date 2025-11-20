# ================================
# إدارة قاعدة البيانات
# AI Chatbot Service - Database Configuration
# ================================

import os
from sqlalchemy import create_engine, event, pool
from sqlalchemy.orm import sessionmaker, Session
from sqlalchemy.pool import QueuePool
from models import Base

# قراءة متغيرات البيئة
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://yaman_user:yaman_password@localhost:5433/yaman_workshop"
)

# إنشاء محرك قاعدة البيانات مع تكوين تجمع الاتصالات
engine = create_engine(
    DATABASE_URL,
    poolclass=QueuePool,
    pool_size=20,
    max_overflow=40,
    pool_recycle=3600,
    pool_pre_ping=True,  # التحقق من صحة الاتصال قبل الاستخدام
    echo=False,  # تعطيل طباعة SQL في الإنتاج
    connect_args={
        "connect_timeout": 10,
        "keepalives": 1,
        "keepalives_idle": 30,
    }
)


# حدث: فحص صحة الاتصال
@event.listens_for(engine, "connect")
def receive_connect(dbapi_conn, connection_record):
    """فحص صحة اتصال قاعدة البيانات"""
    cursor = dbapi_conn.cursor()
    cursor.execute("SELECT 1")
    cursor.close()


# إنشاء factory للجلسات
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
    expire_on_commit=False
)


def get_db() -> Session:
    """
    الحصول على جلسة قاعدة البيانات
    Dependency injection for FastAPI
    """
    db = SessionLocal()
    try:
        yield db
    except Exception as e:
        db.rollback()
        raise e
    finally:
        db.close()


async def get_async_db():
    """
    الحصول على جلسة قاعدة البيانات غير متزامنة
    Async database session
    """
    db = SessionLocal()
    try:
        yield db
    except Exception as e:
        db.rollback()
        raise e
    finally:
        db.close()


def init_db():
    """
    إنشاء جميع الجداول
    Initialize database tables
    """
    try:
        Base.metadata.create_all(bind=engine)
        print("✅ تم إنشاء/التحقق من جداول قاعدة البيانات بنجاح")
        print("✅ Database tables created/verified successfully")
    except Exception as e:
        print(f"❌ خطأ في إنشاء جداول قاعدة البيانات: {str(e)}")
        print(f"❌ Error creating database tables: {str(e)}")
        raise


def health_check():
    """
    فحص صحة الاتصال بقاعدة البيانات
    Database health check
    """
    try:
        db = SessionLocal()
        result = db.execute("SELECT 1")
        db.close()
        return True
    except Exception as e:
        print(f"❌ خطأ في الاتصال بقاعدة البيانات: {str(e)}")
        return False