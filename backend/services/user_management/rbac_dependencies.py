# ============================================================================
# RBAC Dependencies & Middleware - Phase 10
# JWT Token verification and Role/Permission-based access control
# ============================================================================

from fastapi import Depends, HTTPException, status, Request
from fastapi.security import HTTPBearer, HTTPAuthCredentials
from sqlalchemy.orm import Session
import jwt
import logging
from typing import List, Optional
from datetime import datetime

from database import get_db
from .rbac_crud import UserRolesCRUD, PermissionsCRUD
from .rbac_models import Role, Permission

logger = logging.getLogger(__name__)

# Security scheme
security = HTTPBearer()

# ============================================================================
# JWT VERIFICATION & CURRENT USER
# ============================================================================

class JWTConfig:
    """JWT Configuration"""
    SECRET_KEY = "your-secret-key-here"  # Should be in environment variables
    ALGORITHM = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES = 480  # 8 hours


async def verify_token(credentials: HTTPAuthCredentials) -> dict:
    """
    Verify JWT token and return payload.
    
    Raises:
        HTTPException: If token is invalid or expired
    """
    token = credentials.credentials
    try:
        payload = jwt.decode(
            token,
            JWTConfig.SECRET_KEY,
            algorithms=[JWTConfig.ALGORITHM]
        )
        user_id: int = payload.get("sub")
        if user_id is None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid token: missing user ID",
                headers={"WWW-Authenticate": "Bearer"},
            )
        return {"user_id": user_id, "payload": payload}
    except jwt.ExpiredSignatureError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Token expired",
            headers={"WWW-Authenticate": "Bearer"},
        )
    except jwt.InvalidTokenError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token",
            headers={"WWW-Authenticate": "Bearer"},
        )


async def get_current_user(
    credentials: HTTPAuthCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> dict:
    """
    Get current authenticated user from JWT token.
    
    Returns:
        dict with user_id, roles, and permissions
    """
    token_data = await verify_token(credentials)
    user_id = token_data["user_id"]
    
    # Get user roles and permissions
    roles = UserRolesCRUD.get_user_roles(db, user_id)
    permissions = UserRolesCRUD.get_user_permissions(db, user_id)
    
    return {
        "user_id": user_id,
        "roles": roles,
        "permissions": permissions,
        "token_payload": token_data["payload"]
    }


async def get_current_user_id(
    current_user: dict = Depends(get_current_user)
) -> int:
    """Get current user ID"""
    return current_user["user_id"]

# ============================================================================
# ROLE-BASED ACCESS CONTROL (RBAC) DEPENDENCIES
# ============================================================================

class RBACDependency:
    """Collection of RBAC dependency functions"""
    
    @staticmethod
    def require_role(required_role: str):
        """
        Dependency factory to check if user has a specific role.
        
        Usage:
            @app.get("/admin")
            async def admin_endpoint(user = Depends(RBACDependency.require_role("admin"))):
                return {"message": "Admin only"}
        """
        async def check_role(
            current_user: dict = Depends(get_current_user),
            db: Session = Depends(get_db)
        ) -> dict:
            user_id = current_user["user_id"]
            
            has_role = UserRolesCRUD.check_user_role(db, user_id, required_role)
            if not has_role:
                logger.warning(f"Access denied: User {user_id} does not have role '{required_role}'")
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"صلاحية مطلوبة: الدور '{required_role}' مطلوب للوصول إلى هذا المورد"
                )
            
            return current_user
        
        return check_role
    
    @staticmethod
    def require_roles(required_roles: List[str]):
        """
        Dependency factory to check if user has ANY of the required roles.
        
        Usage:
            @app.get("/management")
            async def management_endpoint(
                user = Depends(RBACDependency.require_roles(["admin", "supervisor"]))
            ):
                return {"message": "Admin or Supervisor only"}
        """
        async def check_any_role(
            current_user: dict = Depends(get_current_user),
            db: Session = Depends(get_db)
        ) -> dict:
            user_id = current_user["user_id"]
            
            has_any_role = any(
                UserRolesCRUD.check_user_role(db, user_id, role)
                for role in required_roles
            )
            
            if not has_any_role:
                logger.warning(
                    f"Access denied: User {user_id} does not have any of roles {required_roles}"
                )
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"صلاحية مطلوبة: أحد الأدوار {required_roles} مطلوب"
                )
            
            return current_user
        
        return check_any_role
    
    @staticmethod
    def require_permission(required_permission: str):
        """
        Dependency factory to check if user has a specific permission.
        
        Usage:
            @app.post("/inspections")
            async def create_inspection(
                user = Depends(RBACDependency.require_permission("create_inspection"))
            ):
                return {"message": "Inspection created"}
        """
        async def check_permission(
            current_user: dict = Depends(get_current_user),
            db: Session = Depends(get_db)
        ) -> dict:
            user_id = current_user["user_id"]
            
            has_permission = UserRolesCRUD.check_user_permission(
                db, user_id, required_permission
            )
            
            if not has_permission:
                logger.warning(
                    f"Access denied: User {user_id} does not have permission '{required_permission}'"
                )
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"صلاحية مطلوبة: '{required_permission}' مطلوبة للوصول"
                )
            
            return current_user
        
        return check_permission
    
    @staticmethod
    def require_permissions(required_permissions: List[str]):
        """
        Dependency factory to check if user has ALL of the required permissions.
        
        Usage:
            @app.delete("/inspections/{id}")
            async def delete_inspection(
                user = Depends(RBACDependency.require_permissions(["delete_inspection", "view_audit_log"]))
            ):
                return {"message": "Inspection deleted"}
        """
        async def check_all_permissions(
            current_user: dict = Depends(get_current_user),
            db: Session = Depends(get_db)
        ) -> dict:
            user_id = current_user["user_id"]
            
            has_all_permissions = all(
                UserRolesCRUD.check_user_permission(db, user_id, perm)
                for perm in required_permissions
            )
            
            if not has_all_permissions:
                logger.warning(
                    f"Access denied: User {user_id} missing some permissions {required_permissions}"
                )
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"صلاحيات مطلوبة: {required_permissions}"
                )
            
            return current_user
        
        return check_all_permissions
    
    @staticmethod
    def require_admin():
        """
        Convenience method to require admin role.
        """
        return RBACDependency.require_role("admin")

# ============================================================================
# PYDANTIC SCHEMAS FOR RBAC
# ============================================================================

from pydantic import BaseModel
from typing import Optional

class PermissionSchema(BaseModel):
    id: int
    name: str
    description: Optional[str]
    category: Optional[str]
    resource: Optional[str]
    action: Optional[str]
    is_active: bool
    
    class Config:
        from_attributes = True


class RoleSchema(BaseModel):
    id: int
    name: str
    description: Optional[str]
    type: str  # 'static' or 'dynamic'
    is_active: bool
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class RoleDetailSchema(RoleSchema):
    permissions: List[PermissionSchema] = []
    user_count: int = 0


class RoleCreateSchema(BaseModel):
    name: str
    description: Optional[str] = None
    type: str = "dynamic"  # Default to dynamic


class RoleUpdateSchema(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    is_active: Optional[bool] = None


class RolePermissionsUpdateSchema(BaseModel):
    permission_ids: List[int]


class UserRoleAssignSchema(BaseModel):
    role_id: int


class UserRoleRevokeSchema(BaseModel):
    role_id: int


class PermissionCheckSchema(BaseModel):
    permission_name: str


class PermissionCheckResponseSchema(BaseModel):
    user_id: int
    permission_name: str
    has_permission: bool


class UserPermissionsSchema(BaseModel):
    user_id: int
    roles: List[RoleSchema] = []
    permissions: List[PermissionSchema] = []


class RBAAuditLogSchema(BaseModel):
    id: int
    action: str
    entity_type: str
    entity_id: Optional[int]
    performed_by: Optional[int]
    performed_at: datetime
    description: Optional[str]
    
    class Config:
        from_attributes = True

# ============================================================================
# AUDIT MIDDLEWARE
# ============================================================================

class AuditMiddleware:
    """Middleware to log API requests"""
    
    def __init__(self, app):
        self.app = app
    
    async def __call__(self, scope, receive, send):
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return
        
        # Log request
        request = Request(scope, receive)
        client_host = request.client[0] if request.client else "unknown"
        logger.debug(
            f"API Request: {request.method} {request.url.path} "
            f"from {client_host}"
        )
        
        await self.app(scope, receive, send)