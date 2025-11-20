"""
Pydantic Schemas لخدمة الفحص المحسّنة - المرحلة 11
Pydantic Schemas for Enhanced Inspection Service - Phase 11
"""

from pydantic import BaseModel, Field, validator
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum
from decimal import Decimal

# =========================================================================
# Enums
# =========================================================================

class StatusEnum(str, Enum):
    DRAFT = "draft"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    REVIEW = "review"
    APPROVED = "approved"
    TRANSFERRED_TO_SALES = "transferred_to_sales"

class SeverityEnum(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"

class UrgencyEnum(str, Enum):
    LOW = "low"
    NORMAL = "normal"
    HIGH = "high"
    CRITICAL = "critical"

# =========================================================================
# Inspection Type Schemas
# =========================================================================

class InspectionTypeBase(BaseModel):
    code: str = Field(..., min_length=1, max_length=50)
    name_ar: str = Field(..., min_length=1, max_length=255)
    name_en: str = Field(..., min_length=1, max_length=255)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    icon: Optional[str] = None
    color_code: Optional[str] = None

class InspectionTypeCreate(InspectionTypeBase):
    """إنشاء نوع فحص"""
    pass

class InspectionTypeUpdate(BaseModel):
    """تحديث نوع فحص"""
    name_ar: Optional[str] = None
    name_en: Optional[str] = None
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    is_active: Optional[bool] = None

class InspectionTypeResponse(InspectionTypeBase):
    """استجابة نوع الفحص"""
    id: int
    is_dynamic: bool
    is_active: bool
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Inspection Template Schemas
# =========================================================================

class InspectionTemplateBase(BaseModel):
    inspection_type_id: int
    name_ar: str = Field(..., min_length=1)
    name_en: str = Field(..., min_length=1)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    sections: Dict[str, Any]              # أقسام الفحص
    required_fields: Optional[List[str]] = []
    estimated_duration_minutes: Optional[int] = None
    difficulty_level: Optional[int] = Field(1, ge=1, le=5)

class InspectionTemplateCreate(InspectionTemplateBase):
    """إنشاء قالب فحص"""
    pass

class InspectionTemplateResponse(InspectionTemplateBase):
    """استجابة قالب الفحص"""
    id: int
    is_active: bool
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Problem Schemas
# =========================================================================

class ProblemBase(BaseModel):
    problem_category_id: int
    title_ar: str = Field(..., min_length=1)
    title_en: str = Field(..., min_length=1)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    severity: SeverityEnum = SeverityEnum.LOW
    status: Optional[str] = "noted"
    repair_cost: Optional[Decimal] = None
    estimated_repair_time: Optional[int] = None     # بالساعات
    photo_before: Optional[str] = None
    photo_after: Optional[str] = None

class ProblemCreate(ProblemBase):
    """إضافة مشكلة"""
    pass

class ProblemResponse(ProblemBase):
    """استجابة المشكلة"""
    id: int
    created_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Recommended Service Schemas
# =========================================================================

class RecommendedServiceBase(BaseModel):
    service_id: int
    quantity: int = Field(..., ge=1)
    unit_price: Decimal = Field(..., decimal_places=2)
    priority: Optional[int] = Field(1, ge=1, le=5)
    urgency: UrgencyEnum = UrgencyEnum.NORMAL
    notes_ar: Optional[str] = None
    notes_en: Optional[str] = None

class RecommendedServiceCreate(RecommendedServiceBase):
    """إضافة خدمة مقترحة"""
    pass

class RecommendedServiceApprove(BaseModel):
    """الموافقة على خدمة مقترحة"""
    is_approved: bool
    notes: Optional[str] = None

class RecommendedServiceResponse(RecommendedServiceBase):
    """استجابة الخدمة المقترحة"""
    id: int
    total_price: Decimal
    is_approved: bool
    created_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Attachment Schemas
# =========================================================================

class AttachmentBase(BaseModel):
    file_name: str = Field(..., min_length=1)
    file_type: str                         # image, pdf, document
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    upload_category: Optional[str] = None  # photo_external, photo_internal, report
    is_visible_to_customer: bool = True
    is_visible_to_sales: bool = False

class AttachmentCreate(AttachmentBase):
    """رفع مرفق"""
    file_path: str
    file_size: Optional[int] = None
    mime_type: Optional[str] = None

class AttachmentResponse(AttachmentBase):
    """استجابة المرفق"""
    id: int
    file_path: str
    file_size: Optional[int]
    upload_category: Optional[str]
    uploaded_at: datetime
    is_verified: bool
    
    class Config:
        from_attributes = True

# =========================================================================
# Rating Schemas
# =========================================================================

class RatingBase(BaseModel):
    overall_rating: Optional[int] = Field(None, ge=1, le=5)
    inspector_professionalism: Optional[int] = Field(None, ge=1, le=5)
    report_quality: Optional[int] = Field(None, ge=1, le=5)
    timeliness: Optional[int] = Field(None, ge=1, le=5)
    comments: Optional[str] = None
    suggestions_ar: Optional[str] = None
    suggestions_en: Optional[str] = None

class RatingCreate(RatingBase):
    """إضافة تقييم"""
    rated_role: str                        # customer, supervisor, sales

class RatingResponse(RatingBase):
    """استجابة التقييم"""
    id: int
    rated_role: str
    created_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Main Inspection Schemas
# =========================================================================

class InspectionCreateRequest(BaseModel):
    """طلب إنشاء فحص جديد"""
    inspection_type_id: int
    template_id: Optional[int] = None
    customer_id: int
    vehicle_id: int
    priority_level: Optional[int] = Field(1, ge=1, le=5)
    estimated_cost: Optional[Decimal] = None
    estimated_duration_hours: Optional[int] = None
    internal_notes: Optional[str] = None
    customer_notes: Optional[str] = None

class InspectionUpdateRequest(BaseModel):
    """طلب تحديث فحص"""
    status: Optional[StatusEnum] = None
    priority_level: Optional[int] = Field(None, ge=1, le=5)
    findings: Optional[Dict[str, Any]] = None
    recommendations: Optional[Dict[str, Any]] = None
    estimated_cost: Optional[Decimal] = None
    actual_cost: Optional[Decimal] = None
    estimated_duration_hours: Optional[int] = None
    actual_duration_hours: Optional[int] = None
    internal_notes: Optional[str] = None
    customer_notes: Optional[str] = None
    change_reason: Optional[str] = None

class InspectionCompleteRequest(BaseModel):
    """طلب إكمال فحص"""
    findings: Dict[str, Any]
    recommendations: Dict[str, Any]
    actual_cost: Optional[Decimal] = None
    actual_duration_hours: Optional[int] = None
    internal_notes: Optional[str] = None

class InspectionTransferRequest(BaseModel):
    """طلب نقل فحص للمبيعات"""
    reason: Optional[str] = None
    recommended_services: Optional[List[int]] = []  # معرّفات الخدمات المقترحة

class InspectionAssignReviewerRequest(BaseModel):
    """طلب تعيين مراجع"""
    supervisor_id: int
    review_notes: Optional[str] = None

# =========================================================================
# Response Schemas
# =========================================================================

class InspectionDetailResponse(BaseModel):
    """استجابة تفاصيل الفحص"""
    id: int
    inspection_code: str
    inspection_type: InspectionTypeResponse
    status: str
    priority_level: int
    customer_id: int
    vehicle_id: int
    inspector_id: int
    supervisor_id: Optional[int]
    
    # البيانات
    findings: Dict[str, Any]
    recommendations: Dict[str, Any]
    
    # التكاليف والمدة
    estimated_cost: Optional[Decimal]
    actual_cost: Optional[Decimal]
    estimated_duration_hours: Optional[int]
    actual_duration_hours: Optional[int]
    
    # التسلسل الزمني
    created_at: datetime
    started_at: Optional[datetime]
    completed_at: Optional[datetime]
    transferred_at: Optional[datetime]
    
    # الملاحظات
    internal_notes: Optional[str]
    customer_notes: Optional[str]
    
    # القوائم
    problems: Optional[List[ProblemResponse]] = []
    recommended_services: Optional[List[RecommendedServiceResponse]] = []
    attachments: Optional[List[AttachmentResponse]] = []
    ratings: Optional[List[RatingResponse]] = []
    
    class Config:
        from_attributes = True

class InspectionListResponse(BaseModel):
    """استجابة قائمة الفحوصات"""
    id: int
    inspection_code: str
    inspection_type: str
    status: str
    priority_level: int
    customer_id: int
    vehicle_id: int
    inspector_id: int
    
    estimated_cost: Optional[Decimal]
    created_at: datetime
    completed_at: Optional[datetime]
    
    class Config:
        from_attributes = True

class PaginatedInspectionsResponse(BaseModel):
    """استجابة مع الترقيم"""
    items: List[InspectionListResponse]
    total: int
    skip: int
    limit: int

# =========================================================================
# Statistics Response Schemas
# =========================================================================

class InspectorStatsResponse(BaseModel):
    """إحصائيات المهندس"""
    total_inspections: int
    completed_count: int
    in_progress_count: int
    avg_rating: float

class DailyStatisticsResponse(BaseModel):
    """الإحصائيات اليومية"""
    date: str
    total_inspections: int
    completed: int
    in_progress: int
    total_cost: Decimal

# =========================================================================
# Error Response Schemas
# =========================================================================

class ErrorResponse(BaseModel):
    """استجابة خطأ"""
    detail: str
    error_code: Optional[str] = None
    timestamp: datetime = Field(default_factory=datetime.now)

class ValidationErrorResponse(ErrorResponse):
    """استجابة خطأ التحقق"""
    fields: Optional[Dict[str, str]] = None

# =========================================================================
# History Response Schema
# =========================================================================

class InspectionHistoryResponse(BaseModel):
    """استجابة سجل التاريخ"""
    id: int
    inspection_id: int
    action: str
    old_values: Optional[Dict[str, Any]]
    new_values: Optional[Dict[str, Any]]
    change_reason: Optional[str]
    created_at: datetime
    
    class Config:
        from_attributes = True

# =========================================================================
# Notification Payload Schema
# =========================================================================

class NotificationPayload(BaseModel):
    """حمولة الإشعار لإرسالها للخدمة"""
    title_ar: str
    title_en: str
    content_ar: str
    content_en: str
    channels: List[str] = ["email", "whatsapp"]    # email, sms, whatsapp
    audience_type: str = "specific"                 # all, role_based, specific
    target_user_ids: Optional[List[int]] = []
    target_roles: Optional[List[str]] = []
    priority: int = 1
    action_url: Optional[str] = None
    metadata: Optional[Dict[str, Any]] = None