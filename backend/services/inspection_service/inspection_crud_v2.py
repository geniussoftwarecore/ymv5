"""
عمليات CRUD لخدمة الفحص المحسّنة مع RBAC - المرحلة 11
Enhanced CRUD Operations for Inspection Service with RBAC - Phase 11
"""

import logging
from typing import List, Optional, Dict, Any
from datetime import datetime
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, func, desc
from decimal import Decimal

from inspection_models_v2 import (
    InspectionV2, InspectionType, InspectionTemplate, InspectionAttachment,
    InspectionProblem, InspectionRecommendedService, InspectionHistory,
    InspectionRating, ProblemCategory, InspectionStatus
)

logger = logging.getLogger(__name__)

# =========================================================================
# Inspection Type Operations
# =========================================================================

class InspectionTypesCRUD:
    """عمليات إدارة أنواع الفحص"""
    
    @staticmethod
    def create_inspection_type(
        db: Session,
        code: str,
        name_ar: str,
        name_en: str,
        created_by_id: int,
        **kwargs
    ) -> InspectionType:
        """إنشاء نوع فحص جديد"""
        try:
            inspection_type = InspectionType(
                code=code,
                name_ar=name_ar,
                name_en=name_en,
                created_by_id=created_by_id,
                **kwargs
            )
            db.add(inspection_type)
            db.commit()
            db.refresh(inspection_type)
            logger.info(f"Created inspection type: {code}")
            return inspection_type
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating inspection type: {str(e)}")
            raise
    
    @staticmethod
    def get_all_active_types(db: Session) -> List[InspectionType]:
        """الحصول على جميع أنواع الفحص النشطة"""
        return db.query(InspectionType).filter(
            InspectionType.is_active == True
        ).all()
    
    @staticmethod
    def get_type_by_code(db: Session, code: str) -> Optional[InspectionType]:
        """الحصول على نوع فحص برمز"""
        return db.query(InspectionType).filter(
            InspectionType.code == code
        ).first()
    
    @staticmethod
    def update_inspection_type(
        db: Session,
        type_id: int,
        **kwargs
    ) -> InspectionType:
        """تحديث نوع فحص"""
        try:
            inspection_type = db.query(InspectionType).filter(
                InspectionType.id == type_id
            ).first()
            
            if not inspection_type:
                raise ValueError("Inspection type not found")
            
            for key, value in kwargs.items():
                if hasattr(inspection_type, key):
                    setattr(inspection_type, key, value)
            
            inspection_type.updated_at = datetime.now()
            db.commit()
            db.refresh(inspection_type)
            logger.info(f"Updated inspection type: {type_id}")
            return inspection_type
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating inspection type: {str(e)}")
            raise

# =========================================================================
# Inspection Template Operations
# =========================================================================

class InspectionTemplatesCRUD:
    """عمليات إدارة قوالب الفحص"""
    
    @staticmethod
    def create_template(
        db: Session,
        inspection_type_id: int,
        name_ar: str,
        name_en: str,
        sections: Dict[str, Any],
        created_by_id: int,
        **kwargs
    ) -> InspectionTemplate:
        """إنشاء قالب فحص جديد"""
        try:
            template = InspectionTemplate(
                inspection_type_id=inspection_type_id,
                name_ar=name_ar,
                name_en=name_en,
                sections=sections,
                created_by_id=created_by_id,
                **kwargs
            )
            db.add(template)
            db.commit()
            db.refresh(template)
            logger.info(f"Created inspection template: {template.id}")
            return template
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating template: {str(e)}")
            raise
    
    @staticmethod
    def get_templates_by_type(
        db: Session,
        inspection_type_id: int
    ) -> List[InspectionTemplate]:
        """الحصول على قوالب حسب نوع الفحص"""
        return db.query(InspectionTemplate).filter(
            InspectionTemplate.inspection_type_id == inspection_type_id,
            InspectionTemplate.is_active == True
        ).all()

# =========================================================================
# Main Inspection CRUD Operations
# =========================================================================

class InspectionsCRUD:
    """عمليات CRUD للفحوصات الرئيسية"""
    
    @staticmethod
    def create_inspection(
        db: Session,
        inspection_code: str,
        inspection_type_id: int,
        customer_id: int,
        vehicle_id: int,
        inspector_id: int,
        created_by_id: int,
        **kwargs
    ) -> InspectionV2:
        """إنشاء فحص جديد"""
        try:
            inspection = InspectionV2(
                inspection_code=inspection_code,
                inspection_type_id=inspection_type_id,
                customer_id=customer_id,
                vehicle_id=vehicle_id,
                inspector_id=inspector_id,
                created_by_id=created_by_id,
                **kwargs
            )
            db.add(inspection)
            db.flush()
            
            # تسجيل في السجل التاريخي
            history = InspectionHistory(
                inspection_id=inspection.id,
                action="created",
                changed_by_id=created_by_id,
                new_values={"status": inspection.status.value}
            )
            db.add(history)
            db.commit()
            db.refresh(inspection)
            logger.info(f"Created inspection: {inspection_code}")
            return inspection
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating inspection: {str(e)}")
            raise
    
    @staticmethod
    def get_inspection_by_id(db: Session, inspection_id: int) -> Optional[InspectionV2]:
        """الحصول على فحص برقم ID"""
        return db.query(InspectionV2).filter(
            InspectionV2.id == inspection_id
        ).first()
    
    @staticmethod
    def get_inspection_by_code(db: Session, code: str) -> Optional[InspectionV2]:
        """الحصول على فحص برقم الفحص"""
        return db.query(InspectionV2).filter(
            InspectionV2.inspection_code == code
        ).first()
    
    @staticmethod
    def list_inspections(
        db: Session,
        user_id: int,
        user_role: str,
        status: Optional[str] = None,
        customer_id: Optional[int] = None,
        skip: int = 0,
        limit: int = 50
    ) -> tuple[List[InspectionV2], int]:
        """
        قائمة الفحوصات مع احترام RBAC
        يرى المهندس فحوصاته فقط، المشرف يرى كل الفحوصات في فريقه، الإدارة ترى الكل
        """
        try:
            query = db.query(InspectionV2)
            
            # تطبيق RBAC
            if user_role == "engineer":
                query = query.filter(InspectionV2.inspector_id == user_id)
            elif user_role == "supervisor":
                # المشرف يرى الفحوصات التي يشرف عليها أو فحوصات فريقه
                query = query.filter(
                    or_(
                        InspectionV2.supervisor_id == user_id,
                        # أو يمكن إضافة منطق إضافي هنا
                    )
                )
            # الإدارة ترى الكل
            
            # تطبيق المرشحات
            if status:
                query = query.filter(InspectionV2.status == status)
            
            if customer_id:
                query = query.filter(InspectionV2.customer_id == customer_id)
            
            # الحصول على العدد الكلي
            total = query.count()
            
            # تطبيق الحد والتجاوز
            inspections = query.order_by(
                desc(InspectionV2.created_at)
            ).offset(skip).limit(limit).all()
            
            return inspections, total
        except Exception as e:
            logger.error(f"Error listing inspections: {str(e)}")
            raise
    
    @staticmethod
    def update_inspection(
        db: Session,
        inspection_id: int,
        updated_by_id: int,
        change_reason: Optional[str] = None,
        **kwargs
    ) -> InspectionV2:
        """تحديث بيانات الفحص مع تسجيل التاريخ"""
        try:
            inspection = db.query(InspectionV2).filter(
                InspectionV2.id == inspection_id
            ).first()
            
            if not inspection:
                raise ValueError("Inspection not found")
            
            # حفظ القيم القديمة
            old_values = {}
            for key, value in kwargs.items():
                if hasattr(inspection, key):
                    old_values[key] = getattr(inspection, key)
                    setattr(inspection, key, value)
            
            inspection.updated_at = datetime.now()
            inspection.last_modified_by_id = updated_by_id
            
            # تسجيل التاريخ
            history = InspectionHistory(
                inspection_id=inspection_id,
                action="updated",
                old_values=old_values,
                new_values=kwargs,
                changed_by_id=updated_by_id,
                change_reason=change_reason
            )
            db.add(history)
            db.commit()
            db.refresh(inspection)
            logger.info(f"Updated inspection: {inspection_id}")
            return inspection
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating inspection: {str(e)}")
            raise
    
    @staticmethod
    def update_inspection_status(
        db: Session,
        inspection_id: int,
        new_status: InspectionStatus,
        updated_by_id: int,
        reason: Optional[str] = None
    ) -> InspectionV2:
        """تحديث حالة الفحص مع التسجيل"""
        try:
            inspection = db.query(InspectionV2).filter(
                InspectionV2.id == inspection_id
            ).first()
            
            if not inspection:
                raise ValueError("Inspection not found")
            
            old_status = inspection.status
            inspection.status = new_status
            inspection.updated_at = datetime.now()
            inspection.last_modified_by_id = updated_by_id
            
            # تحديث الطوابع الزمنية حسب الحالة
            if new_status == InspectionStatus.IN_PROGRESS:
                inspection.started_at = datetime.now()
            elif new_status == InspectionStatus.COMPLETED:
                inspection.completed_at = datetime.now()
            elif new_status == InspectionStatus.REVIEW:
                inspection.reviewed_at = datetime.now()
            elif new_status == InspectionStatus.TRANSFERRED_TO_SALES:
                inspection.transferred_at = datetime.now()
            
            # تسجيل التاريخ
            history = InspectionHistory(
                inspection_id=inspection_id,
                action="status_changed",
                old_values={"status": old_status.value},
                new_values={"status": new_status.value},
                changed_by_id=updated_by_id,
                change_reason=reason
            )
            db.add(history)
            db.commit()
            db.refresh(inspection)
            logger.info(f"Updated inspection status: {inspection_code} -> {new_status}")
            return inspection
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating inspection status: {str(e)}")
            raise
    
    @staticmethod
    def soft_delete_inspection(
        db: Session,
        inspection_id: int,
        deleted_by_id: int,
        reason: str
    ) -> InspectionV2:
        """حذف ناعم للفحص (تسجيل في السجل)"""
        try:
            inspection = db.query(InspectionV2).filter(
                InspectionV2.id == inspection_id
            ).first()
            
            if not inspection:
                raise ValueError("Inspection not found")
            
            # إضافة حقل is_deleted (يجب إضافته إلى Model)
            inspection.updated_at = datetime.now()
            inspection.last_modified_by_id = deleted_by_id
            
            history = InspectionHistory(
                inspection_id=inspection_id,
                action="deleted",
                changed_by_id=deleted_by_id,
                change_reason=reason
            )
            db.add(history)
            db.commit()
            db.refresh(inspection)
            logger.info(f"Soft deleted inspection: {inspection_id}")
            return inspection
        except Exception as e:
            db.rollback()
            logger.error(f"Error deleting inspection: {str(e)}")
            raise

# =========================================================================
# Attachment Operations
# =========================================================================

class AttachmentsCRUD:
    """عمليات إدارة المرفقات"""
    
    @staticmethod
    def add_attachment(
        db: Session,
        inspection_id: int,
        file_name: str,
        file_path: str,
        uploaded_by_id: int,
        **kwargs
    ) -> InspectionAttachment:
        """إضافة مرفق جديد"""
        try:
            attachment = InspectionAttachment(
                inspection_id=inspection_id,
                file_name=file_name,
                file_path=file_path,
                uploaded_by_id=uploaded_by_id,
                **kwargs
            )
            db.add(attachment)
            db.commit()
            db.refresh(attachment)
            logger.info(f"Added attachment: {file_name}")
            return attachment
        except Exception as e:
            db.rollback()
            logger.error(f"Error adding attachment: {str(e)}")
            raise
    
    @staticmethod
    def get_inspection_attachments(
        db: Session,
        inspection_id: int
    ) -> List[InspectionAttachment]:
        """الحصول على مرفقات الفحص"""
        return db.query(InspectionAttachment).filter(
            InspectionAttachment.inspection_id == inspection_id
        ).all()
    
    @staticmethod
    def delete_attachment(db: Session, attachment_id: int) -> bool:
        """حذف مرفق"""
        try:
            attachment = db.query(InspectionAttachment).filter(
                InspectionAttachment.id == attachment_id
            ).first()
            
            if not attachment:
                raise ValueError("Attachment not found")
            
            db.delete(attachment)
            db.commit()
            logger.info(f"Deleted attachment: {attachment_id}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error deleting attachment: {str(e)}")
            raise

# =========================================================================
# Problems Operations
# =========================================================================

class ProblemsCRUD:
    """عمليات إدارة المشاكل المكتشفة"""
    
    @staticmethod
    def add_problem(
        db: Session,
        inspection_id: int,
        problem_category_id: int,
        title_ar: str,
        title_en: str,
        **kwargs
    ) -> InspectionProblem:
        """إضافة مشكلة مكتشفة"""
        try:
            problem = InspectionProblem(
                inspection_id=inspection_id,
                problem_category_id=problem_category_id,
                title_ar=title_ar,
                title_en=title_en,
                **kwargs
            )
            db.add(problem)
            db.commit()
            db.refresh(problem)
            logger.info(f"Added problem to inspection: {inspection_id}")
            return problem
        except Exception as e:
            db.rollback()
            logger.error(f"Error adding problem: {str(e)}")
            raise
    
    @staticmethod
    def get_inspection_problems(
        db: Session,
        inspection_id: int
    ) -> List[InspectionProblem]:
        """الحصول على مشاكل الفحص"""
        return db.query(InspectionProblem).filter(
            InspectionProblem.inspection_id == inspection_id
        ).all()

# =========================================================================
# Recommended Services Operations
# =========================================================================

class RecommendedServicesCRUD:
    """عمليات إدارة الخدمات المقترحة"""
    
    @staticmethod
    def add_recommended_service(
        db: Session,
        inspection_id: int,
        service_id: int,
        quantity: int,
        unit_price: Decimal,
        **kwargs
    ) -> InspectionRecommendedService:
        """إضافة خدمة مقترحة"""
        try:
            total_price = quantity * unit_price
            service = InspectionRecommendedService(
                inspection_id=inspection_id,
                service_id=service_id,
                quantity=quantity,
                unit_price=unit_price,
                total_price=total_price,
                **kwargs
            )
            db.add(service)
            db.commit()
            db.refresh(service)
            logger.info(f"Added recommended service to inspection: {inspection_id}")
            return service
        except Exception as e:
            db.rollback()
            logger.error(f"Error adding recommended service: {str(e)}")
            raise
    
    @staticmethod
    def get_inspection_recommended_services(
        db: Session,
        inspection_id: int
    ) -> List[InspectionRecommendedService]:
        """الحصول على الخدمات المقترحة"""
        return db.query(InspectionRecommendedService).filter(
            InspectionRecommendedService.inspection_id == inspection_id
        ).all()
    
    @staticmethod
    def get_total_recommended_cost(db: Session, inspection_id: int) -> Decimal:
        """حساب إجمالي تكلفة الخدمات المقترحة"""
        result = db.query(func.sum(InspectionRecommendedService.total_price)).filter(
            InspectionRecommendedService.inspection_id == inspection_id
        ).scalar()
        return result or Decimal(0)

# =========================================================================
# Rating Operations
# =========================================================================

class RatingsCRUD:
    """عمليات إدارة التقييمات"""
    
    @staticmethod
    def add_rating(
        db: Session,
        inspection_id: int,
        rated_by_id: int,
        **kwargs
    ) -> InspectionRating:
        """إضافة تقييم"""
        try:
            rating = InspectionRating(
                inspection_id=inspection_id,
                rated_by_id=rated_by_id,
                **kwargs
            )
            db.add(rating)
            db.commit()
            db.refresh(rating)
            logger.info(f"Added rating to inspection: {inspection_id}")
            return rating
        except Exception as e:
            db.rollback()
            logger.error(f"Error adding rating: {str(e)}")
            raise
    
    @staticmethod
    def get_inspection_ratings(
        db: Session,
        inspection_id: int
    ) -> List[InspectionRating]:
        """الحصول على تقييمات الفحص"""
        return db.query(InspectionRating).filter(
            InspectionRating.inspection_id == inspection_id
        ).all()

# =========================================================================
# Statistics Operations
# =========================================================================

class StatisticsCRUD:
    """عمليات الإحصائيات"""
    
    @staticmethod
    def get_inspector_statistics(
        db: Session,
        inspector_id: int
    ) -> Dict[str, Any]:
        """إحصائيات المهندس"""
        inspections = db.query(InspectionV2).filter(
            InspectionV2.inspector_id == inspector_id
        ).all()
        
        return {
            "total_inspections": len(inspections),
            "completed_count": len([i for i in inspections if i.status == InspectionStatus.COMPLETED]),
            "in_progress_count": len([i for i in inspections if i.status == InspectionStatus.IN_PROGRESS]),
            "avg_rating": db.query(func.avg(InspectionRating.overall_rating)).filter(
                InspectionV2.inspector_id == inspector_id,
                InspectionRating.inspection_id == InspectionV2.id
            ).scalar() or 0
        }
    
    @staticmethod
    def get_daily_statistics(db: Session, date: str) -> Dict[str, Any]:
        """إحصائيات يومية"""
        from datetime import datetime as dt
        date_obj = dt.strptime(date, "%Y-%m-%d")
        
        inspections = db.query(InspectionV2).filter(
            func.date(InspectionV2.created_at) == date_obj.date()
        ).all()
        
        return {
            "date": date,
            "total_inspections": len(inspections),
            "completed": len([i for i in inspections if i.status == InspectionStatus.COMPLETED]),
            "in_progress": len([i for i in inspections if i.status == InspectionStatus.IN_PROGRESS]),
            "total_cost": sum([i.estimated_cost or 0 for i in inspections])
        }