# ============================================================================
# PHASE 13: Service Catalog System - FastAPI Endpoints
# REST API endpoints for Services Management with RBAC Integration
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, Query, status, File, UploadFile
from sqlalchemy.orm import Session
from typing import List, Optional
from uuid import UUID
from datetime import date
from decimal import Decimal

from service_models_phase13 import (
    Service, ServiceCategory, VehicleType, EngineerSpecialization
)
from service_crud_phase13 import (
    ServiceCRUD, ServiceImageCRUD, VehicleCompatibilityCRUD,
    EngineerSpecializationCRUD, ServicePricingTierCRUD, DiscountCodeCRUD,
    ServiceChangeLogCRUD, ServiceNotificationCRUD
)
from service_schemas_phase13 import (
    ServiceCategoryCreate, ServiceCategoryResponse, ServiceCategoryUpdate,
    ServiceCreate, ServiceUpdate, ServiceResponse, ServiceDetailedResponse,
    ServiceImageCreate, ServiceImageResponse,
    ServiceVehicleCompatibilityCreate, ServiceVehicleCompatibilityResponse,
    EngineerSpecializationCreate, EngineerSpecializationResponse,
    ServicePricingTierCreate, ServicePricingTierResponse,
    DiscountCodeCreate, DiscountCodeResponse, DiscountCodeValidationResponse,
    ServiceChangeLogResponse, ServiceNotificationResponse,
    ServiceFilterParams, ServiceListResponse, ServicePricingRequest,
    ServicePricingResponse, BulkServiceUpdate, BulkServiceResponse,
    VehicleTypeCreate, VehicleTypeResponse, ServiceAnalytics
)

# Import RBAC dependencies (assuming these exist in your project)
from core.security import get_current_user, verify_permission
from core.database import get_db

router = APIRouter(prefix="/api/v1/services", tags=["Services Management"])


# ============================================================================
# SERVICE CATEGORIES ENDPOINTS
# ============================================================================

@router.get("/categories", response_model=List[ServiceCategoryResponse])
async def list_categories(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=500),
    is_active: Optional[bool] = None,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """List all service categories"""
    query = db.query(ServiceCategory)
    
    if is_active is not None:
        query = query.filter(ServiceCategory.is_active == is_active)
    
    categories = query.offset(skip).limit(limit).all()
    return categories


@router.post(
    "/categories",
    response_model=ServiceCategoryResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(verify_permission('service_create'))]
)
async def create_category(
    category: ServiceCategoryCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Create a new service category"""
    try:
        new_category = ServiceCategory(
            **category.dict(),
            created_by=current_user.id
        )
        db.add(new_category)
        db.commit()
        db.refresh(new_category)
        return new_category
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Failed to create category: {str(e)}"
        )


@router.get("/categories/{category_id}", response_model=ServiceCategoryResponse)
async def get_category(
    category_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get a specific service category"""
    category = db.query(ServiceCategory).filter(
        ServiceCategory.id == category_id
    ).first()
    
    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Category not found"
        )
    
    return category


@router.put(
    "/categories/{category_id}",
    response_model=ServiceCategoryResponse,
    dependencies=[Depends(verify_permission('service_update'))]
)
async def update_category(
    category_id: UUID,
    category_update: ServiceCategoryUpdate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Update a service category"""
    category = db.query(ServiceCategory).filter(
        ServiceCategory.id == category_id
    ).first()
    
    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Category not found"
        )
    
    try:
        update_data = category_update.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(category, field, value)
        
        db.commit()
        db.refresh(category)
        return category
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Failed to update category: {str(e)}"
        )


# ============================================================================
# SERVICES ENDPOINTS
# ============================================================================

@router.get("/", response_model=ServiceListResponse)
async def list_services(
    params: ServiceFilterParams = Depends(),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """List all services with filtering and pagination"""
    if params.search_query:
        services, total = ServiceCRUD.search_services(
            db,
            params.search_query,
            category_id=params.category_id,
            is_active=params.is_active or True,
            skip=params.skip,
            limit=params.limit
        )
    else:
        services, total = ServiceCRUD.get_all_services(
            db,
            category_id=params.category_id,
            is_active=params.is_active,
            is_featured=params.is_featured,
            skip=params.skip,
            limit=params.limit
        )
    
    return ServiceListResponse(
        total=total,
        services=[ServiceResponse.from_orm(s) for s in services],
        page=params.skip // params.limit + 1,
        page_size=params.limit
    )


@router.post(
    "/",
    response_model=ServiceDetailedResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(verify_permission('service_create'))]
)
async def create_service(
    service: ServiceCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Create a new service"""
    try:
        new_service = ServiceCRUD.create_service(
            db,
            category_id=service.category_id,
            name_ar=service.name_ar,
            name_en=service.name_en,
            description_ar=service.description_ar,
            description_en=service.description_en,
            base_price=service.base_price,
            estimated_minutes=service.estimated_minutes,
            created_by=current_user.id,
            is_time_based=service.is_time_based,
            price_per_minute=service.price_per_minute,
            is_featured=service.is_featured,
            visibility_roles=service.visibility_roles,
            service_metadata=service.service_metadata
        )
        
        # Create notification
        ServiceNotificationCRUD.create_notification(
            db,
            new_service.id,
            'creation',
            'خدمة جديدة تمت إضافتها',
            'New Service Created',
            f'تمت إضافة الخدمة: {new_service.name_ar}',
            f'New service added: {new_service.name_en}'
        )
        
        return ServiceDetailedResponse.from_orm(new_service)
    except Exception as e:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Failed to create service: {str(e)}"
        )


@router.get("/{service_id}", response_model=ServiceDetailedResponse)
async def get_service(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get detailed service information"""
    service = ServiceCRUD.get_service(db, service_id)
    
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    return ServiceDetailedResponse.from_orm(service)


@router.put(
    "/{service_id}",
    response_model=ServiceDetailedResponse,
    dependencies=[Depends(verify_permission('service_update'))]
)
async def update_service(
    service_id: UUID,
    service_update: ServiceUpdate,
    reason: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Update a service"""
    update_data = service_update.dict(exclude_unset=True)
    
    updated_service = ServiceCRUD.update_service(
        db,
        service_id,
        current_user.id,
        **update_data
    )
    
    if not updated_service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    # Create notification for price changes
    if 'base_price' in update_data:
        ServiceNotificationCRUD.create_notification(
            db,
            service_id,
            'price_change',
            'تغيير في سعر الخدمة',
            'Service Price Changed',
            f'تم تغيير سعر الخدمة: {updated_service.name_ar}',
            f'Service price changed: {updated_service.name_en}'
        )
    
    return ServiceDetailedResponse.from_orm(updated_service)


@router.delete(
    "/{service_id}",
    status_code=status.HTTP_204_NO_CONTENT,
    dependencies=[Depends(verify_permission('service_delete'))]
)
async def delete_service(
    service_id: UUID,
    reason: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Delete/deactivate a service"""
    service = ServiceCRUD.soft_delete_service(
        db,
        service_id,
        current_user.id,
        reason or "Deleted by user"
    )
    
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )


@router.post("/{service_id}/toggle-featured", response_model=ServiceResponse)
async def toggle_featured(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Toggle featured status of a service"""
    service = ServiceCRUD.toggle_featured(db, service_id, current_user.id)
    
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    return ServiceResponse.from_orm(service)


# ============================================================================
# SERVICE IMAGES ENDPOINTS
# ============================================================================

@router.post(
    "/{service_id}/images",
    response_model=ServiceImageResponse,
    status_code=status.HTTP_201_CREATED
)
async def add_service_image(
    service_id: UUID,
    image: ServiceImageCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Add image to service"""
    service = ServiceCRUD.get_service(db, service_id)
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    new_image = ServiceImageCRUD.add_image(
        db,
        service_id,
        image.image_url,
        image.image_base64,
        image.alt_text_ar,
        image.alt_text_en,
        image.is_primary,
        image.display_order
    )
    
    return ServiceImageResponse.from_orm(new_image)


@router.get("/{service_id}/images", response_model=List[ServiceImageResponse])
async def get_service_images(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get all images for a service"""
    images = ServiceImageCRUD.get_service_images(db, service_id)
    return [ServiceImageResponse.from_orm(i) for i in images]


@router.delete("/{service_id}/images/{image_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_service_image(
    service_id: UUID,
    image_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Delete a service image"""
    if not ServiceImageCRUD.delete_image(db, image_id):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Image not found"
        )


# ============================================================================
# VEHICLE COMPATIBILITY ENDPOINTS
# ============================================================================

@router.post(
    "/{service_id}/vehicle-compatibility",
    response_model=ServiceVehicleCompatibilityResponse,
    status_code=status.HTTP_201_CREATED
)
async def add_vehicle_compatibility(
    service_id: UUID,
    compatibility: ServiceVehicleCompatibilityCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Add vehicle compatibility to service"""
    service = ServiceCRUD.get_service(db, service_id)
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    new_compatibility = VehicleCompatibilityCRUD.add_compatibility(
        db,
        service_id,
        compatibility.vehicle_type_id,
        compatibility.price_adjustment,
        compatibility.estimated_minutes_adjustment,
        compatibility.notes_ar,
        compatibility.notes_en,
        compatibility.is_available
    )
    
    return ServiceVehicleCompatibilityResponse.from_orm(new_compatibility)


@router.get(
    "/{service_id}/vehicle-compatibility",
    response_model=List[ServiceVehicleCompatibilityResponse]
)
async def get_vehicle_compatibility(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get vehicle compatibility for a service"""
    compatibilities = VehicleCompatibilityCRUD.get_compatible_vehicles(db, service_id)
    return [ServiceVehicleCompatibilityResponse.from_orm(c) for c in compatibilities]


# ============================================================================
# ENGINEER SPECIALIZATION ENDPOINTS
# ============================================================================

@router.post(
    "/engineers/specializations",
    response_model=EngineerSpecializationResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(verify_permission('engineer_assign_specialization'))]
)
async def assign_engineer_specialization(
    specialization: EngineerSpecializationCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Assign a service specialization to an engineer"""
    new_specialization = EngineerSpecializationCRUD.assign_specialization(
        db,
        specialization.engineer_id,
        specialization.service_id,
        specialization.expertise_level,
        specialization.certification_number,
        specialization.certification_expiry,
        specialization.experience_years,
        specialization.is_primary_specialization
    )
    
    return EngineerSpecializationResponse.from_orm(new_specialization)


@router.get(
    "/engineers/{engineer_id}/specializations",
    response_model=List[EngineerSpecializationResponse]
)
async def get_engineer_specializations(
    engineer_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get all specializations for an engineer"""
    specializations = EngineerSpecializationCRUD.get_engineer_specializations(
        db,
        engineer_id
    )
    
    return [EngineerSpecializationResponse.from_orm(s) for s in specializations]


@router.get(
    "/{service_id}/available-engineers",
    response_model=List[EngineerSpecializationResponse]
)
async def get_available_engineers_for_service(
    service_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get all available engineers for a service"""
    engineers = EngineerSpecializationCRUD.get_available_engineers(db, service_id)
    
    return [EngineerSpecializationResponse.from_orm(e) for e in engineers]


# ============================================================================
# PRICING ENDPOINTS
# ============================================================================

@router.post("/calculate-pricing", response_model=ServicePricingResponse)
async def calculate_service_pricing(
    pricing_request: ServicePricingRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Calculate final price for a service with discounts"""
    service = ServiceCRUD.get_service(db, pricing_request.service_id)
    if not service:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service not found"
        )
    
    base_price = Decimal(str(service.base_price))
    vehicle_adjustment = Decimal('0')
    quantity_discount = Decimal('0')
    discount_amount = Decimal('0')
    applied_discount_code = None
    
    # Calculate vehicle adjustment
    if pricing_request.vehicle_type_id:
        compatibility = db.query(ServiceVehicleCompatibility).filter(
            ServiceVehicleCompatibility.service_id == pricing_request.service_id,
            ServiceVehicleCompatibility.vehicle_type_id == pricing_request.vehicle_type_id
        ).first()
        
        if compatibility:
            vehicle_adjustment = Decimal(str(compatibility.price_adjustment))
    
    # Calculate quantity discount from tiers
    pricing_tiers = ServicePricingTierCRUD.get_service_pricing_tiers(
        db,
        pricing_request.service_id
    )
    
    for tier in pricing_tiers:
        if (tier.min_quantity <= pricing_request.quantity and
            (tier.max_quantity is None or pricing_request.quantity <= tier.max_quantity)):
            if tier.custom_price:
                base_price = Decimal(str(tier.custom_price))
            elif tier.discount_percentage:
                quantity_discount = base_price * Decimal(str(tier.discount_percentage)) / Decimal('100')
            elif tier.fixed_discount:
                quantity_discount = Decimal(str(tier.fixed_discount))
            break
    
    # Apply discount code
    if pricing_request.discount_code:
        is_valid, discount, error = DiscountCodeCRUD.validate_discount_code(
            db,
            pricing_request.discount_code,
            pricing_request.user_role,
            pricing_request.service_id,
            base_price + vehicle_adjustment - quantity_discount
        )
        
        if is_valid:
            if discount.discount_type == 'percentage':
                discount_amount = (base_price + vehicle_adjustment - quantity_discount) * Decimal(str(discount.discount_value)) / Decimal('100')
            else:
                discount_amount = Decimal(str(discount.discount_value))
            
            applied_discount_code = discount.code
            DiscountCodeCRUD.increment_usage(db, discount.id)
    
    final_price = base_price + vehicle_adjustment - quantity_discount - discount_amount
    final_price = max(final_price, Decimal('0'))
    
    # Calculate estimated time
    estimated_minutes = service.estimated_minutes
    if pricing_request.vehicle_type_id:
        compatibility = db.query(ServiceVehicleCompatibility).filter(
            ServiceVehicleCompatibility.service_id == pricing_request.service_id,
            ServiceVehicleCompatibility.vehicle_type_id == pricing_request.vehicle_type_id
        ).first()
        
        if compatibility:
            estimated_minutes += compatibility.estimated_minutes_adjustment
    
    return ServicePricingResponse(
        service_id=pricing_request.service_id,
        base_price=base_price,
        vehicle_adjustment=vehicle_adjustment,
        quantity_discount=quantity_discount,
        discount_amount=discount_amount,
        applied_discount_code=applied_discount_code,
        final_price=final_price,
        estimated_minutes=estimated_minutes
    )


# ============================================================================
# DISCOUNT CODE ENDPOINTS
# ============================================================================

@router.post(
    "/discount-codes",
    response_model=DiscountCodeResponse,
    status_code=status.HTTP_201_CREATED,
    dependencies=[Depends(verify_permission('service_manage_discounts'))]
)
async def create_discount_code(
    code: DiscountCodeCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Create a new discount code"""
    new_code = DiscountCodeCRUD.create_code(
        db,
        code.code,
        code.discount_type,
        code.discount_value,
        current_user.id,
        code.description_ar,
        code.description_en,
        code.max_usage,
        code.applicable_services,
        code.applicable_categories,
        code.applicable_roles,
        code.min_order_value,
        code.valid_until
    )
    
    return DiscountCodeResponse.from_orm(new_code)


@router.get("/discount-codes", response_model=List[DiscountCodeResponse])
async def list_discount_codes(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=500),
    is_active: Optional[bool] = None,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """List discount codes"""
    query = db.query(DiscountCode)
    
    if is_active is not None:
        query = query.filter(DiscountCode.is_active == is_active)
    
    codes = query.offset(skip).limit(limit).all()
    return [DiscountCodeResponse.from_orm(c) for c in codes]


@router.post(
    "/discount-codes/{code_id}/validate",
    response_model=DiscountCodeValidationResponse
)
async def validate_discount_code(
    pricing_request: ServicePricingRequest,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Validate a discount code"""
    is_valid, discount, error = DiscountCodeCRUD.validate_discount_code(
        db,
        pricing_request.discount_code or "",
        pricing_request.user_role,
        pricing_request.service_id
    )
    
    if is_valid:
        return DiscountCodeValidationResponse(
            is_valid=True,
            discount_type=discount.discount_type,
            discount_value=discount.discount_value,
            discount_code_id=discount.id
        )
    else:
        return DiscountCodeValidationResponse(
            is_valid=False,
            error_message=error
        )


# ============================================================================
# CHANGE LOGS ENDPOINTS
# ============================================================================

@router.get(
    "/{service_id}/change-logs",
    response_model=List[ServiceChangeLogResponse],
    dependencies=[Depends(verify_permission('service_view_logs'))]
)
async def get_service_change_logs(
    service_id: UUID,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=500),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get change logs for a service"""
    logs = ServiceChangeLogCRUD.get_service_logs(db, service_id, skip, limit)
    return [ServiceChangeLogResponse.from_orm(l) for l in logs]


# ============================================================================
# NOTIFICATIONS ENDPOINTS
# ============================================================================

@router.get(
    "/notifications",
    response_model=List[ServiceNotificationResponse]
)
async def get_notifications(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=500),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get notifications for current user's role"""
    # Assuming user has a role attribute
    notifications = ServiceNotificationCRUD.get_unread_notifications(
        db,
        current_user.role,
        skip,
        limit
    )
    
    return [ServiceNotificationResponse.from_orm(n) for n in notifications]


@router.post("/notifications/{notification_id}/mark-read")
async def mark_notification_as_read(
    notification_id: UUID,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Mark notification as read"""
    notification = ServiceNotificationCRUD.mark_as_read(
        db,
        notification_id,
        current_user.role
    )
    
    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )
    
    return {"message": "Notification marked as read"}


# ============================================================================
# ANALYTICS ENDPOINTS
# ============================================================================

@router.get("/analytics/summary", response_model=ServiceAnalytics)
async def get_analytics_summary(
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """Get analytics summary for all services"""
    total_services = db.query(Service).count()
    active_services = db.query(Service).filter(Service.is_active == True).count()
    featured_services = db.query(Service).filter(Service.is_featured == True).count()
    total_categories = db.query(ServiceCategory).count()
    
    services = db.query(Service).all()
    avg_price = Decimal('0')
    avg_estimated_minutes = 0
    
    if services:
        total_price = sum(s.base_price for s in services)
        avg_price = total_price / len(services)
        total_minutes = sum(s.estimated_minutes for s in services)
        avg_estimated_minutes = total_minutes // len(services)
    
    most_popular = db.query(Service).filter(
        Service.is_active == True
    ).order_by(Service.updated_at.desc()).first()
    
    total_engineers = db.query(EngineerSpecialization).count()
    total_discounts = db.query(DiscountCode).filter(DiscountCode.is_active == True).count()
    
    return ServiceAnalytics(
        total_services=total_services,
        active_services=active_services,
        featured_services=featured_services,
        total_categories=total_categories,
        avg_price=avg_price,
        avg_estimated_minutes=avg_estimated_minutes,
        most_popular_service=most_popular.name_en if most_popular else None,
        total_engineers=total_engineers,
        total_active_discounts=total_discounts
    )