"""
API Endpoints لخدمة الفحص المحسّنة - المرحلة 11
API Endpoints for Enhanced Inspection Service - Phase 11
"""

import logging
import httpx
from typing import Optional, List
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, status, Query
from sqlalchemy.orm import Session
import os
from pathlib import Path

# استيراد المودل والـ CRUD والـ Schemas
from inspection_models_v2 import (
    InspectionV2, InspectionType, InspectionTemplate, InspectionAttachment,
    InspectionProblem, InspectionRecommendedService, InspectionHistory,
    InspectionRating, InspectionStatus
)
from inspection_crud_v2 import (
    InspectionTypesCRUD, InspectionTemplatesCRUD, InspectionsCRUD,
    AttachmentsCRUD, ProblemsCRUD, RecommendedServicesCRUD,
    RatingsCRUD, StatisticsCRUD
)
from inspection_schemas_v2 import (
    InspectionTypeCreate, InspectionTypeResponse,
    InspectionCreateRequest, InspectionUpdateRequest,
    InspectionDetailResponse, InspectionListResponse,
    PaginatedInspectionsResponse, ProblemCreate, ProblemResponse,
    RecommendedServiceCreate, RecommendedServiceResponse,
    AttachmentCreate, AttachmentResponse, RatingCreate, RatingResponse,
    InspectionCompleteRequest, InspectionTransferRequest,
    NotificationPayload, InspectorStatsResponse,
    InspectionHistoryResponse
)

logger = logging.getLogger(__name__)

# =========================================================================
# Setup
# =========================================================================

router = APIRouter(prefix="/api/v1/inspections", tags=["inspections"])

# إعدادات المرفقات
UPLOAD_DIR = os.getenv("UPLOAD_DIR", "uploads/inspections")
Path(UPLOAD_DIR).mkdir(parents=True, exist_ok=True)

# URLs الخدمات الأخرى
NOTIFICATIONS_SERVICE_URL = os.getenv("NOTIFICATIONS_SERVICE_URL", "http://notifications:8007")
RBAC_SERVICE_URL = os.getenv("RBAC_SERVICE_URL", "http://user_management:8001")

# =========================================================================
# Dependency: Get Current User
# =========================================================================

async def get_current_user(token: str = None):
    """الحصول على بيانات المستخدم الحالي من Token"""
    # يمكن تطبيق JWT verification هنا
    return {
        "user_id": 1,
        "role": "engineer",
        "email": "engineer@example.com"
    }

async def check_permission(required_permission: str):
    """فحص الصلاحيات من RBAC Service"""
    async def verify(current_user = Depends(get_current_user)):
        # استدعاء RBAC service للتحقق من الصلاحية
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(
                    f"{RBAC_SERVICE_URL}/api/v1/users/{current_user['user_id']}/permissions",
                    headers={"Authorization": f"Bearer {current_user.get('token')}"}
                )
                if response.status_code != 200:
                    raise HTTPException(status_code=403, detail="Forbidden")
                
                permissions = response.json()
                if required_permission not in permissions:
                    raise HTTPException(status_code=403, detail="Insufficient permissions")
        except Exception as e:
            logger.error(f"Error checking permissions: {str(e)}")
            raise HTTPException(status_code=500, detail="Internal server error")
        
        return current_user
    
    return verify

# =========================================================================
# Helper: Send Notification
# =========================================================================

async def send_notification(payload: NotificationPayload, token: str = None):
    """إرسال إشعار إلى خدمة الإشعارات"""
    try:
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"{NOTIFICATIONS_SERVICE_URL}/api/v1/notifications/send",
                json=payload.dict(),
                headers={"Authorization": f"Bearer {token}"} if token else {},
                timeout=10
            )
            if response.status_code not in [200, 201]:
                logger.warning(f"Failed to send notification: {response.text}")
    except Exception as e:
        logger.error(f"Error sending notification: {str(e)}")

# =========================================================================
# Inspection Types Endpoints
# =========================================================================

@router.get("/types", response_model=List[InspectionTypeResponse])
async def get_inspection_types(db: Session = Depends(get_db)):
    """الحصول على جميع أنواع الفحص"""
    try:
        types = InspectionTypesCRUD.get_all_active_types(db)
        return types
    except Exception as e:
        logger.error(f"Error getting inspection types: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/types", response_model=InspectionTypeResponse, status_code=201)
async def create_inspection_type(
    request: InspectionTypeCreate,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspection_types:manage"))
):
    """إنشاء نوع فحص جديد (إدارة فقط)"""
    try:
        inspection_type = InspectionTypesCRUD.create_inspection_type(
            db,
            code=request.code,
            name_ar=request.name_ar,
            name_en=request.name_en,
            created_by_id=current_user['user_id'],
            description_ar=request.description_ar,
            description_en=request.description_en,
            icon=request.icon,
            color_code=request.color_code,
            is_dynamic=True
        )
        
        # إرسال إشعار
        await send_notification(
            NotificationPayload(
                title_ar="نوع فحص جديد",
                title_en="New Inspection Type",
                content_ar=f"تم إضافة نوع فحص جديد: {request.name_ar}",
                content_en=f"New inspection type created: {request.name_en}",
                target_roles=["admin", "supervisor"]
            )
        )
        
        return inspection_type
    except Exception as e:
        logger.error(f"Error creating inspection type: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Inspection Templates Endpoints
# =========================================================================

@router.get("/templates", response_model=List[InspectionTemplateResponse])
async def get_templates(
    inspection_type_id: Optional[int] = Query(None),
    db: Session = Depends(get_db)
):
    """الحصول على قوالب الفحص"""
    try:
        if inspection_type_id:
            templates = InspectionTemplatesCRUD.get_templates_by_type(db, inspection_type_id)
        else:
            templates = db.query(InspectionTemplate).filter(
                InspectionTemplate.is_active == True
            ).all()
        return templates
    except Exception as e:
        logger.error(f"Error getting templates: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/templates", response_model=InspectionTemplateResponse, status_code=201)
async def create_template(
    inspection_type_id: int,
    name_ar: str,
    name_en: str,
    sections: dict,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspection_templates:manage"))
):
    """إنشاء قالب فحص جديد"""
    try:
        template = InspectionTemplatesCRUD.create_template(
            db,
            inspection_type_id=inspection_type_id,
            name_ar=name_ar,
            name_en=name_en,
            sections=sections,
            created_by_id=current_user['user_id']
        )
        return template
    except Exception as e:
        logger.error(f"Error creating template: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Main Inspection Endpoints
# =========================================================================

@router.post("", response_model=InspectionDetailResponse, status_code=201)
async def create_inspection(
    request: InspectionCreateRequest,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:create"))
):
    """إنشاء فحص جديد"""
    try:
        # توليد رقم الفحص
        inspection_code = f"INS-{datetime.now().strftime('%Y%m%d')}-{current_user['user_id']}"
        
        # إنشاء الفحص
        inspection = InspectionsCRUD.create_inspection(
            db,
            inspection_code=inspection_code,
            inspection_type_id=request.inspection_type_id,
            customer_id=request.customer_id,
            vehicle_id=request.vehicle_id,
            inspector_id=current_user['user_id'],
            created_by_id=current_user['user_id'],
            template_id=request.template_id,
            priority_level=request.priority_level,
            estimated_cost=request.estimated_cost,
            estimated_duration_hours=request.estimated_duration_hours,
            internal_notes=request.internal_notes,
            customer_notes=request.customer_notes
        )
        
        # إرسال إشعارات
        await send_notification(
            NotificationPayload(
                title_ar="فحص جديد",
                title_en="New Inspection",
                content_ar=f"تم إنشاء فحص جديد: {inspection_code}",
                content_en=f"New inspection created: {inspection_code}",
                target_roles=["supervisor", "admin"],
                action_url=f"/inspections/{inspection.id}"
            )
        )
        
        # إرسال إشعار للعميل
        await send_notification(
            NotificationPayload(
                title_ar="تم بدء الفحص",
                title_en="Inspection Started",
                content_ar="تم بدء فحص مركبتك",
                content_en="Your vehicle inspection has started",
                target_user_ids=[request.customer_id]
            )
        )
        
        return inspection
    except Exception as e:
        logger.error(f"Error creating inspection: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{inspection_id}", response_model=InspectionDetailResponse)
async def get_inspection(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """الحصول على تفاصيل الفحص"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        # التحقق من الصلاحيات
        if current_user['role'] == 'engineer' and inspection.inspector_id != current_user['user_id']:
            raise HTTPException(status_code=403, detail="Forbidden")
        
        return inspection
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting inspection: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("", response_model=PaginatedInspectionsResponse)
async def list_inspections(
    status: Optional[str] = Query(None),
    customer_id: Optional[int] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """قائمة الفحوصات مع الصلاحيات"""
    try:
        inspections, total = InspectionsCRUD.list_inspections(
            db,
            user_id=current_user['user_id'],
            user_role=current_user['role'],
            status=status,
            customer_id=customer_id,
            skip=skip,
            limit=limit
        )
        
        return {
            "items": inspections,
            "total": total,
            "skip": skip,
            "limit": limit
        }
    except Exception as e:
        logger.error(f"Error listing inspections: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.put("/{inspection_id}", response_model=InspectionDetailResponse)
async def update_inspection(
    inspection_id: int,
    request: InspectionUpdateRequest,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:edit"))
):
    """تحديث الفحص"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        # التحقق من الصلاحيات
        if current_user['role'] == 'engineer' and inspection.inspector_id != current_user['user_id']:
            raise HTTPException(status_code=403, detail="Cannot edit others' inspections")
        
        # تحديث البيانات
        update_data = request.dict(exclude_unset=True)
        inspection = InspectionsCRUD.update_inspection(
            db,
            inspection_id,
            updated_by_id=current_user['user_id'],
            **update_data
        )
        
        # إرسال إشعار بالتحديث
        await send_notification(
            NotificationPayload(
                title_ar="تحديث الفحص",
                title_en="Inspection Updated",
                content_ar=f"تم تحديث الفحص {inspection.inspection_code}",
                content_en=f"Inspection {inspection.inspection_code} updated",
                target_roles=["supervisor", "admin"]
            )
        )
        
        return inspection
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating inspection: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/{inspection_id}/complete", response_model=InspectionDetailResponse)
async def complete_inspection(
    inspection_id: int,
    request: InspectionCompleteRequest,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:edit"))
):
    """إكمال الفحص"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        # تحديث الحالة إلى مكتمل
        inspection = InspectionsCRUD.update_inspection_status(
            db,
            inspection_id,
            InspectionStatus.COMPLETED,
            current_user['user_id'],
            "Completed by engineer"
        )
        
        # تحديث البيانات
        InspectionsCRUD.update_inspection(
            db,
            inspection_id,
            updated_by_id=current_user['user_id'],
            findings=request.findings,
            recommendations=request.recommendations,
            actual_cost=request.actual_cost,
            actual_duration_hours=request.actual_duration_hours,
            internal_notes=request.internal_notes
        )
        
        # إرسال إشعار للمشرف بالمراجعة
        await send_notification(
            NotificationPayload(
                title_ar="فحص جاهز للمراجعة",
                title_en="Inspection Ready for Review",
                content_ar=f"الفحص {inspection.inspection_code} جاهز للمراجعة",
                content_en=f"Inspection {inspection.inspection_code} is ready for review",
                target_roles=["supervisor"],
                action_url=f"/inspections/{inspection.id}"
            )
        )
        
        return inspection
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error completing inspection: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.post("/{inspection_id}/transfer-to-sales", response_model=InspectionDetailResponse)
async def transfer_to_sales(
    inspection_id: int,
    request: InspectionTransferRequest,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:transfer_to_sales"))
):
    """نقل الفحص لقسم المبيعات"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        if inspection.status != InspectionStatus.APPROVED:
            raise HTTPException(status_code=400, detail="Only approved inspections can be transferred")
        
        # تحديث الحالة
        inspection = InspectionsCRUD.update_inspection_status(
            db,
            inspection_id,
            InspectionStatus.TRANSFERRED_TO_SALES,
            current_user['user_id'],
            request.reason or "Transferred to sales department"
        )
        
        # إرسال إشعار لقسم المبيعات
        await send_notification(
            NotificationPayload(
                title_ar="فحص جديد للمتابعة",
                title_en="New Inspection for Sales Follow-up",
                content_ar=f"فحص جديد يحتاج متابعة مبيعات: {inspection.inspection_code}",
                content_en=f"New inspection requires sales follow-up: {inspection.inspection_code}",
                target_roles=["sales"],
                action_url=f"/inspections/{inspection.id}"
            )
        )
        
        return inspection
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error transferring inspection: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Attachments Endpoints
# =========================================================================

@router.post("/{inspection_id}/attachments", response_model=AttachmentResponse, status_code=201)
async def upload_attachment(
    inspection_id: int,
    file: UploadFile = File(...),
    description_ar: Optional[str] = None,
    description_en: Optional[str] = None,
    upload_category: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspection_attachments:upload"))
):
    """رفع مرفق للفحص"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        # حفظ الملف
        file_extension = Path(file.filename).suffix
        file_path = f"{UPLOAD_DIR}/{inspection_id}_{datetime.now().timestamp()}{file_extension}"
        
        with open(file_path, "wb") as f:
            f.write(file.file.read())
        
        # إنشاء سجل المرفق
        attachment = AttachmentsCRUD.add_attachment(
            db,
            inspection_id=inspection_id,
            file_name=file.filename,
            file_path=file_path,
            uploaded_by_id=current_user['user_id'],
            file_type=upload_category,
            file_size=file.size,
            mime_type=file.content_type,
            description_ar=description_ar,
            description_en=description_en,
            upload_category=upload_category
        )
        
        return attachment
    except Exception as e:
        logger.error(f"Error uploading attachment: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{inspection_id}/attachments", response_model=List[AttachmentResponse])
async def get_attachments(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """الحصول على مرفقات الفحص"""
    try:
        attachments = AttachmentsCRUD.get_inspection_attachments(db, inspection_id)
        return attachments
    except Exception as e:
        logger.error(f"Error getting attachments: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Problems Endpoints
# =========================================================================

@router.post("/{inspection_id}/problems", response_model=ProblemResponse, status_code=201)
async def add_problem(
    inspection_id: int,
    request: ProblemCreate,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:edit"))
):
    """إضافة مشكلة مكتشفة"""
    try:
        problem = ProblemsCRUD.add_problem(
            db,
            inspection_id=inspection_id,
            problem_category_id=request.problem_category_id,
            title_ar=request.title_ar,
            title_en=request.title_en,
            description_ar=request.description_ar,
            description_en=request.description_en,
            severity=request.severity,
            repair_cost=request.repair_cost,
            estimated_repair_time=request.estimated_repair_time
        )
        return problem
    except Exception as e:
        logger.error(f"Error adding problem: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{inspection_id}/problems", response_model=List[ProblemResponse])
async def get_problems(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """الحصول على مشاكل الفحص"""
    try:
        problems = ProblemsCRUD.get_inspection_problems(db, inspection_id)
        return problems
    except Exception as e:
        logger.error(f"Error getting problems: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Recommended Services Endpoints
# =========================================================================

@router.post("/{inspection_id}/recommended-services", response_model=RecommendedServiceResponse, status_code=201)
async def add_recommended_service(
    inspection_id: int,
    request: RecommendedServiceCreate,
    db: Session = Depends(get_db),
    current_user = Depends(check_permission("inspections:edit"))
):
    """إضافة خدمة مقترحة"""
    try:
        service = RecommendedServicesCRUD.add_recommended_service(
            db,
            inspection_id=inspection_id,
            service_id=request.service_id,
            quantity=request.quantity,
            unit_price=request.unit_price,
            priority=request.priority,
            urgency=request.urgency,
            notes_ar=request.notes_ar,
            notes_en=request.notes_en
        )
        return service
    except Exception as e:
        logger.error(f"Error adding recommended service: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

@router.get("/{inspection_id}/recommended-services", response_model=List[RecommendedServiceResponse])
async def get_recommended_services(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """الحصول على الخدمات المقترحة"""
    try:
        services = RecommendedServicesCRUD.get_inspection_recommended_services(db, inspection_id)
        return services
    except Exception as e:
        logger.error(f"Error getting recommended services: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Ratings Endpoints
# =========================================================================

@router.post("/{inspection_id}/ratings", response_model=RatingResponse, status_code=201)
async def add_rating(
    inspection_id: int,
    request: RatingCreate,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """إضافة تقييم للفحص"""
    try:
        rating = RatingsCRUD.add_rating(
            db,
            inspection_id=inspection_id,
            rated_by_id=current_user['user_id'],
            rated_role=request.rated_role,
            overall_rating=request.overall_rating,
            inspector_professionalism=request.inspector_professionalism,
            report_quality=request.report_quality,
            timeliness=request.timeliness,
            comments=request.comments,
            suggestions_ar=request.suggestions_ar,
            suggestions_en=request.suggestions_en
        )
        return rating
    except Exception as e:
        logger.error(f"Error adding rating: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# Statistics Endpoints
# =========================================================================

@router.get("/statistics/inspector/{inspector_id}", response_model=InspectorStatsResponse)
async def get_inspector_stats(
    inspector_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """إحصائيات المهندس"""
    try:
        # التحقق من الصلاحيات
        if current_user['role'] == 'engineer' and inspector_id != current_user['user_id']:
            raise HTTPException(status_code=403, detail="Forbidden")
        
        stats = StatisticsCRUD.get_inspector_statistics(db, inspector_id)
        return stats
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting inspector stats: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")

# =========================================================================
# History Endpoints
# =========================================================================

@router.get("/{inspection_id}/history", response_model=List[InspectionHistoryResponse])
async def get_inspection_history(
    inspection_id: int,
    db: Session = Depends(get_db),
    current_user = Depends(get_current_user)
):
    """الحصول على سجل تاريخ الفحص"""
    try:
        inspection = InspectionsCRUD.get_inspection_by_id(db, inspection_id)
        
        if not inspection:
            raise HTTPException(status_code=404, detail="Inspection not found")
        
        # التحقق من الصلاحيات
        if current_user['role'] not in ['admin', 'supervisor']:
            raise HTTPException(status_code=403, detail="Forbidden")
        
        return inspection.history
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting inspection history: {str(e)}")
        raise HTTPException(status_code=500, detail="Internal server error")