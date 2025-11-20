# ============================================================================
# PHASE 15: SALES MANAGEMENT MODELS
# SQLAlchemy ORM Models for Sales, Discounts, Payments, and Analytics
# ============================================================================

from sqlalchemy import Column, Integer, String, Float, DateTime, Boolean, JSON, ARRAY, ForeignKey, Enum, Numeric, Date, Text
from sqlalchemy.orm import relationship
from sqlalchemy.ext.declarative import declarative_base
from datetime import datetime
import enum

Base = declarative_base()

# ============================================================================
# ENUMS
# ============================================================================

class DiscountType(str, enum.Enum):
    """Discount calculation types"""
    percentage = "percentage"
    fixed_amount = "fixed_amount"
    tiered = "tiered"


class SaleStatus(str, enum.Enum):
    """Sales order statuses"""
    pending = "pending"
    confirmed = "confirmed"
    in_progress = "in_progress"
    delivered = "delivered"
    canceled = "canceled"
    on_hold = "on_hold"


class PaymentStatus(str, enum.Enum):
    """Payment statuses"""
    unpaid = "unpaid"
    partial = "partial"
    paid = "paid"


class TransactionStatus(str, enum.Enum):
    """Payment transaction statuses"""
    pending = "pending"
    processing = "processing"
    completed = "completed"
    failed = "failed"
    refunded = "refunded"


class InstallmentPaymentStatus(str, enum.Enum):
    """Installment payment statuses"""
    pending = "pending"
    paid = "paid"
    overdue = "overdue"
    pardoned = "pardoned"


class PipelineStage(str, enum.Enum):
    """Sales pipeline stages"""
    lead = "lead"
    qualified = "qualified"
    negotiation = "negotiation"
    proposal = "proposal"
    closed_won = "closed_won"
    closed_lost = "closed_lost"


class SalePriority(str, enum.Enum):
    """Sales order priority levels"""
    low = "low"
    normal = "normal"
    high = "high"
    urgent = "urgent"


# ============================================================================
# DISCOUNT TABLES
# ============================================================================

class DiscountCode(Base):
    """Discount codes management"""
    __tablename__ = "discount_codes"
    
    id = Column(Integer, primary_key=True)
    code = Column(String(50), unique=True, nullable=False)
    description_ar = Column(Text, nullable=True)
    description_en = Column(Text, nullable=True)
    discount_type = Column(Enum(DiscountType), nullable=False)
    discount_value = Column(Numeric(10, 2), nullable=False)
    max_uses = Column(Integer, nullable=True)
    current_uses = Column(Integer, default=0)
    min_purchase_amount = Column(Numeric(15, 2), nullable=True)
    max_discount_amount = Column(Numeric(15, 2), nullable=True)
    applicable_roles = Column(ARRAY(String), default=['customer', 'engineer', 'sales'])
    applicable_services = Column(ARRAY(Integer), nullable=True)
    applicable_customers = Column(ARRAY(Integer), nullable=True)
    start_date = Column(DateTime, nullable=False)
    expiry_date = Column(DateTime, nullable=False)
    is_active = Column(Boolean, default=True)
    created_by = Column(Integer, ForeignKey('users.id'), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    discount_tiers = relationship("DiscountTier", back_populates="discount_code", cascade="all, delete-orphan")
    sales_orders = relationship("SalesOrder", back_populates="discount_code")
    
    def __repr__(self):
        return f"<DiscountCode {self.code}>"


class DiscountTier(Base):
    """Tiered discount configuration"""
    __tablename__ = "discount_tiers"
    
    id = Column(Integer, primary_key=True)
    discount_code_id = Column(Integer, ForeignKey('discount_codes.id'), nullable=False)
    min_quantity = Column(Integer, nullable=True)
    min_amount = Column(Numeric(15, 2), nullable=True)
    discount_value = Column(Numeric(10, 2), nullable=False)
    is_percentage = Column(Boolean, default=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    discount_code = relationship("DiscountCode", back_populates="discount_tiers")
    
    def __repr__(self):
        return f"<DiscountTier {self.id}>"


# ============================================================================
# PAYMENT TABLES
# ============================================================================

class PaymentMethod(Base):
    """Payment methods supported"""
    __tablename__ = "payment_methods"
    
    id = Column(Integer, primary_key=True)
    method_name_ar = Column(String(100), nullable=False)
    method_name_en = Column(String(100), nullable=False)
    method_code = Column(String(50), unique=True, nullable=False)
    description = Column(Text, nullable=True)
    is_active = Column(Boolean, default=True)
    requires_gateway = Column(Boolean, default=False)
    gateway_config = Column(JSON, nullable=True)
    transaction_fee_percentage = Column(Numeric(5, 2), default=0)
    processing_time_hours = Column(Integer, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    sales_orders = relationship("SalesOrder", back_populates="payment_method")
    payment_transactions = relationship("PaymentTransaction", back_populates="payment_method")
    
    def __repr__(self):
        return f"<PaymentMethod {self.method_code}>"


class InstallmentPlan(Base):
    """Installment payment plans"""
    __tablename__ = "installment_plans"
    
    id = Column(Integer, primary_key=True)
    plan_name_ar = Column(String(100), nullable=False)
    plan_name_en = Column(String(100), nullable=False)
    number_of_installments = Column(Integer, nullable=False)
    interest_rate = Column(Numeric(5, 2), default=0)
    minimum_amount = Column(Numeric(15, 2), nullable=True)
    maximum_amount = Column(Numeric(15, 2), nullable=True)
    early_payment_discount = Column(Numeric(5, 2), default=0)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    sales_orders = relationship("SalesOrder", back_populates="installment_plan")
    installment_payments = relationship("InstallmentPayment", back_populates="installment_plan")
    
    def __repr__(self):
        return f"<InstallmentPlan {self.plan_name_en}>"


# ============================================================================
# MAIN SALES TABLES
# ============================================================================

class SalesOrder(Base):
    """Main sales orders table"""
    __tablename__ = "sales_orders"
    
    id = Column(Integer, primary_key=True)
    order_number = Column(String(50), unique=True, nullable=False)
    customer_id = Column(Integer, ForeignKey('users.id'), nullable=False)
    service_id = Column(Integer, ForeignKey('services.id'), nullable=False)
    engineer_id = Column(Integer, ForeignKey('engineer_profiles.id'), nullable=True)
    
    sale_status = Column(Enum(SaleStatus), default=SaleStatus.pending)
    sale_priority = Column(Enum(SalePriority), default=SalePriority.normal)
    
    # Pricing
    base_price = Column(Numeric(15, 2), nullable=False)
    discount_code_id = Column(Integer, ForeignKey('discount_codes.id'), nullable=True)
    discount_amount = Column(Numeric(15, 2), default=0)
    discount_percentage = Column(Numeric(5, 2), default=0)
    tax_amount = Column(Numeric(15, 2), default=0)
    final_amount = Column(Numeric(15, 2), nullable=False)
    
    # Payment
    payment_status = Column(Enum(PaymentStatus), default=PaymentStatus.unpaid)
    payment_method_id = Column(Integer, ForeignKey('payment_methods.id'), nullable=True)
    installment_plan_id = Column(Integer, ForeignKey('installment_plans.id'), nullable=True)
    total_paid = Column(Numeric(15, 2), default=0)
    
    # Details
    description_ar = Column(Text, nullable=True)
    description_en = Column(Text, nullable=True)
    notes = Column(Text, nullable=True)
    delivery_date = Column(Date, nullable=True)
    completed_date = Column(DateTime, nullable=True)
    
    # Audit
    created_by = Column(Integer, ForeignKey('users.id'), nullable=False)
    updated_by = Column(Integer, ForeignKey('users.id'), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    customer = relationship("User", foreign_keys=[customer_id], backref="sales_orders_as_customer")
    service = relationship("Service", backref="sales_orders")
    discount_code = relationship("DiscountCode", back_populates="sales_orders")
    payment_method = relationship("PaymentMethod", back_populates="sales_orders")
    installment_plan = relationship("InstallmentPlan", back_populates="sales_orders")
    sales_order_items = relationship("SalesOrderItem", back_populates="sales_order", cascade="all, delete-orphan")
    payment_transactions = relationship("PaymentTransaction", back_populates="sales_order", cascade="all, delete-orphan")
    installment_payments = relationship("InstallmentPayment", back_populates="sales_order", cascade="all, delete-orphan")
    activity_logs = relationship("SalesActivityLog", back_populates="sales_order", cascade="all, delete-orphan")
    
    def __repr__(self):
        return f"<SalesOrder {self.order_number}>"


class SalesOrderItem(Base):
    """Individual items in a sales order"""
    __tablename__ = "sales_order_items"
    
    id = Column(Integer, primary_key=True)
    sales_order_id = Column(Integer, ForeignKey('sales_orders.id'), nullable=False)
    service_id = Column(Integer, ForeignKey('services.id'), nullable=False)
    quantity = Column(Integer, default=1)
    unit_price = Column(Numeric(15, 2), nullable=False)
    total_price = Column(Numeric(15, 2), nullable=False)
    description = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    sales_order = relationship("SalesOrder", back_populates="sales_order_items")
    service = relationship("Service", backref="order_items")
    
    def __repr__(self):
        return f"<SalesOrderItem {self.id}>"


class PaymentTransaction(Base):
    """Payment transaction history"""
    __tablename__ = "payment_transactions"
    
    id = Column(Integer, primary_key=True)
    sales_order_id = Column(Integer, ForeignKey('sales_orders.id'), nullable=False)
    transaction_id = Column(String(100), unique=True, nullable=True)
    payment_method_id = Column(Integer, ForeignKey('payment_methods.id'), nullable=False)
    amount = Column(Numeric(15, 2), nullable=False)
    transaction_fee = Column(Numeric(15, 2), default=0)
    transaction_status = Column(Enum(TransactionStatus), default=TransactionStatus.pending)
    payment_date = Column(DateTime, nullable=True)
    reference_number = Column(String(100), nullable=True)
    gateway_response = Column(JSON, nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    sales_order = relationship("SalesOrder", back_populates="payment_transactions")
    payment_method = relationship("PaymentMethod", back_populates="payment_transactions")
    
    def __repr__(self):
        return f"<PaymentTransaction {self.transaction_id}>"


class InstallmentPayment(Base):
    """Installment payment tracking"""
    __tablename__ = "installment_payments"
    
    id = Column(Integer, primary_key=True)
    sales_order_id = Column(Integer, ForeignKey('sales_orders.id'), nullable=False)
    installment_number = Column(Integer, nullable=False)
    due_date = Column(Date, nullable=False)
    amount = Column(Numeric(15, 2), nullable=False)
    paid_amount = Column(Numeric(15, 2), default=0)
    payment_status = Column(Enum(InstallmentPaymentStatus), default=InstallmentPaymentStatus.pending)
    payment_date = Column(DateTime, nullable=True)
    payment_transaction_id = Column(Integer, ForeignKey('payment_transactions.id'), nullable=True)
    notes = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    sales_order = relationship("SalesOrder", back_populates="installment_payments")
    installment_plan = relationship("InstallmentPlan", back_populates="installment_payments")
    payment_transaction = relationship("PaymentTransaction", foreign_keys=[payment_transaction_id])
    
    def __repr__(self):
        return f"<InstallmentPayment {self.id}>"


# ============================================================================
# ANALYTICS AND TRACKING TABLES
# ============================================================================

class SalesActivityLog(Base):
    """Sales order activity audit log"""
    __tablename__ = "sales_activity_logs"
    
    id = Column(Integer, primary_key=True)
    sales_order_id = Column(Integer, ForeignKey('sales_orders.id'), nullable=False)
    activity_type = Column(String(50), nullable=False)
    old_values = Column(JSON, nullable=True)
    new_values = Column(JSON, nullable=True)
    changed_by = Column(Integer, ForeignKey('users.id'), nullable=True)
    description = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    sales_order = relationship("SalesOrder", back_populates="activity_logs")
    changed_by_user = relationship("User", foreign_keys=[changed_by])
    
    def __repr__(self):
        return f"<SalesActivityLog {self.id}>"


class SalesMetrics(Base):
    """Daily sales performance metrics cache"""
    __tablename__ = "sales_metrics"
    
    id = Column(Integer, primary_key=True)
    metric_date = Column(Date, nullable=False, unique=True)
    total_sales_orders = Column(Integer, default=0)
    total_revenue = Column(Numeric(20, 2), default=0)
    total_discount_given = Column(Numeric(20, 2), default=0)
    total_payment_collected = Column(Numeric(20, 2), default=0)
    completed_orders = Column(Integer, default=0)
    canceled_orders = Column(Integer, default=0)
    average_order_value = Column(Numeric(15, 2), default=0)
    conversion_rate = Column(Numeric(5, 2), default=0)
    top_service_id = Column(Integer, nullable=True)
    top_engineer_id = Column(Integer, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    def __repr__(self):
        return f"<SalesMetrics {self.metric_date}>"


class SalesPipeline(Base):
    """Sales pipeline tracking"""
    __tablename__ = "sales_pipeline"
    
    id = Column(Integer, primary_key=True)
    customer_id = Column(Integer, ForeignKey('users.id'), nullable=False)
    service_id = Column(Integer, ForeignKey('services.id'), nullable=False)
    pipeline_stage = Column(Enum(PipelineStage), nullable=False)
    estimated_value = Column(Numeric(15, 2), nullable=True)
    probability_percentage = Column(Numeric(5, 2), nullable=True)
    next_followup_date = Column(Date, nullable=True)
    notes = Column(Text, nullable=True)
    created_by = Column(Integer, ForeignKey('users.id'), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    customer = relationship("User", foreign_keys=[customer_id], backref="pipeline_as_customer")
    service = relationship("Service", backref="pipeline_opportunities")
    created_by_user = relationship("User", foreign_keys=[created_by])
    
    def __repr__(self):
        return f"<SalesPipeline {self.id}>"


# ============================================================================
# END OF PHASE 15 MODELS
# ============================================================================