# API routes for Notifications Service
import asyncio
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from typing import List, Optional
import logging

from config import settings
from models import Notification, NotificationStatus
from schemas import (
    SendNotificationRequest, SendNotificationResponse, 
    NotificationSummary, NotificationListResponse,
    NotificationRecipientResponse, DeliveryStats, ChannelEnum,
    ErrorResponse
)
from crud import NotificationCRUD
from notification_service import notification_service
from database import get_db

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api/v1/notifications", tags=["notifications"])

# ============================================================================
# SEND NOTIFICATION ENDPOINT
# ============================================================================

@router.post(
    "/send",
    response_model=SendNotificationResponse,
    status_code=status.HTTP_201_CREATED,
    responses={
        400: {"model": ErrorResponse, "description": "Invalid request"},
        401: {"model": ErrorResponse, "description": "Unauthorized"},
        403: {"model": ErrorResponse, "description": "Forbidden - Admin only"},
        500: {"model": ErrorResponse, "description": "Internal server error"}
    }
)
async def send_notification(
    request: SendNotificationRequest,
    current_user = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """
    Send a notification through specified channels
    
    - **title**: Notification title (for email subject)
    - **content**: Message content
    - **channels**: List of channels (Email, WhatsApp, SMS)
    - **audience_type**: all, role_based, or specific_users
    - **audience_ids**: User IDs for specific_users audience
    - **target_roles**: Roles for role_based audience
    
    Returns statistics of sent notifications
    """
    try:
        # Validate channels
        if not request.channels:
            raise HTTPException(
                status_code=400,
                detail="يجب اختيار قناة واحدة على الأقل (At least one channel must be selected)"
            )
        
        # Validate content
        if not request.content or not request.content.strip():
            raise HTTPException(
                status_code=400,
                detail="المحتوى لا يمكن أن يكون فارغاً (Content cannot be empty)"
            )
        
        # Get recipients based on audience type
        recipients = await _get_recipients(db, request)
        
        if not recipients:
            raise HTTPException(
                status_code=400,
                detail="لا توجد مستقبلين متطابقين (No recipients found)"
            )
        
        # Create notification record
        channels_str = ",".join([ch.value for ch in request.channels])
        notification = NotificationCRUD.create_notification(
            db=db,
            title=request.title,
            content=request.content,
            channels=channels_str,
            audience_type=request.audience_type.value,
            audience_description=_build_audience_description(request),
            sent_by=current_user.id,
            email_channel=ChannelEnum.EMAIL in request.channels,
            whatsapp_channel=ChannelEnum.WHATSAPP in request.channels,
            sms_channel=ChannelEnum.SMS in request.channels
        )
        
        # Update status to in_progress
        NotificationCRUD.update_notification_status(
            db, notification.id, NotificationStatus.IN_PROGRESS
        )
        
        # Create recipient records and send notifications
        stats = await _send_to_all_recipients(
            db, notification, recipients, request
        )
        
        # Update notification stats
        NotificationCRUD.update_notification_stats(db, notification.id)
        notification = NotificationCRUD.get_notification(db, notification.id)
        
        # Mark as completed
        NotificationCRUD.update_notification_status(
            db, notification.id, NotificationStatus.COMPLETED
        )
        
        return SendNotificationResponse(
            id=notification.id,
            message="تم إرسال الإشعار بنجاح (Notification sent successfully)",
            total_recipients=len(recipients),
            statistics=stats,
            status=notification.status,
            sent_at=notification.sent_at
        )
    
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error sending notification: {str(e)}")
        # Mark notification as failed
        if 'notification' in locals():
            NotificationCRUD.update_notification_status(
                db, notification.id, NotificationStatus.FAILED,
                error_message=str(e)
            )
        raise HTTPException(
            status_code=500,
            detail=f"خطأ في إرسال الإشعار: {str(e)}"
        )

# ============================================================================
# LIST NOTIFICATIONS ENDPOINT
# ============================================================================

@router.get(
    "",
    response_model=NotificationListResponse,
    status_code=status.HTTP_200_OK,
    responses={
        401: {"model": ErrorResponse, "description": "Unauthorized"},
        403: {"model": ErrorResponse, "description": "Forbidden - Admin only"}
    }
)
async def list_notifications(
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    current_user = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """
    Get list of sent notifications with pagination
    
    - **page**: Page number (1-indexed)
    - **page_size**: Number of items per page (1-100)
    """
    try:
        skip = (page - 1) * page_size
        notifications, total = NotificationCRUD.get_notifications(
            db, skip=skip, limit=page_size
        )
        
        items = []
        for notif in notifications:
            # Get sender info
            # sender = db.query(User).filter(User.id == notif.sent_by).first()
            item = NotificationSummary(
                id=notif.id,
                title=notif.title,
                content=notif.content,
                channels=notif.channels,
                audience_type=notif.audience_type,
                total_recipients=notif.total_recipients,
                email_sent=notif.email_sent,
                email_failed=notif.email_failed,
                whatsapp_sent=notif.whatsapp_sent,
                whatsapp_failed=notif.whatsapp_failed,
                sms_sent=notif.sms_sent,
                sms_failed=notif.sms_failed,
                status=notif.status,
                sent_at=notif.sent_at,
                sent_by_id=notif.sent_by,
                sent_by_name=None,  # TODO: Get from User service
                sent_by_email=None
            )
            items.append(item)
        
        return NotificationListResponse(
            total=total,
            page=page,
            page_size=page_size,
            items=items
        )
    
    except Exception as e:
        logger.error(f"Error listing notifications: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail=f"خطأ في جلب الإشعارات: {str(e)}"
        )

# ============================================================================
# GET NOTIFICATION DETAILS
# ============================================================================

@router.get(
    "/{notification_id}",
    response_model=NotificationSummary,
    status_code=status.HTTP_200_OK
)
async def get_notification_detail(
    notification_id: int,
    current_user = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """Get notification details"""
    try:
        notification = NotificationCRUD.get_notification(db, notification_id)
        
        if not notification:
            raise HTTPException(
                status_code=404,
                detail="الإشعار غير موجود (Notification not found)"
            )
        
        return NotificationSummary.from_orm(notification)
    
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting notification: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# GET NOTIFICATION RECIPIENTS
# ============================================================================

@router.get(
    "/{notification_id}/recipients",
    response_model=List[NotificationRecipientResponse],
    status_code=status.HTTP_200_OK
)
async def get_notification_recipients(
    notification_id: int,
    page: int = Query(1, ge=1),
    page_size: int = Query(50, ge=1, le=500),
    current_user = Depends(get_current_admin),
    db: Session = Depends(get_db)
):
    """Get recipient delivery status for a notification"""
    try:
        # Verify notification exists
        notification = NotificationCRUD.get_notification(db, notification_id)
        if not notification:
            raise HTTPException(
                status_code=404,
                detail="الإشعار غير موجود (Notification not found)"
            )
        
        skip = (page - 1) * page_size
        recipients, total = NotificationCRUD.get_recipient_by_notification(
            db, notification_id, skip=skip, limit=page_size
        )
        
        return [NotificationRecipientResponse.from_orm(r) for r in recipients]
    
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting recipients: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

async def _get_recipients(db: Session, request: SendNotificationRequest) -> List[dict]:
    """Get recipients based on audience type"""
    # TODO: Implement actual recipient fetching from User service
    # For now, return mock data
    return [
        {
            "id": 1,
            "email": "user1@example.com",
            "phone": "+966501234567",
            "name": "المستخدم الأول"
        },
        {
            "id": 2,
            "email": "user2@example.com",
            "phone": "+966501234568",
            "name": "المستخدم الثاني"
        }
    ]

def _build_audience_description(request: SendNotificationRequest) -> str:
    """Build audience description"""
    if request.audience_type.value == "all":
        return "جميع المستخدمين (All users)"
    elif request.audience_type.value == "role_based" and request.target_roles:
        return f"الأدوار: {', '.join(request.target_roles)}"
    elif request.audience_type.value == "specific_users" and request.audience_ids:
        return f"عدد المستخدمين: {len(request.audience_ids)}"
    return ""

async def _send_to_all_recipients(
    db: Session,
    notification: Notification,
    recipients: List[dict],
    request: SendNotificationRequest
) -> List[DeliveryStats]:
    """Send notification to all recipients and collect statistics"""
    
    stats = {ch.value: {"sent": 0, "failed": 0} for ch in request.channels}
    
    for recipient_data in recipients:
        # Create recipient record
        recipient_record = NotificationCRUD.create_notification_recipient(
            db=db,
            notification_id=notification.id,
            recipient_id=recipient_data.get("id"),
            recipient_email=recipient_data.get("email"),
            recipient_phone=recipient_data.get("phone"),
            recipient_name=recipient_data.get("name")
        )
        
        # Send through each channel
        await notification_service.send_to_recipient(
            db, recipient_record, notification,
            request.channels, request.content, request.title
        )
        
        # Update stats
        if recipient_record.email_status.value == "sent":
            stats[ChannelEnum.EMAIL.value]["sent"] += 1
        elif recipient_record.email_status.value == "failed":
            stats[ChannelEnum.EMAIL.value]["failed"] += 1
        
        if recipient_record.sms_status.value == "sent":
            stats[ChannelEnum.SMS.value]["sent"] += 1
        elif recipient_record.sms_status.value == "failed":
            stats[ChannelEnum.SMS.value]["failed"] += 1
        
        if recipient_record.whatsapp_status.value == "sent":
            stats[ChannelEnum.WHATSAPP.value]["sent"] += 1
        elif recipient_record.whatsapp_status.value == "failed":
            stats[ChannelEnum.WHATSAPP.value]["failed"] += 1
    
    # Convert to response format
    return [
        DeliveryStats(
            channel=ChannelEnum(ch),
            sent=stats[ch]["sent"],
            failed=stats[ch]["failed"]
        )
        for ch in stats.keys()
    ]

# Placeholder for dependency
async def get_current_admin(token: str = None):
    """Validate admin user - implement with your auth logic"""
    # TODO: Implement with JWT validation
    return {"id": 1, "role": "admin"}

# Placeholder for database
def get_db():
    """Get database session - implement with your session logic"""
    # TODO: Implement with SQLAlchemy session
    return None