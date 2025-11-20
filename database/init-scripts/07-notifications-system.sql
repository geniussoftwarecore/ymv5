-- ============================================================================
-- NOTIFICATIONS SYSTEM - Phase 4
-- ============================================================================
-- This schema implements a comprehensive notification system with support for:
-- - Multiple channels (Email, WhatsApp, SMS)
-- - Detailed recipient tracking
-- - Full audit trail
-- ============================================================================

-- Drop existing objects if they exist (for development/testing)
-- DROP TABLE IF EXISTS notification_recipients CASCADE;
-- DROP TABLE IF EXISTS notifications CASCADE;

-- ============================================================================
-- TABLE: notifications
-- Purpose: Store the master records of all sent notifications
-- ============================================================================
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    
    -- Content
    title VARCHAR(255) NOT NULL COMMENT 'Notification title (for email subject)',
    content TEXT NOT NULL COMMENT 'Notification message content',
    
    -- Channels (comma-separated: "Email,WhatsApp,SMS")
    channels VARCHAR(100) NOT NULL COMMENT 'Channels used: Email,WhatsApp,SMS',
    email_channel BOOLEAN DEFAULT FALSE,
    whatsapp_channel BOOLEAN DEFAULT FALSE,
    sms_channel BOOLEAN DEFAULT FALSE,
    
    -- Audience
    audience_type VARCHAR(50) NOT NULL DEFAULT 'all' COMMENT 'all, role_based, or specific_users',
    audience_description VARCHAR(255) COMMENT 'Description of target audience',
    
    -- Statistics
    total_recipients INTEGER DEFAULT 0,
    email_sent INTEGER DEFAULT 0,
    email_failed INTEGER DEFAULT 0,
    whatsapp_sent INTEGER DEFAULT 0,
    whatsapp_failed INTEGER DEFAULT 0,
    sms_sent INTEGER DEFAULT 0,
    sms_failed INTEGER DEFAULT 0,
    
    -- Metadata
    sent_by INTEGER COMMENT 'User ID who sent this notification',
    sent_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    -- Status
    status VARCHAR(50) NOT NULL DEFAULT 'completed' COMMENT 'pending, in_progress, completed, failed',
    error_message TEXT COMMENT 'If status is failed, store error details',
    
    -- Foreign key
    CONSTRAINT fk_notifications_sent_by 
        FOREIGN KEY (sent_by) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================================
-- TABLE: notification_recipients
-- Purpose: Track individual delivery status for each recipient and channel
-- ============================================================================
CREATE TABLE IF NOT EXISTS notification_recipients (
    id SERIAL PRIMARY KEY,
    
    -- References
    notification_id INTEGER NOT NULL,
    recipient_id INTEGER NOT NULL,
    
    -- Recipient contact info (cached for audit trail)
    recipient_email VARCHAR(255),
    recipient_phone VARCHAR(20),
    recipient_name VARCHAR(255),
    
    -- Channel delivery status
    email_status VARCHAR(50) DEFAULT 'pending' COMMENT 'pending, sent, failed',
    email_error VARCHAR(255),
    
    whatsapp_status VARCHAR(50) DEFAULT 'pending' COMMENT 'pending, sent, failed',
    whatsapp_error VARCHAR(255),
    
    sms_status VARCHAR(50) DEFAULT 'pending' COMMENT 'pending, sent, failed',
    sms_error VARCHAR(255),
    
    -- Timestamps
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    email_sent_at TIMESTAMP,
    whatsapp_sent_at TIMESTAMP,
    sms_sent_at TIMESTAMP,
    
    -- External tracking (for SMS/WhatsApp service provider IDs)
    email_provider_id VARCHAR(255),
    whatsapp_provider_id VARCHAR(255),
    sms_provider_id VARCHAR(255),
    
    CONSTRAINT fk_notification_recipients_notification 
        FOREIGN KEY (notification_id) REFERENCES notifications(id) ON DELETE CASCADE,
    CONSTRAINT fk_notification_recipients_recipient 
        FOREIGN KEY (recipient_id) REFERENCES users(id) ON DELETE CASCADE,
    
    CONSTRAINT unique_notification_recipient 
        UNIQUE(notification_id, recipient_id)
);

-- ============================================================================
-- INDEXES for Performance
-- ============================================================================

-- For fetching latest notifications
CREATE INDEX IF NOT EXISTS idx_notifications_sent_at 
    ON notifications(sent_at DESC);

-- For filtering by sender
CREATE INDEX IF NOT EXISTS idx_notifications_sent_by 
    ON notifications(sent_by);

-- For filtering by status
CREATE INDEX IF NOT EXISTS idx_notifications_status 
    ON notifications(status);

-- For channel filtering
CREATE INDEX IF NOT EXISTS idx_notifications_email_channel 
    ON notifications(email_channel) WHERE email_channel = TRUE;

CREATE INDEX IF NOT EXISTS idx_notifications_whatsapp_channel 
    ON notifications(whatsapp_channel) WHERE whatsapp_channel = TRUE;

CREATE INDEX IF NOT EXISTS idx_notifications_sms_channel 
    ON notifications(sms_channel) WHERE sms_channel = TRUE;

-- For recipient lookups
CREATE INDEX IF NOT EXISTS idx_notification_recipients_notification 
    ON notification_recipients(notification_id);

CREATE INDEX IF NOT EXISTS idx_notification_recipients_recipient 
    ON notification_recipients(recipient_id);

-- For status tracking
CREATE INDEX IF NOT EXISTS idx_notification_recipients_email_status 
    ON notification_recipients(email_status);

CREATE INDEX IF NOT EXISTS idx_notification_recipients_whatsapp_status 
    ON notification_recipients(whatsapp_status);

CREATE INDEX IF NOT EXISTS idx_notification_recipients_sms_status 
    ON notification_recipients(sms_status);

-- For audit trail
CREATE INDEX IF NOT EXISTS idx_notification_recipients_created_at 
    ON notification_recipients(created_at DESC);

-- ============================================================================
-- VIEWS for Common Queries
-- ============================================================================

-- View for getting notification summary with statistics
CREATE OR REPLACE VIEW notification_summary AS
SELECT 
    n.id,
    n.title,
    n.content,
    n.channels,
    n.audience_type,
    n.total_recipients,
    n.email_sent,
    n.email_failed,
    n.whatsapp_sent,
    n.whatsapp_failed,
    n.sms_sent,
    n.sms_failed,
    n.status,
    n.sent_at,
    u.id as sent_by_id,
    u.full_name as sent_by_name,
    u.email as sent_by_email,
    CAST(n.total_recipients AS FLOAT) as total_success_rate,
    CASE 
        WHEN n.total_recipients = 0 THEN 0
        ELSE ROUND(
            ((n.email_sent + n.whatsapp_sent + n.sms_sent)::FLOAT / 
             (n.total_recipients * 3)) * 100, 2
        )
    END as overall_success_percentage
FROM notifications n
LEFT JOIN users u ON n.sent_by = u.id
ORDER BY n.sent_at DESC;

-- View for getting notification recipients summary
CREATE OR REPLACE VIEW notification_recipients_summary AS
SELECT 
    nr.notification_id,
    nr.recipient_id,
    nr.recipient_name,
    nr.recipient_email,
    nr.recipient_phone,
    CASE 
        WHEN nr.email_status = 'sent' AND nr.whatsapp_status = 'sent' AND nr.sms_status = 'sent' 
            THEN 'fully_delivered'
        WHEN nr.email_status = 'sent' OR nr.whatsapp_status = 'sent' OR nr.sms_status = 'sent' 
            THEN 'partially_delivered'
        WHEN nr.email_status = 'failed' AND nr.whatsapp_status = 'failed' AND nr.sms_status = 'failed' 
            THEN 'failed'
        ELSE 'pending'
    END as overall_status,
    nr.email_status,
    nr.whatsapp_status,
    nr.sms_status,
    nr.created_at
FROM notification_recipients nr
ORDER BY nr.created_at DESC;

-- ============================================================================
-- FUNCTIONS for Common Operations
-- ============================================================================

-- Function to update notification statistics
CREATE OR REPLACE FUNCTION update_notification_stats(
    notification_id_param INTEGER
)
RETURNS void AS $$
BEGIN
    UPDATE notifications
    SET 
        total_recipients = (
            SELECT COUNT(DISTINCT recipient_id) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param
        ),
        email_sent = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND email_status = 'sent'
        ),
        email_failed = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND email_status = 'failed'
        ),
        whatsapp_sent = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND whatsapp_status = 'sent'
        ),
        whatsapp_failed = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND whatsapp_status = 'failed'
        ),
        sms_sent = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND sms_status = 'sent'
        ),
        sms_failed = (
            SELECT COUNT(*) 
            FROM notification_recipients 
            WHERE notification_id = notification_id_param 
            AND sms_status = 'failed'
        ),
        updated_at = CURRENT_TIMESTAMP
    WHERE id = notification_id_param;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- COMMENTS for Documentation
-- ============================================================================

COMMENT ON TABLE notifications IS 'Master table for all notifications sent through the system';
COMMENT ON TABLE notification_recipients IS 'Detailed delivery tracking for each recipient and channel';
COMMENT ON COLUMN notifications.channels IS 'Comma-separated list of channels used';
COMMENT ON COLUMN notifications.audience_type IS 'Type of audience: all (everyone), role_based, specific_users';
COMMENT ON COLUMN notification_recipients.email_status IS 'Email delivery status: pending, sent, or failed';
COMMENT ON COLUMN notification_recipients.whatsapp_status IS 'WhatsApp delivery status: pending, sent, or failed';
COMMENT ON COLUMN notification_recipients.sms_status IS 'SMS delivery status: pending, sent, or failed';

-- ============================================================================
-- END OF NOTIFICATIONS SYSTEM SCHEMA
-- ============================================================================