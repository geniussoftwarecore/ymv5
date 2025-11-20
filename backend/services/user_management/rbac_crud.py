# ============================================================================
# RBAC CRUD Operations - Phase 10
# Database operations for Role-Based Access Control System
# ============================================================================

from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, func, text
from datetime import datetime, timedelta
import logging
from typing import List, Optional, Dict, Any

from .rbac_models import Role, Permission, UserRole, RolePermission, RBACAuditLog

logger = logging.getLogger(__name__)

# ============================================================================
# ROLE CRUD OPERATIONS
# ============================================================================

class RolesCRUD:
    """CRUD operations for Roles"""
    
    @staticmethod
    def create_role(
        db: Session,
        name: str,
        description: str = None,
        role_type: str = 'dynamic',
        created_by: int = None
    ) -> Role:
        """
        Create a new role.
        
        Args:
            db: Database session
            name: Role name (unique)
            description: Role description
            role_type: 'static' or 'dynamic'
            created_by: User ID of creator
            
        Returns:
            Created Role object
        """
        try:
            role = Role(
                name=name.lower().strip(),
                description=description,
                type=role_type,
                is_active=True
            )
            db.add(role)
            db.commit()
            db.refresh(role)
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'create_role', 'role', role.id,
                new_value={'name': name, 'type': role_type},
                performed_by=created_by
            )
            
            logger.info(f"Role created: {name} (ID: {role.id})")
            return role
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating role: {str(e)}")
            raise
    
    @staticmethod
    def get_role_by_id(db: Session, role_id: int) -> Optional[Role]:
        """Get role by ID"""
        return db.query(Role).filter(Role.id == role_id).first()
    
    @staticmethod
    def get_role_by_name(db: Session, name: str) -> Optional[Role]:
        """Get role by name"""
        return db.query(Role).filter(Role.name == name.lower()).first()
    
    @staticmethod
    def get_all_roles(db: Session, active_only: bool = True) -> List[Role]:
        """Get all roles"""
        query = db.query(Role)
        if active_only:
            query = query.filter(Role.is_active == True)
        return query.order_by(Role.name).all()
    
    @staticmethod
    def get_static_roles(db: Session) -> List[Role]:
        """Get all static (predefined) roles"""
        return db.query(Role).filter(
            and_(Role.type == 'static', Role.is_active == True)
        ).all()
    
    @staticmethod
    def update_role(
        db: Session,
        role_id: int,
        name: str = None,
        description: str = None,
        is_active: bool = None,
        updated_by: int = None
    ) -> Optional[Role]:
        """Update role information"""
        try:
            role = RolesCRUD.get_role_by_id(db, role_id)
            if not role:
                return None
            
            old_value = {
                'name': role.name,
                'description': role.description,
                'is_active': role.is_active
            }
            
            if name:
                role.name = name.lower().strip()
            if description is not None:
                role.description = description
            if is_active is not None:
                role.is_active = is_active
            
            role.updated_at = datetime.utcnow()
            db.commit()
            db.refresh(role)
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'update_role', 'role', role_id,
                old_value=old_value,
                new_value={
                    'name': role.name,
                    'description': role.description,
                    'is_active': role.is_active
                },
                performed_by=updated_by
            )
            
            logger.info(f"Role updated: {role.name} (ID: {role_id})")
            return role
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating role: {str(e)}")
            raise
    
    @staticmethod
    def delete_role(db: Session, role_id: int, deleted_by: int = None) -> bool:
        """
        Delete a role (soft delete by setting is_active=False for static roles).
        Dynamic roles can be hard deleted.
        """
        try:
            role = RolesCRUD.get_role_by_id(db, role_id)
            if not role:
                return False
            
            if role.type == 'static':
                # Soft delete for static roles
                role.is_active = False
                db.commit()
            else:
                # Hard delete for dynamic roles
                db.delete(role)
                db.commit()
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'delete_role', 'role', role_id,
                old_value={'name': role.name},
                performed_by=deleted_by
            )
            
            logger.info(f"Role deleted: {role.name} (ID: {role_id})")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error deleting role: {str(e)}")
            raise

# ============================================================================
# PERMISSION CRUD OPERATIONS
# ============================================================================

class PermissionsCRUD:
    """CRUD operations for Permissions"""
    
    @staticmethod
    def get_all_permissions(db: Session, active_only: bool = True) -> List[Permission]:
        """Get all permissions"""
        query = db.query(Permission)
        if active_only:
            query = query.filter(Permission.is_active == True)
        return query.order_by(Permission.name).all()
    
    @staticmethod
    def get_permissions_by_category(
        db: Session,
        category: str,
        active_only: bool = True
    ) -> List[Permission]:
        """Get permissions by category"""
        query = db.query(Permission).filter(Permission.category == category)
        if active_only:
            query = query.filter(Permission.is_active == True)
        return query.all()
    
    @staticmethod
    def get_permission_by_name(db: Session, name: str) -> Optional[Permission]:
        """Get permission by name"""
        return db.query(Permission).filter(
            Permission.name == name.lower()
        ).first()
    
    @staticmethod
    def create_permission(
        db: Session,
        name: str,
        description: str = None,
        category: str = None,
        resource: str = None,
        action: str = None,
        created_by: int = None
    ) -> Permission:
        """Create a new permission"""
        try:
            permission = Permission(
                name=name.lower().strip(),
                description=description,
                category=category,
                resource=resource,
                action=action,
                is_active=True
            )
            db.add(permission)
            db.commit()
            db.refresh(permission)
            
            logger.info(f"Permission created: {name} (ID: {permission.id})")
            return permission
        except Exception as e:
            db.rollback()
            logger.error(f"Error creating permission: {str(e)}")
            raise

# ============================================================================
# ROLE-PERMISSION OPERATIONS
# ============================================================================

class RolePermissionsCRUD:
    """CRUD operations for Role-Permission relationships"""
    
    @staticmethod
    def get_role_permissions(db: Session, role_id: int) -> List[Permission]:
        """Get all permissions for a role"""
        return db.query(Permission).join(
            RolePermission
        ).filter(
            RolePermission.role_id == role_id,
            Permission.is_active == True
        ).all()
    
    @staticmethod
    def assign_permission_to_role(
        db: Session,
        role_id: int,
        permission_id: int,
        assigned_by: int = None
    ) -> Optional[RolePermission]:
        """Assign a permission to a role"""
        try:
            # Check if already exists
            existing = db.query(RolePermission).filter(
                and_(
                    RolePermission.role_id == role_id,
                    RolePermission.permission_id == permission_id
                )
            ).first()
            
            if existing:
                return existing
            
            role_perm = RolePermission(
                role_id=role_id,
                permission_id=permission_id,
                assigned_by=assigned_by
            )
            db.add(role_perm)
            db.commit()
            db.refresh(role_perm)
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'assign_permission', 'role_permission',
                role_perm.id,
                new_value={
                    'role_id': role_id,
                    'permission_id': permission_id
                },
                performed_by=assigned_by
            )
            
            logger.info(f"Permission {permission_id} assigned to role {role_id}")
            return role_perm
        except Exception as e:
            db.rollback()
            logger.error(f"Error assigning permission: {str(e)}")
            raise
    
    @staticmethod
    def revoke_permission_from_role(
        db: Session,
        role_id: int,
        permission_id: int,
        revoked_by: int = None
    ) -> bool:
        """Revoke a permission from a role"""
        try:
            role_perm = db.query(RolePermission).filter(
                and_(
                    RolePermission.role_id == role_id,
                    RolePermission.permission_id == permission_id
                )
            ).first()
            
            if not role_perm:
                return False
            
            db.delete(role_perm)
            db.commit()
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'revoke_permission', 'role_permission',
                role_perm.id,
                old_value={
                    'role_id': role_id,
                    'permission_id': permission_id
                },
                performed_by=revoked_by
            )
            
            logger.info(f"Permission {permission_id} revoked from role {role_id}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error revoking permission: {str(e)}")
            raise
    
    @staticmethod
    def update_role_permissions(
        db: Session,
        role_id: int,
        permission_ids: List[int],
        updated_by: int = None
    ) -> bool:
        """Replace all permissions for a role with new set"""
        try:
            # Remove existing permissions
            db.query(RolePermission).filter(
                RolePermission.role_id == role_id
            ).delete()
            
            # Add new permissions
            for permission_id in permission_ids:
                RolePermissionsCRUD.assign_permission_to_role(
                    db, role_id, permission_id, updated_by
                )
            
            logger.info(f"Permissions updated for role {role_id}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error updating role permissions: {str(e)}")
            raise

# ============================================================================
# USER-ROLE OPERATIONS
# ============================================================================

class UserRolesCRUD:
    """CRUD operations for User-Role relationships"""
    
    @staticmethod
    def get_user_roles(db: Session, user_id: int) -> List[Role]:
        """Get all roles for a user"""
        return db.query(Role).join(
            UserRole
        ).filter(
            UserRole.user_id == user_id,
            Role.is_active == True
        ).all()
    
    @staticmethod
    def assign_role_to_user(
        db: Session,
        user_id: int,
        role_id: int,
        assigned_by: int = None
    ) -> Optional[UserRole]:
        """Assign a role to a user"""
        try:
            # Check if already exists
            existing = db.query(UserRole).filter(
                and_(
                    UserRole.user_id == user_id,
                    UserRole.role_id == role_id
                )
            ).first()
            
            if existing:
                return existing
            
            user_role = UserRole(
                user_id=user_id,
                role_id=role_id,
                assigned_by=assigned_by
            )
            db.add(user_role)
            db.commit()
            db.refresh(user_role)
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'assign_user_role', 'user_role',
                user_role.id,
                new_value={
                    'user_id': user_id,
                    'role_id': role_id
                },
                performed_by=assigned_by
            )
            
            logger.info(f"Role {role_id} assigned to user {user_id}")
            return user_role
        except Exception as e:
            db.rollback()
            logger.error(f"Error assigning role: {str(e)}")
            raise
    
    @staticmethod
    def revoke_role_from_user(
        db: Session,
        user_id: int,
        role_id: int,
        revoked_by: int = None
    ) -> bool:
        """Revoke a role from a user"""
        try:
            user_role = db.query(UserRole).filter(
                and_(
                    UserRole.user_id == user_id,
                    UserRole.role_id == role_id
                )
            ).first()
            
            if not user_role:
                return False
            
            db.delete(user_role)
            db.commit()
            
            # Log to audit
            RolesCRUD.log_rbac_audit(
                db, 'revoke_user_role', 'user_role',
                user_role.id,
                old_value={
                    'user_id': user_id,
                    'role_id': role_id
                },
                performed_by=revoked_by
            )
            
            logger.info(f"Role {role_id} revoked from user {user_id}")
            return True
        except Exception as e:
            db.rollback()
            logger.error(f"Error revoking role: {str(e)}")
            raise
    
    @staticmethod
    def check_user_permission(
        db: Session,
        user_id: int,
        permission_name: str
    ) -> bool:
        """
        Check if a user has a specific permission.
        Uses database function for efficiency.
        """
        try:
            result = db.execute(
                text(f"SELECT user_has_permission(:user_id, :permission_name)"),
                {"user_id": user_id, "permission_name": permission_name}
            ).scalar()
            return bool(result)
        except Exception as e:
            logger.warning(f"Error checking permission: {str(e)}")
            return False
    
    @staticmethod
    def check_user_role(db: Session, user_id: int, role_name: str) -> bool:
        """
        Check if a user has a specific role.
        Uses database function for efficiency.
        """
        try:
            result = db.execute(
                text(f"SELECT user_has_role(:user_id, :role_name)"),
                {"user_id": user_id, "role_name": role_name}
            ).scalar()
            return bool(result)
        except Exception as e:
            logger.warning(f"Error checking role: {str(e)}")
            return False
    
    @staticmethod
    def get_user_permissions(db: Session, user_id: int) -> List[Permission]:
        """Get all permissions for a user (flattened from all roles)"""
        return db.query(Permission).distinct().join(
            RolePermission
        ).join(
            Role
        ).join(
            UserRole
        ).filter(
            UserRole.user_id == user_id,
            Role.is_active == True,
            Permission.is_active == True
        ).all()

# ============================================================================
# AUDIT LOG OPERATIONS
# ============================================================================

class RolesCRUD:
    """Additional RBAC utility methods"""
    
    @staticmethod
    def log_rbac_audit(
        db: Session,
        action: str,
        entity_type: str,
        entity_id: int,
        old_value: Dict = None,
        new_value: Dict = None,
        performed_by: int = None,
        ip_address: str = None,
        description: str = None
    ) -> RBACAuditLog:
        """Log RBAC changes to audit log"""
        try:
            audit_log = RBACAuditLog(
                action=action,
                entity_type=entity_type,
                entity_id=entity_id,
                old_value=old_value,
                new_value=new_value,
                performed_by=performed_by,
                ip_address=ip_address,
                description=description
            )
            db.add(audit_log)
            db.commit()
            return audit_log
        except Exception as e:
            logger.error(f"Error logging RBAC audit: {str(e)}")
            raise
    
    @staticmethod
    def get_rbac_audit_logs(
        db: Session,
        action: str = None,
        entity_type: str = None,
        days: int = 30
    ) -> List[RBACAuditLog]:
        """Get RBAC audit logs"""
        query = db.query(RBACAuditLog)
        
        if action:
            query = query.filter(RBACAuditLog.action == action)
        if entity_type:
            query = query.filter(RBACAuditLog.entity_type == entity_type)
        
        if days:
            start_date = datetime.utcnow() - timedelta(days=days)
            query = query.filter(RBACAuditLog.performed_at >= start_date)
        
        return query.order_by(RBACAuditLog.performed_at.desc()).all()