-- ============================================================================
-- PHASE 13: Services Management System
-- Database Schema for Service Catalog with Multi-language Support, Pricing,
-- and Engineer Assignment
-- ============================================================================

-- ============================================================================
-- 1. SERVICE CATEGORIES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    icon_name VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID,
    CONSTRAINT fk_created_by_user FOREIGN KEY (created_by) 
        REFERENCES "user" (id) ON DELETE SET NULL
);

CREATE INDEX idx_service_categories_active ON service_categories(is_active);
CREATE INDEX idx_service_categories_order ON service_categories(display_order);

-- ============================================================================
-- 2. SERVICES TABLE (Main Table)
-- ============================================================================
CREATE TABLE IF NOT EXISTS services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    category_id UUID NOT NULL,
    name_ar VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NOT NULL,
    description_ar TEXT,
    description_en TEXT,
    
    -- Pricing & Duration
    base_price DECIMAL(10, 2) NOT NULL,
    estimated_minutes INTEGER NOT NULL,
    is_time_based BOOLEAN DEFAULT FALSE,
    price_per_minute DECIMAL(10, 4),
    
    -- Status & Visibility
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    visibility_roles JSONB DEFAULT '["customer", "engineer", "supervisor", "manager", "admin"]'::jsonb,
    
    -- Metadata
    service_metadata JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID,
    updated_by UUID,
    
    CONSTRAINT fk_service_category FOREIGN KEY (category_id) 
        REFERENCES service_categories (id) ON DELETE RESTRICT,
    CONSTRAINT fk_service_created_by FOREIGN KEY (created_by) 
        REFERENCES "user" (id) ON DELETE SET NULL,
    CONSTRAINT fk_service_updated_by FOREIGN KEY (updated_by) 
        REFERENCES "user" (id) ON DELETE SET NULL,
    CONSTRAINT chk_base_price CHECK (base_price >= 0),
    CONSTRAINT chk_estimated_minutes CHECK (estimated_minutes > 0)
);

CREATE INDEX idx_services_category ON services(category_id);
CREATE INDEX idx_services_name_ar ON services(name_ar);
CREATE INDEX idx_services_name_en ON services(name_en);
CREATE INDEX idx_services_active ON services(is_active);
CREATE INDEX idx_services_featured ON services(is_featured);
CREATE INDEX idx_services_created_by ON services(created_by);

-- ============================================================================
-- 3. SERVICE IMAGES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_images (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    image_base64 BYTEA,
    alt_text_ar VARCHAR(255),
    alt_text_en VARCHAR(255),
    is_primary BOOLEAN DEFAULT FALSE,
    display_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_service_images_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE CASCADE,
    UNIQUE (service_id, is_primary) WHERE is_primary = TRUE
);

CREATE INDEX idx_service_images_service ON service_images(service_id);
CREATE INDEX idx_service_images_primary ON service_images(is_primary);

-- ============================================================================
-- 4. VEHICLE TYPES & SERVICE COMPATIBILITY
-- ============================================================================
CREATE TABLE IF NOT EXISTS vehicle_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    make_ar VARCHAR(100) NOT NULL,
    make_en VARCHAR(100) NOT NULL,
    model_ar VARCHAR(100) NOT NULL,
    model_en VARCHAR(100) NOT NULL,
    year_from INTEGER,
    year_to INTEGER,
    engine_type VARCHAR(50), -- 'petrol', 'diesel', 'hybrid', 'electric'
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_years CHECK (year_from <= year_to OR year_to IS NULL)
);

CREATE INDEX idx_vehicle_types_make ON vehicle_types(make_en);
CREATE INDEX idx_vehicle_types_model ON vehicle_types(model_en);

-- ============================================================================
-- 5. SERVICE-VEHICLE COMPATIBILITY TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_vehicle_compatibility (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL,
    vehicle_type_id UUID NOT NULL,
    price_adjustment DECIMAL(10, 2) DEFAULT 0, -- Additional price for this vehicle type
    estimated_minutes_adjustment INTEGER DEFAULT 0,
    notes_ar TEXT,
    notes_en TEXT,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_compatibility_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE CASCADE,
    CONSTRAINT fk_compatibility_vehicle FOREIGN KEY (vehicle_type_id) 
        REFERENCES vehicle_types (id) ON DELETE CASCADE,
    CONSTRAINT uk_service_vehicle UNIQUE (service_id, vehicle_type_id)
);

CREATE INDEX idx_compatibility_service ON service_vehicle_compatibility(service_id);
CREATE INDEX idx_compatibility_vehicle ON service_vehicle_compatibility(vehicle_type_id);

-- ============================================================================
-- 6. ENGINEER SPECIALIZATION TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS engineer_specializations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    engineer_id UUID NOT NULL,
    service_id UUID NOT NULL,
    expertise_level VARCHAR(50) DEFAULT 'intermediate', -- 'beginner', 'intermediate', 'expert'
    certification_number VARCHAR(100),
    certification_expiry DATE,
    is_primary_specialization BOOLEAN DEFAULT FALSE,
    experience_years INTEGER DEFAULT 0,
    rating DECIMAL(3, 2) DEFAULT 0,
    total_services_completed INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_engineer_spec_user FOREIGN KEY (engineer_id) 
        REFERENCES "user" (id) ON DELETE CASCADE,
    CONSTRAINT fk_engineer_spec_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE CASCADE,
    CONSTRAINT uk_engineer_service UNIQUE (engineer_id, service_id),
    CONSTRAINT chk_expertise_level CHECK (expertise_level IN ('beginner', 'intermediate', 'expert')),
    CONSTRAINT chk_rating CHECK (rating >= 0 AND rating <= 5)
);

CREATE INDEX idx_engineer_specializations_engineer ON engineer_specializations(engineer_id);
CREATE INDEX idx_engineer_specializations_service ON engineer_specializations(service_id);
CREATE INDEX idx_engineer_specializations_expertise ON engineer_specializations(expertise_level);

-- ============================================================================
-- 7. PRICING TIERS TABLE (for volume discounts)
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_pricing_tiers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL,
    tier_name_ar VARCHAR(255) NOT NULL,
    tier_name_en VARCHAR(255) NOT NULL,
    min_quantity INTEGER NOT NULL DEFAULT 1,
    max_quantity INTEGER,
    discount_percentage DECIMAL(5, 2) DEFAULT 0,
    fixed_discount DECIMAL(10, 2) DEFAULT 0,
    custom_price DECIMAL(10, 2),
    is_active BOOLEAN DEFAULT TRUE,
    valid_from DATE DEFAULT CURRENT_DATE,
    valid_until DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_pricing_tier_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE CASCADE,
    CONSTRAINT chk_quantity CHECK (min_quantity > 0 AND (max_quantity IS NULL OR max_quantity >= min_quantity)),
    CONSTRAINT chk_discount CHECK (discount_percentage >= 0 AND discount_percentage <= 100)
);

CREATE INDEX idx_pricing_tiers_service ON service_pricing_tiers(service_id);
CREATE INDEX idx_pricing_tiers_valid ON service_pricing_tiers(valid_from, valid_until);

-- ============================================================================
-- 8. DISCOUNT CODES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS discount_codes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) NOT NULL UNIQUE,
    description_ar TEXT,
    description_en TEXT,
    discount_type VARCHAR(20) DEFAULT 'percentage', -- 'percentage' or 'fixed'
    discount_value DECIMAL(10, 2) NOT NULL,
    max_usage INTEGER DEFAULT -1, -- -1 for unlimited
    usage_count INTEGER DEFAULT 0,
    applicable_services JSONB DEFAULT 'null'::jsonb, -- null for all services
    applicable_categories JSONB DEFAULT 'null'::jsonb,
    applicable_roles JSONB DEFAULT '["customer", "engineer", "supervisor"]'::jsonb,
    min_order_value DECIMAL(10, 2) DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    valid_from TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    valid_until TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID,
    
    CONSTRAINT fk_discount_created_by FOREIGN KEY (created_by) 
        REFERENCES "user" (id) ON DELETE SET NULL,
    CONSTRAINT chk_discount_type CHECK (discount_type IN ('percentage', 'fixed')),
    CONSTRAINT chk_discount_value CHECK (discount_value > 0)
);

CREATE INDEX idx_discount_codes_code ON discount_codes(code);
CREATE INDEX idx_discount_codes_active ON discount_codes(is_active);
CREATE INDEX idx_discount_codes_valid_dates ON discount_codes(valid_from, valid_until);

-- ============================================================================
-- 9. SERVICE CHANGE LOG TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_change_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID NOT NULL,
    change_type VARCHAR(50) NOT NULL, -- 'create', 'update', 'delete', 'activate', 'deactivate'
    changed_fields JSONB, -- Store before/after values
    old_values JSONB,
    new_values JSONB,
    change_reason TEXT,
    changed_by UUID NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_changelog_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE CASCADE,
    CONSTRAINT fk_changelog_user FOREIGN KEY (changed_by) 
        REFERENCES "user" (id) ON DELETE RESTRICT,
    CONSTRAINT chk_change_type CHECK (change_type IN ('create', 'update', 'delete', 'activate', 'deactivate'))
);

CREATE INDEX idx_service_change_logs_service ON service_change_logs(service_id);
CREATE INDEX idx_service_change_logs_changed_by ON service_change_logs(changed_by);
CREATE INDEX idx_service_change_logs_changed_at ON service_change_logs(changed_at);

-- ============================================================================
-- 10. SERVICE NOTIFICATIONS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    service_id UUID,
    notification_type VARCHAR(50) NOT NULL, -- 'price_change', 'availability_change', 'deletion', 'creation'
    title_ar VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NOT NULL,
    message_ar TEXT NOT NULL,
    message_en TEXT NOT NULL,
    severity VARCHAR(20) DEFAULT 'info', -- 'info', 'warning', 'critical'
    recipient_roles JSONB DEFAULT '["supervisor", "manager", "admin"]'::jsonb,
    is_read BOOLEAN DEFAULT FALSE,
    read_by_roles JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_notification_service FOREIGN KEY (service_id) 
        REFERENCES services (id) ON DELETE SET NULL
);

CREATE INDEX idx_service_notifications_service ON service_notifications(service_id);
CREATE INDEX idx_service_notifications_created_at ON service_notifications(created_at);
CREATE INDEX idx_service_notifications_type ON service_notifications(notification_type);

-- ============================================================================
-- VIEWS
-- ============================================================================

-- View: All Services with Complete Information
CREATE OR REPLACE VIEW services_complete_view AS
SELECT 
    s.id,
    s.category_id,
    sc.name_ar AS category_name_ar,
    sc.name_en AS category_name_en,
    s.name_ar,
    s.name_en,
    s.description_ar,
    s.description_en,
    s.base_price,
    s.estimated_minutes,
    s.is_time_based,
    s.price_per_minute,
    s.is_active,
    s.is_featured,
    s.created_at,
    s.updated_at,
    COUNT(DISTINCT si.id) AS image_count,
    COUNT(DISTINCT svc.id) AS vehicle_compatibility_count,
    COUNT(DISTINCT es.id) AS available_engineers,
    (SELECT image_url FROM service_images WHERE service_id = s.id AND is_primary = TRUE LIMIT 1) AS primary_image,
    u.full_name AS created_by_name,
    u2.full_name AS updated_by_name
FROM 
    services s
    LEFT JOIN service_categories sc ON s.category_id = sc.id
    LEFT JOIN service_images si ON s.id = si.service_id
    LEFT JOIN service_vehicle_compatibility svc ON s.id = svc.service_id
    LEFT JOIN engineer_specializations es ON s.id = es.service_id AND es.expertise_level IN ('intermediate', 'expert')
    LEFT JOIN "user" u ON s.created_by = u.id
    LEFT JOIN "user" u2 ON s.updated_by = u2.id
GROUP BY 
    s.id, sc.id, u.id, u2.id;

-- View: Engineer Services Availability
CREATE OR REPLACE VIEW engineer_services_availability_view AS
SELECT 
    es.engineer_id,
    u.full_name AS engineer_name,
    es.service_id,
    s.name_ar,
    s.name_en,
    es.expertise_level,
    es.certification_number,
    es.certification_expiry,
    es.experience_years,
    es.rating,
    es.total_services_completed,
    (es.certification_expiry >= CURRENT_DATE OR es.certification_expiry IS NULL) AS is_certified,
    COUNT(DISTINCT svc.id) AS can_service_vehicle_types
FROM 
    engineer_specializations es
    INNER JOIN "user" u ON es.engineer_id = u.id
    INNER JOIN services s ON es.service_id = s.id
    LEFT JOIN service_vehicle_compatibility svc ON es.service_id = svc.service_id
WHERE 
    s.is_active = TRUE
GROUP BY 
    es.id, u.id, s.id;

-- View: Service Pricing Summary
CREATE OR REPLACE VIEW service_pricing_summary_view AS
SELECT 
    s.id,
    s.name_ar,
    s.name_en,
    s.base_price,
    s.estimated_minutes,
    MIN(spt.custom_price) AS min_tier_price,
    MAX(spt.custom_price) AS max_tier_price,
    COUNT(DISTINCT spt.id) AS pricing_tiers_count,
    COUNT(DISTINCT svc.id) AS vehicle_price_variants,
    (
        SELECT COALESCE(dc.discount_value, 0) FROM discount_codes dc 
        WHERE dc.is_active = TRUE 
        AND (dc.applicable_services IS NULL OR s.id = ANY(dc.applicable_services::uuid[]))
        ORDER BY dc.discount_value DESC LIMIT 1
    ) AS best_active_discount
FROM 
    services s
    LEFT JOIN service_pricing_tiers spt ON s.id = spt.service_id AND spt.is_active = TRUE
    LEFT JOIN service_vehicle_compatibility svc ON s.id = svc.service_id
GROUP BY 
    s.id;

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- Function: Get Service Price Based on Vehicle Type and Quantity
CREATE OR REPLACE FUNCTION get_service_price(
    p_service_id UUID,
    p_vehicle_type_id UUID DEFAULT NULL,
    p_quantity INTEGER DEFAULT 1
) RETURNS TABLE (
    base_price DECIMAL,
    adjustment DECIMAL,
    final_price DECIMAL,
    pricing_tier_name_en VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        s.base_price,
        COALESCE(svc.price_adjustment, 0) + COALESCE(spt.fixed_discount, -spt.custom_price, 0),
        s.base_price + COALESCE(svc.price_adjustment, 0) - COALESCE(spt.fixed_discount, 0),
        spt.tier_name_en
    FROM 
        services s
        LEFT JOIN service_vehicle_compatibility svc 
            ON s.id = svc.service_id AND svc.vehicle_type_id = COALESCE(p_vehicle_type_id, vehicle_type_id)
        LEFT JOIN service_pricing_tiers spt 
            ON s.id = spt.service_id 
            AND spt.is_active = TRUE
            AND p_quantity >= spt.min_quantity 
            AND (spt.max_quantity IS NULL OR p_quantity <= spt.max_quantity)
    WHERE 
        s.id = p_service_id
    LIMIT 1;
END;
$$ LANGUAGE plpgsql;

-- Function: Get Available Engineers for Service
CREATE OR REPLACE FUNCTION get_available_engineers_for_service(
    p_service_id UUID,
    p_exclude_busy BOOLEAN DEFAULT FALSE
) RETURNS TABLE (
    engineer_id UUID,
    engineer_name VARCHAR,
    expertise_level VARCHAR,
    rating DECIMAL,
    total_completed INTEGER,
    experience_years INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        es.engineer_id,
        u.full_name,
        es.expertise_level,
        es.rating,
        es.total_services_completed,
        es.experience_years
    FROM 
        engineer_specializations es
        INNER JOIN "user" u ON es.engineer_id = u.id
    WHERE 
        es.service_id = p_service_id
        AND u.is_active = TRUE
        AND (es.certification_expiry IS NULL OR es.certification_expiry >= CURRENT_DATE)
    ORDER BY 
        es.expertise_level DESC, 
        es.rating DESC,
        es.total_services_completed DESC;
END;
$$ LANGUAGE plpgsql;

-- Function: Apply Discount Code
CREATE OR REPLACE FUNCTION apply_discount_code(
    p_code VARCHAR,
    p_service_id UUID,
    p_user_role VARCHAR
) RETURNS TABLE (
    is_valid BOOLEAN,
    discount_type VARCHAR,
    discount_value DECIMAL,
    error_message VARCHAR
) AS $$
DECLARE
    v_discount_record RECORD;
    v_error_msg VARCHAR;
BEGIN
    -- Find discount code
    SELECT * INTO v_discount_record FROM discount_codes 
    WHERE code = p_code AND is_active = TRUE;
    
    IF v_discount_record IS NULL THEN
        RETURN QUERY SELECT FALSE, NULL::VARCHAR, NULL::DECIMAL, 'Code not found or inactive'::VARCHAR;
        RETURN;
    END IF;
    
    -- Check expiry
    IF v_discount_record.valid_until < CURRENT_TIMESTAMP THEN
        RETURN QUERY SELECT FALSE, NULL::VARCHAR, NULL::DECIMAL, 'Code has expired'::VARCHAR;
        RETURN;
    END IF;
    
    -- Check max usage
    IF v_discount_record.max_usage > 0 AND v_discount_record.usage_count >= v_discount_record.max_usage THEN
        RETURN QUERY SELECT FALSE, NULL::VARCHAR, NULL::DECIMAL, 'Code usage limit exceeded'::VARCHAR;
        RETURN;
    END IF;
    
    -- Check applicable roles
    IF v_discount_record.applicable_roles IS NOT NULL 
       AND NOT (p_user_role = ANY(v_discount_record.applicable_roles::text[])) THEN
        RETURN QUERY SELECT FALSE, NULL::VARCHAR, NULL::DECIMAL, 'Code not applicable to your role'::VARCHAR;
        RETURN;
    END IF;
    
    -- Check applicable services
    IF v_discount_record.applicable_services IS NOT NULL 
       AND NOT (p_service_id = ANY(v_discount_record.applicable_services::uuid[])) THEN
        RETURN QUERY SELECT FALSE, NULL::VARCHAR, NULL::DECIMAL, 'Code not applicable to this service'::VARCHAR;
        RETURN;
    END IF;
    
    -- All checks passed
    RETURN QUERY SELECT TRUE, v_discount_record.discount_type, v_discount_record.discount_value, NULL::VARCHAR;
    
    -- Increment usage count
    UPDATE discount_codes SET usage_count = usage_count + 1 WHERE id = v_discount_record.id;
    
END;
$$ LANGUAGE plpgsql;

-- Function: Log Service Change
CREATE OR REPLACE FUNCTION log_service_change(
    p_service_id UUID,
    p_change_type VARCHAR,
    p_old_values JSONB,
    p_new_values JSONB,
    p_changed_by UUID,
    p_reason TEXT DEFAULT NULL
) RETURNS UUID AS $$
DECLARE
    v_log_id UUID;
BEGIN
    INSERT INTO service_change_logs (
        service_id,
        change_type,
        old_values,
        new_values,
        changed_by,
        change_reason
    ) VALUES (
        p_service_id,
        p_change_type,
        p_old_values,
        p_new_values,
        p_changed_by,
        p_reason
    )
    RETURNING id INTO v_log_id;
    
    -- Create notification for supervisors/managers
    IF p_change_type IN ('delete', 'update') THEN
        INSERT INTO service_notifications (
            service_id,
            notification_type,
            title_ar,
            title_en,
            message_ar,
            message_en,
            severity
        ) VALUES (
            p_service_id,
            CASE p_change_type 
                WHEN 'delete' THEN 'deletion'
                WHEN 'update' THEN 'price_change'
                ELSE 'availability_change'
            END,
            CASE p_change_type 
                WHEN 'delete' THEN 'تم حذف خدمة'
                WHEN 'update' THEN 'تم تعديل خدمة'
                ELSE 'تغيير توفر الخدمة'
            END,
            CASE p_change_type 
                WHEN 'delete' THEN 'Service Deleted'
                WHEN 'update' THEN 'Service Updated'
                ELSE 'Service Availability Changed'
            END,
            'تم ' || LOWER(p_change_type) || ' الخدمة بواسطة المستخدم. السبب: ' || COALESCE(p_reason, 'لا يوجد'),
            'Service has been ' || LOWER(p_change_type) || ' by user. Reason: ' || COALESCE(p_reason, 'None'),
            CASE p_change_type WHEN 'delete' THEN 'critical' ELSE 'info' END
        );
    END IF;
    
    RETURN v_log_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Trigger: Auto-update service updated_at
CREATE OR REPLACE FUNCTION update_service_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_service_timestamp ON services;
CREATE TRIGGER trigger_update_service_timestamp
BEFORE UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION update_service_timestamp();

-- Trigger: Log service changes
CREATE OR REPLACE FUNCTION trigger_log_service_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        PERFORM log_service_change(
            NEW.id,
            'update',
            row_to_json(OLD),
            row_to_json(NEW),
            COALESCE(NEW.updated_by, OLD.updated_by),
            'System auto-logged change'
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_log_service_changes ON services;
CREATE TRIGGER trigger_log_service_changes
AFTER UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION trigger_log_service_changes();

-- ============================================================================
-- INITIAL DATA
-- ============================================================================

-- Insert Service Categories
INSERT INTO service_categories (name_ar, name_en, description_ar, description_en, icon_name, display_order)
VALUES 
    ('الميكانيكا', 'Mechanics', 'خدمات الإصلاح الميكانيكية', 'Mechanical repair services', 'wrench', 1),
    ('الكهرباء', 'Electrical', 'خدمات الأنظمة الكهربائية', 'Electrical systems services', 'zap', 2),
    ('الدهان', 'Painting', 'خدمات الدهان والتجميل', 'Painting and detailing services', 'palette', 3),
    ('الفحص', 'Inspection', 'فحوصات شاملة للمركبة', 'Comprehensive vehicle inspections', 'clipboard-check', 4),
    ('الصيانة', 'Maintenance', 'خدمات الصيانة الدورية', 'Periodic maintenance services', 'sliders', 5),
    ('أخرى', 'Other', 'خدمات أخرى', 'Other services', 'ellipsis-horizontal', 6)
ON CONFLICT DO NOTHING;

-- Insert Sample Services
INSERT INTO services (category_id, name_ar, name_en, description_ar, description_en, base_price, estimated_minutes)
SELECT 
    id,
    CASE name_en
        WHEN 'Mechanics' THEN 'تغيير الزيت'
        WHEN 'Electrical' THEN 'إصلاح البطارية'
        WHEN 'Painting' THEN 'دهان المصد'
        WHEN 'Inspection' THEN 'فحص شامل'
        WHEN 'Maintenance' THEN 'صيانة دورية'
        ELSE 'خدمة أخرى'
    END,
    CASE name_en
        WHEN 'Mechanics' THEN 'Oil Change'
        WHEN 'Electrical' THEN 'Battery Repair'
        WHEN 'Painting' THEN 'Bumper Painting'
        WHEN 'Inspection' THEN 'Full Inspection'
        WHEN 'Maintenance' THEN 'Periodic Maintenance'
        ELSE 'Other Service'
    END,
    CASE name_en
        WHEN 'Mechanics' THEN 'تغيير الزيت والفلاتر'
        WHEN 'Electrical' THEN 'إصلاح وصيانة البطارية'
        WHEN 'Painting' THEN 'دهان المصد بجودة عالية'
        WHEN 'Inspection' THEN 'فحص شامل للمركبة'
        WHEN 'Maintenance' THEN 'صيانة دورية شاملة'
        ELSE 'خدمة إضافية'
    END,
    CASE name_en
        WHEN 'Mechanics' THEN 'Oil and filter change'
        WHEN 'Electrical' THEN 'Battery repair and maintenance'
        WHEN 'Painting' THEN 'Bumper painting with high quality'
        WHEN 'Inspection' THEN 'Full vehicle inspection'
        WHEN 'Maintenance' THEN 'Comprehensive periodic maintenance'
        ELSE 'Additional service'
    END,
    CASE name_en
        WHEN 'Mechanics' THEN 150.00
        WHEN 'Electrical' THEN 200.00
        WHEN 'Painting' THEN 300.00
        WHEN 'Inspection' THEN 100.00
        WHEN 'Maintenance' THEN 250.00
        ELSE 200.00
    END,
    CASE name_en
        WHEN 'Mechanics' THEN 45
        WHEN 'Electrical' THEN 60
        WHEN 'Painting' THEN 120
        WHEN 'Inspection' THEN 90
        WHEN 'Maintenance' THEN 180
        ELSE 60
    END
FROM service_categories
WHERE name_en IN ('Mechanics', 'Electrical', 'Painting', 'Inspection', 'Maintenance', 'Other')
ON CONFLICT DO NOTHING;

-- ============================================================================
-- PERMISSIONS SETUP
-- ============================================================================
INSERT INTO permissions (name, description, category, resource, action)
VALUES
    ('service_create', 'Create a new service', 'services', 'service', 'create'),
    ('service_view', 'View services', 'services', 'service', 'view'),
    ('service_update', 'Update service details', 'services', 'service', 'update'),
    ('service_delete', 'Delete a service', 'services', 'service', 'delete'),
    ('service_manage_pricing', 'Manage service pricing', 'services', 'service', 'manage_pricing'),
    ('service_manage_discounts', 'Manage discount codes', 'services', 'service', 'manage_discounts'),
    ('service_view_logs', 'View service change logs', 'services', 'service', 'view_logs'),
    ('engineer_assign_specialization', 'Assign engineers to services', 'services', 'engineer', 'assign_specialization')
ON CONFLICT (name) DO NOTHING;

-- Assign permissions to roles
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'admin' 
  AND p.name IN ('service_create', 'service_view', 'service_update', 'service_delete', 
                  'service_manage_pricing', 'service_manage_discounts', 'service_view_logs',
                  'engineer_assign_specialization')
ON CONFLICT (role_id, permission_id) DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'supervisor' 
  AND p.name IN ('service_view', 'service_update', 'service_manage_pricing', 'service_view_logs')
ON CONFLICT (role_id, permission_id) DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'engineer' 
  AND p.name IN ('service_view')
ON CONFLICT (role_id, permission_id) DO NOTHING;

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r, permissions p
WHERE r.name = 'customer' 
  AND p.name IN ('service_view')
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- ============================================================================
-- COMMENTS
-- ============================================================================
COMMENT ON TABLE services IS 'Main services table with multi-language support, pricing, and vehicle compatibility';
COMMENT ON TABLE service_categories IS 'Service categories for organization and filtering';
COMMENT ON TABLE service_images IS 'Service images and gallery support';
COMMENT ON TABLE vehicle_types IS 'Vehicle make, model, and type information';
COMMENT ON TABLE service_vehicle_compatibility IS 'Pricing and compatibility of services for specific vehicle types';
COMMENT ON TABLE engineer_specializations IS 'Engineer expertise areas and certifications for services';
COMMENT ON TABLE service_pricing_tiers IS 'Volume-based pricing tiers for services';
COMMENT ON TABLE discount_codes IS 'Discount codes and promotional offers';
COMMENT ON TABLE service_change_logs IS 'Audit trail of all service modifications';
COMMENT ON TABLE service_notifications IS 'Notifications about service changes for supervisors and managers';