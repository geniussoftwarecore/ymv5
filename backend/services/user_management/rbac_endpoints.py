# ============================================================================
# RBAC API Endpoints - Phase 10
# REST API endpoints for Role-Based Access Control management
# ============================================================================

from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
import logging
from typing import List

from database import get_db
from .rbac_crud import (
    RolesCRUD, PermissionsCRUD, RolePermissionsCRUD, UserRolesCRUD
)
from .rbac_dependencies import (
    RBACDependency, get_current_user, get_current_user_id,
    RoleSchema, RoleDetailSchema, RoleCreateSchema, RoleUpdateSchema,
    RolePermissionsUpdateSchema, PermissionSchema, UserPermissionsSchema,
    PermissionCheckResponseSchema, RBAAuditLogSchema
)
from .rbac_crud import RolesCRUD as AuditCRUD

logger = logging.getLogger(__name__)

# Create router
router = APIRouter(prefix="/api/v1/rbac", tags=["RBAC System"])

# ============================================================================
# ROLE ENDPOINTS
# ============================================================================

@router.get("/roles", response_model=List[RoleSchema])
async def get_all_roles(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
    active_only: bool = Query(True)
):
    """
    Get all roles in the system.
    
    Args:
        active_only: Filter only active roles
    """
    try:
        roles = RolesCRUD.get_all_roles(db, active_only=active_only)
        return roles
    except Exception as e:
        logger.error(f"Error fetching roles: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب الأدوار"
        )


@router.get("/roles/static", response_model=List[RoleSchema])
async def get_static_roles(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all predefined static roles"""
    try:
        roles = RolesCRUD.get_static_roles(db)
        return roles
    except Exception as e:
        logger.error(f"Error fetching static roles: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب الأدوار الثابتة"
        )


@router.get("/roles/{role_id}", response_model=RoleDetailSchema)
async def get_role_details(
    role_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get detailed information about a specific role"""
    try:
        role = RolesCRUD.get_role_by_id(db, role_id)
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        # Get permission count
        permissions = RolePermissionsCRUD.get_role_permissions(db, role_id)
        
        return {
            "id": role.id,
            "name": role.name,
            "description": role.description,
            "type": role.type,
            "is_active": role.is_active,
            "created_at": role.created_at,
            "updated_at": role.updated_at,
            "permissions": permissions,
            "user_count": len(role.users)
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching role details: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب تفاصيل الدور"
        )


@router.post("/roles", response_model=RoleSchema, status_code=status.HTTP_201_CREATED)
async def create_role(
    role_data: RoleCreateSchema,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Create a new role.
    Requires 'manage_roles' permission.
    """
    try:
        # Check if role already exists
        existing = RolesCRUD.get_role_by_name(db, role_data.name)
        if existing:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="الدور موجود بالفعل"
            )
        
        role = RolesCRUD.create_role(
            db,
            name=role_data.name,
            description=role_data.description,
            role_type=role_data.type,
            created_by=current_user["user_id"]
        )
        
        return role
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating role: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل إنشاء الدور"
        )


@router.put("/roles/{role_id}", response_model=RoleSchema)
async def update_role(
    role_id: int,
    role_data: RoleUpdateSchema,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Update an existing role.
    Requires 'manage_roles' permission.
    """
    try:
        role = RolesCRUD.update_role(
            db,
            role_id,
            name=role_data.name,
            description=role_data.description,
            is_active=role_data.is_active,
            updated_by=current_user["user_id"]
        )
        
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        return role
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating role: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل تحديث الدور"
        )


@router.delete("/roles/{role_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_role(
    role_id: int,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Delete a role.
    Requires 'manage_roles' permission.
    Static roles are soft-deleted; dynamic roles are hard-deleted.
    """
    try:
        success = RolesCRUD.delete_role(
            db, role_id, deleted_by=current_user["user_id"]
        )
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error deleting role: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل حذف الدور"
        )

# ============================================================================
# PERMISSION ENDPOINTS
# ============================================================================

@router.get("/permissions", response_model=List[PermissionSchema])
async def get_all_permissions(
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db),
    category: str = Query(None)
):
    """
    Get all available permissions.
    
    Args:
        category: Filter by category (optional)
    """
    try:
        if category:
            permissions = PermissionsCRUD.get_permissions_by_category(db, category)
        else:
            permissions = PermissionsCRUD.get_all_permissions(db)
        
        return permissions
    except Exception as e:
        logger.error(f"Error fetching permissions: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب الصلاحيات"
        )

# ============================================================================
# ROLE-PERMISSION ENDPOINTS
# ============================================================================

@router.get("/roles/{role_id}/permissions", response_model=List[PermissionSchema])
async def get_role_permissions(
    role_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Get all permissions for a specific role"""
    try:
        role = RolesCRUD.get_role_by_id(db, role_id)
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        permissions = RolePermissionsCRUD.get_role_permissions(db, role_id)
        return permissions
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching role permissions: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب صلاحيات الدور"
        )


@router.post("/roles/{role_id}/permissions/{permission_id}", status_code=status.HTTP_201_CREATED)
async def assign_permission_to_role(
    role_id: int,
    permission_id: int,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Assign a permission to a role.
    Requires 'manage_roles' permission.
    """
    try:
        role = RolesCRUD.get_role_by_id(db, role_id)
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        perm = PermissionsCRUD.get_permission_by_name(db, permission_id)
        if not perm:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الصلاحية غير موجودة"
            )
        
        result = RolePermissionsCRUD.assign_permission_to_role(
            db, role_id, permission_id,
            assigned_by=current_user["user_id"]
        )
        
        return {"message": "تم إضافة الصلاحية للدور بنجاح", "data": result}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error assigning permission: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل إضافة الصلاحية"
        )


@router.delete("/roles/{role_id}/permissions/{permission_id}", status_code=status.HTTP_204_NO_CONTENT)
async def revoke_permission_from_role(
    role_id: int,
    permission_id: int,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Revoke a permission from a role.
    Requires 'manage_roles' permission.
    """
    try:
        success = RolePermissionsCRUD.revoke_permission_from_role(
            db, role_id, permission_id,
            revoked_by=current_user["user_id"]
        )
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="العلاقة بين الدور والصلاحية غير موجودة"
            )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error revoking permission: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل إزالة الصلاحية"
        )


@router.put("/roles/{role_id}/permissions", response_model=dict)
async def update_role_permissions(
    role_id: int,
    permissions_data: RolePermissionsUpdateSchema,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Replace all permissions for a role with a new set.
    Requires 'manage_roles' permission.
    """
    try:
        role = RolesCRUD.get_role_by_id(db, role_id)
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        RolePermissionsCRUD.update_role_permissions(
            db, role_id, permissions_data.permission_ids,
            updated_by=current_user["user_id"]
        )
        
        return {"message": "تم تحديث صلاحيات الدور بنجاح"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error updating permissions: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل تحديث الصلاحيات"
        )

# ============================================================================
# USER-ROLE ENDPOINTS
# ============================================================================

@router.get("/users/{user_id}/permissions", response_model=UserPermissionsSchema)
async def get_user_permissions(
    user_id: int,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get all roles and permissions for a user.
    """
    try:
        roles = UserRolesCRUD.get_user_roles(db, user_id)
        permissions = UserRolesCRUD.get_user_permissions(db, user_id)
        
        return {
            "user_id": user_id,
            "roles": roles,
            "permissions": permissions
        }
    except Exception as e:
        logger.error(f"Error fetching user permissions: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب صلاحيات المستخدم"
        )


@router.post("/users/{user_id}/roles/{role_id}", status_code=status.HTTP_201_CREATED)
async def assign_role_to_user(
    user_id: int,
    role_id: int,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Assign a role to a user.
    Requires 'manage_roles' permission.
    """
    try:
        role = RolesCRUD.get_role_by_id(db, role_id)
        if not role:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="الدور غير موجود"
            )
        
        result = UserRolesCRUD.assign_role_to_user(
            db, user_id, role_id,
            assigned_by=current_user["user_id"]
        )
        
        return {"message": "تم إسناد الدور للمستخدم بنجاح", "data": result}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error assigning role: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل إسناد الدور"
        )


@router.delete("/users/{user_id}/roles/{role_id}", status_code=status.HTTP_204_NO_CONTENT)
async def revoke_role_from_user(
    user_id: int,
    role_id: int,
    current_user: dict = Depends(RBACDependency.require_permission("manage_roles")),
    db: Session = Depends(get_db)
):
    """
    Revoke a role from a user.
    Requires 'manage_roles' permission.
    """
    try:
        success = UserRolesCRUD.revoke_role_from_user(
            db, user_id, role_id,
            revoked_by=current_user["user_id"]
        )
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="العلاقة بين المستخدم والدور غير موجودة"
            )
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error revoking role: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل إزالة الدور"
        )


@router.get("/users/{user_id}/check-permission/{permission_name}", response_model=PermissionCheckResponseSchema)
async def check_user_permission(
    user_id: int,
    permission_name: str,
    current_user: dict = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Check if a user has a specific permission.
    """
    try:
        has_permission = UserRolesCRUD.check_user_permission(db, user_id, permission_name)
        
        return {
            "user_id": user_id,
            "permission_name": permission_name,
            "has_permission": has_permission
        }
    except Exception as e:
        logger.error(f"Error checking permission: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل التحقق من الصلاحية"
        )

# ============================================================================
# AUDIT LOG ENDPOINTS
# ============================================================================

@router.get("/audit-logs", response_model=List[RBAAuditLogSchema])
async def get_audit_logs(
    current_user: dict = Depends(RBACDependency.require_permission("view_audit_log")),
    db: Session = Depends(get_db),
    action: str = Query(None),
    entity_type: str = Query(None),
    days: int = Query(30)
):
    """
    Get RBAC audit logs.
    Requires 'view_audit_log' permission.
    """
    try:
        logs = AuditCRUD.get_rbac_audit_logs(
            db, action=action, entity_type=entity_type, days=days
        )
        return logs
    except Exception as e:
        logger.error(f"Error fetching audit logs: {str(e)}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="فشل جلب السجلات"
        )