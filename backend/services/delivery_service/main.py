# خدمة التسليم - Delivery Service Main API
# مرحلة 6: تسليم السيارة للعميل
# Phase 6: Vehicle Delivery System
# 2025-01-14

from fastapi import FastAPI, Depends, HTTPException, UploadFile, File, BackgroundTasks, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, EmailStr, Field
from sqlalchemy.orm import Session
from typing import List, Optional, Dict, Any
from datetime import datetime
import os
from dotenv import load_dotenv
import asyncio
import logging

load_dotenv()

# استيراد المحليات
from .database import get_db, engine
from .models import Base
from .crud import NotificationsCRUD, TemplatesCRUD, SignaturesCRUD, DeliveryLogsCRUD, RatingsCRUD
from .notification_handler import NotificationService
from .signature_handler import SignatureFileHandler

# إعداد السجل
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# إنشاء الجداول
Base.metadata.create_all(bind=engine)

# إنشاء التطبيق
app = FastAPI(
    title="Delivery Service",
    description="خدمة تسليم السيارات للعميل - Vehicle Delivery Service",
    version="1.0.0"
)

# إضافة CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ================================
# نماذج Pydantic
# ================================

class NotificationRequest(BaseModel):
    """طلب إرسال إشعار"""
    work_order_id: int
    customer_email: str
    customer_phone: str
    customer_name: str
    order_number: str
    vehicle_make: str
    vehicle_model: str
    vehicle_license_plate: str
    total_amount: float
    services_list: Optional[List[str]] = None
    channels: List[str] = Field(default=["email", "sms", "whatsapp"])
    language: str = Field(default="ar", description="ar or en")

class SignatureRequest(BaseModel):
    """طلب حفظ التوقيع"""
    work_order_id: int
    customer_id: int
    signature_data: str  # Base64 encoded
    device_type: Optional[str] = None
    ip_address: Optional[str] = None

class CloseDeliveryRequest(BaseModel):
    """طلب إغلاق أمر التسليم"""
    work_order_id: int
    delivery_notes: Optional[str] = None
    customer_feedback: Optional[str] = None

class DeliveryStatusResponse(BaseModel):
    """استجابة حالة التسليم"""
    work_order_id: int
    status: str
    notification_sent: bool
    signature_verified: bool
    delivery_completed: bool

# ================================
# نماذج التقييمات
# ================================

class CustomerRatingRequest(BaseModel):
    """طلب إضافة تقييم العميل"""
    work_order_id: int
    customer_id: int
    overall_rating: int = Field(..., ge=1, le=5, description="التقييم الكلي من 1-5")
    rating_level: str = Field(..., description="very_poor, poor, fair, good, excellent")
    service_quality_rating: Optional[int] = Field(None, ge=1, le=5)
    staff_behavior_rating: Optional[int] = Field(None, ge=1, le=5)
    time_efficiency_rating: Optional[int] = Field(None, ge=1, le=5)
    price_value_rating: Optional[int] = Field(None, ge=1, le=5)
    comments: Optional[str] = None
    rating_source: str = Field(default="mobile_app", description="mobile_app, web, in_person, survey")
    device_type: Optional[str] = None
    ip_address: Optional[str] = None

class CustomerRatingResponse(BaseModel):
    """استجابة التقييم"""
    id: int
    uuid: str
    work_order_id: int
    customer_id: int
    overall_rating: int
    rating_level: str
    service_quality_rating: Optional[int]
    staff_behavior_rating: Optional[int]
    time_efficiency_rating: Optional[int]
    price_value_rating: Optional[int]
    comments: Optional[str]
    rating_source: str
    is_verified: bool
    created_at: datetime
    updated_at: datetime

class RatingUpdateRequest(BaseModel):
    """طلب تحديث التقييم"""
    overall_rating: Optional[int] = Field(None, ge=1, le=5)
    rating_level: Optional[str] = None
    service_quality_rating: Optional[int] = Field(None, ge=1, le=5)
    staff_behavior_rating: Optional[int] = Field(None, ge=1, le=5)
    time_efficiency_rating: Optional[int] = Field(None, ge=1, le=5)
    price_value_rating: Optional[int] = Field(None, ge=1, le=5)
    comments: Optional[str] = None
    is_verified: Optional[bool] = None

class RatingsStatisticsResponse(BaseModel):
    """إحصائيات التقييمات"""
    total_ratings: int
    average_rating: float
    excellent: int
    good: int
    fair: int
    poor: int
    very_poor: int
    average_service_quality: Optional[float] = None
    average_staff_behavior: Optional[float] = None
    average_time_efficiency: Optional[float] = None
    average_price_value: Optional[float] = None

# ================================
# متغيرات عامة
# ================================

notification_service = NotificationService()
signature_handler = SignatureFileHandler()

# ================================
# Endpoints
# ================================

@app.get("/health", tags=["Health"])
async def health_check():
    """فحص صحة الخدمة - Health check"""
    return {
        "status": "healthy",
        "service": "delivery_service",
        "timestamp": datetime.utcnow().isoformat()
    }

@app.post("/api/v1/work-orders/{work_order_id}/notify-delivery", tags=["Notifications"])
async def notify_delivery(
    work_order_id: int,
    request: NotificationRequest,
    background_tasks: BackgroundTasks,
    db: Session = Depends(get_db)
):
    """
    إرسال إشعارات التسليم عبر قنوات متعددة
    Send delivery notifications via multiple channels
    """
    try:
        # الحصول على قوالب الرسائل
        email_template = TemplatesCRUD.get_template_by_name(db, "delivery_notification_email")
        sms_template = TemplatesCRUD.get_template_by_name(db, "delivery_notification_sms")
        whatsapp_template = TemplatesCRUD.get_template_by_name(db, "delivery_notification_whatsapp")

        # إعداد متغيرات القالب
        variables = {
            "customer_name": request.customer_name,
            "order_number": request.order_number,
            "vehicle_make": request.vehicle_make,
            "vehicle_model": request.vehicle_model,
            "vehicle_license_plate": request.vehicle_license_plate,
            "total_amount": str(request.total_amount),
            "services_list": "\n".join(request.services_list) if request.services_list else "لا توجد خدمات"
        }

        # إعداد نصوص الرسائل
        email_subject = email_template.subject_ar if request.language == "ar" else email_template.subject_en
        email_body = _format_message(email_template.body_ar if request.language == "ar" else email_template.body_en, variables)
        sms_body = _format_message(sms_template.body_ar if request.language == "ar" else sms_template.body_en, variables)
        whatsapp_body = _format_message(whatsapp_template.body_ar if request.language == "ar" else whatsapp_template.body_en, variables)

        # إنشاء سجلات الإشعارات
        if "email" in request.channels:
            notification = NotificationsCRUD.create_notification_log(
                db,
                work_order_id,
                "email",
                recipient_email=request.customer_email,
                message_subject=email_subject,
                message_body=email_body
            )

        if "sms" in request.channels:
            notification = NotificationsCRUD.create_notification_log(
                db,
                work_order_id,
                "sms",
                recipient_phone=request.customer_phone,
                message_body=sms_body
            )

        if "whatsapp" in request.channels:
            notification = NotificationsCRUD.create_notification_log(
                db,
                work_order_id,
                "whatsapp",
                recipient_phone=request.customer_phone,
                message_body=whatsapp_body
            )

        # إرسال الإشعارات في الخلفية
        background_tasks.add_task(
            _send_notifications_async,
            work_order_id,
            request.customer_email,
            request.customer_phone,
            email_subject,
            email_body,
            sms_body,
            whatsapp_body,
            request.channels,
            db
        )

        return {
            "success": True,
            "message": "تم بدء إرسال الإشعارات",
            "work_order_id": work_order_id,
            "channels": request.channels
        }

    except Exception as e:
        logger.error(f"خطأ في إرسال الإشعارات: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/api/v1/work-orders/{work_order_id}/signature", tags=["Signatures"])
async def upload_signature(
    work_order_id: int,
    request: SignatureRequest,
    db: Session = Depends(get_db)
):
    """
    حفظ توقيع العميل الإلكتروني
    Save customer electronic signature
    """
    try:
        # حفظ التوقيع
        success, file_url, error = signature_handler.save_signature_from_base64(
            request.signature_data,
            work_order_id
        )

        if not success:
            raise HTTPException(status_code=400, detail=error)

        # حفظ في قاعدة البيانات
        signature = SignaturesCRUD.create_signature(
            db,
            work_order_id,
            request.customer_id,
            request.signature_data.encode(),
            device_type=request.device_type,
            ip_address=request.ip_address
        )

        # تحديث URL
        SignaturesCRUD.update_signature(
            db,
            signature.id,
            signature_url=file_url
        )

        logger.info(f"تم حفظ التوقيع: WO{work_order_id} -> {file_url}")

        return {
            "success": True,
            "message": "تم حفظ التوقيع بنجاح",
            "work_order_id": work_order_id,
            "signature_url": file_url,
            "signature_id": signature.id
        }

    except Exception as e:
        logger.error(f"خطأ في حفظ التوقيع: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.put("/api/v1/work-orders/{work_order_id}/close", tags=["Delivery"])
async def close_delivery(
    work_order_id: int,
    request: CloseDeliveryRequest,
    db: Session = Depends(get_db)
):
    """
    إغلاق أمر التسليم نهائياً
    Close delivery order finally
    """
    try:
        # الحصول على سجل التسليم
        delivery_log = DeliveryLogsCRUD.get_delivery_log_by_work_order(db, work_order_id)
        
        if not delivery_log:
            # إنشاء سجل جديد
            delivery_log = DeliveryLogsCRUD.create_delivery_log(db, work_order_id)

        # تحديث السجل
        updated_log = DeliveryLogsCRUD.update_delivery_log(
            db,
            delivery_log.id,
            delivery_notes=request.delivery_notes,
            customer_feedback=request.customer_feedback,
            delivery_confirmed_at=datetime.utcnow(),
            status="completed"
        )

        logger.info(f"تم إغلاق أمر التسليم: WO{work_order_id}")

        return {
            "success": True,
            "message": "تم إغلاق أمر التسليم بنجاح",
            "work_order_id": work_order_id,
            "status": "completed",
            "delivery_confirmed_at": updated_log.delivery_confirmed_at.isoformat()
        }

    except Exception as e:
        logger.error(f"خطأ في إغلاق أمر التسليم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/work-orders/{work_order_id}/delivery-status", tags=["Status"])
async def get_delivery_status(
    work_order_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على حالة التسليم - Get delivery status"""
    try:
        # الحصول على سجل التسليم
        delivery_log = DeliveryLogsCRUD.get_delivery_log_by_work_order(db, work_order_id)
        
        # الحصول على التوقيع
        signature = SignaturesCRUD.get_signature_by_work_order(db, work_order_id)
        
        # الحصول على الإشعارات
        notifications = NotificationsCRUD.get_notifications_by_work_order(db, work_order_id)
        
        notification_sent = any(n.status == "sent" for n in notifications)

        return {
            "work_order_id": work_order_id,
            "notification_sent": notification_sent,
            "signature_verified": signature.is_verified if signature else False,
            "signature_url": signature.signature_url if signature else None,
            "delivery_status": delivery_log.status if delivery_log else "pending",
            "delivery_confirmed_at": delivery_log.delivery_confirmed_at.isoformat() if delivery_log and delivery_log.delivery_confirmed_at else None,
            "notifications": [
                {
                    "channel": n.channel,
                    "status": n.status,
                    "sent_at": n.sent_at.isoformat() if n.sent_at else None,
                    "error_message": n.error_message
                }
                for n in notifications
            ]
        }

    except Exception as e:
        logger.error(f"خطأ في الحصول على حالة التسليم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/notifications/{work_order_id}/log", tags=["Notifications"])
async def get_notifications_log(
    work_order_id: int,
    db: Session = Depends(get_db)
):
    """الحصول على سجل الإشعارات - Get notifications log"""
    try:
        notifications = NotificationsCRUD.get_notifications_by_work_order(db, work_order_id)
        
        return {
            "work_order_id": work_order_id,
            "total": len(notifications),
            "notifications": [
                {
                    "id": n.id,
                    "channel": n.channel,
                    "status": n.status,
                    "sent_at": n.sent_at.isoformat() if n.sent_at else None,
                    "error_message": n.error_message,
                    "retry_count": n.retry_count
                }
                for n in notifications
            ]
        }

    except Exception as e:
        logger.error(f"خطأ في الحصول على سجل الإشعارات: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ================================
# Endpoints التقييمات
# Customer Ratings Endpoints
# ================================

@app.post("/api/v1/work-orders/{work_order_id}/ratings", 
          response_model=CustomerRatingResponse, 
          tags=["Ratings"])
async def create_customer_rating(
    work_order_id: int,
    request: CustomerRatingRequest,
    db: Session = Depends(get_db)
):
    """
    إضافة تقييم العميل للخدمة
    Add customer rating for the service
    """
    try:
        # التحقق من أن الطلب يطابق المسار
        if request.work_order_id != work_order_id:
            raise HTTPException(
                status_code=400,
                detail="معرّف أمر العمل في المسار والطلب غير متطابق"
            )
        
        # التحقق من أن التقييم لم يكن موجوداً
        existing_rating = RatingsCRUD.get_rating_by_work_order(db, work_order_id)
        if existing_rating:
            raise HTTPException(
                status_code=409,
                detail="التقييم موجود بالفعل لهذا أمر العمل"
            )
        
        # إنشاء التقييم
        rating = RatingsCRUD.create_rating(
            db=db,
            work_order_id=request.work_order_id,
            customer_id=request.customer_id,
            overall_rating=request.overall_rating,
            rating_level=request.rating_level,
            service_quality_rating=request.service_quality_rating,
            staff_behavior_rating=request.staff_behavior_rating,
            time_efficiency_rating=request.time_efficiency_rating,
            price_value_rating=request.price_value_rating,
            comments=request.comments,
            rating_source=request.rating_source,
            device_type=request.device_type,
            ip_address=request.ip_address,
            is_verified=True
        )
        
        logger.info(f"تم إضافة تقييم جديد: WO{work_order_id}, Rating: {request.overall_rating}/5")
        
        return CustomerRatingResponse(
            id=rating.id,
            uuid=str(rating.uuid),
            work_order_id=rating.work_order_id,
            customer_id=rating.customer_id,
            overall_rating=rating.overall_rating,
            rating_level=rating.rating_level,
            service_quality_rating=rating.service_quality_rating,
            staff_behavior_rating=rating.staff_behavior_rating,
            time_efficiency_rating=rating.time_efficiency_rating,
            price_value_rating=rating.price_value_rating,
            comments=rating.comments,
            rating_source=rating.rating_source,
            is_verified=rating.is_verified,
            created_at=rating.created_at,
            updated_at=rating.updated_at
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"خطأ في إضافة التقييم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/work-orders/{work_order_id}/ratings", 
         response_model=Optional[CustomerRatingResponse],
         tags=["Ratings"])
async def get_customer_rating(
    work_order_id: int,
    db: Session = Depends(get_db)
):
    """
    الحصول على تقييم العميل لأمر عمل معين
    Get customer rating for a work order
    """
    try:
        rating = RatingsCRUD.get_rating_by_work_order(db, work_order_id)
        
        if not rating:
            raise HTTPException(
                status_code=404,
                detail="لم يتم العثور على تقييم لهذا أمر العمل"
            )
        
        return CustomerRatingResponse(
            id=rating.id,
            uuid=str(rating.uuid),
            work_order_id=rating.work_order_id,
            customer_id=rating.customer_id,
            overall_rating=rating.overall_rating,
            rating_level=rating.rating_level,
            service_quality_rating=rating.service_quality_rating,
            staff_behavior_rating=rating.staff_behavior_rating,
            time_efficiency_rating=rating.time_efficiency_rating,
            price_value_rating=rating.price_value_rating,
            comments=rating.comments,
            rating_source=rating.rating_source,
            is_verified=rating.is_verified,
            created_at=rating.created_at,
            updated_at=rating.updated_at
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"خطأ في الحصول على التقييم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.put("/api/v1/ratings/{rating_id}", 
         response_model=CustomerRatingResponse,
         tags=["Ratings"])
async def update_customer_rating(
    rating_id: int,
    request: RatingUpdateRequest,
    db: Session = Depends(get_db)
):
    """
    تحديث تقييم العميل
    Update customer rating
    """
    try:
        rating = RatingsCRUD.get_rating_by_id(db, rating_id)
        
        if not rating:
            raise HTTPException(
                status_code=404,
                detail="لم يتم العثور على التقييم"
            )
        
        # تحديث البيانات
        update_data = {}
        for field in ['overall_rating', 'rating_level', 'service_quality_rating', 
                      'staff_behavior_rating', 'time_efficiency_rating', 'price_value_rating',
                      'comments', 'is_verified']:
            if getattr(request, field) is not None:
                update_data[field] = getattr(request, field)
        
        rating = RatingsCRUD.update_rating(db, rating_id, **update_data)
        
        logger.info(f"تم تحديث التقييم: {rating_id}")
        
        return CustomerRatingResponse(
            id=rating.id,
            uuid=str(rating.uuid),
            work_order_id=rating.work_order_id,
            customer_id=rating.customer_id,
            overall_rating=rating.overall_rating,
            rating_level=rating.rating_level,
            service_quality_rating=rating.service_quality_rating,
            staff_behavior_rating=rating.staff_behavior_rating,
            time_efficiency_rating=rating.time_efficiency_rating,
            price_value_rating=rating.price_value_rating,
            comments=rating.comments,
            rating_source=rating.rating_source,
            is_verified=rating.is_verified,
            created_at=rating.created_at,
            updated_at=rating.updated_at
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"خطأ في تحديث التقييم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/customers/{customer_id}/ratings", 
         response_model=List[CustomerRatingResponse],
         tags=["Ratings"])
async def get_customer_ratings(
    customer_id: int,
    limit: int = Query(10, ge=1, le=100),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db)
):
    """
    الحصول على تقييمات العميل
    Get customer ratings
    """
    try:
        ratings = RatingsCRUD.get_customer_ratings(db, customer_id, limit, offset)
        
        return [
            CustomerRatingResponse(
                id=r.id,
                uuid=str(r.uuid),
                work_order_id=r.work_order_id,
                customer_id=r.customer_id,
                overall_rating=r.overall_rating,
                rating_level=r.rating_level,
                service_quality_rating=r.service_quality_rating,
                staff_behavior_rating=r.staff_behavior_rating,
                time_efficiency_rating=r.time_efficiency_rating,
                price_value_rating=r.price_value_rating,
                comments=r.comments,
                rating_source=r.rating_source,
                is_verified=r.is_verified,
                created_at=r.created_at,
                updated_at=r.updated_at
            )
            for r in ratings
        ]
        
    except Exception as e:
        logger.error(f"خطأ في الحصول على تقييمات العميل: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.delete("/api/v1/ratings/{rating_id}", tags=["Ratings"])
async def delete_customer_rating(
    rating_id: int,
    db: Session = Depends(get_db)
):
    """
    حذف تقييم العميل
    Delete customer rating
    """
    try:
        success = RatingsCRUD.delete_rating(db, rating_id)
        
        if not success:
            raise HTTPException(
                status_code=404,
                detail="لم يتم العثور على التقييم"
            )
        
        logger.info(f"تم حذف التقييم: {rating_id}")
        
        return {"message": "تم حذف التقييم بنجاح", "rating_id": rating_id}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"خطأ في حذف التقييم: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/v1/ratings/statistics", 
         response_model=RatingsStatisticsResponse,
         tags=["Ratings"])
async def get_ratings_statistics(
    start_date: Optional[datetime] = Query(None, description="تاريخ البداية"),
    end_date: Optional[datetime] = Query(None, description="تاريخ النهاية"),
    db: Session = Depends(get_db)
):
    """
    الحصول على إحصائيات التقييمات
    Get ratings statistics
    """
    try:
        stats = RatingsCRUD.get_ratings_statistics(db, start_date, end_date)
        
        return RatingsStatisticsResponse(**stats)
        
    except Exception as e:
        logger.error(f"خطأ في الحصول على إحصائيات التقييمات: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# ================================
# دوال مساعدة
# ================================

def _format_message(template: str, variables: Dict[str, Any]) -> str:
    """تنسيق الرسالة بالمتغيرات - Format message with variables"""
    message = template
    for key, value in variables.items():
        message = message.replace(f"{{{key}}}", str(value))
    return message

async def _send_notifications_async(
    work_order_id: int,
    customer_email: str,
    customer_phone: str,
    email_subject: str,
    email_body: str,
    sms_body: str,
    whatsapp_body: str,
    channels: List[str],
    db: Session
):
    """إرسال الإشعارات بشكل غير متزامن - Send notifications asynchronously"""
    try:
        results = await notification_service.send_multi_channel_notification(
            customer_email,
            customer_phone,
            email_subject,
            email_body,
            sms_body,
            whatsapp_body,
            channels
        )

        # تحديث حالة الإشعارات في قاعدة البيانات
        for channel, result in results.items():
            notification = NotificationsCRUD.get_notifications_by_work_order(db, work_order_id)
            for notif in notification:
                if notif.channel == channel:
                    if result.get("success"):
                        NotificationsCRUD.update_notification_status(db, notif.id, "sent")
                    else:
                        NotificationsCRUD.update_notification_status(
                            db, 
                            notif.id, 
                            "failed",
                            result.get("error", "Unknown error")
                        )

        logger.info(f"تم إكمال إرسال الإشعارات: WO{work_order_id}")

    except Exception as e:
        logger.error(f"خطأ في إرسال الإشعارات: {str(e)}")

# ================================
# Startup/Shutdown
# ================================

@app.on_event("startup")
async def startup_event():
    """عند بدء التطبيق - On startup"""
    logger.info("✅ تم بدء خدمة التسليم")
    logger.info(f"قاعدة البيانات: {os.getenv('DATABASE_URL', 'localhost')}")

@app.on_event("shutdown")
async def shutdown_event():
    """عند إيقاف التطبيق - On shutdown"""
    logger.info("❌ تم إيقاف خدمة التسليم")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8008,
        reload=True
    )