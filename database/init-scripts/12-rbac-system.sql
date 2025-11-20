-- ============================================================================
-- RBAC (Role-Based Access Control) System - Phase 10
-- Yaman Hybrid Workshop Management System
-- ============================================================================
-- This schema implements a complete RBAC system with:
-- - 5 default static roles (Engineer, Sales, Supervisor, Customer, Admin)
-- - Dynamic role support for future extensibility
-- - Permission management (initially 15 core permissions)
-- - Many-to-Many relationships for flexibility
-- ============================================================================

-- ============================================================================
-- 1. ROLES TABLE - Stores both static and dynamic roles
-- ============================================================================
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    type VARCHAR(20) NOT NULL DEFAULT 'static', -- 'static' or 'dynamic'
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT role_type_check CHECK (type IN ('static', 'dynamic')),
    CONSTRAINT valid_role_name CHECK (name ~ '^[a-zA-Z0-9_\-]{3,}$')
);

-- Create index for faster lookups
CREATE INDEX idx_roles_name ON roles(name);
CREATE INDEX idx_roles_type ON roles(type);
CREATE INDEX idx_roles_active ON roles(is_active);

-- ============================================================================
-- 2. PERMISSIONS TABLE - Stores all available permissions
-- ============================================================================
CREATE TABLE IF NOT EXISTS permissions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) UNIQUE NOT NULL,
    description TEXT,
    category VARCHAR(50), -- 'user_management', 'service', 'inspection', 'reports', 'system', 'delivery'
    resource VARCHAR(100), -- The resource this permission applies to (e.g., 'customer', 'inspection', 'service')
    action VARCHAR(50), -- The action (e.g., 'create', 'read', 'update', 'delete', 'export')
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT valid_permission_name CHECK (name ~ '^[a-z_]{3,}$')
);

-- Create indexes
CREATE INDEX idx_permissions_category ON permissions(category);
CREATE INDEX idx_permissions_resource ON permissions(resource);
CREATE INDEX idx_permissions_action ON permissions(action);
CREATE INDEX idx_permissions_active ON permissions(is_active);

-- ============================================================================
-- 3. USER_ROLES JUNCTION TABLE - Links users to roles (Many-to-Many)
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_roles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by INTEGER, -- Admin who assigned this role
    
    CONSTRAINT fk_user_roles_user_id 
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_roles_role_id 
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    CONSTRAINT unique_user_role UNIQUE(user_id, role_id)
);

-- Create indexes
CREATE INDEX idx_user_roles_user_id ON user_roles(user_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);

-- ============================================================================
-- 4. ROLE_PERMISSIONS JUNCTION TABLE - Links roles to permissions (Many-to-Many)
-- ============================================================================
CREATE TABLE IF NOT EXISTS role_permissions (
    id SERIAL PRIMARY KEY,
    role_id INTEGER NOT NULL,
    permission_id INTEGER NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_by INTEGER, -- Admin who assigned this permission to role
    
    CONSTRAINT fk_role_permissions_role_id 
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    CONSTRAINT fk_role_permissions_permission_id 
        FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE,
    CONSTRAINT unique_role_permission UNIQUE(role_id, permission_id)
);

-- Create indexes
CREATE INDEX idx_role_permissions_role_id ON role_permissions(role_id);
CREATE INDEX idx_role_permissions_permission_id ON role_permissions(permission_id);

-- ============================================================================
-- 5. AUDIT LOG TABLE - Track all role and permission changes
-- ============================================================================
CREATE TABLE IF NOT EXISTS rbac_audit_log (
    id SERIAL PRIMARY KEY,
    action VARCHAR(50) NOT NULL, -- 'create_role', 'update_role', 'delete_role', 'assign_permission', 'revoke_permission', 'assign_user_role', 'revoke_user_role'
    entity_type VARCHAR(50) NOT NULL, -- 'role', 'permission', 'user_role', 'role_permission'
    entity_id INTEGER,
    old_value JSONB,
    new_value JSONB,
    performed_by INTEGER, -- User who performed this action
    performed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45), -- IPv4 or IPv6
    description TEXT
);

-- Create indexes
CREATE INDEX idx_rbac_audit_entity ON rbac_audit_log(entity_type, entity_id);
CREATE INDEX idx_rbac_audit_action ON rbac_audit_log(action);
CREATE INDEX idx_rbac_audit_performed_by ON rbac_audit_log(performed_by);
CREATE INDEX idx_rbac_audit_performed_at ON rbac_audit_log(performed_at DESC);

-- ============================================================================
-- 6. UTILITY VIEWS - For easier querying
-- ============================================================================

-- View: Get user permissions (flattened)
CREATE OR REPLACE VIEW user_permissions_view AS
SELECT 
    u.id as user_id,
    u.email,
    u.full_name,
    r.id as role_id,
    r.name as role_name,
    r.type as role_type,
    p.id as permission_id,
    p.name as permission_name,
    p.category,
    p.resource,
    p.action,
    r.is_active as role_active,
    p.is_active as permission_active
FROM users u
INNER JOIN user_roles ur ON u.id = ur.user_id
INNER JOIN roles r ON ur.role_id = r.id
INNER JOIN role_permissions rp ON r.id = rp.role_id
INNER JOIN permissions p ON rp.permission_id = p.id
WHERE u.is_active = TRUE 
  AND r.is_active = TRUE 
  AND p.is_active = TRUE;

-- View: Get role summary
CREATE OR REPLACE VIEW role_summary_view AS
SELECT 
    r.id,
    r.name,
    r.description,
    r.type,
    COUNT(DISTINCT ur.user_id) as user_count,
    COUNT(DISTINCT rp.permission_id) as permission_count,
    r.is_active,
    r.created_at,
    r.updated_at
FROM roles r
LEFT JOIN user_roles ur ON r.id = ur.role_id
LEFT JOIN role_permissions rp ON r.id = rp.role_id
GROUP BY r.id, r.name, r.description, r.type, r.is_active, r.created_at, r.updated_at;

-- View: Get role permissions summary
CREATE OR REPLACE VIEW role_permissions_view AS
SELECT 
    r.id as role_id,
    r.name as role_name,
    r.type as role_type,
    COUNT(DISTINCT p.id) as total_permissions,
    COUNT(DISTINCT CASE WHEN p.category = 'user_management' THEN p.id END) as user_mgmt_perms,
    COUNT(DISTINCT CASE WHEN p.category = 'service' THEN p.id END) as service_perms,
    COUNT(DISTINCT CASE WHEN p.category = 'inspection' THEN p.id END) as inspection_perms,
    COUNT(DISTINCT CASE WHEN p.category = 'reports' THEN p.id END) as report_perms,
    COUNT(DISTINCT CASE WHEN p.category = 'delivery' THEN p.id END) as delivery_perms,
    COUNT(DISTINCT CASE WHEN p.category = 'system' THEN p.id END) as system_perms
FROM roles r
LEFT JOIN role_permissions rp ON r.id = rp.role_id
LEFT JOIN permissions p ON rp.permission_id = p.id AND p.is_active = TRUE
GROUP BY r.id, r.name, r.type;

-- ============================================================================
-- 7. HELPER FUNCTIONS
-- ============================================================================

-- Function: Check if user has permission
CREATE OR REPLACE FUNCTION user_has_permission(
    p_user_id INTEGER,
    p_permission_name VARCHAR
) RETURNS BOOLEAN AS $$
DECLARE
    v_has_permission BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1
        FROM user_roles ur
        INNER JOIN role_permissions rp ON ur.role_id = rp.role_id
        INNER JOIN permissions p ON rp.permission_id = p.id
        WHERE ur.user_id = p_user_id
          AND p.name = p_permission_name
          AND ur.role_id IN (
              SELECT role_id FROM roles WHERE is_active = TRUE
          )
          AND p.is_active = TRUE
    ) INTO v_has_permission;
    
    RETURN v_has_permission;
END;
$$ LANGUAGE plpgsql;

-- Function: Check if user has role
CREATE OR REPLACE FUNCTION user_has_role(
    p_user_id INTEGER,
    p_role_name VARCHAR
) RETURNS BOOLEAN AS $$
DECLARE
    v_has_role BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1
        FROM user_roles ur
        INNER JOIN roles r ON ur.role_id = r.id
        WHERE ur.user_id = p_user_id
          AND r.name = p_role_name
          AND r.is_active = TRUE
    ) INTO v_has_role;
    
    RETURN v_has_role;
END;
$$ LANGUAGE plpgsql;

-- Function: Get user roles (as comma-separated string)
CREATE OR REPLACE FUNCTION get_user_roles(
    p_user_id INTEGER
) RETURNS TEXT AS $$
DECLARE
    v_roles TEXT;
BEGIN
    SELECT STRING_AGG(r.name, ', ' ORDER BY r.name)
    INTO v_roles
    FROM user_roles ur
    INNER JOIN roles r ON ur.role_id = r.id
    WHERE ur.user_id = p_user_id
      AND r.is_active = TRUE;
    
    RETURN COALESCE(v_roles, 'No roles assigned');
END;
$$ LANGUAGE plpgsql;

-- Function: Get user permissions (as JSON array)
CREATE OR REPLACE FUNCTION get_user_permissions_json(
    p_user_id INTEGER
) RETURNS JSONB AS $$
DECLARE
    v_permissions JSONB;
BEGIN
    SELECT JSONB_AGG(JSONB_BUILD_OBJECT(
        'id', p.id,
        'name', p.name,
        'category', p.category,
        'resource', p.resource,
        'action', p.action
    ) ORDER BY p.name)
    INTO v_permissions
    FROM (
        SELECT DISTINCT p.id, p.name, p.category, p.resource, p.action
        FROM user_roles ur
        INNER JOIN role_permissions rp ON ur.role_id = rp.role_id
        INNER JOIN permissions p ON rp.permission_id = p.id
        WHERE ur.user_id = p_user_id
          AND p.is_active = TRUE
    ) p;
    
    RETURN COALESCE(v_permissions, '[]'::JSONB);
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- 8. TRIGGERS - Auto-update timestamps
-- ============================================================================

CREATE OR REPLACE FUNCTION update_role_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_roles_update_timestamp
BEFORE UPDATE ON roles
FOR EACH ROW
EXECUTE FUNCTION update_role_timestamp();

-- ============================================================================
-- 9. INSERT DEFAULT STATIC ROLES
-- ============================================================================

INSERT INTO roles (name, description, type, is_active) VALUES
    ('engineer', '👨‍🔧 فني الإصلاح - مسؤول عن إصلاح المركبات والتشخيص', 'static', TRUE),
    ('sales', '🧑‍💼 فريق المبيعات - التعامل مع العملاء والعروض', 'static', TRUE),
    ('supervisor', '👨‍🏫 المشرف - الإشراف على عمليات الورش والفحوصات', 'static', TRUE),
    ('customer', '👤 العميل - المستخدم العادي للخدمات', 'static', TRUE),
    ('admin', '👨‍💼 مدير النظام - إدارة كاملة للنظام والصلاحيات', 'static', TRUE)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- 10. INSERT DEFAULT PERMISSIONS (15 Core Permissions)
-- ============================================================================

INSERT INTO permissions (name, description, category, resource, action, is_active) VALUES
    -- User Management (3 permissions)
    ('create_user', 'إنشاء مستخدم جديد في النظام', 'user_management', 'user', 'create', TRUE),
    ('edit_user', 'تعديل بيانات مستخدم', 'user_management', 'user', 'update', TRUE),
    ('delete_user', 'حذف مستخدم من النظام', 'user_management', 'user', 'delete', TRUE),
    
    -- Service Management (3 permissions)
    ('create_service', 'إنشاء خدمة أو سعر جديد', 'service', 'service', 'create', TRUE),
    ('edit_service', 'تعديل تفاصيل الخدمة', 'service', 'service', 'update', TRUE),
    ('delete_service', 'حذف خدمة من النظام', 'service', 'service', 'delete', TRUE),
    
    -- Inspection Management (3 permissions)
    ('create_inspection', 'إنشاء فحص جديد للمركبة', 'inspection', 'inspection', 'create', TRUE),
    ('edit_inspection', 'تعديل بيانات الفحص', 'inspection', 'inspection', 'update', TRUE),
    ('delete_inspection', 'حذف فحص من النظام', 'inspection', 'inspection', 'delete', TRUE),
    
    -- Reports & Analytics (2 permissions)
    ('view_reports', 'عرض التقارير والإحصائيات', 'reports', 'report', 'read', TRUE),
    ('export_reports', 'تصدير التقارير إلى ملفات', 'reports', 'report', 'export', TRUE),
    
    -- Delivery & Ratings (2 permissions)
    ('rate_service', 'تقييم الخدمة المقدمة', 'delivery', 'rating', 'create', TRUE),
    ('view_ratings', 'عرض تقييمات الخدمات', 'delivery', 'rating', 'read', TRUE),
    
    -- System Management (2 permissions)
    ('manage_roles', 'إدارة الأدوار والصلاحيات', 'system', 'role', 'manage', TRUE),
    ('view_audit_log', 'عرض سجل تتبع النشاطات', 'system', 'audit', 'read', TRUE)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- 11. ASSIGN DEFAULT PERMISSIONS TO ROLES
-- ============================================================================

-- ENGINEER Role: Create/Edit/Delete Inspections, View Reports
INSERT INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'engineer' LIMIT 1),
       id FROM permissions WHERE name IN (
           'create_inspection', 'edit_inspection', 'delete_inspection',
           'view_reports', 'rate_service', 'view_ratings'
       )
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- SALES Role: Create/Edit/Delete Services, Create Users, View Reports, Rate Service
INSERT INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'sales' LIMIT 1),
       id FROM permissions WHERE name IN (
           'create_service', 'edit_service', 'delete_service',
           'create_user', 'edit_user',
           'view_reports', 'rate_service', 'view_ratings'
       )
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- SUPERVISOR Role: All permissions except manage_roles
INSERT INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'supervisor' LIMIT 1),
       id FROM permissions WHERE name != 'manage_roles'
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- CUSTOMER Role: Rate Service, View Ratings, View Reports
INSERT INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'customer' LIMIT 1),
       id FROM permissions WHERE name IN (
           'rate_service', 'view_ratings', 'view_reports'
       )
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- ADMIN Role: All permissions
INSERT INTO role_permissions (role_id, permission_id)
SELECT (SELECT id FROM roles WHERE name = 'admin' LIMIT 1),
       id FROM permissions
ON CONFLICT (role_id, permission_id) DO NOTHING;

-- ============================================================================
-- 12. GRANT ACCESS TO admin USER (if exists)
-- ============================================================================

DO $$
DECLARE
    v_admin_user_id INTEGER;
    v_admin_role_id INTEGER;
BEGIN
    -- Find admin user
    SELECT id INTO v_admin_user_id FROM users WHERE email = 'admin@yaman.local' LIMIT 1;
    
    -- Find admin role
    SELECT id INTO v_admin_role_id FROM roles WHERE name = 'admin' LIMIT 1;
    
    -- Assign admin role to admin user if both exist
    IF v_admin_user_id IS NOT NULL AND v_admin_role_id IS NOT NULL THEN
        INSERT INTO user_roles (user_id, role_id, assigned_by)
        VALUES (v_admin_user_id, v_admin_role_id, v_admin_user_id)
        ON CONFLICT (user_id, role_id) DO NOTHING;
    END IF;
END $$;

-- ============================================================================
-- 13. SAMPLE DATA FOR TESTING (Optional)
-- ============================================================================

-- Uncomment to create test users with different roles
/*
-- Create test users and assign roles
INSERT INTO user_roles (user_id, role_id, assigned_by)
SELECT u.id, r.id, (SELECT id FROM users WHERE email = 'admin@yaman.local' LIMIT 1)
FROM users u, roles r
WHERE u.email = 'engineer@yaman.local' AND r.name = 'engineer'
ON CONFLICT (user_id, role_id) DO NOTHING;

INSERT INTO user_roles (user_id, role_id, assigned_by)
SELECT u.id, r.id, (SELECT id FROM users WHERE email = 'admin@yaman.local' LIMIT 1)
FROM users u, roles r
WHERE u.email = 'sales@yaman.local' AND r.name = 'sales'
ON CONFLICT (user_id, role_id) DO NOTHING;
*/

-- ============================================================================
-- END OF RBAC SYSTEM SCHEMA
-- ============================================================================