# ============================================================================
# RBAC Models - Phase 10
# Role-Based Access Control System Models
# ============================================================================

from sqlalchemy import Column, Integer, String, Boolean, DateTime, ForeignKey, Text, Enum, JSONB
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
import enum

Base = declarative_base()

# ============================================================================
# Role Model
# ============================================================================
class Role(Base):
    """
    Represents a role in the system.
    Can be static (predefined) or dynamic (user-created).
    """
    __tablename__ = "roles"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), unique=True, nullable=False, index=True)
    description = Column(Text)
    type = Column(String(20), default='static', nullable=False)  # 'static' or 'dynamic'
    is_active = Column(Boolean, default=True, index=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    permissions = relationship(
        "Permission",
        secondary="role_permissions",
        back_populates="roles",
        cascade="all, delete"
    )
    users = relationship(
        "User",
        secondary="user_roles",
        back_populates="roles",
        cascade="all, delete"
    )
    
    def __repr__(self):
        return f"<Role(id={self.id}, name={self.name}, type={self.type})>"


# ============================================================================
# Permission Model
# ============================================================================
class Permission(Base):
    """
    Represents a permission/capability in the system.
    Each permission belongs to a category and specifies a resource and action.
    """
    __tablename__ = "permissions"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(150), unique=True, nullable=False, index=True)
    description = Column(Text)
    category = Column(String(50), index=True)  # 'user_management', 'service', 'inspection', etc.
    resource = Column(String(100), index=True)  # 'user', 'service', 'inspection', 'report', etc.
    action = Column(String(50), index=True)  # 'create', 'read', 'update', 'delete', 'export', etc.
    is_active = Column(Boolean, default=True, index=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    roles = relationship(
        "Role",
        secondary="role_permissions",
        back_populates="permissions",
        cascade="all, delete"
    )
    
    def __repr__(self):
        return f"<Permission(id={self.id}, name={self.name}, category={self.category})>"


# ============================================================================
# UserRole Model (Junction Table)
# ============================================================================
class UserRole(Base):
    """
    Junction table linking users to roles (Many-to-Many).
    Tracks when a role was assigned and by whom.
    """
    __tablename__ = "user_roles"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    role_id = Column(Integer, ForeignKey("roles.id", ondelete="CASCADE"), nullable=False, index=True)
    assigned_at = Column(DateTime, default=datetime.utcnow)
    assigned_by = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    
    def __repr__(self):
        return f"<UserRole(user_id={self.user_id}, role_id={self.role_id})>"


# ============================================================================
# RolePermission Model (Junction Table)
# ============================================================================
class RolePermission(Base):
    """
    Junction table linking roles to permissions (Many-to-Many).
    Tracks when a permission was assigned to a role and by whom.
    """
    __tablename__ = "role_permissions"
    
    id = Column(Integer, primary_key=True, index=True)
    role_id = Column(Integer, ForeignKey("roles.id", ondelete="CASCADE"), nullable=False, index=True)
    permission_id = Column(Integer, ForeignKey("permissions.id", ondelete="CASCADE"), nullable=False, index=True)
    assigned_at = Column(DateTime, default=datetime.utcnow)
    assigned_by = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    
    def __repr__(self):
        return f"<RolePermission(role_id={self.role_id}, permission_id={self.permission_id})>"


# ============================================================================
# RBAC Audit Log Model
# ============================================================================
class RBACAuditLog(Base):
    """
    Audit log for tracking all RBAC-related changes.
    Useful for compliance and debugging.
    """
    __tablename__ = "rbac_audit_log"
    
    id = Column(Integer, primary_key=True, index=True)
    action = Column(String(50), nullable=False, index=True)  # 'create_role', 'assign_permission', etc.
    entity_type = Column(String(50), nullable=False, index=True)  # 'role', 'permission', 'user_role', etc.
    entity_id = Column(Integer, index=True)
    old_value = Column(JSONB)
    new_value = Column(JSONB)
    performed_by = Column(Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True, index=True)
    performed_at = Column(DateTime, default=datetime.utcnow, index=True)
    ip_address = Column(String(45))  # IPv4 or IPv6
    description = Column(Text)
    
    def __repr__(self):
        return f"<RBACAuditLog(id={self.id}, action={self.action}, entity_type={self.entity_type})>"