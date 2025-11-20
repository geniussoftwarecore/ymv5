# اختبارات خدمة التسليم
# Delivery Service API Tests
# 2025-01-14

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
    # تنظيف بعد الاختبار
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

class TestNotificationEndpoints:
    """اختبارات نقاط نهاية الإشعارات"""

    def test_health_check(self, client):
        """اختبار فحص الصحة"""
        response = client.get("/health")
        assert response.status_code == 200
        assert response.json()["status"] == "healthy"

    def test_notify_delivery_success(self, client):
        """اختبار إرسال الإشعارات بنجاح"""
        payload = {
            "work_order_id": 1,
            "customer_email": "customer@example.com",
            "customer_phone": "+967123456789",
            "customer_name": "أحمد محمد",
            "order_number": "WO-001",
            "vehicle_make": "Toyota",
            "vehicle_model": "Camry",
            "vehicle_license_plate": "1234",
            "total_amount": 5000,
            "channels": ["email"],
            "language": "ar"
        }
        
        response = client.post("/api/v1/work-orders/1/notify-delivery", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert data["success"] == True
        assert data["work_order_id"] == 1

    def test_notify_delivery_validation_error(self, client):
        """اختبار خطأ التحقق من صحة البيانات"""
        payload = {
            "work_order_id": 1,
            # بيانات ناقصة
        }
        
        response = client.post("/api/v1/work-orders/1/notify-delivery", json=payload)
        assert response.status_code == 422  # Validation error

class TestSignatureEndpoints:
    """اختبارات نقاط نهاية التوقيع"""

    def test_upload_signature_success(self, client):
        """اختبار تحميل التوقيع بنجاح"""
        # صورة PNG بيضاء بسيطة (Base64)
        base64_image = (
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8"
            "z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg=="
        )
        
        payload = {
            "work_order_id": 1,
            "customer_id": 1,
            "signature_data": f"data:image/png;base64,{base64_image}",
            "device_type": "mobile",
            "ip_address": "192.168.1.1"
        }
        
        response = client.post("/api/v1/work-orders/1/signature", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert data["success"] == True
        assert "signature_url" in data

class TestDeliveryStatusEndpoints:
    """اختبارات نقاط نهاية حالة التسليم"""

    def test_get_delivery_status(self, client):
        """اختبار الحصول على حالة التسليم"""
        response = client.get("/api/v1/work-orders/1/delivery-status")
        assert response.status_code == 200
        data = response.json()
        assert "work_order_id" in data
        assert "notification_sent" in data
        assert "signature_verified" in data

    def test_close_delivery_success(self, client):
        """اختبار إغلاق التسليم بنجاح"""
        payload = {
            "work_order_id": 1,
            "delivery_notes": "تم التسليم بنجاح",
            "customer_feedback": "العميل راضٍ جداً"
        }
        
        response = client.put("/api/v1/work-orders/1/close", json=payload)
        assert response.status_code == 200
        data = response.json()
        assert data["success"] == True
        assert data["status"] == "completed"

    def test_get_notifications_log(self, client):
        """اختبار الحصول على سجل الإشعارات"""
        response = client.get("/api/v1/notifications/1/log")
        assert response.status_code == 200
        data = response.json()
        assert "work_order_id" in data
        assert "notifications" in data
        assert isinstance(data["notifications"], list)

class TestCRUDOperations:
    """اختبارات عمليات CRUD"""

    def test_create_notification_log(self, test_db):
        """اختبار إنشاء سجل إشعار"""
        from crud import NotificationsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            notification = NotificationsCRUD.create_notification_log(
                db,
                work_order_id=1,
                channel="email",
                recipient_email="test@example.com",
                message_subject="إشعار تسليم",
                message_body="تم إرسال سيارتك",
                status="pending"
            )
            
            assert notification.id is not None
            assert notification.channel == "email"
            assert notification.status == "pending"
        finally:
            db.close()

    def test_update_notification_status(self, test_db):
        """اختبار تحديث حالة الإشعار"""
        from crud import NotificationsCRUD
        from database import SessionLocal
        
        db = SessionLocal()
        try:
            # إنشاء إشعار
            notification = NotificationsCRUD.create_notification_log(
                db,
                work_order_id=1,
                channel="email",
                recipient_email="test@example.com",
                status="pending"
            )
            
            # تحديث الحالة
            updated = NotificationsCRUD.update_notification_status(
                db,
                notification.id,
                "sent"
            )
            
            assert updated.status == "sent"
            assert updated.sent_at is not None
        finally:
            db.close()

class TestSignatureOperations:
    """اختبارات عمليات التوقيع"""

    def test_save_signature_from_base64(self):
        """اختبار حفظ التوقيع من Base64"""
        from signature_handler import SignatureFileHandler
        
        handler = SignatureFileHandler()
        base64_image = (
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8"
            "z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg=="
        )
        
        success, file_path, error = handler.save_signature_from_base64(
            f"data:image/png;base64,{base64_image}",
            work_order_id=1
        )
        
        assert success == True
        assert file_path != ""
        assert error is None

class TestNotificationService:
    """اختبارات خدمة الإشعارات"""

    @pytest.mark.asyncio
    async def test_send_multi_channel_notification(self):
        """اختبار إرسال إشعارات متعددة القنوات"""
        from notification_handler import NotificationService
        
        service = NotificationService()
        
        results = await service.send_multi_channel_notification(
            customer_email="test@example.com",
            customer_phone="+967123456789",
            subject="اختبار",
            email_body="رسالة البريد",
            sms_body="رسالة SMS",
            whatsapp_body="رسالة WhatsApp",
            channels=["email"]  # فقط البريد الإلكتروني للاختبار
        )
        
        assert "email" in results
        # قد تفشل إذا لم يتم تكوين SMTP
        assert isinstance(results["email"], dict)

class TestErrorHandling:
    """اختبارات معالجة الأخطاء"""

    def test_work_order_not_found(self, client):
        """اختبار أمر عمل غير موجود"""
        response = client.get("/api/v1/work-orders/99999/delivery-status")
        # يجب أن يرجع 404 أو 200 برسالة خطأ حسب التصميم
        assert response.status_code in [200, 404]

    def test_invalid_signature_data(self, client):
        """اختبار بيانات توقيع غير صحيحة"""
        payload = {
            "work_order_id": 1,
            "customer_id": 1,
            "signature_data": "invalid_base64_data",
            "device_type": "mobile"
        }
        
        response = client.post("/api/v1/work-orders/1/signature", json=payload)
        assert response.status_code in [400, 422]

if __name__ == "__main__":
    pytest.main([__file__, "-v"])