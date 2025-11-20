from datetime import timedelta
from typing import Any
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session

from api.deps import get_db, get_current_user, get_current_active_user
from core.config import settings
from core.security import create_access_token, create_refresh_token
from crud.user import user as crud_user
from schemas.token import Token, TokenResponse, RefreshToken
from schemas.user import User, UserCreate

router = APIRouter()

@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(
    *,
    db: Session = Depends(get_db),
    user_in: UserCreate,
) -> Any:
    """
    تسجيل مستخدم جديد
    
    الحقول المطلوبة:
    - username: اسم المستخدم (3-50 حرف)
    - email: البريد الإلكتروني (يجب أن يكون فريداً)
    - password: كلمة المرور (8+ أحرف، بها حروف صغيرة وكبيرة وأرقام)
    - full_name: الاسم الكامل (2-100 حرف)
    - phone: رقم الهاتف (اختياري، 7-15 رقم)
    """
    try:
        # التحقق من أن البريد الإلكتروني لم يتم تسجيله من قبل
        user = crud_user.get_by_email(db, email=user_in.email)
        if user:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="البريد الإلكتروني مسجل بالفعل"
            )
        
        # التحقق من أن اسم المستخدم لم يتم استخدامه من قبل
        user = crud_user.get_by_username(db, username=user_in.username)
        if user:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="اسم المستخدم مستخدم بالفعل"
            )
        
        # إنشاء المستخدم الجديد
        user = crud_user.create(db, obj_in=user_in)
        
        # تحديث آخر وقت دخول
        crud_user.update_last_login(db, user)
        
        # إنشاء التوكنات
        access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
        access_token = create_access_token(
            user.id, expires_delta=access_token_expires
        )
        refresh_token = create_refresh_token(user.id)
        
        # إرجاع TokenResponse مع معلومات المستخدم
        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            user_id=user.id,
            username=user.username,
            role=user.role.value,
            user=User.from_orm(user)  # إضافة بيانات المستخدم الكاملة
        )
    
    except HTTPException:
        raise
    except ValueError as e:
        # معالجة أخطاء validation من Pydantic
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=str(e)
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"حدث خطأ أثناء التسجيل: {str(e)}"
        )

@router.post("/login", response_model=TokenResponse)
def login(
    db: Session = Depends(get_db),
    form_data: OAuth2PasswordRequestForm = Depends()
) -> Any:
    """
    تسجيل الدخول والحصول على رمز الوصول
    
    تسجيل الدخول باستخدام اسم المستخدم وكلمة المرور
    """
    try:
        # التحقق من المستخدم والكلمة المرورية
        user = crud_user.authenticate(
            db, username=form_data.username, password=form_data.password
        )
        if not user:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="اسم المستخدم أو كلمة المرور غير صحيحة"
            )
        
        # التحقق من أن المستخدم نشط
        if not crud_user.is_active(user):
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="المستخدم غير نشط أو مقفول"
            )
        
        # تحديث آخر وقت دخول
        crud_user.update_last_login(db, user)
        
        # إنشاء التوكنات
        access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
        access_token = create_access_token(
            user.id, expires_delta=access_token_expires
        )
        refresh_token = create_refresh_token(user.id)
        
        # إرجاع TokenResponse مع معلومات المستخدم الكاملة
        from schemas.token import UserLoginResponse
        
        user_response = UserLoginResponse(
            id=user.id,
            username=user.username,
            email=user.email,
            full_name=user.full_name,
            phone=user.phone,
            role=user.role.value,
            is_active=user.is_active,
            is_verified=user.is_verified,
            created_at=user.created_at,
            last_login=user.last_login
        )
        
        return TokenResponse(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer",
            expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60,
            user_id=user.id,
            username=user.username,
            role=user.role.value,
            user=user_response
        )
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"حدث خطأ أثناء تسجيل الدخول: {str(e)}"
        )

@router.post("/refresh", response_model=Token)
def refresh_token(
    *,
    db: Session = Depends(get_db),
    refresh_data: RefreshToken
) -> Any:
    """تحديث رمز الوصول باستخدام رمز التحديث"""
    from jose import jwt, JWTError
    
    try:
        payload = jwt.decode(
            refresh_data.refresh_token,
            settings.SECRET_KEY,
            algorithms=[settings.ALGORITHM]
        )
        user_id = payload.get("sub")
        token_type = payload.get("type")
        
        if token_type != "refresh":
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid token type"
            )
        
    except JWTError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid refresh token"
        )
    
    user = crud_user.get(db, id=int(user_id))
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    
    if not crud_user.is_active(user):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Inactive user"
        )
    
    # Create new tokens
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        user.id, expires_delta=access_token_expires
    )
    new_refresh_token = create_refresh_token(user.id)
    
    return Token(
        access_token=access_token,
        refresh_token=new_refresh_token,
        token_type="bearer",
        expires_in=settings.ACCESS_TOKEN_EXPIRE_MINUTES * 60
    )

@router.post("/logout")
def logout(
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """تسجيل الخروج"""
    # In a real application, you would invalidate the token
    # For now, we just return a success message
    return {"message": "تم تسجيل الخروج بنجاح"}

@router.get("/me", response_model=User)
def read_users_me(
    current_user: User = Depends(get_current_active_user)
) -> Any:
    """الحصول على بيانات المستخدم الحالي"""
    return current_user

@router.get("/check-username/{username}")
def check_username_availability(
    *,
    db: Session = Depends(get_db),
    username: str
) -> Any:
    """التحقق من توفر اسم المستخدم"""
    user = crud_user.get_by_username(db, username=username)
    return {
        "available": user is None,
        "username": username
    }

@router.get("/check-email/{email}")
def check_email_availability(
    *,
    db: Session = Depends(get_db),
    email: str
) -> Any:
    """التحقق من توفر البريد الإلكتروني"""
    user = crud_user.get_by_email(db, email=email)
    return {
        "available": user is None,
        "email": email
    }

@router.post("/test-token", response_model=User)
def test_token(current_user: User = Depends(get_current_user)) -> Any:
    """اختبار صحة الرمز المميز"""
    return current_user
