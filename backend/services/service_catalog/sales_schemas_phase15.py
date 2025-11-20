# ============================================================================
# PHASE 15: SALES MANAGEMENT SCHEMAS
# Pydantic validation and response models
# ============================================================================

from pydantic import BaseModel, Field, validator
from typing import List, Optional, Dict, Any
from datetime import datetime, date
from decimal import Decimal
from enum import Enum


# ============================================================================
# ENUMS FOR VALIDATION
# ============================================================================

class DiscountTypeEnum(str, Enum):
    percentage = "percentage"
    fixed_amount = "fixed_amount"
    tiered = "tiered"


class SaleStatusEnum(str, Enum):
    pending = "pending"
    confirmed = "confirmed"
    in_progress = "in_progress"
    delivered = "delivered"
    canceled = "canceled"
    on_hold = "on_hold"


class PaymentStatusEnum(str, Enum):
    unpaid = "unpaid"
    partial = "partial"
    paid = "paid"


class TransactionStatusEnum(str, Enum):
    pending = "pending"
    processing = "processing"
    completed = "completed"
    failed = "failed"
    refunded = "refunded"


class PipelineStageEnum(str, Enum):
    lead = "lead"
    qualified = "qualified"
    negotiation = "negotiation"
    proposal = "proposal"
    closed_won = "closed_won"
    closed_lost = "closed_lost"


class SalePriorityEnum(str, Enum):
    low = "low"
    normal = "normal"
    high = "high"
    urgent = "urgent"


# ============================================================================
# DISCOUNT SCHEMAS
# ============================================================================

class DiscountTierSchema(BaseModel):
    id: int
    min_quantity: Optional[int]
    min_amount: Optional[Decimal]
    discount_value: Decimal
    is_percentage: bool
    
    class Config:
        from_attributes = True


class DiscountCodeCreateRequest(BaseModel):
    code: str = Field(..., min_length=2, max_length=50)
    discount_type: DiscountTypeEnum
    discount_value: Decimal = Field(..., gt=0)
    description_ar: Optional[str]
    description_en: Optional[str]
    start_date: datetime
    expiry_date: datetime
    max_uses: Optional[int]
    min_purchase_amount: Optional[Decimal]
    max_discount_amount: Optional[Decimal]
    applicable_roles: Optional[List[str]]
    applicable_services: Optional[List[int]]
    applicable_customers: Optional[List[int]]
    
    @validator('expiry_date')
    def validate_date_range(cls, v, values):
        if 'start_date' in values and v <= values['start_date']:
            raise ValueError('Expiry date must be after start date')
        return v


class DiscountCodeResponse(BaseModel):
    id: int
    code: str
    discount_type: DiscountTypeEnum
    discount_value: Decimal
    description_ar: Optional[str]
    description_en: Optional[str]
    is_active: bool
    current_uses: int
    max_uses: Optional[int]
    start_date: datetime
    expiry_date: datetime
    discount_tiers: List[DiscountTierSchema] = []
    
    class Config:
        from_attributes = True


class ApplyDiscountRequest(BaseModel):
    discount_code: str = Field(..., min_length=2)
    amount: Optional[Decimal]
    quantity: Optional[int] = 1


class DiscountCalculationResponse(BaseModel):
    discount_code: str
    discount_type: DiscountTypeEnum
    discount_amount: Decimal
    percentage: Decimal
    max_discount: Optional[Decimal]
    final_amount: Decimal


# ============================================================================
# PAYMENT SCHEMAS
# ============================================================================

class PaymentMethodResponse(BaseModel):
    id: int
    method_name_ar: str
    method_name_en: str
    method_code: str
    description: Optional[str]
    is_active: bool
    requires_gateway: bool
    transaction_fee_percentage: Decimal
    processing_time_hours: Optional[int]
    
    class Config:
        from_attributes = True


class InstallmentPlanResponse(BaseModel):
    id: int
    plan_name_ar: str
    plan_name_en: str
    number_of_installments: int
    interest_rate: Decimal
    early_payment_discount: Decimal
    minimum_amount: Optional[Decimal]
    maximum_amount: Optional[Decimal]
    is_active: bool
    
    class Config:
        from_attributes = True


class PaymentTransactionCreateRequest(BaseModel):
    payment_method_id: int
    amount: Decimal = Field(..., gt=0)
    transaction_id: Optional[str]
    reference_number: Optional[str]
    notes: Optional[str]
    gateway_response: Optional[Dict[str, Any]]


class PaymentTransactionResponse(BaseModel):
    id: int
    sales_order_id: int
    transaction_id: Optional[str]
    payment_method: Optional[PaymentMethodResponse]
    amount: Decimal
    transaction_fee: Decimal
    transaction_status: TransactionStatusEnum
    payment_date: Optional[datetime]
    reference_number: Optional[str]
    created_at: datetime
    
    class Config:
        from_attributes = True


class InstallmentPaymentResponse(BaseModel):
    id: int
    installment_number: int
    due_date: date
    amount: Decimal
    paid_amount: Decimal
    payment_status: str
    payment_date: Optional[datetime]
    
    class Config:
        from_attributes = True


# ============================================================================
# SALES ORDER SCHEMAS
# ============================================================================

class SalesOrderItemCreateRequest(BaseModel):
    service_id: int
    quantity: int = Field(default=1, gt=0)
    unit_price: Decimal = Field(..., gt=0)
    description: Optional[str]


class SalesOrderItemResponse(BaseModel):
    id: int
    service_id: int
    quantity: int
    unit_price: Decimal
    total_price: Decimal
    
    class Config:
        from_attributes = True


class SalesOrderCreateRequest(BaseModel):
    customer_id: int
    service_id: int
    base_price: Decimal = Field(..., gt=0)
    engineer_id: Optional[int]
    discount_code_id: Optional[int]
    payment_method_id: Optional[int]
    installment_plan_id: Optional[int]
    sale_priority: Optional[SalePriorityEnum] = "normal"
    description_ar: Optional[str]
    description_en: Optional[str]
    notes: Optional[str]
    delivery_date: Optional[date]
    items: Optional[List[SalesOrderItemCreateRequest]] = []


class SalesOrderUpdateRequest(BaseModel):
    engineer_id: Optional[int]
    sale_status: Optional[SaleStatusEnum]
    sale_priority: Optional[SalePriorityEnum]
    notes: Optional[str]
    delivery_date: Optional[date]


class SalesOrderResponse(BaseModel):
    id: int
    order_number: str
    customer_id: int
    service_id: int
    engineer_id: Optional[int]
    base_price: Decimal
    discount_amount: Decimal
    discount_percentage: Decimal
    tax_amount: Decimal
    final_amount: Decimal
    sale_status: SaleStatusEnum
    sale_priority: SalePriorityEnum
    payment_status: PaymentStatusEnum
    total_paid: Decimal
    description_ar: Optional[str]
    description_en: Optional[str]
    delivery_date: Optional[date]
    completed_date: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    items: List[SalesOrderItemResponse] = []
    
    class Config:
        from_attributes = True


class SalesOrderDetailResponse(SalesOrderResponse):
    payment_transactions: List[PaymentTransactionResponse] = []
    installment_payments: List[InstallmentPaymentResponse] = []
    activity_logs: Optional[List[Dict[str, Any]]] = []


class CancelOrderRequest(BaseModel):
    reason: Optional[str]


class SalesOrderFilterRequest(BaseModel):
    customer_id: Optional[int]
    service_id: Optional[int]
    engineer_id: Optional[int]
    sale_status: Optional[SaleStatusEnum]
    payment_status: Optional[PaymentStatusEnum]
    start_date: Optional[datetime]
    end_date: Optional[datetime]
    skip: int = 0
    limit: int = 50


# ============================================================================
# ANALYTICS SCHEMAS
# ============================================================================

class SalesSummaryResponse(BaseModel):
    total_orders: int
    total_revenue: float
    total_paid: float
    total_discount: float
    pending_payment: float
    average_order_value: float
    completed_orders: int
    canceled_orders: int
    conversion_rate: Optional[float]
    date_range: str


class EngineerSalesStatisticsResponse(BaseModel):
    engineer_id: int
    total_orders: int
    total_revenue: Decimal
    total_paid: Decimal
    average_order_value: Decimal
    completion_rate: float


class ServiceSalesStatisticsResponse(BaseModel):
    service_id: int
    total_orders: int
    total_revenue: Decimal
    average_order_value: Decimal
    top_engineer: Optional[int]


class DailySalesMetricsResponse(BaseModel):
    metric_date: date
    total_sales_orders: int
    total_revenue: Decimal
    total_discount_given: Decimal
    total_payment_collected: Decimal
    completed_orders: int
    canceled_orders: int
    average_order_value: Decimal
    conversion_rate: Decimal
    
    class Config:
        from_attributes = True


class SalesMetricsFilterRequest(BaseModel):
    start_date: Optional[date]
    end_date: Optional[date]
    engineer_id: Optional[int]
    service_id: Optional[int]


# ============================================================================
# SALES PIPELINE SCHEMAS
# ============================================================================

class SalesPipelineCreateRequest(BaseModel):
    customer_id: int
    service_id: int
    estimated_value: Optional[Decimal]
    probability_percentage: Optional[float] = 10
    next_followup_date: Optional[date]
    notes: Optional[str]


class SalesPipelineUpdateRequest(BaseModel):
    pipeline_stage: PipelineStageEnum
    probability_percentage: Optional[float]
    next_followup_date: Optional[date]
    notes: Optional[str]


class SalesPipelineResponse(BaseModel):
    id: int
    customer_id: int
    service_id: int
    pipeline_stage: PipelineStageEnum
    estimated_value: Optional[Decimal]
    probability_percentage: Optional[float]
    next_followup_date: Optional[date]
    notes: Optional[str]
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


# ============================================================================
# ERROR RESPONSE SCHEMAS
# ============================================================================

class ErrorResponse(BaseModel):
    error_code: str
    message_en: str
    message_ar: str
    details: Optional[Dict[str, Any]]
    timestamp: datetime = Field(default_factory=datetime.utcnow)


class ValidationErrorResponse(ErrorResponse):
    field_errors: Dict[str, List[str]]


# ============================================================================
# RESPONSE WRAPPER SCHEMAS
# ============================================================================

class PaginatedResponse(BaseModel):
    items: List[Any]
    total: int
    skip: int
    limit: int
    has_more: bool
    
    class Config:
        from_attributes = True


class ApiResponse(BaseModel):
    success: bool
    message: Optional[str]
    data: Optional[Any]
    timestamp: datetime = Field(default_factory=datetime.utcnow)


# ============================================================================
# END OF PHASE 15 SCHEMAS
# ============================================================================