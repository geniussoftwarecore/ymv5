"""
معالجة الملفات والمرفقات
File handling and attachment management
"""

import os
import shutil
import uuid
from datetime import datetime
from pathlib import Path
from typing import Optional, List, Tuple
from fastapi import UploadFile, HTTPException, status

# ===================================================================
# إعدادات الملفات
# ===================================================================

UPLOAD_BASE_DIR = Path(os.getenv("UPLOAD_BASE_DIR", "uploads"))
INSPECTION_FILES_DIR = UPLOAD_BASE_DIR / "inspections"
MAX_FILE_SIZE = int(os.getenv("MAX_FILE_SIZE", 10 * 1024 * 1024))  # 10MB
ALLOWED_FILE_TYPES = {
    "image/jpeg", "image/png", "image/gif", "image/webp",
    "application/pdf",
    "application/msword",
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
    "application/vnd.ms-excel",
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    "video/mp4", "video/quicktime"
}

# ===================================================================
# تهيئة المجلدات
# ===================================================================

def init_upload_directories():
    """
    إنشاء المجلدات المطلوبة للملفات المرفوعة
    """
    INSPECTION_FILES_DIR.mkdir(parents=True, exist_ok=True)
    print(f"✅ تم تهيئة مجلد الملفات: {INSPECTION_FILES_DIR}")

# ===================================================================
# دوال التحقق من الملفات
# ===================================================================

def validate_file(file: UploadFile) -> Tuple[bool, Optional[str]]:
    """
    التحقق من صحة الملف
    يتحقق من:
    - نوع الملف المسموح به
    - حجم الملف
    
    العودة:
        (True, None) إذا كان الملف صحيح
        (False, رسالة الخطأ) إذا كان الملف غير صحيح
    """
    # التحقق من حجم الملف
    if file.size and file.size > MAX_FILE_SIZE:
        return False, f"حجم الملف يتجاوز الحد المسموح به ({MAX_FILE_SIZE / 1024 / 1024:.1f}MB)"
    
    # التحقق من نوع الملف
    if file.content_type not in ALLOWED_FILE_TYPES:
        return False, f"نوع الملف غير مسموح: {file.content_type}"
    
    return True, None

def get_file_extension(filename: str) -> str:
    """الحصول على امتداد الملف"""
    return Path(filename).suffix.lower()

def generate_unique_filename(original_filename: str) -> str:
    """
    توليد اسم ملف فريد
    صيغة: {UUID}_{timestamp}_{original_filename}
    """
    unique_id = str(uuid.uuid4())[:8]
    timestamp = datetime.utcnow().strftime("%Y%m%d%H%M%S")
    return f"{unique_id}_{timestamp}_{original_filename}"

# ===================================================================
# دوال تحميل الملفات
# ===================================================================

async def upload_inspection_file(
    file: UploadFile,
    inspection_id: int,
) -> Tuple[str, str, int]:
    """
    تحميل ملف للفحص
    
    المعاملات:
        file: الملف المراد تحميله
        inspection_id: معرف الفحص
    
    العودة:
        (اسم الملف، المسار النسبي، حجم الملف)
    """
    # التحقق من صحة الملف
    is_valid, error_message = validate_file(file)
    if not is_valid:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=error_message
        )
    
    # إنشاء مجلد الفحص
    inspection_dir = INSPECTION_FILES_DIR / f"inspection_{inspection_id}"
    inspection_dir.mkdir(parents=True, exist_ok=True)
    
    # توليد اسم ملف فريد
    unique_filename = generate_unique_filename(file.filename)
    file_path = inspection_dir / unique_filename
    
    # حفظ الملف
    try:
        contents = await file.read()
        with open(file_path, "wb") as f:
            f.write(contents)
        
        file_size = len(contents)
        relative_path = f"inspections/inspection_{inspection_id}/{unique_filename}"
        
        return unique_filename, relative_path, file_size
    
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"خطأ في تحميل الملف: {str(e)}"
        )

async def upload_multiple_files(
    files: List[UploadFile],
    inspection_id: int,
) -> List[dict]:
    """
    تحميل عدة ملفات للفحص
    
    العودة:
        قائمة بيانات الملفات المحملة
    """
    uploaded_files = []
    
    for file in files:
        try:
            filename, path, size = await upload_inspection_file(file, inspection_id)
            uploaded_files.append({
                "filename": filename,
                "path": path,
                "size": size,
                "content_type": file.content_type,
                "uploaded_at": datetime.utcnow().isoformat()
            })
        except HTTPException as e:
            # استمرار مع الملفات الأخرى حتى لو فشل أحدها
            continue
    
    return uploaded_files

# ===================================================================
# دوال إدارة الملفات
# ===================================================================

def delete_inspection_file(file_path: str) -> bool:
    """
    حذف ملف فحص
    """
    try:
        full_path = UPLOAD_BASE_DIR / file_path
        if full_path.exists():
            full_path.unlink()
            return True
        return False
    except Exception as e:
        print(f"❌ خطأ في حذف الملف: {str(e)}")
        return False

def delete_inspection_files(inspection_id: int) -> bool:
    """
    حذف جميع ملفات الفحص
    """
    try:
        inspection_dir = INSPECTION_FILES_DIR / f"inspection_{inspection_id}"
        if inspection_dir.exists():
            shutil.rmtree(inspection_dir)
            return True
        return False
    except Exception as e:
        print(f"❌ خطأ في حذف مجلد الفحص: {str(e)}")
        return False

def get_file_size(file_path: str) -> Optional[int]:
    """الحصول على حجم الملف"""
    try:
        full_path = UPLOAD_BASE_DIR / file_path
        if full_path.exists():
            return full_path.stat().st_size
        return None
    except Exception:
        return None

def file_exists(file_path: str) -> bool:
    """التحقق من وجود الملف"""
    try:
        full_path = UPLOAD_BASE_DIR / file_path
        return full_path.exists()
    except Exception:
        return False

# ===================================================================
# دوال مساعدة
# ===================================================================

def get_file_url(file_path: str) -> str:
    """الحصول على رابط الملف"""
    base_url = os.getenv("API_BASE_URL", "http://localhost:8008")
    return f"{base_url}/files/{file_path}"

def cleanup_old_files(days: int = 30):
    """
    حذف الملفات القديمة (أكثر من عدد الأيام المحدد)
    """
    cutoff_time = datetime.utcnow().timestamp() - (days * 24 * 60 * 60)
    
    for file_path in INSPECTION_FILES_DIR.rglob("*"):
        if file_path.is_file():
            if file_path.stat().st_mtime < cutoff_time:
                try:
                    file_path.unlink()
                    print(f"✅ تم حذف الملف القديم: {file_path}")
                except Exception as e:
                    print(f"❌ خطأ في حذف الملف: {str(e)}")

def get_file_mime_type(filename: str) -> str:
    """الحصول على نوع MIME للملف"""
    extension_map = {
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".png": "image/png",
        ".gif": "image/gif",
        ".webp": "image/webp",
        ".pdf": "application/pdf",
        ".doc": "application/msword",
        ".docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        ".xls": "application/vnd.ms-excel",
        ".xlsx": "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ".mp4": "video/mp4",
        ".mov": "video/quicktime",
    }
    
    ext = Path(filename).suffix.lower()
    return extension_map.get(ext, "application/octet-stream")