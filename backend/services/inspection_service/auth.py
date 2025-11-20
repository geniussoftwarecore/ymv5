"""
مصادقة وتفويض (Authentication & Authorization)
للتحقق من الصلاحيات والأدوار
"""

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthCredentials
from sqlalchemy.orm import Session
from typing import Optional
import jwt
import os
from datetime import datetime, timedelta

from database import get_db
from models import User, Role

# ===================================================================
# إعدادات المصادقة
# ===================================================================

security = HTTPBearer()

SECRET_KEY = os.getenv("SECRET_KEY", "your-secret-key-change-in-production")
ALGORITHM = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "480"))

# ===================================================================
# دوال JWT
# ===================================================================

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    """
    إنشاء JWT token
    """
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt

def decode_token(token: str) -> Optional[dict]:
    """
    فك تشفير JWT token
    """
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except jwt.ExpiredSignatureError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="انتهت صلاحية التوكن"
        )
    except jwt.InvalidTokenError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="توكن غير صحيح"
        )

# ===================================================================
# دوال التحقق من المصادقة
# ===================================================================

async def get_current_user(
    credentials: HTTPAuthCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """
    الحصول على المستخدم الحالي من JWT token
    """
    token = credentials.credentials
    payload = decode_token(token)
    
    user_id: int = payload.get("sub")
    if user_id is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="بيانات التوكن غير صحيحة"
        )
    
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="المستخدم غير موجود"
        )
    
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="المستخدم معطل"
        )
    
    return user

async def get_current_user_optional(
    credentials: Optional[HTTPAuthCredentials] = Depends(security),
    db: Session = Depends(get_db)
) -> Optional[User]:
    """
    الحصول على المستخدم الحالي بشكل اختياري (قد يكون None)
    """
    if not credentials:
        return None
    
    try:
        return await get_current_user(credentials, db)
    except HTTPException:
        return None

# ===================================================================
# دوال التحقق من الأدوار (RBAC)
# ===================================================================

def require_role(required_role: str):
    """
    تحقق من أن المستخدم له دور معين
    
    مثال:
        @app.get("/admin")
        async def admin_endpoint(user = Depends(require_role("admin"))):
            ...
    """
    async def role_checker(
        user: User = Depends(get_current_user)
    ) -> User:
        if user.role.name != required_role:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"تم رفض الوصول - مطلوب دور: {required_role}"
            )
        return user
    
    return role_checker

def require_any_role(required_roles: list):
    """
    تحقق من أن المستخدم له أي دور من الأدوار المحددة
    
    مثال:
        @app.get("/data")
        async def data_endpoint(user = Depends(require_any_role(["admin", "manager"]))):
            ...
    """
    async def role_checker(
        user: User = Depends(get_current_user)
    ) -> User:
        if user.role.name not in required_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"تم رفض الوصول - الأدوار المسموحة: {', '.join(required_roles)}"
            )
        return user
    
    return role_checker

def require_permission(permission: str):
    """
    تحقق من أن المستخدم له إذن معين
    """
    async def permission_checker(
        user: User = Depends(get_current_user)
    ) -> User:
        if user.role.permissions.get(permission) is not True:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"تم رفض الوصول - مطلوب إذن: {permission}"
            )
        return user
    
    return permission_checker

# ===================================================================
# الأدوار المحددة مسبقاً
# ===================================================================

def require_inspector(
    user: User = Depends(get_current_user)
) -> User:
    """التحقق من أن المستخدم مفتش"""
    if user.role.name != "inspector":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="صلاحيات المفتشين فقط"
        )
    return user

def require_engineer(
    user: User = Depends(get_current_user)
) -> User:
    """التحقق من أن المستخدم مهندس"""
    if user.role.name != "engineer":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="صلاحيات المهندسين فقط"
        )
    return user

def require_admin(
    user: User = Depends(get_current_user)
) -> User:
    """التحقق من أن المستخدم مسؤول"""
    if user.role.name != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="صلاحيات المسؤولين فقط"
        )
    return user

def require_sales(
    user: User = Depends(get_current_user)
) -> User:
    """التحقق من أن المستخدم من فريق المبيعات"""
    if user.role.name != "sales":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="صلاحيات فريق المبيعات فقط"
        )
    return user

# ===================================================================
# دوال مساعدة
# ===================================================================

def has_permission(user: User, permission: str) -> bool:
    """
    التحقق من وجود إذن معين للمستخدم
    """
    if not user.role:
        return False
    
    permissions = user.role.permissions or {}
    return permissions.get(permission, False)

def has_role(user: User, role_name: str) -> bool:
    """
    التحقق من وجود دور معين للمستخدم
    """
    if not user.role:
        return False
    
    return user.role.name == role_name

def has_any_role(user: User, role_names: list) -> bool:
    """
    التحقق من وجود أي دور من الأدوار المحددة
    """
    if not user.role:
        return False
    
    return user.role.name in role_names