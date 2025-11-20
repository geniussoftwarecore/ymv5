# معالج الإشعارات - Notification Handler
# Email, SMS, WhatsApp Integration
# 2025-01-14

import os
import asyncio
import aiohttp
from typing import Dict, Optional, List
from datetime import datetime
import logging
import base64
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
import smtplib

# إعداد السجل
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class EmailNotificationHandler:
    """معالج الإشعارات عبر البريد الإلكتروني"""
    
    def __init__(self):
        self.smtp_server = os.getenv("SMTP_SERVER", "smtp.gmail.com")
        self.smtp_port = int(os.getenv("SMTP_PORT", "587"))
        self.sender_email = os.getenv("SENDER_EMAIL", "noreply@yaman-hybrid.com")
        self.sender_password = os.getenv("SENDER_PASSWORD", "")
        self.use_sendgrid = os.getenv("USE_SENDGRID", "false").lower() == "true"
        self.sendgrid_api_key = os.getenv("SENDGRID_API_KEY", "")

    async def send_email(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        html_body: Optional[str] = None
    ) -> Dict[str, bool]:
        """إرسال بريد إلكتروني - Send email"""
        try:
            if self.use_sendgrid:
                return await self._send_via_sendgrid(recipient_email, subject, body, html_body)
            else:
                return await self._send_via_smtp(recipient_email, subject, body, html_body)
        except Exception as e:
            logger.error(f"خطأ في إرسال البريد الإلكتروني: {str(e)}")
            return {"success": False, "error": str(e)}

    async def _send_via_smtp(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        html_body: Optional[str] = None
    ) -> Dict[str, bool]:
        """إرسال عبر SMTP - Send via SMTP"""
        try:
            message = MIMEMultipart("alternative")
            message["Subject"] = subject
            message["From"] = self.sender_email
            message["To"] = recipient_email

            # إضافة نص البريد
            part1 = MIMEText(body, "plain", "utf-8")
            message.attach(part1)

            # إضافة HTML إذا كان متاحاً
            if html_body:
                part2 = MIMEText(html_body, "html", "utf-8")
                message.attach(part2)

            # إرسال البريد
            with smtplib.SMTP(self.smtp_server, self.smtp_port) as server:
                server.starttls()
                server.login(self.sender_email, self.sender_password)
                server.sendmail(self.sender_email, recipient_email, message.as_string())

            logger.info(f"تم إرسال بريد إلى {recipient_email} بنجاح")
            return {"success": True}

        except Exception as e:
            logger.error(f"خطأ SMTP: {str(e)}")
            return {"success": False, "error": str(e)}

    async def _send_via_sendgrid(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        html_body: Optional[str] = None
    ) -> Dict[str, bool]:
        """إرسال عبر SendGrid - Send via SendGrid"""
        try:
            url = "https://api.sendgrid.com/v3/mail/send"
            headers = {
                "Authorization": f"Bearer {self.sendgrid_api_key}",
                "Content-Type": "application/json"
            }
            
            payload = {
                "personalizations": [
                    {"to": [{"email": recipient_email}]}
                ],
                "from": {"email": self.sender_email},
                "subject": subject,
                "content": [
                    {"type": "text/plain", "value": body}
                ]
            }

            if html_body:
                payload["content"].append({
                    "type": "text/html",
                    "value": html_body
                })

            async with aiohttp.ClientSession() as session:
                async with session.post(url, json=payload, headers=headers) as response:
                    if response.status in [200, 201, 202]:
                        logger.info(f"تم إرسال بريد عبر SendGrid إلى {recipient_email}")
                        return {"success": True}
                    else:
                        error = await response.text()
                        logger.error(f"خطأ SendGrid: {error}")
                        return {"success": False, "error": error}

        except Exception as e:
            logger.error(f"خطأ SendGrid: {str(e)}")
            return {"success": False, "error": str(e)}

class SMSNotificationHandler:
    """معالج الإشعارات عبر SMS"""
    
    def __init__(self):
        self.twilio_account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
        self.twilio_auth_token = os.getenv("TWILIO_AUTH_TOKEN", "")
        self.twilio_phone_number = os.getenv("TWILIO_PHONE_NUMBER", "")
        self.api_base = "https://api.twilio.com/2010-04-01"

    async def send_sms(
        self,
        recipient_phone: str,
        message: str
    ) -> Dict[str, bool]:
        """إرسال رسالة SMS - Send SMS message"""
        try:
            if not self.twilio_account_sid:
                logger.warning("Twilio غير مكون - Twilio not configured")
                return {"success": False, "error": "Twilio not configured"}

            # تنسيق رقم الهاتف
            formatted_phone = self._format_phone_number(recipient_phone)

            url = f"{self.api_base}/Accounts/{self.twilio_account_sid}/Messages.json"
            
            auth = aiohttp.BasicAuth(
                self.twilio_account_sid,
                self.twilio_auth_token
            )

            data = {
                "From": self.twilio_phone_number,
                "To": formatted_phone,
                "Body": message
            }

            async with aiohttp.ClientSession() as session:
                async with session.post(url, data=data, auth=auth) as response:
                    if response.status in [200, 201]:
                        result = await response.json()
                        logger.info(f"تم إرسال SMS إلى {formatted_phone} - SID: {result.get('sid')}")
                        return {"success": True, "sid": result.get('sid')}
                    else:
                        error = await response.text()
                        logger.error(f"خطأ Twilio SMS: {error}")
                        return {"success": False, "error": error}

        except Exception as e:
            logger.error(f"خطأ في إرسال SMS: {str(e)}")
            return {"success": False, "error": str(e)}

    def _format_phone_number(self, phone: str) -> str:
        """تنسيق رقم الهاتف - Format phone number"""
        # إزالة المسافات والشرطات
        phone = phone.replace(" ", "").replace("-", "").replace("(", "").replace(")", "")
        
        # إضافة رمز الدولة إذا لم يكن موجوداً
        if not phone.startswith("+"):
            if phone.startswith("967"):  # اليمن
                phone = "+" + phone
            else:
                phone = "+967" + phone

        return phone

class WhatsAppNotificationHandler:
    """معالج الإشعارات عبر WhatsApp"""
    
    def __init__(self):
        self.twilio_account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
        self.twilio_auth_token = os.getenv("TWILIO_AUTH_TOKEN", "")
        self.twilio_whatsapp_number = os.getenv("TWILIO_WHATSAPP_NUMBER", "")
        self.api_base = "https://api.twilio.com/2010-04-01"

    async def send_whatsapp(
        self,
        recipient_phone: str,
        message: str,
        media_url: Optional[str] = None
    ) -> Dict[str, bool]:
        """إرسال رسالة WhatsApp - Send WhatsApp message"""
        try:
            if not self.twilio_account_sid:
                logger.warning("Twilio غير مكون - Twilio not configured")
                return {"success": False, "error": "Twilio not configured"}

            # تنسيق رقم الهاتف
            formatted_phone = self._format_whatsapp_number(recipient_phone)

            url = f"{self.api_base}/Accounts/{self.twilio_account_sid}/Messages.json"
            
            auth = aiohttp.BasicAuth(
                self.twilio_account_sid,
                self.twilio_auth_token
            )

            data = {
                "From": f"whatsapp:{self.twilio_whatsapp_number}",
                "To": f"whatsapp:{formatted_phone}",
                "Body": message
            }

            if media_url:
                data["MediaUrl"] = media_url

            async with aiohttp.ClientSession() as session:
                async with session.post(url, data=data, auth=auth) as response:
                    if response.status in [200, 201]:
                        result = await response.json()
                        logger.info(f"تم إرسال رسالة WhatsApp إلى {formatted_phone}")
                        return {"success": True, "sid": result.get('sid')}
                    else:
                        error = await response.text()
                        logger.error(f"خطأ Twilio WhatsApp: {error}")
                        return {"success": False, "error": error}

        except Exception as e:
            logger.error(f"خطأ في إرسال رسالة WhatsApp: {str(e)}")
            return {"success": False, "error": str(e)}

    def _format_whatsapp_number(self, phone: str) -> str:
        """تنسيق رقم WhatsApp - Format WhatsApp number"""
        phone = phone.replace(" ", "").replace("-", "").replace("(", "").replace(")", "")
        
        if not phone.startswith("+"):
            if phone.startswith("967"):
                phone = "+" + phone
            else:
                phone = "+967" + phone

        return phone

class NotificationService:
    """خدمة الإشعارات المتكاملة - Integrated Notification Service"""
    
    def __init__(self):
        self.email_handler = EmailNotificationHandler()
        self.sms_handler = SMSNotificationHandler()
        self.whatsapp_handler = WhatsAppNotificationHandler()

    async def send_multi_channel_notification(
        self,
        customer_email: str,
        customer_phone: str,
        subject: str,
        email_body: str,
        sms_body: str,
        whatsapp_body: str,
        channels: List[str] = ["email", "sms", "whatsapp"]
    ) -> Dict[str, Dict[str, bool]]:
        """إرسال إشعارات متعددة القنوات - Send multi-channel notifications"""
        
        results = {}
        tasks = []

        if "email" in channels:
            tasks.append(
                self._send_email_wrapper(customer_email, subject, email_body, results)
            )

        if "sms" in channels:
            tasks.append(
                self._send_sms_wrapper(customer_phone, sms_body, results)
            )

        if "whatsapp" in channels:
            tasks.append(
                self._send_whatsapp_wrapper(customer_phone, whatsapp_body, results)
            )

        # تنفيذ جميع المهام بالتوازي
        await asyncio.gather(*tasks, return_exceptions=True)
        
        return results

    async def _send_email_wrapper(self, email: str, subject: str, body: str, results: Dict):
        """تغليف إرسال البريد الإلكتروني"""
        try:
            result = await self.email_handler.send_email(email, subject, body)
            results["email"] = result
        except Exception as e:
            results["email"] = {"success": False, "error": str(e)}

    async def _send_sms_wrapper(self, phone: str, body: str, results: Dict):
        """تغليف إرسال SMS"""
        try:
            result = await self.sms_handler.send_sms(phone, body)
            results["sms"] = result
        except Exception as e:
            results["sms"] = {"success": False, "error": str(e)}

    async def _send_whatsapp_wrapper(self, phone: str, body: str, results: Dict):
        """تغليف إرسال WhatsApp"""
        try:
            result = await self.whatsapp_handler.send_whatsapp(phone, body)
            results["whatsapp"] = result
        except Exception as e:
            results["whatsapp"] = {"success": False, "error": str(e)}