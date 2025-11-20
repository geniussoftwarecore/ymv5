# معالج التوقيعات - Signature Handler
# Signature File Processing & Storage
# 2025-01-14

import os
import base64
import hashlib
import mimetypes
from datetime import datetime
from pathlib import Path
from typing import Optional, Dict, Tuple
from PIL import Image
from io import BytesIO
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class SignatureFileHandler:
    """معالج ملفات التوقيعات"""
    
    ALLOWED_FORMATS = ['png', 'jpeg', 'jpg', 'gif', 'webp', 'svg']
    MAX_FILE_SIZE = 5 * 1024 * 1024  # 5MB
    UPLOAD_DIR = os.getenv("SIGNATURE_UPLOAD_DIR", "./uploads/signatures")
    USE_CLOUD_STORAGE = os.getenv("USE_CLOUD_STORAGE", "false").lower() == "true"

    def __init__(self):
        self._create_upload_directory()
        self.cloud_provider = os.getenv("CLOUD_PROVIDER", "s3")  # s3, gcs, azure

    def _create_upload_directory(self):
        """إنشاء مجلد التحميل إذا لم يكن موجوداً"""
        Path(self.UPLOAD_DIR).mkdir(parents=True, exist_ok=True)
        logger.info(f"مجلد التحميل: {self.UPLOAD_DIR}")

    def save_signature_from_base64(
        self,
        base64_data: str,
        work_order_id: int,
        format: str = "png"
    ) -> Tuple[bool, str, Optional[str]]:
        """
        حفظ التوقيع من بيانات Base64
        Save signature from Base64 data
        
        Returns: (success, file_path, error_message)
        """
        try:
            # تحقق من الصيغة
            if format.lower() not in self.ALLOWED_FORMATS:
                return False, "", f"صيغة غير مدعومة: {format}"

            # فك التشفير من Base64
            if base64_data.startswith('data:image'):
                # تنسيق data URL
                header, base64_string = base64_data.split(',', 1)
            else:
                base64_string = base64_data

            signature_bytes = base64.b64decode(base64_string)

            # تحقق من حجم الملف
            if len(signature_bytes) > self.MAX_FILE_SIZE:
                return False, "", f"حجم الملف كبير جداً. الحد الأقصى: {self.MAX_FILE_SIZE / 1024 / 1024}MB"

            # إنشاء اسم الملف الفريد
            timestamp = datetime.utcnow().strftime("%Y%m%d_%H%M%S")
            filename = f"signature_WO{work_order_id}_{timestamp}.{format.lower()}"
            file_path = os.path.join(self.UPLOAD_DIR, filename)

            # حفظ الملف
            with open(file_path, 'wb') as f:
                f.write(signature_bytes)

            # التحقق من الملف
            if not os.path.exists(file_path):
                return False, "", "فشل حفظ الملف"

            # إنشاء URL
            file_url = f"/signatures/{filename}"

            logger.info(f"تم حفظ التوقيع: {file_path}")
            return True, file_url, None

        except Exception as e:
            logger.error(f"خطأ في حفظ التوقيع: {str(e)}")
            return False, "", str(e)

    def save_signature_from_canvas(
        self,
        canvas_data: str,
        work_order_id: int
    ) -> Tuple[bool, str, Optional[str]]:
        """
        حفظ التوقيع من بيانات HTML5 Canvas
        Save signature from HTML5 Canvas data
        """
        try:
            # استخرج البيانات من data URL
            if canvas_data.startswith('data:image'):
                header, base64_string = canvas_data.split(',', 1)
                format_match = header.split('/')[1].split(';')[0]
                format = 'png' if format_match == 'plain' else format_match
            else:
                return False, "", "صيغة بيانات Canvas غير صحيحة"

            return self.save_signature_from_base64(
                f"data:image/{format};base64,{base64_string}",
                work_order_id,
                format
            )

        except Exception as e:
            logger.error(f"خطأ في حفظ توقيع Canvas: {str(e)}")
            return False, "", str(e)

    def validate_signature_image(self, file_path: str) -> Tuple[bool, Optional[str]]:
        """التحقق من صحة صورة التوقيع"""
        try:
            img = Image.open(file_path)
            img.verify()
            logger.info(f"التوقيع صحيح: {file_path}")
            return True, None
        except Exception as e:
            logger.error(f"خطأ التحقق من التوقيع: {str(e)}")
            return False, str(e)

    def optimize_signature_image(
        self,
        file_path: str,
        quality: int = 85,
        max_width: int = 800
    ) -> Tuple[bool, Optional[str]]:
        """تحسين جودة صورة التوقيع"""
        try:
            img = Image.open(file_path)

            # إعادة التحجيم إذا لزم الأمر
            if img.width > max_width:
                ratio = max_width / img.width
                new_height = int(img.height * ratio)
                img = img.resize((max_width, new_height), Image.Resampling.LANCZOS)

            # حفظ مع ضغط
            img.save(file_path, 'PNG', quality=quality, optimize=True)
            logger.info(f"تم تحسين التوقيع: {file_path}")
            return True, None

        except Exception as e:
            logger.error(f"خطأ في تحسين التوقيع: {str(e)}")
            return False, str(e)

    def generate_thumbnail(
        self,
        file_path: str,
        thumbnail_size: Tuple[int, int] = (150, 150)
    ) -> Tuple[bool, Optional[str]]:
        """إنشاء صورة مصغرة للتوقيع"""
        try:
            img = Image.open(file_path)
            img.thumbnail(thumbnail_size, Image.Resampling.LANCZOS)

            # حفظ الصورة المصغرة
            base, ext = os.path.splitext(file_path)
            thumbnail_path = f"{base}_thumb{ext}"
            img.save(thumbnail_path, 'PNG')

            logger.info(f"تم إنشاء صورة مصغرة: {thumbnail_path}")
            return True, thumbnail_path

        except Exception as e:
            logger.error(f"خطأ في إنشاء صورة مصغرة: {str(e)}")
            return False, None

    def delete_signature(self, file_path: str) -> Tuple[bool, Optional[str]]:
        """حذف ملف التوقيع"""
        try:
            if os.path.exists(file_path):
                os.remove(file_path)
                
                # حذف الصورة المصغرة أيضاً
                base, ext = os.path.splitext(file_path)
                thumbnail_path = f"{base}_thumb{ext}"
                if os.path.exists(thumbnail_path):
                    os.remove(thumbnail_path)

                logger.info(f"تم حذف التوقيع: {file_path}")
                return True, None
            else:
                return False, "الملف غير موجود"

        except Exception as e:
            logger.error(f"خطأ في حذف التوقيع: {str(e)}")
            return False, str(e)

    def compute_file_hash(self, file_path: str) -> str:
        """حساب hash الملف للتحقق من التكامل"""
        sha256_hash = hashlib.sha256()
        with open(file_path, "rb") as f:
            for byte_block in iter(lambda: f.read(4096), b""):
                sha256_hash.update(byte_block)
        return sha256_hash.hexdigest()

    def upload_to_cloud_storage(
        self,
        local_file_path: str,
        remote_path: str
    ) -> Tuple[bool, Optional[str]]:
        """رفع التوقيع إلى التخزين السحابي"""
        try:
            if self.cloud_provider == "s3":
                return self._upload_to_s3(local_file_path, remote_path)
            elif self.cloud_provider == "gcs":
                return self._upload_to_gcs(local_file_path, remote_path)
            else:
                logger.warning(f"مزود تخزين سحابي غير مدعوم: {self.cloud_provider}")
                return False, None

        except Exception as e:
            logger.error(f"خطأ في رفع الملف إلى التخزين السحابي: {str(e)}")
            return False, None

    def _upload_to_s3(self, local_path: str, remote_path: str) -> Tuple[bool, Optional[str]]:
        """رفع إلى AWS S3"""
        try:
            import boto3
            
            s3_client = boto3.client(
                's3',
                aws_access_key_id=os.getenv("AWS_ACCESS_KEY_ID"),
                aws_secret_access_key=os.getenv("AWS_SECRET_ACCESS_KEY"),
                region_name=os.getenv("AWS_REGION", "us-east-1")
            )

            bucket_name = os.getenv("S3_BUCKET_NAME")
            s3_client.upload_file(local_path, bucket_name, remote_path)

            url = f"https://{bucket_name}.s3.amazonaws.com/{remote_path}"
            logger.info(f"تم الرفع إلى S3: {url}")
            return True, url

        except Exception as e:
            logger.error(f"خطأ S3: {str(e)}")
            return False, None

    def _upload_to_gcs(self, local_path: str, remote_path: str) -> Tuple[bool, Optional[str]]:
        """رفع إلى Google Cloud Storage"""
        try:
            from google.cloud import storage

            storage_client = storage.Client(
                project=os.getenv("GCS_PROJECT_ID")
            )
            bucket = storage_client.bucket(os.getenv("GCS_BUCKET_NAME"))
            blob = bucket.blob(remote_path)

            blob.upload_from_filename(local_path)

            url = f"https://storage.googleapis.com/{bucket.name}/{remote_path}"
            logger.info(f"تم الرفع إلى GCS: {url}")
            return True, url

        except Exception as e:
            logger.error(f"خطأ GCS: {str(e)}")
            return False, None