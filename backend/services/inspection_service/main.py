"""
خدمة الفحص الأولي - نظام إدارة ورش يمن الهجين
Inspection Service - Yaman Hybrid Workshop Management System
تدير عملية الفحص الأولي للمركبات وتحديد الخدمات المطلوبة
"""

from fastapi import FastAPI, Depends, HTTPException, UploadFile, File, Query, status
from fastapi.responses import FileResponse, JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
import os
import traceback

from database import get_db, engine, init_db, close_db
from models import Base
from auth import (
    get_current_user, require_inspector, require_engineer,
    require_admin, create_access_token
)
from schemas import (
    InspectionCreate, InspectionUpdate, InspectionServiceCreate,
    InspectionResponse, InspectionDetailResponse, InspectionServiceResponse,
    ServiceResponse, ServiceCategoryResponse, EngineerResponse,
    CustomerResponse, VehicleResponse, MessageResponse,
    ErrorResponse, InspectionStats, EngineerWorkload,
    FileUploadResponse, InspectionFilters
)
import crud
from file_handler import (
    upload_inspection_file, upload_multiple_files,
    delete_inspection_files, init_upload_directories
)

# ===================================================================
# تهيئة التطبيق
# ===================================================================

app = FastAPI(
    title="Inspection Service API",
    description="خدمة الفحص الأولي لنظام إدارة ورش يمن الهجين",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# إعداد CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("CORS_ORIGINS", "*").split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ===================================================================
# أحداث بدء وإيقاف التطبيق
# ===================================================================

@app.on_event("startup")
async def startup_event():
    """تهيئة التطبيق عند البدء"""
    print("🚀 جاري بدء خدمة الفحص...")
    
    # إنشاء الجداول
    Base.metadata.create_all(bind=engine)
    print("✅ تم إنشاء جداول قاعدة البيانات")
    
    # تهيئة مجلدات الملفات
    init_upload_directories()
    print("✅ تم تهيئة مجلدات الملفات")

@app.on_event("shutdown")
async def shutdown_event():
    """إغلاق الموارد عند إيقاف التطبيق"""
    print("🛑 جاري إيقاف خدمة الفحص...")
    close_db()

# ===================================================================
# نقاط النهاية الصحية (Health Check)
# ===================================================================

@app.get("/health", tags=["Health"])
async def health_check():
    """فحص صحة الخدمة"""
    return {
        "status": "healthy",
        "service": "inspection_service",
        "timestamp": datetime.utcnow().isoformat()
    }

# ===================================================================
# نقاط النهاية للفحوصات (Inspections)
# ===================================================================

@app.post("/api/v1/inspections", response_model=InspectionDetailResponse, status_code=201, tags=["Inspections"])
async def create_inspection(
    inspection_data: InspectionCreate,
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    إنشاء فحص أولي جديد
    
    المتطلبات:
    - دور: مفتش (inspector)
    
    البيانات:
    - customer_id: معرف العميل
    - vehicle_id: معرف المركبة
    - inspection_type: نوع الفحص (standard/custom)
    - findings: الملاحظات
    - priority_level: مستوى الأولوية (1-5)
    """
    try:
        # التحقق من وجود العميل والمركبة
        if not crud.get_customer(db, inspection_data.customer_id):
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="العميل غير موجود"
            )
        
        if not crud.get_vehicle(db, inspection_data.vehicle_id):
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="المركبة غير موجودة"
            )
        
        # إنشاء الفحص
        inspection = crud.create_inspection(
            db, inspection_data,
            inspection_data.customer_id,
            inspection_data.vehicle_id,
            user.id
        )
        
        return inspection
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في إنشاء الفحص: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في إنشاء الفحص"
        )

@app.get("/api/v1/inspections", response_model=List[InspectionResponse], tags=["Inspections"])
async def list_inspections(
    status: Optional[str] = Query(None),
    customer_id: Optional[int] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    الحصول على قائمة الفحوصات مع إمكانية الفلترة
    
    المعاملات:
    - status: حالة الفحص (in_progress, completed, transferred_to_sales)
    - customer_id: معرف العميل
    - skip: عدد السجلات المتخطاة
    - limit: عدد السجلات المطلوبة
    """
    try:
        filters = InspectionFilters(
            status=status,
            customer_id=customer_id,
        )
        
        inspections = crud.list_inspections(db, filters, skip, limit)
        return inspections
    
    except Exception as e:
        print(f"❌ خطأ في جلب الفحوصات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب الفحوصات"
        )

@app.get("/api/v1/inspections/{inspection_id}", response_model=InspectionDetailResponse, tags=["Inspections"])
async def get_inspection(
    inspection_id: int,
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """الحصول على تفاصيل فحص محدد"""
    try:
        inspection = crud.get_inspection(db, inspection_id)
        
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        return inspection
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في جلب الفحص: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب الفحص"
        )

@app.put("/api/v1/inspections/{inspection_id}", response_model=InspectionDetailResponse, tags=["Inspections"])
async def update_inspection(
    inspection_id: int,
    update_data: InspectionUpdate,
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    تحديث بيانات الفحص
    
    المتطلبات:
    - دور: مفتش (inspector)
    """
    try:
        inspection = crud.get_inspection(db, inspection_id)
        
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        updated = crud.update_inspection(db, inspection_id, update_data)
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "تحديث الفحص", "inspection", inspection_id)
        
        return updated
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في تحديث الفحص: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في تحديث الفحص"
        )

# ===================================================================
# نقاط النهاية لخدمات الفحص (Inspection Services)
# ===================================================================

@app.post("/api/v1/inspections/{inspection_id}/services", response_model=InspectionServiceResponse, tags=["Services"])
async def add_service_to_inspection(
    inspection_id: int,
    service_data: InspectionServiceCreate,
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    إضافة خدمة إلى الفحص وتعيين مهندس
    
    المتطلبات:
    - دور: مفتش (inspector)
    """
    try:
        # التحقق من وجود الفحص
        inspection = crud.get_inspection(db, inspection_id)
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        # التحقق من وجود الخدمة
        if not crud.get_service(db, service_data.service_id):
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الخدمة غير موجودة"
            )
        
        # إضافة الخدمة
        service = crud.add_inspection_service(db, inspection_id, service_data)
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "إضافة خدمة للفحص", "inspection_service", service.id)
        
        return service
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في إضافة الخدمة: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في إضافة الخدمة"
        )

@app.get("/api/v1/inspections/{inspection_id}/services", response_model=List[InspectionServiceResponse], tags=["Services"])
async def get_inspection_services(
    inspection_id: int,
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """الحصول على قائمة خدمات الفحص"""
    try:
        inspection = crud.get_inspection(db, inspection_id)
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        services = crud.list_inspection_services(db, inspection_id)
        return services
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في جلب الخدمات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب الخدمات"
        )

@app.delete("/api/v1/inspections/services/{service_id}", response_model=MessageResponse, tags=["Services"])
async def remove_service_from_inspection(
    service_id: int,
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    إزالة خدمة من الفحص
    
    المتطلبات:
    - دور: مفتش (inspector)
    """
    try:
        success = crud.remove_inspection_service(db, service_id)
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الخدمة غير موجودة"
            )
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "إزالة خدمة من الفحص", "inspection_service", service_id)
        
        return {"message": "تم حذف الخدمة بنجاح", "success": True}
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في حذف الخدمة: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في حذف الخدمة"
        )

# ===================================================================
# نقاط النهاية لتحميل الملفات (File Upload)
# ===================================================================

@app.post("/api/v1/inspections/{inspection_id}/upload", response_model=FileUploadResponse, tags=["Files"])
async def upload_file(
    inspection_id: int,
    file: UploadFile = File(...),
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    تحميل ملف مرفق للفحص
    
    المتطلبات:
    - دور: مفتش (inspector)
    - الملفات المسموحة: صور، PDF، مستندات، فيديو
    """
    try:
        # التحقق من وجود الفحص
        inspection = crud.get_inspection(db, inspection_id)
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        # تحميل الملف
        filename, path, size = await upload_inspection_file(file, inspection_id)
        
        # إضافة الملف إلى قائمة المرفقات
        if not inspection.attachments:
            inspection.attachments = []
        
        inspection.attachments.append({
            "filename": filename,
            "path": path,
            "size": size,
            "content_type": file.content_type,
            "uploaded_at": datetime.utcnow().isoformat()
        })
        
        db.commit()
        db.refresh(inspection)
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "تحميل ملف", "inspection_file", inspection_id)
        
        return FileUploadResponse(
            filename=filename,
            path=path,
            size=size,
            content_type=file.content_type,
            uploaded_at=datetime.utcnow()
        )
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في تحميل الملف: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في تحميل الملف"
        )

@app.post("/api/v1/inspections/{inspection_id}/upload-multiple", tags=["Files"])
async def upload_multiple_files_endpoint(
    inspection_id: int,
    files: List[UploadFile] = File(...),
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    تحميل عدة ملفات مرفقة للفحص
    """
    try:
        # التحقق من وجود الفحص
        inspection = crud.get_inspection(db, inspection_id)
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        # تحميل الملفات
        uploaded = await upload_multiple_files(files, inspection_id)
        
        # إضافة الملفات إلى قائمة المرفقات
        if not inspection.attachments:
            inspection.attachments = []
        
        inspection.attachments.extend(uploaded)
        db.commit()
        db.refresh(inspection)
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "تحميل ملفات متعددة", "inspection_files", inspection_id)
        
        return {
            "success": True,
            "count": len(uploaded),
            "files": uploaded
        }
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في تحميل الملفات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في تحميل الملفات"
        )

# ===================================================================
# نقاط النهاية لنقل الفحص (Transfer to Sales)
# ===================================================================

@app.put("/api/v1/inspections/{inspection_id}/transfer", response_model=InspectionDetailResponse, tags=["Transfer"])
async def transfer_inspection_to_sales(
    inspection_id: int,
    user = Depends(require_inspector),
    db: Session = Depends(get_db),
):
    """
    نقل الفحص إلى المبيعات
    تغيير الحالة إلى 'transferred_to_sales'
    
    المتطلبات:
    - دور: مفتش (inspector)
    """
    try:
        inspection = crud.get_inspection(db, inspection_id)
        if not inspection:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الفحص غير موجود"
            )
        
        # التحقق من وجود خدمات على الأقل
        services = crud.list_inspection_services(db, inspection_id)
        if not services:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="يجب إضافة خدمة واحدة على الأقل قبل النقل"
            )
        
        # نقل الفحص
        transferred = crud.transfer_inspection_to_sales(db, inspection_id)
        
        # تسجيل النشاط
        crud.log_activity(db, user.id, "نقل الفحص إلى المبيعات", "inspection", inspection_id)
        
        return transferred
    
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في نقل الفحص: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في نقل الفحص"
        )

# ===================================================================
# نقاط النهاية للخدمات (Services)
# ===================================================================

@app.get("/api/v1/services", response_model=List[ServiceResponse], tags=["Services"])
async def list_all_services(
    category_id: Optional[int] = Query(None),
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    الحصول على قائمة الخدمات المتاحة
    
    المعاملات:
    - category_id: معرف فئة الخدمة (اختياري)
    - skip: عدد السجلات المتخطاة
    - limit: عدد السجلات المطلوبة
    """
    try:
        services = crud.list_services(db, category_id, skip, limit)
        return services
    except Exception as e:
        print(f"❌ خطأ في جلب الخدمات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب الخدمات"
        )

@app.get("/api/v1/service-categories", response_model=List[ServiceCategoryResponse], tags=["Services"])
async def list_service_categories(
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """الحصول على قائمة فئات الخدمات"""
    try:
        categories = crud.list_service_categories(db)
        return categories
    except Exception as e:
        print(f"❌ خطأ في جلب فئات الخدمات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب فئات الخدمات"
        )

# ===================================================================
# نقاط النهاية للمهندسين (Engineers)
# ===================================================================

@app.get("/api/v1/engineers", response_model=List[EngineerResponse], tags=["Engineers"])
async def list_all_engineers(
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """الحصول على قائمة المهندسين المتاحين"""
    try:
        engineers = crud.list_engineers(db)
        return engineers
    except Exception as e:
        print(f"❌ خطأ في جلب المهندسين: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب المهندسين"
        )

@app.get("/api/v1/engineers/{engineer_id}/workload", response_model=EngineerWorkload, tags=["Engineers"])
async def get_engineer_workload(
    engineer_id: int,
    user = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """الحصول على عبء العمل للمهندس"""
    try:
        workload = crud.get_engineer_workload(db, engineer_id)
        engineer = crud.get_user(db, engineer_id)
        
        if not engineer:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="المهندس غير موجود"
            )
        
        workload_data = EngineerWorkload(
            engineer=engineer,
            **workload
        )
        
        return workload_data
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ خطأ في جلب عبء العمل: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب عبء العمل"
        )

# ===================================================================
# نقاط النهاية للإحصائيات (Statistics)
# ===================================================================

@app.get("/api/v1/inspections/stats/summary", response_model=InspectionStats, tags=["Statistics"])
async def get_inspection_statistics(
    user = Depends(require_admin),
    db: Session = Depends(get_db),
):
    """
    الحصول على إحصائيات الفحوصات
    
    المتطلبات:
    - دور: مسؤول (admin)
    """
    try:
        stats = crud.get_inspection_stats(db)
        return InspectionStats(**stats)
    except Exception as e:
        print(f"❌ خطأ في جلب الإحصائيات: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="خطأ في جلب الإحصائيات"
        )

# ===================================================================
# معالجة الأخطاء العامة
# ===================================================================

@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    """معالج الاستثناءات HTTP"""
    return JSONResponse(
        status_code=exc.status_code,
        content=ErrorResponse(
            detail=exc.detail,
            status_code=exc.status_code
        ).dict()
    )

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    """معالج الاستثناءات العامة"""
    print(f"❌ خطأ غير متوقع: {str(exc)}")
    traceback.print_exc()
    
    return JSONResponse(
        status_code=500,
        content=ErrorResponse(
            detail="حدث خطأ غير متوقع",
            status_code=500
        ).dict()
    )

# ===================================================================
# نقاط نهاية إضافية
# ===================================================================

@app.get("/", tags=["Root"])
async def root():
    """نقطة النهاية الجذرية"""
    return {
        "service": "Inspection Service",
        "version": "1.0.0",
        "status": "running",
        "documentation": "/docs"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8008,
        reload=os.getenv("RELOAD", "true").lower() == "true"
    )
