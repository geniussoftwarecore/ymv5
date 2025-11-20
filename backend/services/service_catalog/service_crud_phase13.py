# ============================================================================
# PHASE 13: Service Catalog System - CRUD Operations
# Database operations for Services Management
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, func, desc, text
from typing import List, Optional, Dict, Any, Tuple
from datetime import datetime, date
from uuid import UUID
import json
from decimal import Decimal

from service_models_phase13 import (
    Service, ServiceCategory, ServiceImage, VehicleType,
    ServiceVehicleCompatibility, EngineerSpecialization,
    ServicePricingTier, DiscountCode, ServiceChangeLog,
    ServiceNotification, ExpertiseLevel, NotificationType,
    NotificationSeverity
)


class ServiceCRUD:
    """CRUD operations for Services"""
    
    @staticmethod
    def create_service(
        db: Session,
        category_id: UUID,
        name_ar: str,
        name_en: str,
        description_ar: Optional[str],
        description_en: Optional[str],
        base_price: Decimal,
        estimated_minutes: int,
        created_by: UUID,
        is_time_based: bool = False,
        price_per_minute: Optional[Decimal] = None,
        is_featured: bool = False,
        visibility_roles: Optional[List[str]] = None,
        service_metadata: Optional[Dict] = None
    ) -> Service:
        """Create a new service"""
        service = Service(
            category_id=category_id,
            name_ar=name_ar,
            name_en=name_en,
            description_ar=description_ar,
            description_en=description_en,
            base_price=base_price,
            estimated_minutes=estimated_minutes,
            is_time_based=is_time_based,
            price_per_minute=price_per_minute,
            is_featured=is_featured,
            visibility_roles=visibility_roles or ['customer', 'engineer', 'supervisor', 'manager', 'admin'],
            service_metadata=service_metadata or {},
            created_by=created_by
        )
        
        db.add(service)
        db.commit()
        db.refresh(service)
        
        # Log the creation
        ServiceChangeLogCRUD.create_log(
            db,
            service.id,
            'create',
            None,
            None,
            {'service': service.name_en},
            created_by,
            'Service created'
        )
        
        return service
    
    @staticmethod
    def get_service(db: Session, service_id: UUID) -> Optional[Service]:
        """Get a single service by ID"""
        return db.query(Service).filter(Service.id == service_id).first()
    
    @staticmethod
    def get_all_services(
        db: Session,
        category_id: Optional[UUID] = None,
        is_active: Optional[bool] = True,
        is_featured: Optional[bool] = None,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List[Service], int]:
        """Get all services with filters"""
        query = db.query(Service)
        
        if category_id:
            query = query.filter(Service.category_id == category_id)
        if is_active is not None:
            query = query.filter(Service.is_active == is_active)
        if is_featured is not None:
            query = query.filter(Service.is_featured == is_featured)
        
        total = query.count()
        services = query.offset(skip).limit(limit).all()
        
        return services, total
    
    @staticmethod
    def search_services(
        db: Session,
        search_query: str,
        category_id: Optional[UUID] = None,
        is_active: bool = True,
        skip: int = 0,
        limit: int = 100
    ) -> Tuple[List[Service], int]:
        """Search services by name or description"""
        query = db.query(Service).filter(Service.is_active == is_active)
        
        if category_id:
            query = query.filter(Service.category_id == category_id)
        
        # Search in both Arabic and English
        search_pattern = f"%{search_query}%"
        query = query.filter(
            or_(
                Service.name_ar.ilike(search_pattern),
                Service.name_en.ilike(search_pattern),
                Service.description_ar.ilike(search_pattern),
                Service.description_en.ilike(search_pattern)
            )
        )
        
        total = query.count()
        services = query.offset(skip).limit(limit).all()
        
        return services, total
    
    @staticmethod
    def update_service(
        db: Session,
        service_id: UUID,
        updated_by: UUID,
        **kwargs
    ) -> Optional[Service]:
        """Update a service"""
        service = db.query(Service).filter(Service.id == service_id).first()
        
        if not service:
            return None
        
        # Store old values for logging
        old_values = {
            'name_ar': service.name_ar,
            'name_en': service.name_en,
            'base_price': str(service.base_price),
            'estimated_minutes': service.estimated_minutes,
            'is_active': service.is_active
        }
        
        # Update fields
        for key, value in kwargs.items():
            if hasattr(service, key) and value is not None:
                setattr(service, key, value)
        
        service.updated_by = updated_by
        
        db.commit()
        db.refresh(service)
        
        # Log the update
        ServiceChangeLogCRUD.create_log(
            db,
            service_id,
            'update',
            old_values,
            {key: str(getattr(service, key)) for key in old_values.keys()},
            kwargs,
            updated_by,
            f"Service updated"
        )
        
        return service
    
    @staticmethod
    def soft_delete_service(
        db: Session,
        service_id: UUID,
        deleted_by: UUID,
        reason: str = "Deleted by user"
    ) -> Optional[Service]:
        """Soft delete a service (mark as inactive)"""
        service = db.query(Service).filter(Service.id == service_id).first()
        
        if not service:
            return None
        
        service.is_active = False
        service.updated_by = deleted_by
        
        db.commit()
        db.refresh(service)
        
        # Log the deletion
        ServiceChangeLogCRUD.create_log(
            db,
            service_id,
            'delete',
            {'service_name': service.name_en},
            {'is_active': False},
            {},
            deleted_by,
            reason
        )
        
        # Create notification
        ServiceNotificationCRUD.create_notification(
            db,
            service_id,
            NotificationType.DELETION,
            'تم حذف خدمة',
            'Service Deleted',
            f'تم حذف الخدمة: {service.name_ar}',
            f'Service deleted: {service.name_en}',
            NotificationSeverity.CRITICAL
        )
        
        return service
    
    @staticmethod
    def toggle_featured(
        db: Session,
        service_id: UUID,
        updated_by: UUID
    ) -> Optional[Service]:
        """Toggle featured status of service"""
        service = db.query(Service).filter(Service.id == service_id).first()
        
        if not service:
            return None
        
        service.is_featured = not service.is_featured
        service.updated_by = updated_by
        
        db.commit()
        db.refresh(service)
        
        return service


class ServiceImageCRUD:
    """CRUD operations for Service Images"""
    
    @staticmethod
    def add_image(
        db: Session,
        service_id: UUID,
        image_url: str,
        image_base64: Optional[str] = None,
        alt_text_ar: Optional[str] = None,
        alt_text_en: Optional[str] = None,
        is_primary: bool = False,
        display_order: int = 0
    ) -> ServiceImage:
        """Add image to service"""
        
        # If primary, unset other primary images
        if is_primary:
            db.query(ServiceImage).filter(
                ServiceImage.service_id == service_id,
                ServiceImage.is_primary == True
            ).update({ServiceImage.is_primary: False})
        
        image = ServiceImage(
            service_id=service_id,
            image_url=image_url,
            image_base64=image_base64,
            alt_text_ar=alt_text_ar,
            alt_text_en=alt_text_en,
            is_primary=is_primary,
            display_order=display_order
        )
        
        db.add(image)
        db.commit()
        db.refresh(image)
        
        return image
    
    @staticmethod
    def get_service_images(db: Session, service_id: UUID) -> List[ServiceImage]:
        """Get all images for a service"""
        return db.query(ServiceImage).filter(
            ServiceImage.service_id == service_id
        ).order_by(ServiceImage.is_primary.desc(), ServiceImage.display_order).all()
    
    @staticmethod
    def delete_image(db: Session, image_id: UUID) -> bool:
        """Delete an image"""
        result = db.query(ServiceImage).filter(ServiceImage.id == image_id).delete()
        db.commit()
        return result > 0


class VehicleCompatibilityCRUD:
    """CRUD operations for Service-Vehicle Compatibility"""
    
    @staticmethod
    def add_compatibility(
        db: Session,
        service_id: UUID,
        vehicle_type_id: UUID,
        price_adjustment: Decimal = 0,
        estimated_minutes_adjustment: int = 0,
        notes_ar: Optional[str] = None,
        notes_en: Optional[str] = None,
        is_available: bool = True
    ) -> ServiceVehicleCompatibility:
        """Add vehicle compatibility to service"""
        compatibility = ServiceVehicleCompatibility(
            service_id=service_id,
            vehicle_type_id=vehicle_type_id,
            price_adjustment=price_adjustment,
            estimated_minutes_adjustment=estimated_minutes_adjustment,
            notes_ar=notes_ar,
            notes_en=notes_en,
            is_available=is_available
        )
        
        db.add(compatibility)
        db.commit()
        db.refresh(compatibility)
        
        return compatibility
    
    @staticmethod
    def get_compatible_vehicles(db: Session, service_id: UUID) -> List[ServiceVehicleCompatibility]:
        """Get all compatible vehicles for a service"""
        return db.query(ServiceVehicleCompatibility).filter(
            ServiceVehicleCompatibility.service_id == service_id,
            ServiceVehicleCompatibility.is_available == True
        ).all()
    
    @staticmethod
    def update_compatibility(
        db: Session,
        compatibility_id: UUID,
        **kwargs
    ) -> Optional[ServiceVehicleCompatibility]:
        """Update compatibility settings"""
        compatibility = db.query(ServiceVehicleCompatibility).filter(
            ServiceVehicleCompatibility.id == compatibility_id
        ).first()
        
        if not compatibility:
            return None
        
        for key, value in kwargs.items():
            if hasattr(compatibility, key) and value is not None:
                setattr(compatibility, key, value)
        
        compatibility.updated_at = datetime.utcnow()
        db.commit()
        db.refresh(compatibility)
        
        return compatibility


class EngineerSpecializationCRUD:
    """CRUD operations for Engineer Specializations"""
    
    @staticmethod
    def assign_specialization(
        db: Session,
        engineer_id: UUID,
        service_id: UUID,
        expertise_level: ExpertiseLevel = ExpertiseLevel.INTERMEDIATE,
        certification_number: Optional[str] = None,
        certification_expiry: Optional[date] = None,
        experience_years: int = 0,
        is_primary: bool = False
    ) -> EngineerSpecialization:
        """Assign a service specialization to an engineer"""
        specialization = EngineerSpecialization(
            engineer_id=engineer_id,
            service_id=service_id,
            expertise_level=expertise_level,
            certification_number=certification_number,
            certification_expiry=certification_expiry,
            is_primary_specialization=is_primary,
            experience_years=experience_years
        )
        
        db.add(specialization)
        db.commit()
        db.refresh(specialization)
        
        return specialization
    
    @staticmethod
    def get_engineer_specializations(db: Session, engineer_id: UUID) -> List[EngineerSpecialization]:
        """Get all specializations for an engineer"""
        return db.query(EngineerSpecialization).filter(
            EngineerSpecialization.engineer_id == engineer_id
        ).order_by(EngineerSpecialization.is_primary_specialization.desc()).all()
    
    @staticmethod
    def get_available_engineers(db: Session, service_id: UUID) -> List[EngineerSpecialization]:
        """Get all available engineers for a service"""
        return db.query(EngineerSpecialization).filter(
            EngineerSpecialization.service_id == service_id,
            or_(
                EngineerSpecialization.certification_expiry >= date.today(),
                EngineerSpecialization.certification_expiry == None
            )
        ).order_by(desc(EngineerSpecialization.expertise_level)).all()
    
    @staticmethod
    def update_engineer_rating(
        db: Session,
        engineer_id: UUID,
        service_id: UUID,
        new_rating: Decimal
    ) -> Optional[EngineerSpecialization]:
        """Update engineer's rating for a service"""
        specialization = db.query(EngineerSpecialization).filter(
            EngineerSpecialization.engineer_id == engineer_id,
            EngineerSpecialization.service_id == service_id
        ).first()
        
        if not specialization:
            return None
        
        specialization.rating = new_rating
        db.commit()
        db.refresh(specialization)
        
        return specialization
    
    @staticmethod
    def increment_services_completed(
        db: Session,
        engineer_id: UUID,
        service_id: UUID
    ) -> Optional[EngineerSpecialization]:
        """Increment completed services count"""
        specialization = db.query(EngineerSpecialization).filter(
            EngineerSpecialization.engineer_id == engineer_id,
            EngineerSpecialization.service_id == service_id
        ).first()
        
        if not specialization:
            return None
        
        specialization.total_services_completed += 1
        db.commit()
        db.refresh(specialization)
        
        return specialization


class ServicePricingTierCRUD:
    """CRUD operations for Service Pricing Tiers"""
    
    @staticmethod
    def create_tier(
        db: Session,
        service_id: UUID,
        tier_name_ar: str,
        tier_name_en: str,
        min_quantity: int,
        discount_percentage: Decimal = 0,
        fixed_discount: Decimal = 0,
        custom_price: Optional[Decimal] = None,
        max_quantity: Optional[int] = None,
        valid_from: Optional[date] = None,
        valid_until: Optional[date] = None
    ) -> ServicePricingTier:
        """Create a pricing tier"""
        tier = ServicePricingTier(
            service_id=service_id,
            tier_name_ar=tier_name_ar,
            tier_name_en=tier_name_en,
            min_quantity=min_quantity,
            max_quantity=max_quantity,
            discount_percentage=discount_percentage,
            fixed_discount=fixed_discount,
            custom_price=custom_price,
            valid_from=valid_from or date.today(),
            valid_until=valid_until
        )
        
        db.add(tier)
        db.commit()
        db.refresh(tier)
        
        return tier
    
    @staticmethod
    def get_service_pricing_tiers(db: Session, service_id: UUID) -> List[ServicePricingTier]:
        """Get all pricing tiers for a service"""
        return db.query(ServicePricingTier).filter(
            ServicePricingTier.service_id == service_id,
            ServicePricingTier.is_active == True,
            ServicePricingTier.valid_from <= date.today(),
            or_(
                ServicePricingTier.valid_until == None,
                ServicePricingTier.valid_until >= date.today()
            )
        ).order_by(ServicePricingTier.min_quantity).all()


class DiscountCodeCRUD:
    """CRUD operations for Discount Codes"""
    
    @staticmethod
    def create_code(
        db: Session,
        code: str,
        discount_type: str,
        discount_value: Decimal,
        created_by: UUID,
        description_ar: Optional[str] = None,
        description_en: Optional[str] = None,
        max_usage: int = -1,
        applicable_services: Optional[List[str]] = None,
        applicable_categories: Optional[List[str]] = None,
        applicable_roles: Optional[List[str]] = None,
        min_order_value: Decimal = 0,
        valid_until: Optional[datetime] = None
    ) -> DiscountCode:
        """Create a discount code"""
        discount = DiscountCode(
            code=code.upper(),
            discount_type=discount_type,
            discount_value=discount_value,
            description_ar=description_ar,
            description_en=description_en,
            max_usage=max_usage,
            applicable_services=applicable_services,
            applicable_categories=applicable_categories,
            applicable_roles=applicable_roles or ['customer', 'engineer', 'supervisor'],
            min_order_value=min_order_value,
            valid_until=valid_until,
            created_by=created_by
        )
        
        db.add(discount)
        db.commit()
        db.refresh(discount)
        
        return discount
    
    @staticmethod
    def validate_discount_code(
        db: Session,
        code: str,
        user_role: str,
        service_id: Optional[UUID] = None,
        order_value: Decimal = 0
    ) -> Tuple[bool, Optional[DiscountCode], Optional[str]]:
        """Validate a discount code"""
        discount = db.query(DiscountCode).filter(
            DiscountCode.code == code.upper(),
            DiscountCode.is_active == True
        ).first()
        
        if not discount:
            return False, None, "Code not found or inactive"
        
        # Check expiry
        if discount.valid_until and discount.valid_until < datetime.utcnow():
            return False, None, "Code has expired"
        
        # Check max usage
        if discount.max_usage > 0 and discount.usage_count >= discount.max_usage:
            return False, None, "Code usage limit exceeded"
        
        # Check role
        if discount.applicable_roles and user_role not in discount.applicable_roles:
            return False, None, "Code not applicable to your role"
        
        # Check service
        if service_id and discount.applicable_services and str(service_id) not in discount.applicable_services:
            return False, None, "Code not applicable to this service"
        
        # Check minimum order value
        if order_value < discount.min_order_value:
            return False, None, f"Minimum order value not met (${discount.min_order_value})"
        
        return True, discount, None
    
    @staticmethod
    def increment_usage(db: Session, code_id: UUID) -> None:
        """Increment usage count of discount code"""
        discount = db.query(DiscountCode).filter(DiscountCode.id == code_id).first()
        if discount:
            discount.usage_count += 1
            db.commit()


class ServiceChangeLogCRUD:
    """CRUD operations for Service Change Logs"""
    
    @staticmethod
    def create_log(
        db: Session,
        service_id: UUID,
        change_type: str,
        old_values: Optional[Dict],
        new_values: Optional[Dict],
        changed_fields: Optional[Dict],
        changed_by: UUID,
        reason: Optional[str] = None
    ) -> ServiceChangeLog:
        """Create a change log entry"""
        log = ServiceChangeLog(
            service_id=service_id,
            change_type=change_type,
            old_values=old_values,
            new_values=new_values,
            changed_fields=changed_fields,
            change_reason=reason,
            changed_by=changed_by
        )
        
        db.add(log)
        db.commit()
        db.refresh(log)
        
        return log
    
    @staticmethod
    def get_service_logs(
        db: Session,
        service_id: UUID,
        skip: int = 0,
        limit: int = 50
    ) -> List[ServiceChangeLog]:
        """Get change logs for a service"""
        return db.query(ServiceChangeLog).filter(
            ServiceChangeLog.service_id == service_id
        ).order_by(desc(ServiceChangeLog.changed_at)).offset(skip).limit(limit).all()


class ServiceNotificationCRUD:
    """CRUD operations for Service Notifications"""
    
    @staticmethod
    def create_notification(
        db: Session,
        service_id: Optional[UUID],
        notification_type: str,
        title_ar: str,
        title_en: str,
        message_ar: str,
        message_en: str,
        severity: str = NotificationSeverity.INFO,
        recipient_roles: Optional[List[str]] = None
    ) -> ServiceNotification:
        """Create a notification"""
        notification = ServiceNotification(
            service_id=service_id,
            notification_type=notification_type,
            title_ar=title_ar,
            title_en=title_en,
            message_ar=message_ar,
            message_en=message_en,
            severity=severity,
            recipient_roles=recipient_roles or ['supervisor', 'manager', 'admin']
        )
        
        db.add(notification)
        db.commit()
        db.refresh(notification)
        
        return notification
    
    @staticmethod
    def get_unread_notifications(
        db: Session,
        user_role: str,
        skip: int = 0,
        limit: int = 50
    ) -> List[ServiceNotification]:
        """Get unread notifications for a role"""
        return db.query(ServiceNotification).filter(
            ServiceNotification.is_read == False
        ).order_by(desc(ServiceNotification.created_at)).offset(skip).limit(limit).all()
    
    @staticmethod
    def mark_as_read(db: Session, notification_id: UUID, user_role: str) -> Optional[ServiceNotification]:
        """Mark notification as read"""
        notification = db.query(ServiceNotification).filter(
            ServiceNotification.id == notification_id
        ).first()
        
        if not notification:
            return None
        
        notification.is_read = True
        if notification.read_by_roles is None:
            notification.read_by_roles = {}
        
        if user_role not in notification.read_by_roles:
            notification.read_by_roles[user_role] = datetime.utcnow().isoformat()
        
        db.commit()
        db.refresh(notification)
        
        return notification