# ============================================================================
# PHASE 14: Engineer Management API Endpoints
# RESTful API for Engineer Profiles and Management
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime, time
from engineer_models_phase14 import (
    EngineerProfile, EngineerService, EngineerRating, EngineerPerformance,
    EngineerAvailability, EngineerTaskAssignment, EngineerNotification,
    EngineerCertificate
)
from engineer_schemas_phase14 import (
    EngineerProfileCreate, EngineerProfileUpdate, EngineerProfileResponse,
    EngineerServiceAssign, EngineerServiceResponse,
    EngineerRatingCreate, EngineerRatingResponse,
    EngineerPerformanceResponse,
    AvailabilitySchedule, EngineerAvailabilityResponse,
    EngineerTaskAssignmentCreate, TaskStatusUpdate, EngineerTaskAssignmentResponse,
    EngineerNotificationCreate, EngineerNotificationResponse,
    EngineerCertificateCreate, EngineerCertificateResponse,
    EngineerFilterParams, TaskFilterParams,
    EngineerStatistics, SpecializationStats,
    BulkAssignServices, BulkStatusUpdate,
    EngineerListResponse, NotificationListResponse,
    ErrorResponse
)
from engineer_crud_phase14 import (
    EngineerProfileCRUD, EngineerServiceCRUD, EngineerRatingCRUD,
    EngineerPerformanceCRUD, EngineerAvailabilityCRUD,
    EngineerTaskAssignmentCRUD, EngineerChangeLogCRUD,
    EngineerNotificationCRUD, EngineerCertificateCRUD
)


# ============================================================================
# ROUTER SETUP
# ============================================================================

router = APIRouter(
    prefix="/api/v1/engineers",
    tags=["Engineers"],
    responses={
        401: {"description": "Unauthorized - Authentication required"},
        403: {"description": "Forbidden - Insufficient permissions"},
        404: {"description": "Not Found"},
        500: {"description": "Internal Server Error"}
    }
)


# ============================================================================
# DEPENDENCIES
# ============================================================================

def get_current_user_from_token(token: str = Query(...)):
    """Get current user from token - implement with your auth system"""
    # This is a placeholder - implement with your actual auth
    return 1


def check_permission(permission: str):
    """Check if user has required permission"""
    async def permission_checker(current_user = Depends(get_current_user_from_token)):
        # This is a placeholder - implement with your RBAC system
        return current_user
    return permission_checker


# ============================================================================
# 1. ENGINEER PROFILE ENDPOINTS
# ============================================================================

@router.get("", response_model=EngineerListResponse)
async def list_engineers(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=500),
    db: Session = Depends(get_db)
):
    """
    Get all engineers with pagination.
    
    **Required Permission**: engineer_view
    """
    engineers = EngineerProfileCRUD.get_all(db, skip=skip, limit=limit)
    total = db.query(EngineerProfile).filter(EngineerProfile.is_active == True).count()
    
    return EngineerListResponse(
        total=total,
        skip=skip,
        limit=limit,
        data=[EngineerProfileResponse.from_orm(e) for e in engineers]
    )


@router.get("/search", response_model=EngineerListResponse)
async def search_engineers(
    filters: EngineerFilterParams = Depends(),
    db: Session = Depends(get_db)
):
    """
    Search engineers with advanced filters.
    
    **Filters**:
    - specialization: Search by specialization
    - expertise_level: Filter by expertise level
    - is_available: Filter by availability status
    - min_rating: Filter by minimum rating
    
    **Required Permission**: engineer_view
    """
    engineers = EngineerProfileCRUD.search(
        db,
        specialization=filters.specialization,
        expertise_level=filters.expertise_level,
        is_available=filters.is_available,
        min_rating=filters.min_rating,
        skip=filters.skip,
        limit=filters.limit
    )
    
    total = db.query(EngineerProfile).filter(
        EngineerProfile.is_active == True
    ).count()
    
    return EngineerListResponse(
        total=total,
        skip=filters.skip,
        limit=filters.limit,
        data=[EngineerProfileResponse.from_orm(e) for e in engineers]
    )


@router.get("/top-performers", response_model=List[EngineerProfileResponse])
async def get_top_engineers(
    limit: int = Query(10, ge=1, le=50),
    db: Session = Depends(get_db)
):
    """
    Get top performing engineers.
    
    **Sorting**: By performance score (descending)
    **Required Permission**: engineer_view
    """
    engineers = EngineerProfileCRUD.get_top_engineers(db, limit=limit)
    return [EngineerProfileResponse.from_orm(e) for e in engineers]


@router.get("/available", response_model=EngineerListResponse)
async def get_available_engineers(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=500),
    db: Session = Depends(get_db)
):
    """
    Get available engineers for assignment.
    
    **Filters**: Only active and available engineers
    **Sorting**: By performance score (descending)
    **Required Permission**: engineer_view
    """
    engineers = EngineerProfileCRUD.get_available_engineers(db, skip=skip, limit=limit)
    total = db.query(EngineerProfile).filter(
        and_(
            EngineerProfile.is_active == True,
            EngineerProfile.is_available == True
        )
    ).count()
    
    return EngineerListResponse(
        total=total,
        skip=skip,
        limit=limit,
        data=[EngineerProfileResponse.from_orm(e) for e in engineers]
    )


@router.get("/{engineer_id}", response_model=EngineerProfileResponse)
async def get_engineer(
    engineer_id: int = Query(..., gt=0),
    db: Session = Depends(get_db)
):
    """
    Get engineer profile by ID.
    
    **Required Permission**: engineer_view
    """
    engineer = EngineerProfileCRUD.get_by_id(db, engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    return EngineerProfileResponse.from_orm(engineer)


@router.post("", response_model=EngineerProfileResponse, status_code=status.HTTP_201_CREATED)
async def create_engineer(
    profile_data: EngineerProfileCreate,
    current_user = Depends(check_permission("engineer_create")),
    db: Session = Depends(get_db)
):
    """
    Create new engineer profile.
    
    **Required Permission**: engineer_create
    **Required Role**: Admin
    """
    existing = EngineerProfileCRUD.get_by_user_id(db, profile_data.user_id)
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Engineer profile already exists for this user"
        )
    
    engineer = EngineerProfileCRUD.create(db, **profile_data.dict())
    return EngineerProfileResponse.from_orm(engineer)


@router.put("/{engineer_id}", response_model=EngineerProfileResponse)
async def update_engineer(
    engineer_id: int,
    update_data: EngineerProfileUpdate,
    current_user = Depends(check_permission("engineer_update")),
    db: Session = Depends(get_db)
):
    """
    Update engineer profile.
    
    **Required Permission**: engineer_update
    **Required Role**: Admin, Supervisor
    """
    engineer = EngineerProfileCRUD.update(db, engineer_id, update_data.dict(exclude_unset=True))
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    # Log the change
    EngineerChangeLogCRUD.log_change(
        db, engineer_id, current_user,
        change_type="update",
        field_name="profile_update"
    )
    
    return EngineerProfileResponse.from_orm(engineer)


@router.delete("/{engineer_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_engineer(
    engineer_id: int,
    current_user = Depends(check_permission("engineer_delete")),
    db: Session = Depends(get_db)
):
    """
    Soft delete engineer profile.
    
    **Required Permission**: engineer_delete
    **Required Role**: Admin
    """
    if not EngineerProfileCRUD.delete(db, engineer_id):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    # Log the change
    EngineerChangeLogCRUD.log_change(
        db, engineer_id, current_user,
        change_type="delete",
        change_reason="Soft delete"
    )


# ============================================================================
# 2. ENGINEER SERVICES ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/services", response_model=List[EngineerServiceResponse])
async def get_engineer_services(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get all services assigned to engineer.
    
    **Required Permission**: engineer_view
    """
    services = EngineerServiceCRUD.get_engineer_services(db, engineer_id)
    return [EngineerServiceResponse.from_orm(s) for s in services]


@router.post("/services/assign", response_model=EngineerServiceResponse, status_code=status.HTTP_201_CREATED)
async def assign_service_to_engineer(
    assignment: EngineerServiceAssign,
    current_user = Depends(check_permission("engineer_manage_services")),
    db: Session = Depends(get_db)
):
    """
    Assign service to engineer.
    
    **Required Permission**: engineer_manage_services
    **Required Role**: Admin, Supervisor
    """
    engineer = EngineerProfileCRUD.get_by_id(db, assignment.engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    service_assignment = EngineerServiceCRUD.assign_service(
        db,
        assignment.engineer_id,
        assignment.service_id,
        proficiency_level=assignment.proficiency_level,
        years_of_experience=assignment.years_of_experience
    )
    
    return EngineerServiceResponse.from_orm(service_assignment)


@router.post("/services/bulk-assign", status_code=status.HTTP_201_CREATED)
async def bulk_assign_services(
    bulk_data: BulkAssignServices,
    current_user = Depends(check_permission("engineer_manage_services")),
    db: Session = Depends(get_db)
):
    """
    Bulk assign multiple services to engineer.
    
    **Required Permission**: engineer_manage_services
    """
    engineer = EngineerProfileCRUD.get_by_id(db, bulk_data.engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    assigned_count = 0
    for service_id in bulk_data.service_ids:
        EngineerServiceCRUD.assign_service(
            db,
            bulk_data.engineer_id,
            service_id,
            proficiency_level=bulk_data.proficiency_level
        )
        assigned_count += 1
    
    return {"message": f"Successfully assigned {assigned_count} services", "count": assigned_count}


@router.delete("/{engineer_id}/services/{service_id}", status_code=status.HTTP_204_NO_CONTENT)
async def remove_service_from_engineer(
    engineer_id: int,
    service_id: int,
    current_user = Depends(check_permission("engineer_manage_services")),
    db: Session = Depends(get_db)
):
    """
    Remove service assignment from engineer.
    
    **Required Permission**: engineer_manage_services
    """
    if not EngineerServiceCRUD.remove_service(db, engineer_id, service_id):
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Service assignment not found"
        )


# ============================================================================
# 3. ENGINEER RATINGS ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/ratings", response_model=List[EngineerRatingResponse])
async def get_engineer_ratings(
    engineer_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db)
):
    """
    Get all ratings for engineer.
    
    **Required Permission**: engineer_view
    """
    ratings = EngineerRatingCRUD.get_engineer_ratings(db, engineer_id, skip=skip, limit=limit)
    return [EngineerRatingResponse.from_orm(r) for r in ratings]


@router.post("/{engineer_id}/ratings", response_model=EngineerRatingResponse, status_code=status.HTTP_201_CREATED)
async def add_rating(
    engineer_id: int,
    rating_data: EngineerRatingCreate,
    db: Session = Depends(get_db)
):
    """
    Add rating for engineer (from customer).
    
    **Permissions**: Any authenticated user can rate an engineer
    """
    engineer = EngineerProfileCRUD.get_by_id(db, engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    rating = EngineerRatingCRUD.add_rating(
        db,
        engineer_id,
        rating_data.customer_id,
        rating_data.rating,
        **rating_data.dict(exclude={'engineer_id', 'customer_id', 'rating'})
    )
    
    return EngineerRatingResponse.from_orm(rating)


@router.get("/{engineer_id}/rating/average", response_model=Dict[str, float])
async def get_average_rating(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get average rating for engineer.
    
    **Required Permission**: engineer_view
    """
    avg_rating = EngineerRatingCRUD.get_average_rating(db, engineer_id)
    return {"average_rating": avg_rating}


# ============================================================================
# 4. ENGINEER PERFORMANCE ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/performance", response_model=EngineerPerformanceResponse)
async def get_performance(
    engineer_id: int,
    current_user = Depends(check_permission("engineer_view_performance")),
    db: Session = Depends(get_db)
):
    """
    Get engineer performance metrics.
    
    **Required Permission**: engineer_view_performance
    """
    performance = EngineerPerformanceCRUD.get_performance(db, engineer_id)
    if not performance:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Performance record not found"
        )
    
    return EngineerPerformanceResponse.from_orm(performance)


@router.put("/{engineer_id}/performance", response_model=EngineerPerformanceResponse)
async def update_performance(
    engineer_id: int,
    metrics: Dict[str, float],
    current_user = Depends(check_permission("engineer_view_performance")),
    db: Session = Depends(get_db)
):
    """
    Update engineer performance metrics.
    
    **Required Permission**: engineer_view_performance
    **Required Role**: Admin, Supervisor
    """
    performance = EngineerPerformanceCRUD.update_performance(db, engineer_id, metrics)
    if not performance:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Performance record not found"
        )
    
    return EngineerPerformanceResponse.from_orm(performance)


@router.get("/{engineer_id}/performance/score", response_model=Dict[str, float])
async def calculate_performance_score(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Calculate engineer performance score.
    
    **Score Calculation**: 40% completion + 30% rating + 20% on-time + 10% quality
    """
    score = EngineerPerformanceCRUD.calculate_performance_score(db, engineer_id)
    return {
        "engineer_id": engineer_id,
        "performance_score": round(score, 2),
        "grade": "A" if score >= 80 else "B" if score >= 60 else "C" if score >= 40 else "D"
    }


# ============================================================================
# 5. ENGINEER AVAILABILITY ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/availability", response_model=List[EngineerAvailabilityResponse])
async def get_availability_schedule(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get engineer availability schedule for the week.
    
    **Required Permission**: engineer_view
    """
    schedule = EngineerAvailabilityCRUD.get_availability_schedule(db, engineer_id)
    return [EngineerAvailabilityResponse.from_orm(s) for s in schedule]


@router.post("/{engineer_id}/availability", response_model=EngineerAvailabilityResponse, status_code=status.HTTP_201_CREATED)
async def set_availability(
    engineer_id: int,
    availability: AvailabilitySchedule,
    current_user = Depends(check_permission("engineer_manage_availability")),
    db: Session = Depends(get_db)
):
    """
    Set availability for specific day.
    
    **Required Permission**: engineer_manage_availability
    """
    engineer = EngineerProfileCRUD.get_by_id(db, engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    schedule = EngineerAvailabilityCRUD.set_availability(
        db,
        engineer_id,
        availability.day_of_week,
        availability.start_time,
        availability.end_time,
        availability.is_available
    )
    
    return EngineerAvailabilityResponse.from_orm(schedule)


@router.get("/{engineer_id}/availability/day/{day_of_week}", response_model=Dict[str, bool])
async def check_availability_on_day(
    engineer_id: int,
    day_of_week: str,
    db: Session = Depends(get_db)
):
    """
    Check if engineer is available on specific day.
    
    **Day Format**: SAT, SUN, MON, TUE, WED, THU, FRI
    """
    is_available = EngineerAvailabilityCRUD.is_available_on_day(db, engineer_id, day_of_week)
    return {"day": day_of_week, "is_available": is_available}


# ============================================================================
# 6. ENGINEER TASK ASSIGNMENT ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/tasks", response_model=List[EngineerTaskAssignmentResponse])
async def get_engineer_tasks(
    engineer_id: int,
    status: Optional[str] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=500),
    db: Session = Depends(get_db)
):
    """
    Get tasks assigned to engineer.
    
    **Filters**: Optional status filter (pending, in_progress, completed, cancelled)
    **Required Permission**: engineer_view
    """
    tasks = EngineerTaskAssignmentCRUD.get_engineer_tasks(
        db, engineer_id, status=status, skip=skip, limit=limit
    )
    return [EngineerTaskAssignmentResponse.from_orm(t) for t in tasks]


@router.post("/{engineer_id}/tasks", response_model=EngineerTaskAssignmentResponse, status_code=status.HTTP_201_CREATED)
async def assign_task_to_engineer(
    engineer_id: int,
    assignment: EngineerTaskAssignmentCreate,
    current_user = Depends(check_permission("engineer_manage_services")),
    db: Session = Depends(get_db)
):
    """
    Assign work order task to engineer.
    
    **Required Permission**: engineer_manage_services
    """
    engineer = EngineerProfileCRUD.get_by_id(db, engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    task = EngineerTaskAssignmentCRUD.assign_task(db, engineer_id, assignment.work_order_id)
    
    # Create notification
    EngineerNotificationCRUD.create_notification(
        db,
        engineer_id,
        "new_assignment",
        "مهمة جديدة",
        "New Task Assignment",
        f"تم تكليفك بمهمة جديدة رقم {assignment.work_order_id}",
        f"You have been assigned to task {assignment.work_order_id}",
        severity="info"
    )
    
    return EngineerTaskAssignmentResponse.from_orm(task)


@router.get("/{engineer_id}/tasks/pending", response_model=List[EngineerTaskAssignmentResponse])
async def get_pending_tasks(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get pending tasks for engineer.
    
    **Required Permission**: engineer_view
    """
    tasks = EngineerTaskAssignmentCRUD.get_pending_tasks(db, engineer_id)
    return [EngineerTaskAssignmentResponse.from_orm(t) for t in tasks]


@router.put("/{engineer_id}/tasks/{task_id}", response_model=EngineerTaskAssignmentResponse)
async def update_task_status(
    engineer_id: int,
    task_id: int,
    status_update: TaskStatusUpdate,
    current_user = Depends(check_permission("engineer_manage_services")),
    db: Session = Depends(get_db)
):
    """
    Update task assignment status.
    
    **Status Values**: pending, in_progress, completed, cancelled
    **Required Permission**: engineer_manage_services
    """
    task = EngineerTaskAssignmentCRUD.update_task_status(
        db,
        task_id,
        status_update.status,
        **status_update.dict(exclude={'status'}, exclude_unset=True)
    )
    
    if not task:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Task not found"
        )
    
    return EngineerTaskAssignmentResponse.from_orm(task)


# ============================================================================
# 7. ENGINEER NOTIFICATIONS ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/notifications", response_model=NotificationListResponse)
async def get_notifications(
    engineer_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db)
):
    """
    Get notifications for engineer.
    
    **Required Permission**: engineer_view
    """
    unread = db.query(EngineerNotification).filter(
        and_(
            EngineerNotification.engineer_id == engineer_id,
            EngineerNotification.is_read == False
        )
    ).count()
    
    notifications = db.query(EngineerNotification)\
        .filter(EngineerNotification.engineer_id == engineer_id)\
        .order_by(desc(EngineerNotification.created_at))\
        .offset(skip)\
        .limit(limit)\
        .all()
    
    total = db.query(EngineerNotification)\
        .filter(EngineerNotification.engineer_id == engineer_id)\
        .count()
    
    return NotificationListResponse(
        total=total,
        unread=unread,
        data=[EngineerNotificationResponse.from_orm(n) for n in notifications]
    )


@router.get("/{engineer_id}/notifications/unread", response_model=List[EngineerNotificationResponse])
async def get_unread_notifications(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get unread notifications for engineer.
    
    **Required Permission**: engineer_view
    """
    notifications = EngineerNotificationCRUD.get_unread_notifications(db, engineer_id)
    return [EngineerNotificationResponse.from_orm(n) for n in notifications]


@router.post("/{engineer_id}/notifications/{notification_id}/read", status_code=status.HTTP_204_NO_CONTENT)
async def mark_notification_as_read(
    engineer_id: int,
    notification_id: int,
    db: Session = Depends(get_db)
):
    """
    Mark notification as read.
    """
    notification = EngineerNotificationCRUD.mark_as_read(db, notification_id)
    if not notification:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Notification not found"
        )


# ============================================================================
# 8. ENGINEER CERTIFICATES ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/certificates", response_model=List[EngineerCertificateResponse])
async def get_certificates(
    engineer_id: int,
    db: Session = Depends(get_db)
):
    """
    Get all certificates for engineer.
    
    **Required Permission**: engineer_view
    """
    certificates = EngineerCertificateCRUD.get_engineer_certificates(db, engineer_id)
    return [EngineerCertificateResponse.from_orm(c) for c in certificates]


@router.post("/{engineer_id}/certificates", response_model=EngineerCertificateResponse, status_code=status.HTTP_201_CREATED)
async def add_certificate(
    engineer_id: int,
    certificate_data: EngineerCertificateCreate,
    current_user = Depends(check_permission("engineer_update")),
    db: Session = Depends(get_db)
):
    """
    Add certificate to engineer.
    
    **Required Permission**: engineer_update
    """
    engineer = EngineerProfileCRUD.get_by_id(db, engineer_id)
    if not engineer:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Engineer not found"
        )
    
    certificate = EngineerCertificateCRUD.add_certificate(
        db,
        engineer_id,
        **certificate_data.dict(exclude={'engineer_id'})
    )
    
    return EngineerCertificateResponse.from_orm(certificate)


@router.put("/{engineer_id}/certificates/{certificate_id}/verify", response_model=EngineerCertificateResponse)
async def verify_certificate(
    engineer_id: int,
    certificate_id: int,
    current_user = Depends(check_permission("engineer_update")),
    db: Session = Depends(get_db)
):
    """
    Verify engineer certificate.
    
    **Required Permission**: engineer_update
    **Required Role**: Admin
    """
    certificate = EngineerCertificateCRUD.verify_certificate(db, certificate_id, current_user)
    if not certificate:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Certificate not found"
        )
    
    return EngineerCertificateResponse.from_orm(certificate)


# ============================================================================
# 9. ANALYTICS & STATISTICS ENDPOINTS
# ============================================================================

@router.get("/analytics/statistics", response_model=EngineerStatistics)
async def get_engineer_statistics(
    current_user = Depends(check_permission("engineer_view")),
    db: Session = Depends(get_db)
):
    """
    Get overall engineer statistics.
    
    **Required Permission**: engineer_view
    """
    total = db.query(EngineerProfile).count()
    active = db.query(EngineerProfile).filter(EngineerProfile.is_active == True).count()
    available = db.query(EngineerProfile).filter(
        and_(
            EngineerProfile.is_active == True,
            EngineerProfile.is_available == True
        )
    ).count()
    
    avg_rating = db.query(func.avg(EngineerProfile.rating)).scalar() or 0.0
    
    total_services = db.query(func.count(EngineerService.id)).scalar() or 0
    total_completed = db.query(func.sum(EngineerProfile.total_tasks_completed)).scalar() or 0
    
    avg_performance = db.query(func.avg(EngineerPerformance.total_performance_score)).scalar() or 0.0
    
    return EngineerStatistics(
        total_engineers=total,
        active_engineers=active,
        available_engineers=available,
        average_rating=float(avg_rating),
        total_services_assigned=total_services,
        total_tasks_completed=total_completed,
        average_performance_score=float(avg_performance)
    )


@router.get("/analytics/by-specialization", response_model=List[SpecializationStats])
async def get_specialization_statistics(
    current_user = Depends(check_permission("engineer_view")),
    db: Session = Depends(get_db)
):
    """
    Get statistics grouped by specialization.
    
    **Required Permission**: engineer_view
    """
    specs = db.query(
        EngineerProfile.specialization,
        func.count(EngineerProfile.id).label('count'),
        func.avg(EngineerProfile.rating).label('avg_rating'),
        func.sum(EngineerProfile.total_tasks_completed).label('total_tasks')
    ).group_by(EngineerProfile.specialization).all()
    
    result = []
    for spec, count, avg_rating, total_tasks in specs:
        avg_performance = db.query(func.avg(EngineerPerformance.total_performance_score))\
            .join(EngineerProfile).filter(EngineerProfile.specialization == spec).scalar() or 0.0
        
        result.append(SpecializationStats(
            specialization=spec,
            engineer_count=count,
            average_rating=float(avg_rating or 0.0),
            total_tasks_completed=total_tasks or 0,
            average_performance_score=float(avg_performance)
        ))
    
    return result


# ============================================================================
# 10. CHANGE LOG ENDPOINTS
# ============================================================================

@router.get("/{engineer_id}/change-logs", response_model=List[EngineerChangeLogResponse])
async def get_change_history(
    engineer_id: int,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
    current_user = Depends(check_permission("engineer_view_logs")),
    db: Session = Depends(get_db)
):
    """
    Get change history for engineer (audit log).
    
    **Required Permission**: engineer_view_logs
    """
    logs = EngineerChangeLogCRUD.get_change_history(db, engineer_id, skip=skip, limit=limit)
    return [EngineerChangeLogResponse.from_orm(l) for l in logs]


# ============================================================================
# End of Phase 14: Engineer Management Endpoints
# ============================================================================