from typing import Optional
from pydantic import BaseModel, EmailStr, validator, Field
from datetime import datetime
import re
from db.models import UserRole, UserStatus

# Base User Schema
class UserBase(BaseModel):
    email: EmailStr
    username: str
    full_name: str
    phone: Optional[str] = None
    address: Optional[str] = None
    role: UserRole = UserRole.CUSTOMER
    status: UserStatus = UserStatus.PENDING

# User Create Schema
class UserCreate(UserBase):
    password: str = Field(..., min_length=8)
    
    @validator('password')
    def validate_password(cls, v):
        """
        التحقق من قوة كلمة المرور:
        - 8 أحرف على الأقل
        - يجب أن تحتوي على حروف صغيرة وكبيرة وأرقام
        """
        if len(v) < 8:
            raise ValueError('كلمة المرور يجب أن تكون 8 أحرف على الأقل')
        
        if not re.search(r'[a-z]', v):
            raise ValueError('كلمة المرور يجب أن تحتوي على حروف صغيرة')
        
        if not re.search(r'[A-Z]', v):
            raise ValueError('كلمة المرور يجب أن تحتوي على حروف كبيرة')
        
        if not re.search(r'\d', v):
            raise ValueError('كلمة المرور يجب أن تحتوي على أرقام')
        
        return v
    
    @validator('username')
    def validate_username(cls, v):
        """التحقق من اسم المستخدم"""
        if len(v) < 3:
            raise ValueError('اسم المستخدم يجب أن يكون 3 أحرف على الأقل')
        
        if len(v) > 50:
            raise ValueError('اسم المستخدم لا يجب أن يزيد عن 50 حرف')
        
        # التحقق من أن اسم المستخدم يحتوي فقط على حروف وأرقام وشرطة تحتية
        if not re.match(r'^[a-zA-Z0-9_-]+$', v):
            raise ValueError('اسم المستخدم يجب أن يحتوي على حروف وأرقام و_- فقط')
        
        return v
    
    @validator('phone')
    def validate_phone(cls, v):
        """التحقق من رقم الهاتف"""
        if v is None or v == '':
            return v
        
        # إزالة المسافات والشرطات
        cleaned_phone = v.replace(' ', '').replace('-', '').replace('(', '').replace(')', '')
        
        if len(cleaned_phone) < 7:
            raise ValueError('رقم الهاتف غير صحيح')
        
        if len(cleaned_phone) > 15:
            raise ValueError('رقم الهاتف لا يجب أن يزيد عن 15 رقم')
        
        # التحقق من أن الرقم يبدأ برقم أو بعلامة +
        if not re.match(r'^[\+]?[0-9]{7,15}$', cleaned_phone):
            raise ValueError('رقم الهاتف غير صحيح')
        
        return v
    
    @validator('full_name')
    def validate_full_name(cls, v):
        """التحقق من الاسم الكامل"""
        if not v or len(v.strip()) == 0:
            raise ValueError('الاسم الكامل مطلوب')
        
        if len(v) < 2:
            raise ValueError('الاسم الكامل يجب أن يكون حرفين على الأقل')
        
        if len(v) > 100:
            raise ValueError('الاسم الكامل لا يجب أن يزيد عن 100 حرف')
        
        return v

# User Update Schema
class UserUpdate(BaseModel):
    email: Optional[EmailStr] = None
    username: Optional[str] = None
    full_name: Optional[str] = None
    phone: Optional[str] = None
    address: Optional[str] = None
    role: Optional[UserRole] = None
    status: Optional[UserStatus] = None
    is_active: Optional[bool] = None
    is_verified: Optional[bool] = None
    profile_image: Optional[str] = None
    notes: Optional[str] = None

# User Response Schema
class User(UserBase):
    id: int
    is_active: bool
    is_verified: bool
    created_at: datetime
    updated_at: Optional[datetime] = None
    last_login: Optional[datetime] = None
    profile_image: Optional[str] = None
    notes: Optional[str] = None
    
    class Config:
        from_attributes = True

# User Login Schema
class UserLogin(BaseModel):
    username: str
    password: str

# User Response Schema Alias
UserResponse = User

# User Profile Schema
class UserProfile(BaseModel):
    id: int
    email: EmailStr
    username: str
    full_name: str
    phone: Optional[str] = None
    role: UserRole
    status: UserStatus
    profile_image: Optional[str] = None
    created_at: datetime
    last_login: Optional[datetime] = None
    
    class Config:
        from_attributes = True

# Password Change Schema
class PasswordChange(BaseModel):
    current_password: str
    new_password: str
    confirm_password: str
    
    @validator('confirm_password')
    def passwords_match(cls, v, values, **kwargs):
        if 'new_password' in values and v != values['new_password']:
            raise ValueError('كلمات المرور غير متطابقة')
        return v
