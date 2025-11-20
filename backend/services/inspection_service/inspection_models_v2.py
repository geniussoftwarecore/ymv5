"""
نماذج قاعدة البيانات المحسّنة لخدمة الفحص - المرحلة 11
Enhanced Database Models for Inspection Service - Phase 11
"""

from sqlalchemy import (
    Column, Integer, String, Text, DateTime, Boolean, DECIMAL, 
    ForeignKey, JSON, Index, CheckConstraint, Enum as SQLEnum
)
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from datetime import datetime
from enum import Enum

Base = declarative_base()

# =========================================================================
# Enums
# =========================================================================

class InspectionStatus(str, Enum):
    """حالات الفحص"""
    DRAFT = "draft"                    # مسودة
    IN_PROGRESS = "in_progress"        # قيد التنفيذ
    COMPLETED = "completed"            # مكتمل
    REVIEW = "review"                  # قيد المراجعة
    APPROVED = "approved"              # موافق عليه
    TRANSFERRED_TO_SALES = "transferred_to_sales"  # منقول للمبيعات

class ProblemSeverity(str, Enum):
    """درجات خطورة المشاكل"""
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"

class UrgencyLevel(str, Enum):
    """مستويات الاستعجالية"""
    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"
    CRITICAL = "critical"

# =========================================================================
# 1. أنواع الفحص (Inspection Types)
# =========================================================================

class InspectionType(Base):
    """أنواع الفحص المختلفة"""
    __tablename__ = "inspection_types"
    
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String(50), unique=True, nullable=False)
    name_ar = Column(String(255), nullable=False)
    name_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    icon = Column(String(255))
    color_code = Column(String(10))
    is_dynamic = Column(Boolean, default=False)
    is_active = Column(Boolean, default=True)
    created_by_id = Column(Integer, ForeignKey("users.id"))
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    templates = relationship("InspectionTemplate", back_populates="inspection_type")
    inspections = relationship("InspectionV2", back_populates="inspection_type")
    created_by = relationship("User")
    
    __table_args__ = (
        Index("idx_inspection_types_code", "code"),
        Index("idx_inspection_types_is_active", "is_active"),
    )

# =========================================================================
# 2. قوالب الفحص (Inspection Templates)
# =========================================================================

class InspectionTemplate(Base):
    """قوالب الفحص القابلة للتخصيص"""
    __tablename__ = "inspection_templates"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_type_id = Column(Integer, ForeignKey("inspection_types.id"), nullable=False)
    name_ar = Column(String(255), nullable=False)
    name_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    sections = Column(JSON, nullable=False)              # أقسام الفحص: [{name, fields: [{name, type, required}]}]
    required_fields = Column(JSON, default=[])
    estimated_duration_minutes = Column(Integer)
    difficulty_level = Column(Integer, default=1)       # 1-5
    is_active = Column(Boolean, default=True)
    created_by_id = Column(Integer, ForeignKey("users.id"))
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # العلاقات
    inspection_type = relationship("InspectionType", back_populates="templates")
    inspections = relationship("InspectionV2", back_populates="template")
    created_by = relationship("User")
    
    __table_args__ = (
        Index("idx_inspection_templates_type_id", "inspection_type_id"),
        Index("idx_inspection_templates_is_active", "is_active"),
    )

# =========================================================================
# 3. جدول الفحوصات المحسّن (Inspections V2)
# =========================================================================

class InspectionV2(Base):
    """نظام الفحص المحسّن مع RBAC"""
    __tablename__ = "inspections_v2"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_code = Column(String(20), unique=True, nullable=False)
    
    # البيانات الأساسية
    inspection_type_id = Column(Integer, ForeignKey("inspection_types.id"), nullable=False)
    template_id = Column(Integer, ForeignKey("inspection_templates.id"))
    
    # الجهات المعنية
    customer_id = Column(Integer, ForeignKey("customers.id"), nullable=False)
    vehicle_id = Column(Integer, ForeignKey("vehicles.id"), nullable=False)
    inspector_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    supervisor_id = Column(Integer, ForeignKey("users.id"))
    
    # حالة الفحص
    status = Column(SQLEnum(InspectionStatus), default=InspectionStatus.DRAFT)
    priority_level = Column(Integer, default=1)         # 1-5
    
    # النتائج
    findings = Column(JSON, default={})                 # البيانات المفصلة للفحص
    recommendations = Column(JSON, default={})          # التوصيات
    
    # التكاليف والمدة
    estimated_cost = Column(DECIMAL(15, 2))
    actual_cost = Column(DECIMAL(15, 2))
    estimated_duration_hours = Column(Integer)
    actual_duration_hours = Column(Integer)
    
    # المرفقات
    attachments = Column(JSON, default=[])              # [{id, file_path, file_type, uploaded_by_id, uploaded_at}]
    
    # الرؤية والصلاحيات (RBAC)
    visible_to_roles = Column(JSON, default=["admin", "engineer", "supervisor"])
    editable_by_roles = Column(JSON, default=["admin", "engineer"])
    
    # التسلسل الزمني
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    started_at = Column(DateTime)
    completed_at = Column(DateTime)
    reviewed_at = Column(DateTime)
    transferred_at = Column(DateTime)
    
    # الملاحظات
    internal_notes = Column(Text)
    customer_notes = Column(Text)
    
    # التتبع
    created_by_id = Column(Integer, ForeignKey("users.id"))
    last_modified_by_id = Column(Integer, ForeignKey("users.id"))
    
    # العلاقات
    inspection_type = relationship("InspectionType", back_populates="inspections")
    template = relationship("InspectionTemplate", back_populates="inspections")
    customer = relationship("Customer")
    vehicle = relationship("Vehicle")
    inspector = relationship("User", foreign_keys=[inspector_id])
    supervisor = relationship("User", foreign_keys=[supervisor_id])
    created_by = relationship("User", foreign_keys=[created_by_id])
    last_modified_by = relationship("User", foreign_keys=[last_modified_by_id])
    history = relationship("InspectionHistory", back_populates="inspection")
    problems = relationship("InspectionProblem", back_populates="inspection")
    recommended_services = relationship("InspectionRecommendedService", back_populates="inspection")
    ratings = relationship("InspectionRating", back_populates="inspection")
    
    __table_args__ = (
        Index("idx_inspections_v2_code", "inspection_code"),
        Index("idx_inspections_v2_customer_id", "customer_id"),
        Index("idx_inspections_v2_vehicle_id", "vehicle_id"),
        Index("idx_inspections_v2_inspector_id", "inspector_id"),
        Index("idx_inspections_v2_status", "status"),
        Index("idx_inspections_v2_type_id", "inspection_type_id"),
        Index("idx_inspections_v2_created_at", "created_at"),
        CheckConstraint("priority_level >= 1 AND priority_level <= 5"),
    )

# =========================================================================
# 4. تاريخ الفحص (Inspection History)
# =========================================================================

class InspectionHistory(Base):
    """سجل تاريخي للتغييرات على الفحص"""
    __tablename__ = "inspection_history"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections_v2.id"), nullable=False)
    action = Column(String(50), nullable=False)         # created, updated, status_changed, etc.
    old_values = Column(JSON)
    new_values = Column(JSON)
    changed_by_id = Column(Integer, ForeignKey("users.id"))
    change_reason = Column(Text)
    ip_address = Column(String(45))
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    inspection = relationship("InspectionV2", back_populates="history")
    changed_by = relationship("User")
    
    __table_args__ = (
        Index("idx_inspection_history_inspection_id", "inspection_id"),
        Index("idx_inspection_history_action", "action"),
        Index("idx_inspection_history_created_at", "created_at"),
    )

# =========================================================================
# 5. مرفقات الفحص (Inspection Attachments)
# =========================================================================

class InspectionAttachment(Base):
    """مرفقات الفحص (صور، تقارير، إلخ)"""
    __tablename__ = "inspection_attachments"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections_v2.id"), nullable=False)
    
    file_name = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    file_type = Column(String(50))                      # image, pdf, document
    file_size = Column(Integer)                         # بالبايت
    
    mime_type = Column(String(100))
    storage_location = Column(String(255))              # local, s3, cdn
    
    # البيانات الوصفية
    description_ar = Column(Text)
    description_en = Column(Text)
    upload_category = Column(String(50))                # photo_external, photo_internal, report, estimation
    
    # من قام برفع الملف
    uploaded_by_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    uploaded_at = Column(DateTime, default=func.now())
    
    # الرؤية
    is_visible_to_customer = Column(Boolean, default=True)
    is_visible_to_sales = Column(Boolean, default=False)
    
    # الحالة
    is_verified = Column(Boolean, default=False)
    verified_by_id = Column(Integer, ForeignKey("users.id"))
    verification_notes = Column(Text)
    
    # العلاقات
    uploaded_by = relationship("User", foreign_keys=[uploaded_by_id])
    verified_by = relationship("User", foreign_keys=[verified_by_id])
    
    __table_args__ = (
        Index("idx_attachments_inspection_id", "inspection_id"),
        Index("idx_attachments_uploaded_by_id", "uploaded_by_id"),
        Index("idx_attachments_file_type", "file_type"),
    )

# =========================================================================
# 6. تصنيفات المشاكل (Problem Categories)
# =========================================================================

class ProblemCategory(Base):
    """تصنيفات المشاكل المكتشفة"""
    __tablename__ = "problem_categories"
    
    id = Column(Integer, primary_key=True, index=True)
    code = Column(String(50), unique=True, nullable=False)
    name_ar = Column(String(255), nullable=False)
    name_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    icon = Column(String(255))
    color_code = Column(String(10))
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    problems = relationship("InspectionProblem", back_populates="category")

# =========================================================================
# 7. المشاكل المكتشفة (Inspection Problems)
# =========================================================================

class InspectionProblem(Base):
    """المشاكل المكتشفة في الفحص"""
    __tablename__ = "inspection_problems"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections_v2.id"), nullable=False)
    problem_category_id = Column(Integer, ForeignKey("problem_categories.id"), nullable=False)
    
    title_ar = Column(String(255), nullable=False)
    title_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    
    severity = Column(SQLEnum(ProblemSeverity), default=ProblemSeverity.LOW)
    status = Column(String(20), default="noted")        # noted, under_investigation, confirmed, resolved
    
    repair_cost = Column(DECIMAL(10, 2))
    estimated_repair_time = Column(Integer)             # بالساعات
    
    photo_before = Column(String(500))
    photo_after = Column(String(500))
    
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    inspection = relationship("InspectionV2", back_populates="problems")
    category = relationship("ProblemCategory", back_populates="problems")
    
    __table_args__ = (
        Index("idx_inspection_problems_inspection_id", "inspection_id"),
        Index("idx_inspection_problems_category_id", "problem_category_id"),
    )

# =========================================================================
# 8. الخدمات المقترحة (Recommended Services)
# =========================================================================

class InspectionRecommendedService(Base):
    """الخدمات المقترحة من الفحص"""
    __tablename__ = "inspection_recommended_services"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections_v2.id"), nullable=False)
    service_id = Column(Integer, ForeignKey("services.id"), nullable=False)
    
    quantity = Column(Integer, default=1)
    unit_price = Column(DECIMAL(10, 2))
    total_price = Column(DECIMAL(10, 2))
    
    priority = Column(Integer, default=1)               # 1-5
    urgency = Column(SQLEnum(UrgencyLevel), default=UrgencyLevel.NORMAL)
    
    notes_ar = Column(Text)
    notes_en = Column(Text)
    
    is_approved = Column(Boolean, default=False)
    approved_by_id = Column(Integer, ForeignKey("users.id"))
    
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    inspection = relationship("InspectionV2", back_populates="recommended_services")
    approved_by = relationship("User")
    
    __table_args__ = (
        Index("idx_recommended_services_inspection_id", "inspection_id"),
    )

# =========================================================================
# 9. التقييمات (Inspection Ratings)
# =========================================================================

class InspectionRating(Base):
    """تقييمات الفحص من قبل العملاء والإشراف"""
    __tablename__ = "inspection_ratings"
    
    id = Column(Integer, primary_key=True, index=True)
    inspection_id = Column(Integer, ForeignKey("inspections_v2.id"), nullable=False)
    
    # من قيّم
    rated_by_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    rated_role = Column(String(50))                     # customer, supervisor, sales
    
    # التقييمات
    overall_rating = Column(Integer)                    # 1-5
    inspector_professionalism = Column(Integer)         # 1-5
    report_quality = Column(Integer)                    # 1-5
    timeliness = Column(Integer)                        # 1-5
    
    # الملاحظات
    comments = Column(Text)
    suggestions_ar = Column(Text)
    suggestions_en = Column(Text)
    
    created_at = Column(DateTime, default=func.now())
    
    # العلاقات
    inspection = relationship("InspectionV2", back_populates="ratings")
    rated_by = relationship("User")
    
    __table_args__ = (
        Index("idx_inspection_ratings_inspection_id", "inspection_id"),
    )