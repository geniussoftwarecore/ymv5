"""
اختبارات شاملة لخدمة الفحص الأولي
Comprehensive Testing for Inspection Service
"""

import pytest
import asyncio
from decimal import Decimal
from datetime import datetime, timedelta
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, Session
from fastapi.testclient import TestClient

from main import app
from database import get_db
from models import Base, Role, User, Customer, Vehicle, Service, ServiceCategory, Inspection
from crud import (
    create_customer, create_vehicle, create_inspection,
    add_inspection_service, get_inspection, list_inspections
)
from schemas import (
    CreateInspectionRequest, InspectionServiceCreate
)

# ===================================================================
# إعدادات الاختبارات
# ===================================================================

# قاعدة بيانات اختبار في الذاكرة
SQLALCHEMY_DATABASE_URL = "sqlite:///./test.db"
engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base.metadata.create_all(bind=engine)

def override_get_db():
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = override_get_db

client = TestClient(app)

# ===================================================================
# Fixtures
# ===================================================================

@pytest.fixture
def db():
    """إنشاء جلسة قاعدة بيانات للاختبار"""
    connection = engine.connect()
    transaction = connection.begin()
    session = TestingSessionLocal(bind=connection)
    
    yield session
    
    session.close()
    transaction.rollback()
    connection.close()

@pytest.fixture
def setup_data(db: Session):
    """إعداد البيانات الأولية للاختبار"""
    # إنشاء أدوار
    inspector_role = Role(
        name="inspector",
        display_name="مفتش",
        permissions={"create": True, "read": True}
    )
    engineer_role = Role(
        name="engineer",
        display_name="مهندس",
        permissions={"read": True, "update": True}
    )
    admin_role = Role(
        name="admin",
        display_name="مسؤول",
        permissions={"create": True, "read": True, "update": True, "delete": True}
    )
    
    db.add_all([inspector_role, engineer_role, admin_role])
    db.commit()
    
    # إنشاء مستخدمين
    inspector = User(
        email="inspector@test.com",
        password_hash="hashed_password",
        first_name="أحمد",
        last_name="المفتش",
        role_id=inspector_role.id
    )
    engineer = User(
        email="engineer@test.com",
        password_hash="hashed_password",
        first_name="محمد",
        last_name="المهندس",
        specialization="engine",
        role_id=engineer_role.id
    )
    
    db.add_all([inspector, engineer])
    db.commit()
    
    # إنشاء عميل
    customer = create_customer(db, {
        "customer_code": "CUST001",
        "company_name": "شركة اختبار",
        "tax_number": "123456789",
        "address": "صنعاء",
        "city": "صنعاء",
        "emergency_contact": "777123456",
        "notes": "عميل اختبار"
    }, inspector.id)
    
    # إنشاء مركبة
    vehicle = create_vehicle(db, {
        "brand_id": 1,
        "model_id": 1,
        "license_plate": "A1234",
        "vin": "VIN123456789",
        "year": 2020,
        "color": "أحمر",
        "engine_type": "البنزين",
        "mileage": 50000,
        "notes": "مركبة اختبار"
    }, customer.id)
    
    # إنشاء فئة خدمات
    category = ServiceCategory(
        name="الصيانة الدورية",
        description="خدمات الصيانة",
        icon="maintenance"
    )
    db.add(category)
    db.commit()
    
    # إنشاء خدمات
    service1 = Service(
        category_id=category.id,
        name="تغيير الزيت والمرشح",
        description="تغيير زيت المحرك",
        base_price=Decimal("150"),
        estimated_duration=30,
        difficulty_level=1
    )
    service2 = Service(
        category_id=category.id,
        name="فحص شامل",
        description="فحص شامل للمركبة",
        base_price=Decimal("250"),
        estimated_duration=90,
        difficulty_level=1
    )
    
    db.add_all([service1, service2])
    db.commit()
    
    return {
        "inspector": inspector,
        "engineer": engineer,
        "customer": customer,
        "vehicle": vehicle,
        "services": [service1, service2]
    }

# ===================================================================
# اختبارات الفحوصات
# ===================================================================

class TestInspections:
    """اختبارات إنشاء وإدارة الفحوصات"""
    
    def test_create_inspection(self, db: Session, setup_data):
        """اختبار إنشاء فحص جديد"""
        data = setup_data
        
        request = CreateInspectionRequest(
            customerId=data["customer"].id,
            vehicleId=data["vehicle"].id,
            inspectionType="standard",
            priorityLevel=2,
            findings="نتائج أولية",
            recommendations="توصيات"
        )
        
        inspection = create_inspection(db, request, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        assert inspection is not None
        assert inspection.inspection_code.startswith("INS-")
        assert inspection.status == "in_progress"
        assert inspection.customer_id == data["customer"].id
        assert inspection.vehicle_id == data["vehicle"].id
    
    def test_get_inspection(self, db: Session, setup_data):
        """اختبار جلب فحص محدد"""
        data = setup_data
        
        # إنشاء فحص
        request = CreateInspectionRequest(
            customerId=data["customer"].id,
            vehicleId=data["vehicle"].id,
            inspectionType="standard",
            priorityLevel=1,
            findings=None,
            recommendations=None
        )
        
        inspection = create_inspection(db, request, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        # جلب الفحص
        fetched = get_inspection(db, inspection.id)
        
        assert fetched is not None
        assert fetched.id == inspection.id
        assert fetched.inspection_code == inspection.inspection_code
    
    def test_list_inspections(self, db: Session, setup_data):
        """اختبار الحصول على قائمة الفحوصات"""
        data = setup_data
        
        # إنشاء عدة فحوصات
        for i in range(3):
            request = CreateInspectionRequest(
                customerId=data["customer"].id,
                vehicleId=data["vehicle"].id,
                inspectionType="standard",
                priorityLevel=i + 1,
                findings=None,
                recommendations=None
            )
            create_inspection(db, request, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        # جلب القائمة
        inspections = list_inspections(db)
        
        assert len(inspections) == 3
    
    def test_inspection_unique_code(self, db: Session, setup_data):
        """اختبار تفرد رمز الفحص"""
        data = setup_data
        
        # إنشاء فحصين
        request1 = CreateInspectionRequest(
            customerId=data["customer"].id,
            vehicleId=data["vehicle"].id,
            inspectionType="standard",
            priorityLevel=1,
            findings=None,
            recommendations=None
        )
        
        inspection1 = create_inspection(db, request1, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        inspection2 = create_inspection(db, request1, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        # التحقق من تفرد الأكواد
        assert inspection1.inspection_code != inspection2.inspection_code

# ===================================================================
# اختبارات الخدمات
# ===================================================================

class TestServices:
    """اختبارات إدارة الخدمات"""
    
    def test_add_service_to_inspection(self, db: Session, setup_data):
        """اختبار إضافة خدمة للفحص"""
        data = setup_data
        
        # إنشاء فحص
        request = CreateInspectionRequest(
            customerId=data["customer"].id,
            vehicleId=data["vehicle"].id,
            inspectionType="standard",
            priorityLevel=1,
            findings=None,
            recommendations=None
        )
        
        inspection = create_inspection(db, request, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        # إضافة خدمة
        service_request = InspectionServiceCreate(
            serviceId=data["services"][0].id,
            assignedEngineerId=data["engineer"].id,
            quantity=1,
            unitPrice=Decimal("150"),
            notes="اختبار"
        )
        
        service = add_inspection_service(db, inspection.id, service_request)
        
        assert service is not None
        assert service.inspection_id == inspection.id
        assert service.service_id == data["services"][0].id
        assert service.assigned_engineer_id == data["engineer"].id
        assert service.total_price == Decimal("150")

# ===================================================================
# اختبارات API
# ===================================================================

class TestInspectionAPI:
    """اختبارات نقاط نهاية API"""
    
    def test_health_check(self):
        """اختبار فحص صحة الخدمة"""
        response = client.get("/health")
        assert response.status_code == 200
        assert response.json()["status"] == "healthy"
    
    def test_list_inspections_endpoint(self):
        """اختبار نقطة نهاية جلب الفحوصات"""
        # ملاحظة: هذا اختبار بسيط - في الحقيقة يحتاج إلى مصادقة
        # response = client.get("/api/v1/inspections")
        # يجب أن يتطلب Bearer token
        pass

# ===================================================================
# اختبارات الأداء
# ===================================================================

class TestPerformance:
    """اختبارات الأداء"""
    
    def test_create_multiple_inspections_performance(self, db: Session, setup_data):
        """اختبار أداء إنشاء فحوصات متعددة"""
        data = setup_data
        
        import time
        start = time.time()
        
        for i in range(10):
            request = CreateInspectionRequest(
                customerId=data["customer"].id,
                vehicleId=data["vehicle"].id,
                inspectionType="standard",
                priorityLevel=1,
                findings=None,
                recommendations=None
            )
            create_inspection(db, request, data["customer"].id, data["vehicle"].id, data["inspector"].id)
        
        elapsed = time.time() - start
        
        # يجب أن ينتهي في أقل من ثانية
        assert elapsed < 1.0, f"أخذ الإنشاء {elapsed} ثانية"

# ===================================================================
# تشغيل الاختبارات
# ===================================================================

if __name__ == "__main__":
    # تشغيل: pytest test_inspection_api.py -v
    pytest.main([__file__, "-v", "--tb=short"])