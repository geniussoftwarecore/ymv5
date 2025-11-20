# ============================================================================
# PHASE 13: Service Catalog System - Models
# SQLAlchemy ORM Models for Services Management with Multi-language Support
# ============================================================================

from sqlalchemy import (
    Column, String, Text, Boolean, DateTime, Integer, 
    ForeignKey, Numeric, JSONB, Enum, UniqueConstraint, Date, DECIMAL
)
from sqlalchemy.orm import relationship
from sqlalchemy.dialects.postgresql import UUID
from datetime import datetime
import uuid
from enum import Enum as PyEnum


class ExpertiseLevel(str, PyEnum):
    """Engineer expertise levels"""
    BEGINNER = "beginner"
    INTERMEDIATE = "intermediate"
    EXPERT = "expert"


class DiscountType(str, PyEnum):
    """Discount application types"""
    PERCENTAGE = "percentage"
    FIXED = "fixed"


class ChangeType(str, PyEnum):
    """Types of service changes"""
    CREATE = "create"
    UPDATE = "update"
    DELETE = "delete"
    ACTIVATE = "activate"
    DEACTIVATE = "deactivate"


class NotificationType(str, PyEnum):
    """Service notification types"""
    PRICE_CHANGE = "price_change"
    AVAILABILITY_CHANGE = "availability_change"
    DELETION = "deletion"
    CREATION = "creation"


class NotificationSeverity(str, PyEnum):
    """Notification severity levels"""
    INFO = "info"
    WARNING = "warning"
    CRITICAL = "critical"


# ============================================================================
# SERVICE CATEGORIES
# ============================================================================

class ServiceCategory(object):
    """Service Categories ORM Model"""
    __tablename__ = 'service_categories'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name_ar = Column(String(255), nullable=False)
    name_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    icon_name = Column(String(100))
    is_active = Column(Boolean, default=True)
    display_order = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    created_by = Column(UUID(as_uuid=True), ForeignKey('user.id'), nullable=True)
    
    # Relationships
    services = relationship('Service', back_populates='category')
    creator = relationship('User', foreign_keys=[created_by])


# ============================================================================
# SERVICES
# ============================================================================

class Service(object):
    """Main Services ORM Model"""
    __tablename__ = 'services'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    category_id = Column(UUID(as_uuid=True), ForeignKey('service_categories.id'), nullable=False)
    
    # Localized names and descriptions
    name_ar = Column(String(255), nullable=False)
    name_en = Column(String(255), nullable=False)
    description_ar = Column(Text)
    description_en = Column(Text)
    
    # Pricing and duration
    base_price = Column(Numeric(10, 2), nullable=False)
    estimated_minutes = Column(Integer, nullable=False)
    is_time_based = Column(Boolean, default=False)
    price_per_minute = Column(Numeric(10, 4))
    
    # Status and visibility
    is_active = Column(Boolean, default=True)
    is_featured = Column(Boolean, default=False)
    visibility_roles = Column(JSONB, default=['customer', 'engineer', 'supervisor', 'manager', 'admin'])
    
    # Metadata
    service_metadata = Column(JSONB, default={})
    
    # Audit fields
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    created_by = Column(UUID(as_uuid=True), ForeignKey('user.id'), nullable=True)
    updated_by = Column(UUID(as_uuid=True), ForeignKey('user.id'), nullable=True)
    
    # Relationships
    category = relationship('ServiceCategory', back_populates='services')
    images = relationship('ServiceImage', back_populates='service', cascade='all, delete-orphan')
    vehicle_compatibility = relationship('ServiceVehicleCompatibility', back_populates='service', cascade='all, delete-orphan')
    engineer_specializations = relationship('EngineerSpecialization', back_populates='service', cascade='all, delete-orphan')
    pricing_tiers = relationship('ServicePricingTier', back_populates='service', cascade='all, delete-orphan')
    change_logs = relationship('ServiceChangeLog', back_populates='service', cascade='all, delete-orphan')
    notifications = relationship('ServiceNotification', back_populates='service', cascade='all, delete-orphan')
    
    creator = relationship('User', foreign_keys=[created_by])
    updater = relationship('User', foreign_keys=[updated_by])


# ============================================================================
# SERVICE IMAGES
# ============================================================================

class ServiceImage(object):
    """Service Images ORM Model"""
    __tablename__ = 'service_images'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='CASCADE'), nullable=False)
    image_url = Column(String(500), nullable=False)
    image_base64 = Column(String)
    alt_text_ar = Column(String(255))
    alt_text_en = Column(String(255))
    is_primary = Column(Boolean, default=False)
    display_order = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    service = relationship('Service', back_populates='images')


# ============================================================================
# VEHICLE TYPES
# ============================================================================

class VehicleType(object):
    """Vehicle Types ORM Model"""
    __tablename__ = 'vehicle_types'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    make_ar = Column(String(100), nullable=False)
    make_en = Column(String(100), nullable=False)
    model_ar = Column(String(100), nullable=False)
    model_en = Column(String(100), nullable=False)
    year_from = Column(Integer)
    year_to = Column(Integer)
    engine_type = Column(String(50))  # 'petrol', 'diesel', 'hybrid', 'electric'
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    service_compatibility = relationship('ServiceVehicleCompatibility', back_populates='vehicle_type')


# ============================================================================
# SERVICE-VEHICLE COMPATIBILITY
# ============================================================================

class ServiceVehicleCompatibility(object):
    """Service-Vehicle Compatibility ORM Model"""
    __tablename__ = 'service_vehicle_compatibility'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='CASCADE'), nullable=False)
    vehicle_type_id = Column(UUID(as_uuid=True), ForeignKey('vehicle_types.id', ondelete='CASCADE'), nullable=False)
    price_adjustment = Column(Numeric(10, 2), default=0)
    estimated_minutes_adjustment = Column(Integer, default=0)
    notes_ar = Column(Text)
    notes_en = Column(Text)
    is_available = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    __table_args__ = (
        UniqueConstraint('service_id', 'vehicle_type_id', name='uk_service_vehicle'),
    )
    
    # Relationships
    service = relationship('Service', back_populates='vehicle_compatibility')
    vehicle_type = relationship('VehicleType', back_populates='service_compatibility')


# ============================================================================
# ENGINEER SPECIALIZATIONS
# ============================================================================

class EngineerSpecialization(object):
    """Engineer Specializations ORM Model"""
    __tablename__ = 'engineer_specializations'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    engineer_id = Column(UUID(as_uuid=True), ForeignKey('user.id', ondelete='CASCADE'), nullable=False)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='CASCADE'), nullable=False)
    expertise_level = Column(Enum(ExpertiseLevel), default=ExpertiseLevel.INTERMEDIATE)
    certification_number = Column(String(100))
    certification_expiry = Column(Date)
    is_primary_specialization = Column(Boolean, default=False)
    experience_years = Column(Integer, default=0)
    rating = Column(Numeric(3, 2), default=0)
    total_services_completed = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    __table_args__ = (
        UniqueConstraint('engineer_id', 'service_id', name='uk_engineer_service'),
    )
    
    # Relationships
    engineer = relationship('User', foreign_keys=[engineer_id])
    service = relationship('Service', back_populates='engineer_specializations')


# ============================================================================
# SERVICE PRICING TIERS
# ============================================================================

class ServicePricingTier(object):
    """Service Pricing Tiers ORM Model"""
    __tablename__ = 'service_pricing_tiers'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='CASCADE'), nullable=False)
    tier_name_ar = Column(String(255), nullable=False)
    tier_name_en = Column(String(255), nullable=False)
    min_quantity = Column(Integer, nullable=False, default=1)
    max_quantity = Column(Integer)
    discount_percentage = Column(Numeric(5, 2), default=0)
    fixed_discount = Column(Numeric(10, 2), default=0)
    custom_price = Column(Numeric(10, 2))
    is_active = Column(Boolean, default=True)
    valid_from = Column(Date, default=datetime.utcnow().date())
    valid_until = Column(Date)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    service = relationship('Service', back_populates='pricing_tiers')


# ============================================================================
# DISCOUNT CODES
# ============================================================================

class DiscountCode(object):
    """Discount Codes ORM Model"""
    __tablename__ = 'discount_codes'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    code = Column(String(50), nullable=False, unique=True)
    description_ar = Column(Text)
    description_en = Column(Text)
    discount_type = Column(Enum(DiscountType), default=DiscountType.PERCENTAGE)
    discount_value = Column(Numeric(10, 2), nullable=False)
    max_usage = Column(Integer, default=-1)  # -1 for unlimited
    usage_count = Column(Integer, default=0)
    applicable_services = Column(JSONB)  # null for all
    applicable_categories = Column(JSONB)  # null for all
    applicable_roles = Column(JSONB, default=['customer', 'engineer', 'supervisor'])
    min_order_value = Column(Numeric(10, 2), default=0)
    is_active = Column(Boolean, default=True)
    valid_from = Column(DateTime, default=datetime.utcnow)
    valid_until = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow)
    created_by = Column(UUID(as_uuid=True), ForeignKey('user.id'), nullable=True)
    
    # Relationships
    creator = relationship('User', foreign_keys=[created_by])


# ============================================================================
# SERVICE CHANGE LOGS
# ============================================================================

class ServiceChangeLog(object):
    """Service Change Logs ORM Model"""
    __tablename__ = 'service_change_logs'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='CASCADE'), nullable=False)
    change_type = Column(Enum(ChangeType), nullable=False)
    changed_fields = Column(JSONB)
    old_values = Column(JSONB)
    new_values = Column(JSONB)
    change_reason = Column(Text)
    changed_by = Column(UUID(as_uuid=True), ForeignKey('user.id'), nullable=False)
    changed_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    service = relationship('Service', back_populates='change_logs')
    user = relationship('User', foreign_keys=[changed_by])


# ============================================================================
# SERVICE NOTIFICATIONS
# ============================================================================

class ServiceNotification(object):
    """Service Notifications ORM Model"""
    __tablename__ = 'service_notifications'
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    service_id = Column(UUID(as_uuid=True), ForeignKey('services.id', ondelete='SET NULL'), nullable=True)
    notification_type = Column(Enum(NotificationType), nullable=False)
    title_ar = Column(String(255), nullable=False)
    title_en = Column(String(255), nullable=False)
    message_ar = Column(Text, nullable=False)
    message_en = Column(Text, nullable=False)
    severity = Column(Enum(NotificationSeverity), default=NotificationSeverity.INFO)
    recipient_roles = Column(JSONB, default=['supervisor', 'manager', 'admin'])
    is_read = Column(Boolean, default=False)
    read_by_roles = Column(JSONB, default={})
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    service = relationship('Service', back_populates='notifications')