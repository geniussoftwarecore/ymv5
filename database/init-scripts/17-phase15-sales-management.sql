-- ============================================================================
-- PHASE 15: SALES MANAGEMENT SYSTEM
-- Advanced Sales, Discounts, Payments, and Analytics
-- ============================================================================

-- ============================================================================
-- 1. DISCOUNT SYSTEM TABLES
-- ============================================================================

-- Discount codes and tiers
CREATE TABLE IF NOT EXISTS discount_codes (
  id SERIAL PRIMARY KEY,
  code VARCHAR(50) UNIQUE NOT NULL,
  description_ar TEXT,
  description_en TEXT,
  discount_type VARCHAR(20) NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'tiered')),
  discount_value DECIMAL(10, 2) NOT NULL,
  max_uses INTEGER,
  current_uses INTEGER DEFAULT 0,
  min_purchase_amount DECIMAL(15, 2),
  max_discount_amount DECIMAL(15, 2),
  applicable_roles VARCHAR[] DEFAULT ARRAY['customer', 'engineer', 'sales'],
  applicable_services INTEGER[] DEFAULT NULL,
  applicable_customers INTEGER[] DEFAULT NULL,
  start_date TIMESTAMP NOT NULL,
  expiry_date TIMESTAMP NOT NULL,
  is_active BOOLEAN DEFAULT true,
  created_by INTEGER NOT NULL REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Discount tiers for tiered discounts
CREATE TABLE IF NOT EXISTS discount_tiers (
  id SERIAL PRIMARY KEY,
  discount_code_id INTEGER NOT NULL REFERENCES discount_codes(id) ON DELETE CASCADE,
  min_quantity INTEGER,
  min_amount DECIMAL(15, 2),
  discount_value DECIMAL(10, 2) NOT NULL,
  is_percentage BOOLEAN DEFAULT false,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 2. PAYMENT METHODS AND PLANS
-- ============================================================================

-- Payment methods supported
CREATE TABLE IF NOT EXISTS payment_methods (
  id SERIAL PRIMARY KEY,
  method_name_ar VARCHAR(100) NOT NULL,
  method_name_en VARCHAR(100) NOT NULL,
  method_code VARCHAR(50) UNIQUE NOT NULL,
  description TEXT,
  is_active BOOLEAN DEFAULT true,
  requires_gateway BOOLEAN DEFAULT false,
  gateway_config JSONB,
  transaction_fee_percentage DECIMAL(5, 2) DEFAULT 0,
  processing_time_hours INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Installment plans
CREATE TABLE IF NOT EXISTS installment_plans (
  id SERIAL PRIMARY KEY,
  plan_name_ar VARCHAR(100) NOT NULL,
  plan_name_en VARCHAR(100) NOT NULL,
  number_of_installments INTEGER NOT NULL,
  interest_rate DECIMAL(5, 2) DEFAULT 0,
  minimum_amount DECIMAL(15, 2),
  maximum_amount DECIMAL(15, 2),
  early_payment_discount DECIMAL(5, 2),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 3. MAIN SALES TABLES
-- ============================================================================

-- Sales Orders
CREATE TABLE IF NOT EXISTS sales_orders (
  id SERIAL PRIMARY KEY,
  order_number VARCHAR(50) UNIQUE NOT NULL,
  customer_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  service_id INTEGER NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
  engineer_id INTEGER REFERENCES engineer_profiles(id) ON DELETE SET NULL,
  sale_status VARCHAR(30) NOT NULL CHECK (sale_status IN ('pending', 'confirmed', 'in_progress', 'delivered', 'canceled', 'on_hold')),
  sale_priority VARCHAR(20) DEFAULT 'normal' CHECK (sale_priority IN ('low', 'normal', 'high', 'urgent')),
  
  -- Pricing
  base_price DECIMAL(15, 2) NOT NULL,
  discount_code_id INTEGER REFERENCES discount_codes(id) ON DELETE SET NULL,
  discount_amount DECIMAL(15, 2) DEFAULT 0,
  discount_percentage DECIMAL(5, 2) DEFAULT 0,
  tax_amount DECIMAL(15, 2) DEFAULT 0,
  final_amount DECIMAL(15, 2) NOT NULL,
  
  -- Payment
  payment_status VARCHAR(30) DEFAULT 'unpaid' CHECK (payment_status IN ('unpaid', 'partial', 'paid')),
  payment_method_id INTEGER REFERENCES payment_methods(id) ON DELETE SET NULL,
  installment_plan_id INTEGER REFERENCES installment_plans(id) ON DELETE SET NULL,
  total_paid DECIMAL(15, 2) DEFAULT 0,
  
  -- Details
  description_ar TEXT,
  description_en TEXT,
  notes TEXT,
  delivery_date DATE,
  completed_date TIMESTAMP,
  
  -- Audit
  created_by INTEGER NOT NULL REFERENCES users(id) ON DELETE SET NULL,
  updated_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sales order items (multiple services/products per order)
CREATE TABLE IF NOT EXISTS sales_order_items (
  id SERIAL PRIMARY KEY,
  sales_order_id INTEGER NOT NULL REFERENCES sales_orders(id) ON DELETE CASCADE,
  service_id INTEGER NOT NULL REFERENCES services(id) ON DELETE RESTRICT,
  quantity INTEGER DEFAULT 1,
  unit_price DECIMAL(15, 2) NOT NULL,
  total_price DECIMAL(15, 2) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Payment transactions
CREATE TABLE IF NOT EXISTS payment_transactions (
  id SERIAL PRIMARY KEY,
  sales_order_id INTEGER NOT NULL REFERENCES sales_orders(id) ON DELETE CASCADE,
  transaction_id VARCHAR(100) UNIQUE,
  payment_method_id INTEGER NOT NULL REFERENCES payment_methods(id) ON DELETE RESTRICT,
  amount DECIMAL(15, 2) NOT NULL,
  transaction_fee DECIMAL(15, 2) DEFAULT 0,
  transaction_status VARCHAR(30) DEFAULT 'pending' CHECK (transaction_status IN ('pending', 'processing', 'completed', 'failed', 'refunded')),
  payment_date TIMESTAMP,
  reference_number VARCHAR(100),
  gateway_response JSONB,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Installment payments tracking
CREATE TABLE IF NOT EXISTS installment_payments (
  id SERIAL PRIMARY KEY,
  sales_order_id INTEGER NOT NULL REFERENCES sales_orders(id) ON DELETE CASCADE,
  installment_number INTEGER NOT NULL,
  due_date DATE NOT NULL,
  amount DECIMAL(15, 2) NOT NULL,
  paid_amount DECIMAL(15, 2) DEFAULT 0,
  payment_status VARCHAR(30) DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'overdue', 'pardoned')),
  payment_date TIMESTAMP,
  payment_transaction_id INTEGER REFERENCES payment_transactions(id) ON DELETE SET NULL,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 4. SALES ANALYTICS AND TRACKING
-- ============================================================================

-- Sales activity logs
CREATE TABLE IF NOT EXISTS sales_activity_logs (
  id SERIAL PRIMARY KEY,
  sales_order_id INTEGER NOT NULL REFERENCES sales_orders(id) ON DELETE CASCADE,
  activity_type VARCHAR(50) NOT NULL,
  old_values JSONB,
  new_values JSONB,
  changed_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sales performance metrics (cache table for analytics)
CREATE TABLE IF NOT EXISTS sales_metrics (
  id SERIAL PRIMARY KEY,
  metric_date DATE NOT NULL,
  total_sales_orders INTEGER DEFAULT 0,
  total_revenue DECIMAL(20, 2) DEFAULT 0,
  total_discount_given DECIMAL(20, 2) DEFAULT 0,
  total_payment_collected DECIMAL(20, 2) DEFAULT 0,
  completed_orders INTEGER DEFAULT 0,
  canceled_orders INTEGER DEFAULT 0,
  average_order_value DECIMAL(15, 2) DEFAULT 0,
  conversion_rate DECIMAL(5, 2) DEFAULT 0,
  top_service_id INTEGER,
  top_engineer_id INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sales pipeline (deals status tracking)
CREATE TABLE IF NOT EXISTS sales_pipeline (
  id SERIAL PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  service_id INTEGER NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  pipeline_stage VARCHAR(50) NOT NULL CHECK (pipeline_stage IN ('lead', 'qualified', 'negotiation', 'proposal', 'closed_won', 'closed_lost')),
  estimated_value DECIMAL(15, 2),
  probability_percentage DECIMAL(5, 2),
  next_followup_date DATE,
  notes TEXT,
  created_by INTEGER NOT NULL REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 5. VIEWS FOR ANALYTICS AND REPORTING
-- ============================================================================

-- Complete sales orders view with related data
CREATE OR REPLACE VIEW sales_complete_view AS
SELECT 
  so.id,
  so.order_number,
  so.customer_id,
  u_customer.email as customer_email,
  u_customer.full_name as customer_name,
  so.service_id,
  s.name_ar as service_name_ar,
  s.name_en as service_name_en,
  so.engineer_id,
  ep.specialization,
  so.base_price,
  so.discount_amount,
  so.tax_amount,
  so.final_amount,
  so.sale_status,
  so.payment_status,
  so.total_paid,
  (so.final_amount - so.total_paid) as remaining_amount,
  so.created_at,
  so.updated_at,
  COUNT(soi.id) as item_count
FROM sales_orders so
LEFT JOIN users u_customer ON so.customer_id = u_customer.id
LEFT JOIN services s ON so.service_id = s.id
LEFT JOIN engineer_profiles ep ON so.engineer_id = ep.id
LEFT JOIN sales_order_items soi ON so.id = soi.sales_order_id
GROUP BY so.id, u_customer.email, u_customer.full_name, s.name_ar, s.name_en, 
         ep.specialization;

-- Sales revenue by date
CREATE OR REPLACE VIEW sales_revenue_by_date AS
SELECT 
  DATE(so.created_at) as sale_date,
  COUNT(so.id) as total_orders,
  SUM(so.final_amount) as total_revenue,
  SUM(so.total_paid) as total_payment,
  SUM(so.final_amount - so.total_paid) as pending_payment,
  SUM(so.discount_amount) as total_discount,
  COUNT(CASE WHEN so.payment_status = 'paid' THEN 1 END) as paid_orders,
  AVG(so.final_amount) as average_order_value
FROM sales_orders so
GROUP BY DATE(so.created_at);

-- Top performers and products
CREATE OR REPLACE VIEW sales_top_performers AS
SELECT 
  'engineer' as performer_type,
  ep.id,
  ep.user_id,
  u.full_name as name,
  COUNT(so.id) as total_orders,
  SUM(so.final_amount) as total_revenue,
  AVG(so.final_amount) as average_order_value,
  COUNT(CASE WHEN so.payment_status = 'paid' THEN 1 END) as completed_payments
FROM sales_orders so
LEFT JOIN engineer_profiles ep ON so.engineer_id = ep.id
LEFT JOIN users u ON ep.user_id = u.id
WHERE so.engineer_id IS NOT NULL
GROUP BY ep.id, ep.user_id, u.full_name
UNION ALL
SELECT 
  'service' as performer_type,
  s.id,
  NULL::INTEGER as user_id,
  s.name_en as name,
  COUNT(so.id) as total_orders,
  SUM(so.final_amount) as total_revenue,
  AVG(so.final_amount) as average_order_value,
  COUNT(CASE WHEN so.payment_status = 'paid' THEN 1 END) as completed_payments
FROM sales_orders so
LEFT JOIN services s ON so.service_id = s.id
GROUP BY s.id, s.name_en;

-- ============================================================================
-- 6. INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX idx_sales_orders_customer_id ON sales_orders(customer_id);
CREATE INDEX idx_sales_orders_service_id ON sales_orders(service_id);
CREATE INDEX idx_sales_orders_engineer_id ON sales_orders(engineer_id);
CREATE INDEX idx_sales_orders_status ON sales_orders(sale_status);
CREATE INDEX idx_sales_orders_payment_status ON sales_orders(payment_status);
CREATE INDEX idx_sales_orders_created_at ON sales_orders(created_at);
CREATE INDEX idx_sales_orders_order_number ON sales_orders(order_number);

CREATE INDEX idx_payment_transactions_order_id ON payment_transactions(sales_order_id);
CREATE INDEX idx_payment_transactions_status ON payment_transactions(transaction_status);
CREATE INDEX idx_installment_payments_order_id ON installment_payments(sales_order_id);

CREATE INDEX idx_discount_codes_code ON discount_codes(code);
CREATE INDEX idx_discount_codes_active ON discount_codes(is_active);
CREATE INDEX idx_discount_codes_date ON discount_codes(start_date, expiry_date);

CREATE INDEX idx_sales_activity_logs_order_id ON sales_activity_logs(sales_order_id);
CREATE INDEX idx_sales_activity_logs_user_id ON sales_activity_logs(changed_by);
CREATE INDEX idx_sales_metrics_date ON sales_metrics(metric_date);

CREATE INDEX idx_sales_pipeline_customer_id ON sales_pipeline(customer_id);
CREATE INDEX idx_sales_pipeline_stage ON sales_pipeline(pipeline_stage);

-- ============================================================================
-- 7. FUNCTIONS FOR BUSINESS LOGIC
-- ============================================================================

-- Calculate discounts and final price
CREATE OR REPLACE FUNCTION calculate_order_total(
  p_base_price DECIMAL,
  p_discount_code_id INTEGER,
  p_quantity INTEGER DEFAULT 1
) RETURNS TABLE(
  base_amount DECIMAL,
  discount_amount DECIMAL,
  tax_amount DECIMAL,
  final_amount DECIMAL
) AS $$
DECLARE
  v_base_amount DECIMAL;
  v_discount_amount DECIMAL := 0;
  v_discount_type VARCHAR;
  v_discount_value DECIMAL;
  v_tax_amount DECIMAL;
  v_final_amount DECIMAL;
BEGIN
  v_base_amount := p_base_price * p_quantity;
  
  -- Apply discount if provided
  IF p_discount_code_id IS NOT NULL THEN
    SELECT discount_type, discount_value 
    INTO v_discount_type, v_discount_value
    FROM discount_codes 
    WHERE id = p_discount_code_id AND is_active = true;
    
    IF v_discount_type = 'percentage' THEN
      v_discount_amount := (v_base_amount * v_discount_value) / 100;
    ELSE
      v_discount_amount := v_discount_value;
    END IF;
  END IF;
  
  -- Calculate tax (10% default)
  v_tax_amount := ((v_base_amount - v_discount_amount) * 0.10);
  v_final_amount := v_base_amount - v_discount_amount + v_tax_amount;
  
  RETURN QUERY SELECT v_base_amount, v_discount_amount, v_tax_amount, v_final_amount;
END;
$$ LANGUAGE plpgsql;

-- Generate next order number
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS VARCHAR AS $$
DECLARE
  v_year VARCHAR;
  v_month VARCHAR;
  v_sequence INTEGER;
  v_order_number VARCHAR;
BEGIN
  v_year := TO_CHAR(CURRENT_DATE, 'YYYY');
  v_month := TO_CHAR(CURRENT_DATE, 'MM');
  v_sequence := (SELECT COUNT(*) + 1 FROM sales_orders 
                 WHERE EXTRACT(YEAR FROM created_at) = EXTRACT(YEAR FROM CURRENT_DATE)
                 AND EXTRACT(MONTH FROM created_at) = EXTRACT(MONTH FROM CURRENT_DATE));
  
  v_order_number := 'ORD-' || v_year || v_month || '-' || LPAD(v_sequence::TEXT, 5, '0');
  
  RETURN v_order_number;
END;
$$ LANGUAGE plpgsql;

-- Update sales metrics
CREATE OR REPLACE FUNCTION update_sales_metrics(p_date DATE DEFAULT CURRENT_DATE)
RETURNS void AS $$
BEGIN
  INSERT INTO sales_metrics (
    metric_date, total_sales_orders, total_revenue, total_discount_given,
    total_payment_collected, completed_orders, canceled_orders,
    average_order_value, conversion_rate
  )
  SELECT 
    DATE(so.created_at),
    COUNT(so.id),
    SUM(so.final_amount),
    SUM(so.discount_amount),
    SUM(so.total_paid),
    COUNT(CASE WHEN so.sale_status = 'delivered' THEN 1 END),
    COUNT(CASE WHEN so.sale_status = 'canceled' THEN 1 END),
    AVG(so.final_amount),
    (COUNT(CASE WHEN so.payment_status = 'paid' THEN 1 END)::DECIMAL / COUNT(so.id)) * 100
  FROM sales_orders so
  WHERE DATE(so.created_at) = p_date
  GROUP BY DATE(so.created_at)
  ON CONFLICT DO NOTHING;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 8. TRIGGERS FOR AUDIT AND AUTOMATION
-- ============================================================================

-- Trigger to log sales order changes
CREATE OR REPLACE FUNCTION log_sales_order_changes()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO sales_activity_logs (
    sales_order_id,
    activity_type,
    old_values,
    new_values,
    changed_by,
    description
  ) VALUES (
    NEW.id,
    'UPDATE',
    row_to_json(OLD),
    row_to_json(NEW),
    NEW.updated_by,
    'Sales order updated'
  );
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER sales_order_audit_trigger
AFTER UPDATE ON sales_orders
FOR EACH ROW
WHEN (OLD IS DISTINCT FROM NEW)
EXECUTE FUNCTION log_sales_order_changes();

-- Update payment status based on paid amount
CREATE OR REPLACE FUNCTION update_payment_status()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE sales_orders SET
    payment_status = CASE 
      WHEN NEW.total_paid >= final_amount THEN 'paid'
      WHEN NEW.total_paid > 0 THEN 'partial'
      ELSE 'unpaid'
    END
  WHERE id = NEW.id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER payment_status_trigger
AFTER UPDATE ON sales_orders
FOR EACH ROW
WHEN (OLD.total_paid IS DISTINCT FROM NEW.total_paid)
EXECUTE FUNCTION update_payment_status();

-- ============================================================================
-- 9. INITIAL DATA
-- ============================================================================

-- Insert default payment methods
INSERT INTO payment_methods (method_name_ar, method_name_en, method_code, transaction_fee_percentage)
VALUES 
  ('نقد', 'Cash', 'cash', 0),
  ('بطاقة ائتمان', 'Credit Card', 'card', 2.5),
  ('تحويل بنكي', 'Bank Transfer', 'bank_transfer', 0),
  ('محفظة رقمية', 'Digital Wallet', 'wallet', 1.5)
ON CONFLICT (method_code) DO NOTHING;

-- Insert default installment plans
INSERT INTO installment_plans (plan_name_ar, plan_name_en, number_of_installments, interest_rate, early_payment_discount)
VALUES 
  ('بدون تقسيط', 'No Installment', 1, 0, 0),
  ('3 أشهر', '3 Months', 3, 2, 1),
  ('6 أشهر', '6 Months', 6, 4, 2),
  ('12 شهر', '12 Months', 12, 6, 3)
ON CONFLICT DO NOTHING;

-- ============================================================================
-- END OF PHASE 15
-- ============================================================================