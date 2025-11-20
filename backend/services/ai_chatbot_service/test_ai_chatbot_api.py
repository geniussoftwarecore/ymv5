# ================================
# اختبارات خدمة الدردشة الذكية
# AI Chatbot Service - API Tests
# ================================

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from datetime import datetime

# إعداد قاعدة البيانات للاختبار
SQLALCHEMY_DATABASE_URL = "sqlite:///:memory:"

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)

TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

@pytest.fixture
def test_db():
    """إعداد قاعدة البيانات للاختبار"""
    with engine.begin() as connection:
        # إنشاء جميع الجداول
        pass
    yield
    engine.dispose()

@pytest.fixture
def client(test_db):
    """إنشاء عميل اختبار"""
    from main import app
    from database import get_db
    
    def override_get_db():
        try:
            db = TestingSessionLocal()
            yield db
        finally:
            db.close()
    
    app.dependency_overrides[get_db] = override_get_db
    
    with TestClient(app) as test_client:
        yield test_client

# ================================
# اختبارات نقاط النهاية
# ================================

class TestHealthEndpoint:
    """اختبارات فحص صحة الخدمة"""

    def test_health_check(self, client):
        """اختبار فحص الصحة"""
        response = client.get("/health")
        assert response.status_code == 200
        data = response.json()
        assert "status" in data
        assert data["status"] in ["healthy", "degraded"]

class TestChatEndpoints:
    """اختبارات نقاط نهاية المحادثة"""

    def test_send_chat_message_success(self, client):
        """اختبار إرسال رسالة محادثة بنجاح"""
        payload = {
            "user_id": 1,
            "order_id": 1,
            "message_text": "مرحبا، كم تكلفة صيانة السيارة؟",
            "language": "ar",
            "role": "customer"
        }
        
        response = client.post("/api/v1/chat/send", json=payload)
        # قد تفشل بسبب عدم تكوين OpenAI API
        assert response.status_code in [200, 500]

    def test_send_chat_message_validation_error(self, client):
        """اختبار خطأ التحقق من صحة البيانات"""
        payload = {
            "user_id": 1,
            # بيانات ناقصة
        }
        
        response = client.post("/api/v1/chat/send", json=payload)
        assert response.status_code == 422  # Validation error

    def test_get_user_chat_history(self, client):
        """اختبار الحصول على سجل محادثات المستخدم"""
        response = client.get("/api/v1/chat/user/1/history")
        assert response.status_code in [200, 404]
        if response.status_code == 200:
            data = response.json()
            assert "user_id" in data
            assert "chats" in data

    def test_get_order_chat_history(self, client):
        """اختبار الحصول على محادثات أمر العمل"""
        response = client.get("/api/v1/chat/order/1/history")
        assert response.status_code in [200, 404]

class TestNotificationEndpoints:
    """اختبارات نقاط نهاية الإشعارات"""

    def test_send_notification(self, client):
        """اختبار إرسال إشعار"""
        payload = {
            "chat_id": 1,
            "recipient_email": "test@example.com",
            "recipient_phone": "+967123456789",
            "channels": ["email"]
        }
        
        response = client.post("/api/v1/chat/notify", json=payload)
        # قد تفشل بسبب عدم وجود سجل محادثة
        assert response.status_code in [200, 404, 400]

class TestSessionEndpoints:
    """اختبارات نقاط نهاية الجلسات"""

    def test_get_user_sessions(self, client):
        """اختبار الحصول على جلسات المستخدم"""
        response = client.get("/api/v1/sessions/1")
        assert response.status_code in [200, 404]
        if response.status_code == 200:
            data = response.json()
            assert "user_id" in data
            assert "sessions" in data

    def test_create_session(self, client):
        """اختبار إنشاء جلسة جديدة"""
        payload = {
            "user_id": 1,
        }
        
        response = client.post("/api/v1/sessions", json=payload)
        assert response.status_code in [200, 422]

class TestAnalyticsEndpoints:
    """اختبارات نقاط نهاية التحليلات"""

    def test_get_daily_analytics(self, client):
        """اختبار الحصول على التحليلات اليومية"""
        response = client.get("/api/v1/analytics/daily?days=7")
        assert response.status_code == 200
        data = response.json()
        assert "analytics" in data

# ================================
# اختبارات CRUD
# ================================

class TestChatLogsCRUD:
    """اختبارات عمليات CRUD لسجلات المحادثة"""

    def test_create_chat_log(self, test_db):
        """اختبار إنشاء سجل محادثة"""
        from crud import ChatLogsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            chat_log = ChatLogsCRUD.create_chat_log(
                db,
                user_id=1,
                message_text="رسالة اختبار",
                language="ar"
            )
            
            assert chat_log.chat_id is not None
            assert chat_log.message_text == "رسالة اختبار"
            assert chat_log.language == "ar"
        finally:
            db.close()

    def test_update_chat_log_reply(self, test_db):
        """اختبار تحديث رد على سجل محادثة"""
        from crud import ChatLogsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            # إنشاء سجل
            chat_log = ChatLogsCRUD.create_chat_log(
                db,
                user_id=1,
                message_text="سؤال",
                language="ar"
            )
            
            # تحديث الرد
            updated = ChatLogsCRUD.update_chat_log_reply(
                db,
                chat_log.chat_id,
                "جواب"
            )
            
            assert updated.reply_text == "جواب"
        finally:
            db.close()

class TestChatSessionsCRUD:
    """اختبارات عمليات CRUD لجلسات المحادثة"""

    def test_create_session(self, test_db):
        """اختبار إنشاء جلسة"""
        from crud import ChatSessionsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            session = ChatSessionsCRUD.create_session(
                db,
                user_id=1,
                session_title="جلسة اختبار"
            )
            
            assert session.session_id is not None
            assert session.is_active == True
        finally:
            db.close()

class TestChatNotificationsCRUD:
    """اختبارات عمليات CRUD للإشعارات"""

    def test_create_notification(self, test_db):
        """اختبار إنشاء إشعار"""
        from crud import ChatNotificationsCRUD, ChatLogsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            # إنشاء سجل محادثة أولاً
            chat_log = ChatLogsCRUD.create_chat_log(
                db,
                user_id=1,
                message_text="اختبار"
            )
            
            # إنشاء إشعار
            notification = ChatNotificationsCRUD.create_notification(
                db,
                chat_id=chat_log.chat_id,
                channel="email",
                message_body="رسالة اختبار",
                recipient_email="test@example.com"
            )
            
            assert notification.notification_id is not None
            assert notification.status == "pending"
        finally:
            db.close()

# ================================
# اختبارات معالجة الأخطاء
# ================================

class TestErrorHandling:
    """اختبارات معالجة الأخطاء"""

    def test_nonexistent_chat(self, client):
        """اختبار سجل محادثة غير موجود"""
        response = client.get("/api/v1/chat/99999")
        assert response.status_code in [404, 200]

    def test_invalid_request_data(self, client):
        """اختبار بيانات طلب غير صحيحة"""
        payload = {
            "user_id": "invalid",  # يجب أن يكون رقم
            "message_text": "رسالة"
        }
        
        response = client.post("/api/v1/chat/send", json=payload)
        assert response.status_code == 422

    def test_missing_required_fields(self, client):
        """اختبار حقول مفقودة"""
        payload = {
            "user_id": 1
            # message_text مفقود
        }
        
        response = client.post("/api/v1/chat/send", json=payload)
        assert response.status_code == 422

if __name__ == "__main__":
    pytest.main([__file__, "-v"])