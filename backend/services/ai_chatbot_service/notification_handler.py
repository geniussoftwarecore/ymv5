# ================================
# معالج الإشعارات متعددة القنوات
# Multi-Channel Notification Handler
# ================================

import os
import asyncio
from typing import Dict, List
import aiohttp
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
import smtplib


class EmailNotificationHandler:
    """معالج إرسال البريد الإلكتروني"""

    def __init__(self):
        """تهيئة معالج البريد الإلكتروني"""
        self.smtp_server = os.getenv("SMTP_SERVER", "smtp.gmail.com")
        self.smtp_port = int(os.getenv("SMTP_PORT", 587))
        self.sender_email = os.getenv("SENDER_EMAIL", "")
        self.sender_password = os.getenv("SENDER_PASSWORD", "")
        self.use_sendgrid = os.getenv("USE_SENDGRID", "false").lower() == "true"
        self.sendgrid_api_key = os.getenv("SENDGRID_API_KEY", "")

    async def send_email(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        is_html: bool = False
    ) -> Dict[str, any]:
        """
        إرسال البريد الإلكتروني
        
        Args:
            recipient_email: بريد المستقبل
            subject: الموضوع
            body: محتوى البريد
            is_html: هل المحتوى HTML
            
        Returns:
            قاموس بحالة الإرسال
        """
        try:
            if self.use_sendgrid:
                return await self._send_via_sendgrid(recipient_email, subject, body, is_html)
            else:
                return await self._send_via_smtp(recipient_email, subject, body, is_html)
        except Exception as e:
            return {
                "success": False,
                "error": str(e),
                "channel": "email"
            }

    async def _send_via_smtp(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        is_html: bool = False
    ) -> Dict:
        """إرسال عبر SMTP"""
        try:
            # إنشاء الرسالة
            message = MIMEMultipart("alternative")
            message["Subject"] = subject
            message["From"] = self.sender_email
            message["To"] = recipient_email
            
            # إضافة النص
            mime_type = "html" if is_html else "plain"
            part = MIMEText(body, mime_type, "utf-8")
            message.attach(part)
            
            # إرسال الرسالة
            with smtplib.SMTP(self.smtp_server, self.smtp_port) as server:
                server.starttls()
                server.login(self.sender_email, self.sender_password)
                server.send_message(message)
            
            return {
                "success": True,
                "channel": "email",
                "recipient": recipient_email
            }
        except Exception as e:
            print(f"❌ خطأ في إرسال البريد SMTP: {str(e)}")
            return {
                "success": False,
                "error": str(e),
                "channel": "email"
            }

    async def _send_via_sendgrid(
        self,
        recipient_email: str,
        subject: str,
        body: str,
        is_html: bool = False
    ) -> Dict:
        """إرسال عبر SendGrid"""
        try:
            url = "https://api.sendgrid.com/v3/mail/send"
            headers = {
                "Authorization": f"Bearer {self.sendgrid_api_key}",
                "Content-Type": "application/json"
            }
            
            payload = {
                "personalizations": [
                    {
                        "to": [{"email": recipient_email}],
                        "subject": subject
                    }
                ],
                "from": {"email": self.sender_email},
                "content": [
                    {
                        "type": "text/html" if is_html else "text/plain",
                        "value": body
                    }
                ]
            }
            
            async with aiohttp.ClientSession() as session:
                async with session.post(url, json=payload, headers=headers) as response:
                    if response.status in [200, 202]:
                        return {
                            "success": True,
                            "channel": "email",
                            "recipient": recipient_email
                        }
                    else:
                        error_text = await response.text()
                        return {
                            "success": False,
                            "error": error_text,
                            "channel": "email"
                        }
        except Exception as e:
            print(f"❌ خطأ في إرسال البريد SendGrid: {str(e)}")
            return {
                "success": False,
                "error": str(e),
                "channel": "email"
            }


class WhatsAppNotificationHandler:
    """معالج إرسال رسائل WhatsApp عبر Twilio"""

    def __init__(self):
        """تهيئة معالج WhatsApp"""
        self.account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
        self.auth_token = os.getenv("TWILIO_AUTH_TOKEN", "")
        self.twilio_whatsapp_number = os.getenv("TWILIO_WHATSAPP_NUMBER", "")
        self.api_url = f"https://api.twilio.com/2010-04-01/Accounts/{self.account_sid}/Messages.json"

    async def send_whatsapp(
        self,
        recipient_phone: str,
        message_body: str
    ) -> Dict[str, any]:
        """
        إرسال رسالة WhatsApp
        
        Args:
            recipient_phone: رقم هاتف المستقبل (بصيغة +...)
            message_body: محتوى الرسالة
            
        Returns:
            قاموس بحالة الإرسال
        """
        try:
            # تنسيق رقم الهاتف
            if not recipient_phone.startswith("+"):
                recipient_phone = f"+{recipient_phone}"
            
            # تشكيل البيانات
            data = {
                "From": f"whatsapp:{self.twilio_whatsapp_number}",
                "To": f"whatsapp:{recipient_phone}",
                "Body": message_body
            }
            
            # إرسال الطلب
            async with aiohttp.ClientSession() as session:
                auth = aiohttp.BasicAuth(self.account_sid, self.auth_token)
                async with session.post(self.api_url, data=data, auth=auth) as response:
                    if response.status == 201:
                        response_json = await response.json()
                        return {
                            "success": True,
                            "channel": "whatsapp",
                            "recipient": recipient_phone,
                            "message_sid": response_json.get("sid")
                        }
                    else:
                        error_text = await response.text()
                        return {
                            "success": False,
                            "error": error_text,
                            "channel": "whatsapp"
                        }
        except Exception as e:
            print(f"❌ خطأ في إرسال WhatsApp: {str(e)}")
            return {
                "success": False,
                "error": str(e),
                "channel": "whatsapp"
            }


class SMSNotificationHandler:
    """معالج إرسال رسائل SMS عبر Twilio"""

    def __init__(self):
        """تهيئة معالج SMS"""
        self.account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
        self.auth_token = os.getenv("TWILIO_AUTH_TOKEN", "")
        self.twilio_phone_number = os.getenv("TWILIO_PHONE_NUMBER", "")
        self.api_url = f"https://api.twilio.com/2010-04-01/Accounts/{self.account_sid}/Messages.json"

    async def send_sms(
        self,
        recipient_phone: str,
        message_body: str
    ) -> Dict[str, any]:
        """
        إرسال رسالة SMS
        
        Args:
            recipient_phone: رقم هاتف المستقبل
            message_body: محتوى الرسالة
            
        Returns:
            قاموس بحالة الإرسال
        """
        try:
            # تنسيق رقم الهاتف
            if not recipient_phone.startswith("+"):
                recipient_phone = f"+{recipient_phone}"
            
            # تشكيل البيانات
            data = {
                "From": self.twilio_phone_number,
                "To": recipient_phone,
                "Body": message_body
            }
            
            # إرسال الطلب
            async with aiohttp.ClientSession() as session:
                auth = aiohttp.BasicAuth(self.account_sid, self.auth_token)
                async with session.post(self.api_url, data=data, auth=auth) as response:
                    if response.status == 201:
                        response_json = await response.json()
                        return {
                            "success": True,
                            "channel": "sms",
                            "recipient": recipient_phone,
                            "message_sid": response_json.get("sid")
                        }
                    else:
                        error_text = await response.text()
                        return {
                            "success": False,
                            "error": error_text,
                            "channel": "sms"
                        }
        except Exception as e:
            print(f"❌ خطأ في إرسال SMS: {str(e)}")
            return {
                "success": False,
                "error": str(e),
                "channel": "sms"
            }


class NotificationService:
    """خدمة الإشعارات المتعددة القنوات"""

    def __init__(self):
        """تهيئة خدمة الإشعارات"""
        self.email_handler = EmailNotificationHandler()
        self.whatsapp_handler = WhatsAppNotificationHandler()
        self.sms_handler = SMSNotificationHandler()

    async def send_multi_channel_notification(
        self,
        recipient_email: str = None,
        recipient_phone: str = None,
        message_subject: str = "",
        message_body: str = "",
        channels: List[str] = None
    ) -> Dict[str, Dict]:
        """
        إرسال إشعارات متعددة القنوات بشكل متزامن
        
        Args:
            recipient_email: بريد المستقبل
            recipient_phone: هاتف المستقبل
            message_subject: موضوع الرسالة
            message_body: محتوى الرسالة
            channels: قائمة القنوات (email, whatsapp, sms)
            
        Returns:
            قاموس بنتائج جميع القنوات
        """
        if channels is None:
            channels = ["email", "whatsapp", "sms"]
        
        tasks = []
        results = {}
        
        # إنشاء المهام المتزامنة
        if "email" in channels and recipient_email:
            tasks.append(
                self.email_handler.send_email(recipient_email, message_subject, message_body)
            )
        
        if "whatsapp" in channels and recipient_phone:
            tasks.append(
                self.whatsapp_handler.send_whatsapp(recipient_phone, message_body)
            )
        
        if "sms" in channels and recipient_phone:
            tasks.append(
                self.sms_handler.send_sms(recipient_phone, message_body)
            )
        
        # تنفيذ جميع المهام بشكل متزامن
        if tasks:
            responses = await asyncio.gather(*tasks, return_exceptions=True)
            
            for response in responses:
                if isinstance(response, Exception):
                    print(f"❌ خطأ في الإشعار: {str(response)}")
                    results["error"] = str(response)
                else:
                    channel = response.get("channel")
                    results[channel] = response
        
        return results