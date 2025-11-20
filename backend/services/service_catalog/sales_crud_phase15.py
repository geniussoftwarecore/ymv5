# ============================================================================
# PHASE 15: SALES MANAGEMENT CRUD OPERATIONS
# Database operations for Sales, Discounts, Payments, and Analytics
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import func, desc, and_, or_, extract, between
from datetime import datetime, date, timedelta
from decimal import Decimal
from typing import List, Optional, Dict, Any
from sales_models_phase15 import (
    SalesOrder, SalesOrderItem, DiscountCode, DiscountTier,
    PaymentMethod, InstallmentPlan, PaymentTransaction,
    InstallmentPayment, SalesActivityLog, SalesMetrics,
    SalesPipeline, SaleStatus, PaymentStatus, TransactionStatus,
    PipelineStage
)


# ============================================================================
# DISCOUNT CRUD
# ============================================================================

class DiscountCRUD:
    """Discount code and tier management"""
    
    @staticmethod
    def create_discount_code(
        db: Session,
        code: str,
        discount_type: str,
        discount_value: Decimal,
        start_date: datetime,
        expiry_date: datetime,
        created_by: int,
        **kwargs
    ) -> DiscountCode:
        """Create a new discount code"""
        discount = DiscountCode(
            code=code,
            discount_type=discount_type,
            discount_value=discount_value,
            start_date=start_date,
            expiry_date=expiry_date,
            created_by=created_by,
            description_ar=kwargs.get('description_ar'),
            description_en=kwargs.get('description_en'),
            max_uses=kwargs.get('max_uses'),
            min_purchase_amount=kwargs.get('min_purchase_amount'),
            max_discount_amount=kwargs.get('max_discount_amount'),
            applicable_roles=kwargs.get('applicable_roles', ['customer', 'engineer', 'sales']),
            applicable_services=kwargs.get('applicable_services'),
            applicable_customers=kwargs.get('applicable_customers'),
        )
        db.add(discount)
        db.commit()
        db.refresh(discount)
        return discount
    
    @staticmethod
    def get_active_discount_by_code(db: Session, code: str) -> Optional[DiscountCode]:
        """Get an active discount code by code"""
        return db.query(DiscountCode).filter(
            and_(
                DiscountCode.code == code,
                DiscountCode.is_active == True,
                DiscountCode.start_date <= datetime.utcnow(),
                DiscountCode.expiry_date >= datetime.utcnow()
            )
        ).first()
    
    @staticmethod
    def get_valid_discounts(db: Session, user_id: int) -> List[DiscountCode]:
        """Get all valid discounts for a user"""
        return db.query(DiscountCode).filter(
            and_(
                DiscountCode.is_active == True,
                DiscountCode.start_date <= datetime.utcnow(),
                DiscountCode.expiry_date >= datetime.utcnow(),
                or_(
                    DiscountCode.max_uses == None,
                    DiscountCode.current_uses < DiscountCode.max_uses
                )
            )
        ).all()
    
    @staticmethod
    def increment_discount_usage(db: Session, discount_id: int) -> None:
        """Increment discount usage count"""
        discount = db.query(DiscountCode).filter(DiscountCode.id == discount_id).first()
        if discount:
            discount.current_uses += 1
            db.commit()
    
    @staticmethod
    def create_discount_tier(
        db: Session,
        discount_code_id: int,
        discount_value: Decimal,
        **kwargs
    ) -> DiscountTier:
        """Create a discount tier"""
        tier = DiscountTier(
            discount_code_id=discount_code_id,
            discount_value=discount_value,
            min_quantity=kwargs.get('min_quantity'),
            min_amount=kwargs.get('min_amount'),
            is_percentage=kwargs.get('is_percentage', False)
        )
        db.add(tier)
        db.commit()
        db.refresh(tier)
        return tier
    
    @staticmethod
    def get_applicable_tier(
        db: Session,
        discount_id: int,
        quantity: int,
        amount: Decimal
    ) -> Optional[DiscountTier]:
        """Get applicable discount tier based on quantity/amount"""
        tiers = db.query(DiscountTier).filter(
            DiscountTier.discount_code_id == discount_id
        ).order_by(desc(DiscountTier.min_quantity)).all()
        
        for tier in tiers:
            if tier.min_quantity and quantity >= tier.min_quantity:
                return tier
            if tier.min_amount and amount >= tier.min_amount:
                return tier
        
        return None


# ============================================================================
# PAYMENT CRUD
# ============================================================================

class PaymentMethodCRUD:
    """Payment method management"""
    
    @staticmethod
    def get_active_methods(db: Session) -> List[PaymentMethod]:
        """Get all active payment methods"""
        return db.query(PaymentMethod).filter(PaymentMethod.is_active == True).all()
    
    @staticmethod
    def get_method_by_code(db: Session, code: str) -> Optional[PaymentMethod]:
        """Get payment method by code"""
        return db.query(PaymentMethod).filter(
            and_(
                PaymentMethod.method_code == code,
                PaymentMethod.is_active == True
            )
        ).first()


class InstallmentPlanCRUD:
    """Installment plan management"""
    
    @staticmethod
    def get_active_plans(db: Session) -> List[InstallmentPlan]:
        """Get all active installment plans"""
        return db.query(InstallmentPlan).filter(
            InstallmentPlan.is_active == True
        ).all()
    
    @staticmethod
    def get_valid_plan(
        db: Session,
        plan_id: int,
        amount: Decimal
    ) -> Optional[InstallmentPlan]:
        """Get a valid installment plan for an amount"""
        plan = db.query(InstallmentPlan).filter(
            and_(
                InstallmentPlan.id == plan_id,
                InstallmentPlan.is_active == True,
                or_(
                    InstallmentPlan.minimum_amount == None,
                    amount >= InstallmentPlan.minimum_amount
                ),
                or_(
                    InstallmentPlan.maximum_amount == None,
                    amount <= InstallmentPlan.maximum_amount
                )
            )
        ).first()
        return plan


# ============================================================================
# SALES ORDER CRUD
# ============================================================================

class SalesOrderCRUD:
    """Sales order management"""
    
    @staticmethod
    def create_order(
        db: Session,
        customer_id: int,
        service_id: int,
        base_price: Decimal,
        created_by: int,
        **kwargs
    ) -> SalesOrder:
        """Create a new sales order"""
        order_number = SalesOrderCRUD._generate_order_number(db)
        
        order = SalesOrder(
            order_number=order_number,
            customer_id=customer_id,
            service_id=service_id,
            base_price=base_price,
            final_amount=base_price,
            created_by=created_by,
            engineer_id=kwargs.get('engineer_id'),
            discount_code_id=kwargs.get('discount_code_id'),
            payment_method_id=kwargs.get('payment_method_id'),
            installment_plan_id=kwargs.get('installment_plan_id'),
            sale_status=kwargs.get('sale_status', 'pending'),
            sale_priority=kwargs.get('sale_priority', 'normal'),
            description_ar=kwargs.get('description_ar'),
            description_en=kwargs.get('description_en'),
            notes=kwargs.get('notes'),
            delivery_date=kwargs.get('delivery_date'),
        )
        
        db.add(order)
        db.flush()
        
        # Apply discount if provided
        if kwargs.get('discount_code_id'):
            SalesOrderCRUD._apply_discount(db, order, kwargs.get('discount_code_id'))
        
        db.commit()
        db.refresh(order)
        return order
    
    @staticmethod
    def get_order_by_id(db: Session, order_id: int) -> Optional[SalesOrder]:
        """Get sales order by ID"""
        return db.query(SalesOrder).filter(SalesOrder.id == order_id).first()
    
    @staticmethod
    def get_orders_paginated(
        db: Session,
        skip: int = 0,
        limit: int = 50,
        **filters
    ) -> tuple:
        """Get orders with pagination and filters"""
        query = db.query(SalesOrder)
        
        if filters.get('customer_id'):
            query = query.filter(SalesOrder.customer_id == filters['customer_id'])
        if filters.get('service_id'):
            query = query.filter(SalesOrder.service_id == filters['service_id'])
        if filters.get('engineer_id'):
            query = query.filter(SalesOrder.engineer_id == filters['engineer_id'])
        if filters.get('sale_status'):
            query = query.filter(SalesOrder.sale_status == filters['sale_status'])
        if filters.get('payment_status'):
            query = query.filter(SalesOrder.payment_status == filters['payment_status'])
        
        # Date range filter
        if filters.get('start_date') and filters.get('end_date'):
            query = query.filter(
                between(SalesOrder.created_at, filters['start_date'], filters['end_date'])
            )
        
        total = query.count()
        orders = query.order_by(desc(SalesOrder.created_at)).offset(skip).limit(limit).all()
        
        return orders, total
    
    @staticmethod
    def update_order(
        db: Session,
        order_id: int,
        updated_by: int,
        **kwargs
    ) -> SalesOrder:
        """Update a sales order"""
        order = db.query(SalesOrder).filter(SalesOrder.id == order_id).first()
        
        if not order:
            raise ValueError("Order not found")
        
        # Log old values
        old_values = {
            'sale_status': order.sale_status,
            'payment_status': order.payment_status,
            'final_amount': str(order.final_amount),
        }
        
        # Update fields
        if 'sale_status' in kwargs:
            order.sale_status = kwargs['sale_status']
        if 'notes' in kwargs:
            order.notes = kwargs['notes']
        if 'engineer_id' in kwargs:
            order.engineer_id = kwargs['engineer_id']
        if 'delivery_date' in kwargs:
            order.delivery_date = kwargs['delivery_date']
        if 'sale_priority' in kwargs:
            order.sale_priority = kwargs['sale_priority']
        
        order.updated_by = updated_by
        
        # Log activity
        SalesOrderCRUD._log_activity(
            db, order_id, 'UPDATE', old_values, 
            {'sale_status': order.sale_status}, updated_by
        )
        
        db.commit()
        db.refresh(order)
        return order
    
    @staticmethod
    def cancel_order(
        db: Session,
        order_id: int,
        cancelled_by: int,
        reason: str = None
    ) -> SalesOrder:
        """Cancel a sales order"""
        order = db.query(SalesOrder).filter(SalesOrder.id == order_id).first()
        
        if not order:
            raise ValueError("Order not found")
        
        order.sale_status = 'canceled'
        order.updated_by = cancelled_by
        order.notes = reason or order.notes
        
        SalesOrderCRUD._log_activity(
            db, order_id, 'CANCEL', 
            {'sale_status': 'pending'}, 
            {'sale_status': 'canceled'}, 
            cancelled_by, f"Order cancelled. Reason: {reason}"
        )
        
        db.commit()
        db.refresh(order)
        return order
    
    @staticmethod
    def _apply_discount(db: Session, order: SalesOrder, discount_code_id: int) -> None:
        """Apply discount to order"""
        discount = db.query(DiscountCode).filter(
            DiscountCode.id == discount_code_id
        ).first()
        
        if not discount:
            return
        
        discount_amount = Decimal(0)
        
        if discount.discount_type == 'percentage':
            discount_amount = (order.base_price * discount.discount_value) / 100
        elif discount.discount_type == 'fixed_amount':
            discount_amount = discount.discount_value
        
        if discount.max_discount_amount:
            discount_amount = min(discount_amount, discount.max_discount_amount)
        
        order.discount_amount = discount_amount
        order.discount_percentage = (discount_amount / order.base_price * 100) if order.base_price else 0
        order.final_amount = order.base_price - discount_amount
        
        DiscountCRUD.increment_discount_usage(db, discount_code_id)
    
    @staticmethod
    def _generate_order_number(db: Session) -> str:
        """Generate unique order number"""
        today = date.today()
        count = db.query(func.count(SalesOrder.id)).filter(
            extract('year', SalesOrder.created_at) == today.year,
            extract('month', SalesOrder.created_at) == today.month
        ).scalar() + 1
        
        return f"ORD-{today.year}{today.month:02d}-{count:05d}"
    
    @staticmethod
    def _log_activity(
        db: Session,
        order_id: int,
        activity_type: str,
        old_values: Dict,
        new_values: Dict,
        changed_by: int,
        description: str = None
    ) -> None:
        """Log order activity"""
        log = SalesActivityLog(
            sales_order_id=order_id,
            activity_type=activity_type,
            old_values=old_values,
            new_values=new_values,
            changed_by=changed_by,
            description=description
        )
        db.add(log)


# ============================================================================
# PAYMENT TRANSACTION CRUD
# ============================================================================

class PaymentTransactionCRUD:
    """Payment transaction management"""
    
    @staticmethod
    def record_payment(
        db: Session,
        order_id: int,
        payment_method_id: int,
        amount: Decimal,
        **kwargs
    ) -> PaymentTransaction:
        """Record a payment transaction"""
        order = db.query(SalesOrder).filter(SalesOrder.id == order_id).first()
        
        if not order:
            raise ValueError("Order not found")
        
        transaction = PaymentTransaction(
            sales_order_id=order_id,
            payment_method_id=payment_method_id,
            amount=amount,
            transaction_id=kwargs.get('transaction_id'),
            reference_number=kwargs.get('reference_number'),
            transaction_status='pending',
            gateway_response=kwargs.get('gateway_response'),
            notes=kwargs.get('notes'),
        )
        
        db.add(transaction)
        db.flush()
        
        # Update order payment status
        order.total_paid = order.total_paid + amount if order.total_paid else amount
        
        if order.total_paid >= order.final_amount:
            order.payment_status = 'paid'
            order.completed_date = datetime.utcnow()
            order.sale_status = 'delivered'
        elif order.total_paid > 0:
            order.payment_status = 'partial'
        
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def get_transactions_for_order(db: Session, order_id: int) -> List[PaymentTransaction]:
        """Get all transactions for an order"""
        return db.query(PaymentTransaction).filter(
            PaymentTransaction.sales_order_id == order_id
        ).order_by(desc(PaymentTransaction.created_at)).all()
    
    @staticmethod
    def update_transaction_status(
        db: Session,
        transaction_id: int,
        status: str,
        gateway_response: Dict = None
    ) -> PaymentTransaction:
        """Update transaction status"""
        transaction = db.query(PaymentTransaction).filter(
            PaymentTransaction.id == transaction_id
        ).first()
        
        if not transaction:
            raise ValueError("Transaction not found")
        
        transaction.transaction_status = status
        if status == 'completed':
            transaction.payment_date = datetime.utcnow()
        
        if gateway_response:
            transaction.gateway_response = gateway_response
        
        db.commit()
        db.refresh(transaction)
        return transaction


# ============================================================================
# INSTALLMENT PAYMENT CRUD
# ============================================================================

class InstallmentPaymentCRUD:
    """Installment payment management"""
    
    @staticmethod
    def create_installment_schedule(
        db: Session,
        order_id: int,
        plan_id: int
    ) -> List[InstallmentPayment]:
        """Create installment payment schedule"""
        order = db.query(SalesOrder).filter(SalesOrder.id == order_id).first()
        plan = db.query(InstallmentPlan).filter(InstallmentPlan.id == plan_id).first()
        
        if not order or not plan:
            raise ValueError("Order or plan not found")
        
        total_amount = order.final_amount
        installment_amount = total_amount / plan.number_of_installments
        
        payments = []
        for i in range(1, plan.number_of_installments + 1):
            due_date = order.created_at.date() + timedelta(days=30 * i)
            
            payment = InstallmentPayment(
                sales_order_id=order_id,
                installment_number=i,
                due_date=due_date,
                amount=installment_amount
            )
            db.add(payment)
            payments.append(payment)
        
        db.commit()
        return payments
    
    @staticmethod
    def get_pending_installments(db: Session, order_id: int) -> List[InstallmentPayment]:
        """Get pending installments for an order"""
        return db.query(InstallmentPayment).filter(
            and_(
                InstallmentPayment.sales_order_id == order_id,
                InstallmentPayment.payment_status == 'pending'
            )
        ).order_by(InstallmentPayment.installment_number).all()


# ============================================================================
# ANALYTICS CRUD
# ============================================================================

class AnalyticsCRUD:
    """Sales analytics and metrics"""
    
    @staticmethod
    def get_daily_metrics(db: Session, date_val: date = None) -> Optional[SalesMetrics]:
        """Get metrics for a specific date"""
        if not date_val:
            date_val = date.today()
        
        return db.query(SalesMetrics).filter(
            SalesMetrics.metric_date == date_val
        ).first()
    
    @staticmethod
    def get_sales_summary(
        db: Session,
        start_date: date = None,
        end_date: date = None
    ) -> Dict[str, Any]:
        """Get sales summary for period"""
        query = db.query(SalesOrder)
        
        if start_date:
            query = query.filter(SalesOrder.created_at >= start_date)
        if end_date:
            query = query.filter(SalesOrder.created_at <= end_date)
        
        total_orders = query.count()
        total_revenue = db.query(func.sum(SalesOrder.final_amount)).select_from(SalesOrder).scalar() or 0
        total_paid = db.query(func.sum(SalesOrder.total_paid)).select_from(SalesOrder).scalar() or 0
        total_discount = db.query(func.sum(SalesOrder.discount_amount)).select_from(SalesOrder).scalar() or 0
        
        return {
            'total_orders': total_orders,
            'total_revenue': float(total_revenue),
            'total_paid': float(total_paid),
            'total_discount': float(total_discount),
            'pending_payment': float(total_revenue - total_paid) if total_revenue else 0,
            'average_order_value': float(total_revenue / total_orders) if total_orders > 0 else 0,
        }
    
    @staticmethod
    def get_sales_by_engineer(
        db: Session,
        start_date: date = None,
        end_date: date = None
    ) -> List[Dict]:
        """Get sales statistics by engineer"""
        query = db.query(
            SalesOrder.engineer_id,
            func.count(SalesOrder.id).label('total_orders'),
            func.sum(SalesOrder.final_amount).label('total_revenue'),
            func.sum(SalesOrder.total_paid).label('total_paid')
        ).filter(SalesOrder.engineer_id.isnot(None))
        
        if start_date:
            query = query.filter(SalesOrder.created_at >= start_date)
        if end_date:
            query = query.filter(SalesOrder.created_at <= end_date)
        
        return query.group_by(SalesOrder.engineer_id).all()
    
    @staticmethod
    def get_sales_by_service(
        db: Session,
        start_date: date = None,
        end_date: date = None
    ) -> List[Dict]:
        """Get sales statistics by service"""
        query = db.query(
            SalesOrder.service_id,
            func.count(SalesOrder.id).label('total_orders'),
            func.sum(SalesOrder.final_amount).label('total_revenue')
        )
        
        if start_date:
            query = query.filter(SalesOrder.created_at >= start_date)
        if end_date:
            query = query.filter(SalesOrder.created_at <= end_date)
        
        return query.group_by(SalesOrder.service_id).all()


# ============================================================================
# SALES PIPELINE CRUD
# ============================================================================

class SalesPipelineCRUD:
    """Sales pipeline management"""
    
    @staticmethod
    def create_opportunity(
        db: Session,
        customer_id: int,
        service_id: int,
        created_by: int,
        **kwargs
    ) -> SalesPipeline:
        """Create a sales opportunity"""
        pipeline = SalesPipeline(
            customer_id=customer_id,
            service_id=service_id,
            pipeline_stage='lead',
            estimated_value=kwargs.get('estimated_value'),
            probability_percentage=kwargs.get('probability_percentage', 10),
            next_followup_date=kwargs.get('next_followup_date'),
            notes=kwargs.get('notes'),
            created_by=created_by
        )
        db.add(pipeline)
        db.commit()
        db.refresh(pipeline)
        return pipeline
    
    @staticmethod
    def update_stage(
        db: Session,
        pipeline_id: int,
        stage: str
    ) -> SalesPipeline:
        """Update pipeline stage"""
        pipeline = db.query(SalesPipeline).filter(
            SalesPipeline.id == pipeline_id
        ).first()
        
        if pipeline:
            pipeline.pipeline_stage = stage
            db.commit()
            db.refresh(pipeline)
        
        return pipeline


# ============================================================================
# END OF PHASE 15 CRUD
# ============================================================================