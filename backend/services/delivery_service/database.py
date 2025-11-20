# قاعدة البيانات - Database Connection Management
# Database Session & Connection Pool Management
# 2025-01-14

import os
from sqlalchemy import create_engine, event, pool
from sqlalchemy.orm import sessionmaker, Session
from sqlalchemy.pool import QueuePool
from typing import Generator

DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://yaman_user:yaman_password@localhost:5432/yaman_workshop_db"
)

# إعدادات قائمة الانتظار للاتصالات
engine = create_engine(
    DATABASE_URL,
    echo=False,
    poolclass=QueuePool,
    pool_size=20,
    max_overflow=40,
    pool_pre_ping=True,
    pool_recycle=3600,
)

# معالج الاتصالات
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
    expire_on_commit=False
)

# استمع إلى أحداث الاتصال
@event.listens_for(engine, "connect")
def set_sqlite_pragma(dbapi_conn, connection_record):
    """تعيين الخيارات الافتراضية عند الاتصال"""
    cursor = dbapi_conn.cursor()
    cursor.execute("SET application_name = 'delivery_service'")
    cursor.close()

def get_db() -> Generator[Session, None, None]:
    """الحصول على جلسة قاعدة البيانات"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

def get_db_sync() -> Session:
    """الحصول على جلسة قاعدة البيانات المتزامنة"""
    return SessionLocal()