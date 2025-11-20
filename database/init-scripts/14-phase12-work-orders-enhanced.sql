-- ============================================================================
-- PHASE 12: Enhanced Work Orders System with Subtasks, Signatures & WebSocket
-- المرحلة 12: نظام أوامر العمل المحسّن مع المهام الفرعية والتوقيعات
-- ============================================================================

-- Create schema if not exists
CREATE SCHEMA IF NOT EXISTS work_orders_phase12;

-- ============================================================================
-- 1. SUBTASKS TABLE - جدول المهام الفرعية
-- ============================================================================

CREATE TABLE IF NOT EXISTS work_orders_phase12.subtasks (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    
    -- Task details
    task_number VARCHAR(50) UNIQUE NOT NULL, -- e.g., WO-12345-001
    title VARCHAR(255) NOT NULL,
    description TEXT,
    
    -- Assignment
    assigned_to INTEGER NOT NULL REFERENCES user_management.users(id),
    priority VARCHAR(20) DEFAULT 'Medium', -- Low, Medium, High, Critical
    
    -- Status tracking
    status VARCHAR(50) DEFAULT 'Pending', -- Pending, In_Progress, Postponed, Completed, Cancelled
    start_date TIMESTAMP WITH TIME ZONE,
    due_date TIMESTAMP WITH TIME ZONE NOT NULL,
    completed_at TIMESTAMP WITH TIME ZONE,
    
    -- Duration
    estimated_duration INTEGER, -- in minutes
    actual_duration INTEGER,
    
    -- Details
    findings JSONB, -- flexible structure for specific task findings
    notes TEXT,
    postponement_reason TEXT, -- recorded when status = Postponed
    postponed_until TIMESTAMP WITH TIME ZONE,
    
    -- Dependencies
    depends_on_subtask_id INTEGER REFERENCES work_orders_phase12.subtasks(id),
    
    -- Audit
    created_by INTEGER NOT NULL REFERENCES user_management.users(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_subtasks_work_order ON work_orders_phase12.subtasks(work_order_id);
CREATE INDEX idx_subtasks_assigned_to ON work_orders_phase12.subtasks(assigned_to);
CREATE INDEX idx_subtasks_status ON work_orders_phase12.subtasks(status);
CREATE INDEX idx_subtasks_due_date ON work_orders_phase12.subtasks(due_date);

-- ============================================================================
-- 2. SUBTASK HISTORY - تاريخ تغييرات المهام الفرعية
-- ============================================================================

CREATE TABLE IF NOT EXISTS work_orders_phase12.subtask_status_history (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    subtask_id INTEGER NOT NULL REFERENCES work_orders_phase12.subtasks(id) ON DELETE CASCADE,
    
    -- Status change
    previous_status VARCHAR(50),
    new_status VARCHAR(50) NOT NULL,
    
    -- Change details
    changed_by INTEGER NOT NULL REFERENCES user_management.users(id),
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    reason TEXT,
    
    -- Additional context
    postponement_details JSONB -- when status = Postponed
);

CREATE INDEX idx_subtask_history_subtask ON work_orders_phase12.subtask_status_history(subtask_id);
CREATE INDEX idx_subtask_history_changed_at ON work_orders_phase12.subtask_status_history(changed_at DESC);

-- ============================================================================
-- 3. DIGITAL SIGNATURES - التوقيعات الرقمية
-- ============================================================================

CREATE TABLE IF NOT EXISTS work_orders_phase12.signatures (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    
    -- Signer information
    signed_by INTEGER NOT NULL REFERENCES user_management.users(id),
    signer_name VARCHAR(255) NOT NULL,
    signer_role VARCHAR(100) NOT NULL, -- 'Supervisor', 'Engineer', 'Customer', 'Manager'
    
    -- Signature type
    signature_type VARCHAR(50) NOT NULL, -- 'Completion', 'Approval', 'Customer_Receipt'
    
    -- Signature data
    signature_image_url VARCHAR(500), -- base64 or URL to signature image
    signature_data JSONB, -- raw signature data (strokes, etc.)
    signature_timestamp TIMESTAMP WITH TIME ZONE NOT NULL,
    
    -- Verification
    is_verified BOOLEAN DEFAULT FALSE,
    verification_method VARCHAR(100), -- 'OTP', 'BiometricAuth', 'Manual'
    verified_at TIMESTAMP WITH TIME ZONE,
    verified_by INTEGER REFERENCES user_management.users(id),
    
    -- Additional info
    device_info JSONB, -- device used for signing
    location_data JSONB, -- GPS coordinates if available
    notes TEXT,
    
    -- Audit
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_signatures_work_order ON work_orders_phase12.signatures(work_order_id);
CREATE INDEX idx_signatures_signed_by ON work_orders_phase12.signatures(signed_by);
CREATE INDEX idx_signatures_type ON work_orders_phase12.signatures(signature_type);
CREATE INDEX idx_signatures_is_verified ON work_orders_phase12.signatures(is_verified);

-- ============================================================================
-- 4. WORK ORDER STATE HISTORY - تاريخ حالات أمر العمل
-- ============================================================================

CREATE TABLE IF NOT EXISTS work_orders_phase12.work_order_state_history (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    
    -- State transition
    previous_state VARCHAR(50),
    new_state VARCHAR(50) NOT NULL,
    
    -- Change details
    changed_by INTEGER NOT NULL REFERENCES user_management.users(id),
    changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    reason TEXT,
    
    -- Additional fields updated
    updated_fields JSONB
);

CREATE INDEX idx_work_order_history_work_order ON work_orders_phase12.work_order_state_history(work_order_id);
CREATE INDEX idx_work_order_history_changed_at ON work_orders_phase12.work_order_state_history(changed_at DESC);

-- ============================================================================
-- 5. WORK ORDER INSPECTION LINK - ربط الفحوصات بأوامر العمل
-- ============================================================================

CREATE TABLE IF NOT EXISTS work_orders_phase12.work_order_inspections (
    id SERIAL PRIMARY KEY,
    uuid UUID DEFAULT uuid_generate_v4() UNIQUE NOT NULL,
    work_order_id INTEGER NOT NULL REFERENCES work_orders.work_orders(id) ON DELETE CASCADE,
    inspection_id INTEGER NOT NULL REFERENCES public.inspections_v2(id) ON DELETE CASCADE,
    
    -- Relationship
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

CREATE INDEX idx_work_order_inspections_work_order ON work_orders_phase12.work_order_inspections(work_order_id);
CREATE INDEX idx_work_order_inspections_inspection ON work_orders_phase12.work_order_inspections(inspection_id);

-- ============================================================================
-- 6. VIEWS FOR REPORTING
-- ============================================================================

-- View: Active subtasks with assigned engineer info
CREATE OR REPLACE VIEW work_orders_phase12.active_subtasks_view AS
SELECT 
    s.id,
    s.uuid,
    s.task_number,
    s.title,
    s.status,
    s.priority,
    s.due_date,
    s.estimated_duration,
    u.id AS assigned_user_id,
    u.email AS assigned_email,
    u.full_name AS assigned_name,
    u.role AS assigned_role,
    wo.order_number,
    wo.id AS work_order_id,
    c.full_name AS customer_name,
    s.created_at,
    s.updated_at
FROM work_orders_phase12.subtasks s
JOIN user_management.users u ON s.assigned_to = u.id
JOIN work_orders.work_orders wo ON s.work_order_id = wo.id
JOIN user_management.users c ON wo.customer_id = c.id
WHERE s.status IN ('Pending', 'In_Progress');

-- View: Work order completion status
CREATE OR REPLACE VIEW work_orders_phase12.work_order_completion_view AS
SELECT 
    wo.id,
    wo.order_number,
    wo.status,
    COUNT(DISTINCT s.id) AS total_subtasks,
    COUNT(DISTINCT CASE WHEN s.status = 'Completed' THEN s.id END) AS completed_subtasks,
    ROUND(
        COUNT(DISTINCT CASE WHEN s.status = 'Completed' THEN s.id END)::NUMERIC 
        / COUNT(DISTINCT s.id) * 100, 2
    ) AS completion_percentage,
    COUNT(DISTINCT CASE WHEN s.status = 'Postponed' THEN s.id END) AS postponed_subtasks,
    COUNT(DISTINCT sig.id) AS total_signatures,
    COUNT(DISTINCT CASE WHEN sig.signature_type = 'Completion' AND sig.is_verified THEN sig.id END) AS verified_supervisor_signatures,
    COUNT(DISTINCT CASE WHEN sig.signature_type = 'Customer_Receipt' AND sig.is_verified THEN sig.id END) AS verified_customer_signatures
FROM work_orders.work_orders wo
LEFT JOIN work_orders_phase12.subtasks s ON wo.id = s.work_order_id
LEFT JOIN work_orders_phase12.signatures sig ON wo.id = sig.work_order_id
GROUP BY wo.id, wo.order_number, wo.status;

-- ============================================================================
-- 7. FUNCTIONS FOR BUSINESS LOGIC
-- ============================================================================

-- Function: Get subtask by work order
CREATE OR REPLACE FUNCTION work_orders_phase12.get_work_order_subtasks(
    p_work_order_id INTEGER
)
RETURNS TABLE (
    id INTEGER,
    task_number VARCHAR,
    title VARCHAR,
    status VARCHAR,
    priority VARCHAR,
    assigned_name VARCHAR,
    due_date TIMESTAMP WITH TIME ZONE,
    completion_percentage NUMERIC
) AS $$
SELECT 
    s.id,
    s.task_number,
    s.title,
    s.status,
    s.priority,
    u.full_name,
    s.due_date,
    CASE 
        WHEN s.estimated_duration > 0 THEN 
            ROUND((s.actual_duration::NUMERIC / s.estimated_duration) * 100, 2)
        ELSE 0
    END
FROM work_orders_phase12.subtasks s
JOIN user_management.users u ON s.assigned_to = u.id
WHERE s.work_order_id = p_work_order_id
ORDER BY s.due_date;
$$ LANGUAGE SQL;

-- Function: Update subtask status with history
CREATE OR REPLACE FUNCTION work_orders_phase12.update_subtask_status(
    p_subtask_id INTEGER,
    p_new_status VARCHAR,
    p_changed_by INTEGER,
    p_reason TEXT DEFAULT NULL,
    p_postponement_reason TEXT DEFAULT NULL,
    p_postponed_until TIMESTAMP DEFAULT NULL
)
RETURNS TABLE (
    success BOOLEAN,
    message VARCHAR
) AS $$
DECLARE
    v_previous_status VARCHAR;
BEGIN
    -- Get current status
    SELECT status INTO v_previous_status FROM work_orders_phase12.subtasks WHERE id = p_subtask_id;
    
    -- Update subtask status
    UPDATE work_orders_phase12.subtasks
    SET 
        status = p_new_status,
        postponement_reason = CASE WHEN p_new_status = 'Postponed' THEN p_postponement_reason ELSE NULL END,
        postponed_until = CASE WHEN p_new_status = 'Postponed' THEN p_postponed_until ELSE NULL END,
        completed_at = CASE WHEN p_new_status = 'Completed' THEN CURRENT_TIMESTAMP ELSE NULL END,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_subtask_id;
    
    -- Record in history
    INSERT INTO work_orders_phase12.subtask_status_history 
    (subtask_id, previous_status, new_status, changed_by, reason, postponement_details)
    VALUES (
        p_subtask_id, 
        v_previous_status, 
        p_new_status, 
        p_changed_by,
        p_reason,
        CASE WHEN p_new_status = 'Postponed' THEN 
            jsonb_build_object(
                'reason', p_postponement_reason,
                'postponed_until', p_postponed_until
            )
        ELSE NULL END
    );
    
    RETURN QUERY SELECT TRUE::BOOLEAN, 'Status updated successfully'::VARCHAR;
EXCEPTION WHEN OTHERS THEN
    RETURN QUERY SELECT FALSE::BOOLEAN, 'Error updating status'::VARCHAR;
END;
$$ LANGUAGE PLPGSQL;

-- Function: Generate signature verification code
CREATE OR REPLACE FUNCTION work_orders_phase12.generate_signature_verification_code()
RETURNS VARCHAR AS $$
BEGIN
    RETURN LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
END;
$$ LANGUAGE PLPGSQL;

-- Function: Check if work order can be closed (all signatures present)
CREATE OR REPLACE FUNCTION work_orders_phase12.can_close_work_order(p_work_order_id INTEGER)
RETURNS BOOLEAN AS $$
DECLARE
    v_has_supervisor_signature BOOLEAN;
    v_has_customer_signature BOOLEAN;
    v_all_subtasks_done BOOLEAN;
BEGIN
    -- Check supervisor signature
    SELECT EXISTS(
        SELECT 1 FROM work_orders_phase12.signatures
        WHERE work_order_id = p_work_order_id 
        AND signature_type = 'Completion' 
        AND is_verified = TRUE
    ) INTO v_has_supervisor_signature;
    
    -- Check customer signature
    SELECT EXISTS(
        SELECT 1 FROM work_orders_phase12.signatures
        WHERE work_order_id = p_work_order_id 
        AND signature_type = 'Customer_Receipt' 
        AND is_verified = TRUE
    ) INTO v_has_customer_signature;
    
    -- Check all subtasks completed
    SELECT NOT EXISTS(
        SELECT 1 FROM work_orders_phase12.subtasks
        WHERE work_order_id = p_work_order_id
        AND status NOT IN ('Completed', 'Cancelled')
    ) INTO v_all_subtasks_done;
    
    RETURN v_has_supervisor_signature AND v_has_customer_signature AND v_all_subtasks_done;
END;
$$ LANGUAGE PLPGSQL;

-- ============================================================================
-- 8. TRIGGERS FOR AUDIT LOGGING
-- ============================================================================

CREATE OR REPLACE FUNCTION work_orders_phase12.log_subtask_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.status IS DISTINCT FROM OLD.status) THEN
        INSERT INTO work_orders_phase12.subtask_status_history 
        (subtask_id, previous_status, new_status, changed_by, changed_at)
        VALUES (NEW.id, OLD.status, NEW.status, NEW.updated_at::INTEGER, CURRENT_TIMESTAMP);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER trigger_log_subtask_changes
AFTER UPDATE ON work_orders_phase12.subtasks
FOR EACH ROW
EXECUTE FUNCTION work_orders_phase12.log_subtask_changes();

-- ============================================================================
-- 9. SAMPLE DATA (OPTIONAL - for testing)
-- ============================================================================

-- Insert sample postponement reasons
INSERT INTO work_orders_phase12.subtask_status_history 
(subtask_id, previous_status, new_status, changed_by, reason)
VALUES 
-- This will be populated when subtasks are created
ON CONFLICT DO NOTHING;

-- ============================================================================
-- 10. RBAC PERMISSIONS (if not already in Phase 10)
-- ============================================================================

-- Note: These permissions should be added to the RBAC system
-- INSERT INTO rbac_system.permissions (name, category, resource, action, description)
-- VALUES
-- ('view_work_orders', 'Work Orders', 'work_order', 'view', 'View work orders'),
-- ('create_work_orders', 'Work Orders', 'work_order', 'create', 'Create work orders'),
-- ('edit_work_orders', 'Work Orders', 'work_order', 'edit', 'Edit work orders'),
-- ('manage_subtasks', 'Work Orders', 'subtask', 'manage', 'Manage subtasks'),
-- ('sign_work_orders', 'Work Orders', 'signature', 'sign', 'Sign work orders'),
-- ('view_signatures', 'Work Orders', 'signature', 'view', 'View signatures');

-- ============================================================================
-- 11. GRANT PERMISSIONS
-- ============================================================================

GRANT SELECT ON ALL TABLES IN SCHEMA work_orders_phase12 TO yaman_user;
GRANT INSERT, UPDATE ON ALL TABLES IN SCHEMA work_orders_phase12 TO yaman_user;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA work_orders_phase12 TO yaman_user;

-- ============================================================================
-- End of Phase 12 Database Schema
-- ============================================================================