# ============================================================================
# PHASE 15: SALES MANAGEMENT ENDPOINTS
# RESTful API endpoints for sales management
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import date, datetime
from decimal import Decimal

from sales_models_phase15 import (
    SalesOrder, DiscountCode, PaymentTransaction, PaymentMethod,
    InstallmentPlan, SalesMetrics
)
from sales_crud_phase15 import (
    DiscountCRUD, PaymentMethodCRUD, InstallmentPlanCRUD,
    SalesOrderCRUD, PaymentTransactionCRUD, InstallmentPaymentCRUD,
    AnalyticsCRUD, SalesPipelineCRUD
)
from sales_schemas_phase15 import (
    DiscountCodeCreateRequest, DiscountCodeResponse, ApplyDiscountRequest,
    DiscountCalculationResponse, SalesOrderCreateRequest, SalesOrderUpdateRequest,
    SalesOrderResponse, SalesOrderDetailResponse, CancelOrderRequest,
    PaymentTransactionCreateRequest, PaymentTransactionResponse,
    SalesOrderFilterRequest, SalesSummaryResponse, 
    DailySalesMetricsResponse, SalesPipelineCreateRequest,
    SalesPipelineUpdateRequest, SalesPipelineResponse,
    InstallmentPaymentResponse, PaymentMethodResponse,
    InstallmentPlanResponse
)

# ============================================================================
# ROUTER SETUP
# ============================================================================

router = APIRouter(prefix="/api/v1/sales", tags=["sales"])

# Dependency for database session (placeholder)
def get_db():
    """Get database session - implement based on your setup"""
    pass


# RBAC dependency (placeholder)
def get_current_user(db: Session = Depends(get_db)):
    """Get current authenticated user with RBAC checks"""
    pass


def require_permission(permission: str):
    """Decorator for permission checking"""
    async def permission_checker(user = Depends(get_current_user)):
        if not user or permission not in user.permissions:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail={
                    "error_code": "PERMISSION_DENIED",
                    "message_en": "You don't have permission to perform this action",
                    "message_ar": "ليس لديك صلاحية للقيام بهذا الإجراء"
                }
            )
        return user
    return permission_checker


# ============================================================================
# DISCOUNT ENDPOINTS
# ============================================================================

@router.post("/discounts", response_model=DiscountCodeResponse, status_code=status.HTTP_201_CREATED)
async def create_discount_code(
    request: DiscountCodeCreateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("discount_create"))
):
    """Create a new discount code (Admin only)"""
    try:
        discount = DiscountCRUD.create_discount_code(
            db,
            code=request.code,
            discount_type=request.discount_type.value,
            discount_value=request.discount_value,
            start_date=request.start_date,
            expiry_date=request.expiry_date,
            created_by=user.id,
            description_ar=request.description_ar,
            description_en=request.description_en,
            max_uses=request.max_uses,
            min_purchase_amount=request.min_purchase_amount,
            max_discount_amount=request.max_discount_amount,
            applicable_roles=request.applicable_roles,
            applicable_services=request.applicable_services,
            applicable_customers=request.applicable_customers,
        )
        return discount
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "DISCOUNT_CREATE_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في إنشاء الخصم: {str(e)}"
            }
        )


@router.get("/discounts/code/{code}", response_model=DiscountCodeResponse)
async def get_discount_by_code(
    code: str,
    db: Session = Depends(get_db)
):
    """Get discount code details"""
    discount = DiscountCRUD.get_active_discount_by_code(db, code)
    if not discount:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error_code": "DISCOUNT_NOT_FOUND",
                "message_en": "Discount code not found or expired",
                "message_ar": "رمز الخصم غير موجود أو انتهت صلاحيته"
            }
        )
    return discount


@router.post("/discounts/apply", response_model=DiscountCalculationResponse)
async def apply_discount(
    request: ApplyDiscountRequest,
    db: Session = Depends(get_db)
):
    """Apply discount and calculate final amount"""
    try:
        discount = DiscountCRUD.get_active_discount_by_code(db, request.discount_code)
        
        if not discount:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail={
                    "error_code": "DISCOUNT_NOT_FOUND",
                    "message_en": "Discount code not found or expired",
                    "message_ar": "رمز الخصم غير موجود أو انتهت صلاحيته"
                }
            )
        
        # Calculate discount amount
        discount_amount = Decimal(0)
        base_amount = request.amount or Decimal(0)
        
        if discount.discount_type == 'percentage':
            discount_amount = (base_amount * discount.discount_value) / 100
        elif discount.discount_type == 'fixed_amount':
            discount_amount = discount.discount_value
        
        if discount.max_discount_amount:
            discount_amount = min(discount_amount, discount.max_discount_amount)
        
        percentage = (discount_amount / base_amount * 100) if base_amount else Decimal(0)
        final_amount = base_amount - discount_amount
        
        return DiscountCalculationResponse(
            discount_code=discount.code,
            discount_type=discount.discount_type,
            discount_amount=discount_amount,
            percentage=percentage,
            max_discount=discount.max_discount_amount,
            final_amount=final_amount
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "DISCOUNT_APPLY_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في تطبيق الخصم: {str(e)}"
            }
        )


@router.get("/discounts", response_model=List[DiscountCodeResponse])
async def get_available_discounts(
    db: Session = Depends(get_db),
    user = Depends(get_current_user)
):
    """Get all available discount codes for current user"""
    discounts = DiscountCRUD.get_valid_discounts(db, user.id)
    return discounts


# ============================================================================
# PAYMENT METHOD ENDPOINTS
# ============================================================================

@router.get("/payment-methods", response_model=List[PaymentMethodResponse])
async def get_payment_methods(db: Session = Depends(get_db)):
    """Get all active payment methods"""
    methods = PaymentMethodCRUD.get_active_methods(db)
    return methods


@router.get("/installment-plans", response_model=List[InstallmentPlanResponse])
async def get_installment_plans(db: Session = Depends(get_db)):
    """Get all active installment plans"""
    plans = InstallmentPlanCRUD.get_active_plans(db)
    return plans


# ============================================================================
# SALES ORDER ENDPOINTS
# ============================================================================

@router.post("/orders", response_model=SalesOrderResponse, status_code=status.HTTP_201_CREATED)
async def create_sales_order(
    request: SalesOrderCreateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_create"))
):
    """Create a new sales order"""
    try:
        order = SalesOrderCRUD.create_order(
            db,
            customer_id=request.customer_id,
            service_id=request.service_id,
            base_price=request.base_price,
            created_by=user.id,
            engineer_id=request.engineer_id,
            discount_code_id=request.discount_code_id,
            payment_method_id=request.payment_method_id,
            installment_plan_id=request.installment_plan_id,
            sale_priority=request.sale_priority.value if request.sale_priority else 'normal',
            description_ar=request.description_ar,
            description_en=request.description_en,
            notes=request.notes,
            delivery_date=request.delivery_date,
        )
        
        # Create installment schedule if needed
        if request.installment_plan_id:
            InstallmentPaymentCRUD.create_installment_schedule(
                db, order.id, request.installment_plan_id
            )
        
        return order
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ORDER_CREATE_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في إنشاء الطلب: {str(e)}"
            }
        )


@router.get("/orders/{order_id}", response_model=SalesOrderDetailResponse)
async def get_sales_order(
    order_id: int,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view"))
):
    """Get sales order details"""
    order = SalesOrderCRUD.get_order_by_id(db, order_id)
    if not order:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error_code": "ORDER_NOT_FOUND",
                "message_en": "Sales order not found",
                "message_ar": "الطلب غير موجود"
            }
        )
    return order


@router.get("/orders", response_model=dict)
async def list_sales_orders(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    customer_id: Optional[int] = None,
    service_id: Optional[int] = None,
    engineer_id: Optional[int] = None,
    sale_status: Optional[str] = None,
    payment_status: Optional[str] = None,
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view"))
):
    """List sales orders with filters and pagination"""
    try:
        filters = {
            'customer_id': customer_id,
            'service_id': service_id,
            'engineer_id': engineer_id,
            'sale_status': sale_status,
            'payment_status': payment_status,
            'start_date': start_date,
            'end_date': end_date,
        }
        
        orders, total = SalesOrderCRUD.get_orders_paginated(db, skip, limit, **filters)
        
        return {
            "items": orders,
            "total": total,
            "skip": skip,
            "limit": limit,
            "has_more": skip + limit < total
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ORDER_LIST_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في جلب الطلبات: {str(e)}"
            }
        )


@router.put("/orders/{order_id}", response_model=SalesOrderResponse)
async def update_sales_order(
    order_id: int,
    request: SalesOrderUpdateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_update"))
):
    """Update a sales order"""
    try:
        update_data = {}
        if request.engineer_id is not None:
            update_data['engineer_id'] = request.engineer_id
        if request.sale_status is not None:
            update_data['sale_status'] = request.sale_status.value
        if request.sale_priority is not None:
            update_data['sale_priority'] = request.sale_priority.value
        if request.notes is not None:
            update_data['notes'] = request.notes
        if request.delivery_date is not None:
            update_data['delivery_date'] = request.delivery_date
        
        order = SalesOrderCRUD.update_order(db, order_id, user.id, **update_data)
        return order
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error_code": "ORDER_NOT_FOUND",
                "message_en": str(e),
                "message_ar": "الطلب غير موجود"
            }
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ORDER_UPDATE_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في تحديث الطلب: {str(e)}"
            }
        )


@router.post("/orders/{order_id}/cancel", response_model=SalesOrderResponse)
async def cancel_sales_order(
    order_id: int,
    request: CancelOrderRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_delete"))
):
    """Cancel a sales order"""
    try:
        order = SalesOrderCRUD.cancel_order(db, order_id, user.id, request.reason)
        return order
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error_code": "ORDER_NOT_FOUND",
                "message_en": str(e),
                "message_ar": "الطلب غير موجود"
            }
        )


# ============================================================================
# PAYMENT ENDPOINTS
# ============================================================================

@router.post("/orders/{order_id}/payments", response_model=PaymentTransactionResponse)
async def record_payment(
    order_id: int,
    request: PaymentTransactionCreateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("payment_create"))
):
    """Record a payment transaction"""
    try:
        transaction = PaymentTransactionCRUD.record_payment(
            db,
            order_id,
            request.payment_method_id,
            request.amount,
            transaction_id=request.transaction_id,
            reference_number=request.reference_number,
            gateway_response=request.gateway_response,
            notes=request.notes,
        )
        return transaction
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={
                "error_code": "ORDER_NOT_FOUND",
                "message_en": str(e),
                "message_ar": "الطلب غير موجود"
            }
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "PAYMENT_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في تسجيل الدفع: {str(e)}"
            }
        )


@router.get("/orders/{order_id}/payments", response_model=List[PaymentTransactionResponse])
async def get_order_payments(
    order_id: int,
    db: Session = Depends(get_db),
    user = Depends(require_permission("payment_view"))
):
    """Get all payments for an order"""
    transactions = PaymentTransactionCRUD.get_transactions_for_order(db, order_id)
    return transactions


@router.get("/orders/{order_id}/installments", response_model=List[InstallmentPaymentResponse])
async def get_installment_schedule(
    order_id: int,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view"))
):
    """Get installment payment schedule"""
    payments = InstallmentPaymentCRUD.get_pending_installments(db, order_id)
    return payments


# ============================================================================
# ANALYTICS ENDPOINTS
# ============================================================================

@router.get("/analytics/summary", response_model=SalesSummaryResponse)
async def get_sales_summary(
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view_analytics"))
):
    """Get sales summary"""
    try:
        summary = AnalyticsCRUD.get_sales_summary(db, start_date, end_date)
        return {
            **summary,
            "date_range": f"{start_date} to {end_date}" if start_date and end_date else "All time"
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ANALYTICS_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في جلب التحليلات: {str(e)}"
            }
        )


@router.get("/analytics/daily-metrics", response_model=List[DailySalesMetricsResponse])
async def get_daily_metrics(
    start_date: date,
    end_date: date,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view_analytics"))
):
    """Get daily sales metrics"""
    try:
        metrics = db.query(SalesMetrics).filter(
            SalesMetrics.metric_date.between(start_date, end_date)
        ).all()
        return metrics
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "METRICS_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في جلب المقاييس: {str(e)}"
            }
        )


@router.get("/analytics/by-engineer")
async def get_engineer_statistics(
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view_analytics"))
):
    """Get sales statistics by engineer"""
    try:
        stats = AnalyticsCRUD.get_sales_by_engineer(db, start_date, end_date)
        return {
            "data": stats,
            "total_engineers": len(stats)
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ANALYTICS_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في التحليل: {str(e)}"
            }
        )


@router.get("/analytics/by-service")
async def get_service_statistics(
    start_date: Optional[date] = None,
    end_date: Optional[date] = None,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_view_analytics"))
):
    """Get sales statistics by service"""
    try:
        stats = AnalyticsCRUD.get_sales_by_service(db, start_date, end_date)
        return {
            "data": stats,
            "total_services": len(stats)
        }
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "ANALYTICS_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في التحليل: {str(e)}"
            }
        )


# ============================================================================
# SALES PIPELINE ENDPOINTS
# ============================================================================

@router.post("/pipeline", response_model=SalesPipelineResponse, status_code=status.HTTP_201_CREATED)
async def create_pipeline_opportunity(
    request: SalesPipelineCreateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_create"))
):
    """Create a new sales opportunity"""
    try:
        pipeline = SalesPipelineCRUD.create_opportunity(
            db,
            customer_id=request.customer_id,
            service_id=request.service_id,
            created_by=user.id,
            estimated_value=request.estimated_value,
            probability_percentage=request.probability_percentage,
            next_followup_date=request.next_followup_date,
            notes=request.notes,
        )
        return pipeline
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "PIPELINE_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في إنشاء الفرصة: {str(e)}"
            }
        )


@router.put("/pipeline/{pipeline_id}", response_model=SalesPipelineResponse)
async def update_pipeline_stage(
    pipeline_id: int,
    request: SalesPipelineUpdateRequest,
    db: Session = Depends(get_db),
    user = Depends(require_permission("sales_update"))
):
    """Update pipeline stage"""
    try:
        pipeline = SalesPipelineCRUD.update_stage(db, pipeline_id, request.pipeline_stage.value)
        return pipeline
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={
                "error_code": "PIPELINE_ERROR",
                "message_en": str(e),
                "message_ar": f"خطأ في تحديث المرحلة: {str(e)}"
            }
        )


# ============================================================================
# HEALTH CHECK
# ============================================================================

@router.get("/health")
async def health_check():
    """Sales service health check"""
    return {
        "status": "healthy",
        "service": "Sales Management Service Phase 15",
        "timestamp": datetime.utcnow().isoformat()
    }


# ============================================================================
# END OF PHASE 15 ENDPOINTS
# ============================================================================