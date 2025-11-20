"""
عمليات قاعدة البيانات (CRUD) لخدمة الفحص الأولي
Database CRUD operations for inspection service
"""

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, desc
from datetime import datetime
from decimal import Decimal
from typing import List, Optional, Dict, Any

from models import (
    Customer, Vehicle, Inspection, InspectionService, 
    User, Role, Service, ServiceCategory, ActivityLog,
    VehicleBrand, VehicleModel
)
from schemas import (
    InspectionCreate, InspectionUpdate, InspectionServiceCreate,
    CustomerBase, InspectionFilters
)

# ===================================================================
# عمليات العملاء (Customers)
# ===================================================================

def create_customer(db: Session, customer_data: Dict[str, Any], user_id: int) -> Customer:
    """
    إنشاء عميل جديد
    """
    db_customer = Customer(
        user_id=user_id,
        customer_code=customer_data.get("customer_code"),
        company_name=customer_data.get("company_name"),
        tax_number=customer_data.get("tax_number"),
        address=customer_data.get("address"),
        city=customer_data.get("city"),
        emergency_contact=customer_data.get("emergency_contact"),
        preferred_language=customer_data.get("preferred_language", "ar"),
        customer_type=customer_data.get("customer_type", "individual"),
        notes=customer_data.get("notes"),
    )
    db.add(db_customer)
    db.commit()
    db.refresh(db_customer)
    return db_customer

def get_customer(db: Session, customer_id: int) -> Optional[Customer]:
    """الحصول على عميل بواسطة ID"""
    return db.query(Customer).filter(Customer.id == customer_id).first()

def get_customer_by_code(db: Session, customer_code: str) -> Optional[Customer]:
    """الحصول على عميل بواسطة رمز العميل"""
    return db.query(Customer).filter(Customer.customer_code == customer_code).first()

def list_customers(db: Session, skip: int = 0, limit: int = 100) -> List[Customer]:
    """الحصول على قائمة العملاء"""
    return db.query(Customer).offset(skip).limit(limit).all()

def update_customer(db: Session, customer_id: int, customer_data: Dict[str, Any]) -> Optional[Customer]:
    """تحديث بيانات العميل"""
    db_customer = get_customer(db, customer_id)
    if db_customer:
        for key, value in customer_data.items():
            if hasattr(db_customer, key) and value is not None:
                setattr(db_customer, key, value)
        db.commit()
        db.refresh(db_customer)
    return db_customer

# ===================================================================
# عمليات المركبات (Vehicles)
# ===================================================================

def create_vehicle(db: Session, vehicle_data: Dict[str, Any], customer_id: int) -> Vehicle:
    """
    إنشاء مركبة جديدة
    """
    db_vehicle = Vehicle(
        customer_id=customer_id,
        brand_id=vehicle_data.get("brand_id"),
        model_id=vehicle_data.get("model_id"),
        license_plate=vehicle_data.get("license_plate"),
        vin=vehicle_data.get("vin"),
        year=vehicle_data.get("year"),
        color=vehicle_data.get("color"),
        engine_type=vehicle_data.get("engine_type"),
        transmission=vehicle_data.get("transmission"),
        fuel_type=vehicle_data.get("fuel_type"),
        mileage=vehicle_data.get("mileage"),
        insurance_company=vehicle_data.get("insurance_company"),
        notes=vehicle_data.get("notes"),
    )
    db.add(db_vehicle)
    db.commit()
    db.refresh(db_vehicle)
    return db_vehicle

def get_vehicle(db: Session, vehicle_id: int) -> Optional[Vehicle]:
    """الحصول على مركبة بواسطة ID"""
    return db.query(Vehicle).filter(Vehicle.id == vehicle_id).first()

def get_vehicle_by_vin(db: Session, vin: str) -> Optional[Vehicle]:
    """الحصول على مركبة بواسطة VIN"""
    return db.query(Vehicle).filter(Vehicle.vin == vin).first()

def get_vehicle_by_license_plate(db: Session, license_plate: str) -> Optional[Vehicle]:
    """الحصول على مركبة بواسطة لوحة الترخيص"""
    return db.query(Vehicle).filter(Vehicle.license_plate == license_plate).first()

def list_customer_vehicles(db: Session, customer_id: int) -> List[Vehicle]:
    """الحصول على قائمة مركبات العميل"""
    return db.query(Vehicle).filter(Vehicle.customer_id == customer_id).all()

def update_vehicle(db: Session, vehicle_id: int, vehicle_data: Dict[str, Any]) -> Optional[Vehicle]:
    """تحديث بيانات المركبة"""
    db_vehicle = get_vehicle(db, vehicle_id)
    if db_vehicle:
        for key, value in vehicle_data.items():
            if hasattr(db_vehicle, key) and value is not None:
                setattr(db_vehicle, key, value)
        db_vehicle.updated_at = datetime.utcnow()
        db.commit()
        db.refresh(db_vehicle)
    return db_vehicle

# ===================================================================
# عمليات الفحوصات (Inspections)
# ===================================================================

def generate_inspection_code(db: Session) -> str:
    """
    توليد رمز فريد للفحص
    صيغة: INS-YYYY-MMDD-XXXXX
    """
    from datetime import datetime
    today = datetime.utcnow()
    date_part = today.strftime("%Y%m%d")
    
    # الحصول على آخر رمز اليوم
    last_inspection = db.query(Inspection).filter(
        Inspection.inspection_code.like(f"INS-{date_part}%")
    ).order_by(desc(Inspection.id)).first()
    
    sequence = 1 if not last_inspection else int(last_inspection.inspection_code.split("-")[-1]) + 1
    return f"INS-{date_part}-{sequence:05d}"

def create_inspection(
    db: Session,
    inspection_data: InspectionCreate,
    customer_id: int,
    vehicle_id: int,
    inspector_id: int,
) -> Inspection:
    """
    إنشاء فحص جديد
    """
    inspection_code = generate_inspection_code(db)
    
    db_inspection = Inspection(
        inspection_code=inspection_code,
        customer_id=customer_id,
        vehicle_id=vehicle_id,
        inspector_id=inspector_id,
        inspection_type=inspection_data.inspection_type,
        status="in_progress",
        findings=inspection_data.findings,
        recommendations=inspection_data.recommendations,
        priority_level=inspection_data.priority_level,
    )
    db.add(db_inspection)
    db.commit()
    db.refresh(db_inspection)
    
    # تسجيل النشاط
    log_activity(db, inspector_id, "فحص جديد", "inspection", db_inspection.id)
    
    return db_inspection

def get_inspection(db: Session, inspection_id: int) -> Optional[Inspection]:
    """الحصول على فحص بواسطة ID"""
    return db.query(Inspection).filter(Inspection.id == inspection_id).first()

def get_inspection_by_code(db: Session, inspection_code: str) -> Optional[Inspection]:
    """الحصول على فحص بواسطة الرمز"""
    return db.query(Inspection).filter(Inspection.inspection_code == inspection_code).first()

def list_inspections(
    db: Session,
    filters: Optional[InspectionFilters] = None,
    skip: int = 0,
    limit: int = 100,
) -> List[Inspection]:
    """الحصول على قائمة الفحوصات مع الفلترة"""
    query = db.query(Inspection)
    
    if filters:
        if filters.status:
            query = query.filter(Inspection.status == filters.status)
        if filters.customer_id:
            query = query.filter(Inspection.customer_id == filters.customer_id)
        if filters.inspector_id:
            query = query.filter(Inspection.inspector_id == filters.inspector_id)
        if filters.priority_level:
            query = query.filter(Inspection.priority_level == filters.priority_level)
        if filters.inspection_type:
            query = query.filter(Inspection.inspection_type == filters.inspection_type)
    
    return query.order_by(desc(Inspection.created_at)).offset(skip).limit(limit).all()

def update_inspection(
    db: Session,
    inspection_id: int,
    update_data: InspectionUpdate,
) -> Optional[Inspection]:
    """تحديث بيانات الفحص"""
    db_inspection = get_inspection(db, inspection_id)
    if db_inspection:
        update_dict = update_data.dict(exclude_unset=True)
        for key, value in update_dict.items():
            if hasattr(db_inspection, key):
                setattr(db_inspection, key, value)
        db_inspection.updated_at = datetime.utcnow()
        db.commit()
        db.refresh(db_inspection)
    return db_inspection

def transfer_inspection_to_sales(db: Session, inspection_id: int) -> Optional[Inspection]:
    """
    نقل الفحص إلى المبيعات
    تغيير الحالة إلى "transferred_to_sales"
    """
    db_inspection = get_inspection(db, inspection_id)
    if db_inspection:
        db_inspection.status = "transferred_to_sales"
        db_inspection.transferred_at = datetime.utcnow()
        db.commit()
        db.refresh(db_inspection)
        
        # تسجيل النشاط
        log_activity(db, 0, "نقل الفحص إلى المبيعات", "inspection", inspection_id)
    
    return db_inspection

# ===================================================================
# عمليات خدمات الفحص (Inspection Services)
# ===================================================================

def add_inspection_service(
    db: Session,
    inspection_id: int,
    service_data: InspectionServiceCreate,
) -> InspectionService:
    """
    إضافة خدمة إلى الفحص
    """
    service = get_service(db, service_data.service_id)
    
    unit_price = service_data.unit_price or (service.base_price if service else Decimal("0"))
    total_price = unit_price * service_data.quantity
    
    db_service = InspectionService(
        inspection_id=inspection_id,
        service_id=service_data.service_id,
        assigned_engineer_id=service_data.assigned_engineer_id,
        quantity=service_data.quantity,
        unit_price=unit_price,
        total_price=total_price,
        notes=service_data.notes,
    )
    db.add(db_service)
    db.commit()
    db.refresh(db_service)
    return db_service

def remove_inspection_service(db: Session, inspection_service_id: int) -> bool:
    """
    إزالة خدمة من الفحص
    """
    db_service = db.query(InspectionService).filter(
        InspectionService.id == inspection_service_id
    ).first()
    
    if db_service:
        db.delete(db_service)
        db.commit()
        return True
    return False

def list_inspection_services(db: Session, inspection_id: int) -> List[InspectionService]:
    """الحصول على قائمة خدمات الفحص"""
    return db.query(InspectionService).filter(
        InspectionService.inspection_id == inspection_id
    ).all()

# ===================================================================
# عمليات الخدمات (Services)
# ===================================================================

def get_service(db: Session, service_id: int) -> Optional[Service]:
    """الحصول على خدمة بواسطة ID"""
    return db.query(Service).filter(Service.id == service_id).first()

def list_services(
    db: Session,
    category_id: Optional[int] = None,
    skip: int = 0,
    limit: int = 100,
) -> List[Service]:
    """الحصول على قائمة الخدمات"""
    query = db.query(Service).filter(Service.is_active == True)
    
    if category_id:
        query = query.filter(Service.category_id == category_id)
    
    return query.offset(skip).limit(limit).all()

def list_service_categories(db: Session) -> List[ServiceCategory]:
    """الحصول على قائمة فئات الخدمات"""
    return db.query(ServiceCategory).filter(ServiceCategory.is_active == True).all()

# ===================================================================
# عمليات المستخدمين (Users)
# ===================================================================

def get_user(db: Session, user_id: int) -> Optional[User]:
    """الحصول على مستخدم بواسطة ID"""
    return db.query(User).filter(User.id == user_id).first()

def get_user_by_email(db: Session, email: str) -> Optional[User]:
    """الحصول على مستخدم بواسطة البريد الإلكتروني"""
    return db.query(User).filter(User.email == email).first()

def list_engineers(db: Session) -> List[User]:
    """الحصول على قائمة المهندسين"""
    return db.query(User).filter(
        User.role.has(name="engineer"),
        User.is_active == True
    ).all()

def list_inspectors(db: Session) -> List[User]:
    """الحصول على قائمة المفتشين"""
    return db.query(User).filter(
        User.role.has(name="inspector"),
        User.is_active == True
    ).all()

# ===================================================================
# عمليات سجل النشاط (Activity Log)
# ===================================================================

def log_activity(
    db: Session,
    user_id: int,
    action: str,
    resource_type: str,
    resource_id: int,
    old_values: Optional[Dict] = None,
    new_values: Optional[Dict] = None,
) -> ActivityLog:
    """
    تسجيل نشاط المستخدم
    """
    activity = ActivityLog(
        user_id=user_id,
        action=action,
        resource_type=resource_type,
        resource_id=resource_id,
        old_values=old_values,
        new_values=new_values,
    )
    db.add(activity)
    db.commit()
    db.refresh(activity)
    return activity

# ===================================================================
# عمليات إحصائية
# ===================================================================

def get_inspection_stats(db: Session) -> Dict[str, Any]:
    """الحصول على إحصائيات الفحوصات"""
    total = db.query(Inspection).count()
    completed = db.query(Inspection).filter(Inspection.status == "completed").count()
    in_progress = db.query(Inspection).filter(Inspection.status == "in_progress").count()
    transferred = db.query(Inspection).filter(Inspection.status == "transferred_to_sales").count()
    
    return {
        "total_inspections": total,
        "completed_inspections": completed,
        "in_progress_inspections": in_progress,
        "transferred_inspections": transferred,
    }

def get_engineer_workload(db: Session, engineer_id: int) -> Dict[str, Any]:
    """الحصول على عبء العمل للمهندس"""
    assigned = db.query(InspectionService).filter(
        InspectionService.assigned_engineer_id == engineer_id
    ).count()
    
    completed = db.query(InspectionService).filter(
        InspectionService.assigned_engineer_id == engineer_id,
        InspectionService.inspection.has(status="completed")
    ).count()
    
    pending = assigned - completed
    
    return {
        "engineer_id": engineer_id,
        "assigned_services": assigned,
        "completed_services": completed,
        "pending_services": pending,
    }