# ============================================================================
# PHASE 13: Service Catalog System - Pydantic Schemas
# Request/Response validation models for Services Management
# ============================================================================

from pydantic import BaseModel, Field, validator
from typing import Optional, List, Dict, Any
from datetime import datetime, date
from decimal import Decimal
from uuid import UUID
from enum import Enum


# ============================================================================
# ENUMS
# ============================================================================

class ExpertiseLevelEnum(str, Enum):
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class DiscountTypeEnum(str, Enum):
    PERCENTAGE = "percentage"
    FIXED = "fixed"


class NotificationTypeEnum(str, Enum):
    PRICE_CHANGE = "price_change"
    AVAILABILITY_CHANGE = "availability_change"
    DELETION = "deletion"
    CREATION = "creation"


# ============================================================================
# SERVICE CATEGORY SCHEMAS
# ============================================================================

class ServiceCategoryBase(BaseModel):
    name_ar: str = Field(..., min_length=1, max_length=255)
    name_en: str = Field(..., min_length=1, max_length=255)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    icon_name: Optional[str] = None


class ServiceCategoryCreate(ServiceCategoryBase):
    pass


class ServiceCategoryUpdate(BaseModel):
    name_ar: Optional[str] = None
    name_en: Optional[str] = None
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    icon_name: Optional[str] = None
    is_active: Optional[bool] = None


class ServiceCategoryResponse(ServiceCategoryBase):
    id: UUID
    is_active: bool
    display_order: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SERVICE IMAGE SCHEMAS
# ============================================================================

class ServiceImageBase(BaseModel):
    image_url: str = Field(..., min_length=10)
    image_base64: Optional[str] = None
    alt_text_ar: Optional[str] = None
    alt_text_en: Optional[str] = None


class ServiceImageCreate(ServiceImageBase):
    is_primary: bool = False
    display_order: int = 0


class ServiceImageResponse(ServiceImageBase):
    id: UUID
    service_id: UUID
    is_primary: bool
    display_order: int
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# VEHICLE TYPE SCHEMAS
# ============================================================================

class VehicleTypeBase(BaseModel):
    make_ar: str = Field(..., min_length=1, max_length=100)
    make_en: str = Field(..., min_length=1, max_length=100)
    model_ar: str = Field(..., min_length=1, max_length=100)
    model_en: str = Field(..., min_length=1, max_length=100)
    year_from: Optional[int] = None
    year_to: Optional[int] = None
    engine_type: Optional[str] = None


class VehicleTypeCreate(VehicleTypeBase):
    pass


class VehicleTypeResponse(VehicleTypeBase):
    id: UUID
    is_active: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SERVICE-VEHICLE COMPATIBILITY SCHEMAS
# ============================================================================

class ServiceVehicleCompatibilityBase(BaseModel):
    price_adjustment: Decimal = Field(default=0, ge=0)
    estimated_minutes_adjustment: int = Field(default=0, ge=0)
    notes_ar: Optional[str] = None
    notes_en: Optional[str] = None
    is_available: bool = True


class ServiceVehicleCompatibilityCreate(ServiceVehicleCompatibilityBase):
    vehicle_type_id: UUID


class ServiceVehicleCompatibilityUpdate(BaseModel):
    price_adjustment: Optional[Decimal] = None
    estimated_minutes_adjustment: Optional[int] = None
    notes_ar: Optional[str] = None
    notes_en: Optional[str] = None
    is_available: Optional[bool] = None


class ServiceVehicleCompatibilityResponse(ServiceVehicleCompatibilityBase):
    id: UUID
    service_id: UUID
    vehicle_type_id: UUID
    created_at: datetime
    updated_at: datetime
    vehicle_type: VehicleTypeResponse
    
    class Config:
        from_attributes = True


# ============================================================================
# ENGINEER SPECIALIZATION SCHEMAS
# ============================================================================

class EngineerSpecializationBase(BaseModel):
    expertise_level: ExpertiseLevelEnum = ExpertiseLevelEnum.INTERMEDIATE
    certification_number: Optional[str] = None
    certification_expiry: Optional[date] = None
    experience_years: int = Field(default=0, ge=0)


class EngineerSpecializationCreate(EngineerSpecializationBase):
    engineer_id: UUID
    service_id: UUID
    is_primary_specialization: bool = False


class EngineerSpecializationUpdate(BaseModel):
    expertise_level: Optional[ExpertiseLevelEnum] = None
    certification_number: Optional[str] = None
    certification_expiry: Optional[date] = None
    experience_years: Optional[int] = None
    is_primary_specialization: Optional[bool] = None


class EngineerSpecializationResponse(EngineerSpecializationBase):
    id: UUID
    engineer_id: UUID
    service_id: UUID
    is_primary_specialization: bool
    rating: Decimal = Field(ge=0, le=5)
    total_services_completed: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SERVICE PRICING TIER SCHEMAS
# ============================================================================

class ServicePricingTierBase(BaseModel):
    tier_name_ar: str
    tier_name_en: str
    min_quantity: int = Field(default=1, ge=1)
    max_quantity: Optional[int] = None
    discount_percentage: Decimal = Field(default=0, ge=0, le=100)
    fixed_discount: Decimal = Field(default=0, ge=0)
    custom_price: Optional[Decimal] = None
    valid_from: Optional[date] = None
    valid_until: Optional[date] = None


class ServicePricingTierCreate(ServicePricingTierBase):
    pass


class ServicePricingTierResponse(ServicePricingTierBase):
    id: UUID
    service_id: UUID
    is_active: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# DISCOUNT CODE SCHEMAS
# ============================================================================

class DiscountCodeBase(BaseModel):
    code: str = Field(..., min_length=3, max_length=50)
    discount_type: DiscountTypeEnum
    discount_value: Decimal = Field(..., gt=0)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    max_usage: int = Field(default=-1)
    applicable_services: Optional[List[str]] = None
    applicable_categories: Optional[List[str]] = None
    applicable_roles: Optional[List[str]] = None
    min_order_value: Decimal = Field(default=0, ge=0)
    valid_until: Optional[datetime] = None
    
    @validator('code')
    def code_must_be_uppercase(cls, v):
        return v.upper()


class DiscountCodeCreate(DiscountCodeBase):
    pass


class DiscountCodeUpdate(BaseModel):
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    discount_value: Optional[Decimal] = None
    max_usage: Optional[int] = None
    is_active: Optional[bool] = None
    valid_until: Optional[datetime] = None


class DiscountCodeResponse(DiscountCodeBase):
    id: UUID
    usage_count: int
    is_active: bool
    valid_from: datetime
    created_at: datetime
    
    class Config:
        from_attributes = True


class DiscountCodeValidationResponse(BaseModel):
    is_valid: bool
    discount_type: Optional[DiscountTypeEnum] = None
    discount_value: Optional[Decimal] = None
    discount_code_id: Optional[UUID] = None
    error_message: Optional[str] = None


# ============================================================================
# SERVICE SCHEMAS
# ============================================================================

class ServiceBase(BaseModel):
    category_id: UUID
    name_ar: str = Field(..., min_length=1, max_length=255)
    name_en: str = Field(..., min_length=1, max_length=255)
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    base_price: Decimal = Field(..., gt=0)
    estimated_minutes: int = Field(..., gt=0)
    is_time_based: bool = False
    price_per_minute: Optional[Decimal] = Field(None, gt=0)
    is_featured: bool = False
    visibility_roles: Optional[List[str]] = None
    service_metadata: Optional[Dict[str, Any]] = None


class ServiceCreate(ServiceBase):
    pass


class ServiceUpdate(BaseModel):
    category_id: Optional[UUID] = None
    name_ar: Optional[str] = None
    name_en: Optional[str] = None
    description_ar: Optional[str] = None
    description_en: Optional[str] = None
    base_price: Optional[Decimal] = None
    estimated_minutes: Optional[int] = None
    is_time_based: Optional[bool] = None
    price_per_minute: Optional[Decimal] = None
    is_featured: Optional[bool] = None
    is_active: Optional[bool] = None
    visibility_roles: Optional[List[str]] = None
    service_metadata: Optional[Dict[str, Any]] = None


class ServiceResponse(ServiceBase):
    id: UUID
    is_active: bool
    created_at: datetime
    updated_at: datetime
    created_by: Optional[UUID] = None
    updated_by: Optional[UUID] = None
    category: ServiceCategoryResponse
    
    class Config:
        from_attributes = True


class ServiceDetailedResponse(ServiceResponse):
    images: List[ServiceImageResponse] = []
    vehicle_compatibility: List[ServiceVehicleCompatibilityResponse] = []
    engineer_specializations: List[EngineerSpecializationResponse] = []
    pricing_tiers: List[ServicePricingTierResponse] = []
    image_count: int = 0
    vehicle_compatibility_count: int = 0
    available_engineers: int = 0
    primary_image: Optional[str] = None


# ============================================================================
# SERVICE CHANGE LOG SCHEMAS
# ============================================================================

class ServiceChangeLogResponse(BaseModel):
    id: UUID
    service_id: UUID
    change_type: str
    old_values: Optional[Dict] = None
    new_values: Optional[Dict] = None
    changed_fields: Optional[Dict] = None
    change_reason: Optional[str] = None
    changed_by: UUID
    changed_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# SERVICE NOTIFICATION SCHEMAS
# ============================================================================

class ServiceNotificationResponse(BaseModel):
    id: UUID
    service_id: Optional[UUID] = None
    notification_type: str
    title_ar: str
    title_en: str
    message_ar: str
    message_en: str
    severity: str
    is_read: bool
    created_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# FILTER & SEARCH SCHEMAS
# ============================================================================

class ServiceFilterParams(BaseModel):
    category_id: Optional[UUID] = None
    is_active: Optional[bool] = True
    is_featured: Optional[bool] = None
    min_price: Optional[Decimal] = None
    max_price: Optional[Decimal] = None
    search_query: Optional[str] = None
    skip: int = Field(default=0, ge=0)
    limit: int = Field(default=20, ge=1, le=100)


class ServiceListResponse(BaseModel):
    total: int
    services: List[ServiceResponse]
    page: int
    page_size: int


# ============================================================================
# PRICING CALCULATION SCHEMAS
# ============================================================================

class ServicePricingRequest(BaseModel):
    service_id: UUID
    vehicle_type_id: Optional[UUID] = None
    quantity: int = Field(default=1, ge=1)
    discount_code: Optional[str] = None
    user_role: str = "customer"


class ServicePricingResponse(BaseModel):
    service_id: UUID
    base_price: Decimal
    vehicle_adjustment: Decimal = 0
    quantity_discount: Decimal = 0
    applied_discount_code: Optional[str] = None
    discount_amount: Decimal = 0
    final_price: Decimal
    estimated_minutes: int
    currency: str = "SAR"
    
    class Config:
        from_attributes = True


# ============================================================================
# BULK OPERATION SCHEMAS
# ============================================================================

class BulkServiceUpdate(BaseModel):
    service_ids: List[UUID]
    updates: Dict[str, Any]


class BulkServiceResponse(BaseModel):
    updated_count: int
    failed_count: int
    message: str


# ============================================================================
# ANALYTICS SCHEMAS
# ============================================================================

class ServiceAnalytics(BaseModel):
    total_services: int
    active_services: int
    featured_services: int
    total_categories: int
    avg_price: Decimal
    avg_estimated_minutes: int
    most_popular_service: Optional[str] = None
    total_engineers: int
    total_active_discounts: int


class EngineerWorkloadResponse(BaseModel):
    engineer_id: UUID
    engineer_name: str
    total_specializations: int
    total_services_completed: int
    average_rating: Decimal
    primary_specialization: Optional[str] = None
    specializations: List[EngineerSpecializationResponse]