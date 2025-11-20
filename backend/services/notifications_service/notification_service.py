# Notification sending service - handles Email, SMS, WhatsApp
import logging
import smtplib
import asyncio
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from typing import List, Dict, Optional, Tuple
from datetime import datetime
from sqlalchemy.orm import Session
from twilio.rest import Client
from twilio.base.exceptions import TwilioRestException

from config import settings
from models import (
    Notification, NotificationRecipient, DeliveryStatus, NotificationStatus
)
from schemas import ChannelEnum

logger = logging.getLogger(__name__)

class NotificationSendingService:
    """Service for sending notifications through multiple channels"""
    
    def __init__(self):
        """Initialize notification service with Twilio and SMTP clients"""
        self.twilio_client = None
        self.smtp_settings = None
        
        # Initialize Twilio
        if settings.TWILIO_ACCOUNT_SID and settings.TWILIO_AUTH_TOKEN:
            try:
                self.twilio_client = Client(
                    settings.TWILIO_ACCOUNT_SID,
                    settings.TWILIO_AUTH_TOKEN
                )
                logger.info("Twilio client initialized successfully")
            except Exception as e:
                logger.error(f"Failed to initialize Twilio: {str(e)}")
        
        # Initialize SMTP
        if all([settings.SMTP_HOST, settings.SMTP_PORT, settings.SMTP_USER, settings.SMTP_PASSWORD]):
            self.smtp_settings = {
                'host': settings.SMTP_HOST,
                'port': settings.SMTP_PORT,
                'user': settings.SMTP_USER,
                'password': settings.SMTP_PASSWORD,
                'from_email': settings.SMTP_FROM_EMAIL or settings.SMTP_USER,
                'from_name': settings.SMTP_FROM_NAME
            }
            logger.info("SMTP settings configured")
    
    async def send_email(self, recipient_email: str, subject: str, body: str) -> Tuple[bool, Optional[str]]:
        """
        Send email notification
        
        Args:
            recipient_email: Email address of recipient
            subject: Email subject
            body: Email body (HTML/Plain text)
        
        Returns:
            Tuple of (success: bool, error_message: Optional[str])
        """
        try:
            if not self.smtp_settings or not settings.ENABLE_EMAIL:
                return False, "البريد الإلكتروني غير مفعل (Email service not enabled)"
            
            # Create email message
            msg = MIMEMultipart("alternative")
            msg["Subject"] = subject
            msg["From"] = f"{self.smtp_settings['from_name']} <{self.smtp_settings['from_email']}>"
            msg["To"] = recipient_email
            
            # Attach HTML body
            part = MIMEText(body, "html", "utf-8")
            msg.attach(part)
            
            # Send email
            with smtplib.SMTP(self.smtp_settings['host'], self.smtp_settings['port']) as server:
                server.starttls()
                server.login(self.smtp_settings['user'], self.smtp_settings['password'])
                server.sendmail(
                    self.smtp_settings['from_email'],
                    recipient_email,
                    msg.as_string()
                )
            
            logger.info(f"Email sent successfully to {recipient_email}")
            return True, None
        
        except smtplib.SMTPAuthenticationError:
            error = "خطأ في بيانات اعتماد البريد الإلكتروني (SMTP authentication failed)"
            logger.error(f"SMTP auth error: {error}")
            return False, error
        
        except smtplib.SMTPException as e:
            error = f"خطأ في إرسال البريد الإلكتروني: {str(e)}"
            logger.error(f"SMTP error: {error}")
            return False, error
        
        except Exception as e:
            error = f"خطأ غير متوقع: {str(e)}"
            logger.error(f"Unexpected error sending email: {error}")
            return False, error
    
    async def send_sms(self, phone_number: str, message: str) -> Tuple[bool, Optional[str]]:
        """
        Send SMS notification using Twilio
        
        Args:
            phone_number: Recipient phone number (with country code)
            message: SMS message content
        
        Returns:
            Tuple of (success: bool, error_message: Optional[str], provider_id: Optional[str])
        """
        try:
            if not self.twilio_client or not settings.ENABLE_SMS:
                return False, "خدمة الرسائل النصية غير مفعلة (SMS service not enabled)"
            
            # Ensure phone number has country code
            if not phone_number.startswith('+'):
                phone_number = '+966' + phone_number.lstrip('0')
            
            # Limit message length
            if len(message) > settings.MAX_MESSAGE_LENGTH:
                message = message[:settings.MAX_MESSAGE_LENGTH]
            
            # Send SMS
            sms = self.twilio_client.messages.create(
                body=message,
                from_=settings.TWILIO_PHONE_NUMBER,
                to=phone_number
            )
            
            logger.info(f"SMS sent successfully to {phone_number}, SID: {sms.sid}")
            return True, None
        
        except TwilioRestException as e:
            error = f"خطأ Twilio: {e.msg}"
            logger.error(f"Twilio error: {error}")
            return False, error
        
        except Exception as e:
            error = f"خطأ في إرسال الرسالة النصية: {str(e)}"
            logger.error(f"Unexpected error sending SMS: {error}")
            return False, error
    
    async def send_whatsapp(self, phone_number: str, message: str) -> Tuple[bool, Optional[str]]:
        """
        Send WhatsApp notification using Twilio
        
        Args:
            phone_number: Recipient phone number (with country code)
            message: WhatsApp message content
        
        Returns:
            Tuple of (success: bool, error_message: Optional[str], provider_id: Optional[str])
        """
        try:
            if not self.twilio_client or not settings.ENABLE_WHATSAPP:
                return False, "خدمة واتساب غير مفعلة (WhatsApp service not enabled)"
            
            # Ensure phone number has country code
            if not phone_number.startswith('+'):
                phone_number = '+966' + phone_number.lstrip('0')
            
            # Format for WhatsApp
            from_number = f"whatsapp:{settings.TWILIO_WHATSAPP_NUMBER}"
            to_number = f"whatsapp:{phone_number}"
            
            # Send WhatsApp message
            msg = self.twilio_client.messages.create(
                body=message,
                from_=from_number,
                to=to_number
            )
            
            logger.info(f"WhatsApp sent successfully to {phone_number}, SID: {msg.sid}")
            return True, None
        
        except TwilioRestException as e:
            error = f"خطأ Twilio WhatsApp: {e.msg}"
            logger.error(f"Twilio WhatsApp error: {error}")
            return False, error
        
        except Exception as e:
            error = f"خطأ في إرسال رسالة واتساب: {str(e)}"
            logger.error(f"Unexpected error sending WhatsApp: {error}")
            return False, error
    
    async def send_to_recipient(
        self,
        db: Session,
        recipient: NotificationRecipient,
        notification: Notification,
        channels: List[ChannelEnum],
        content: str,
        title: str
    ) -> Dict[str, Tuple[bool, Optional[str]]]:
        """
        Send notification to a single recipient through specified channels
        
        Args:
            db: Database session
            recipient: NotificationRecipient record
            notification: Notification record
            channels: List of channels to send through
            content: Message content
            title: Message title
        
        Returns:
            Dictionary mapping channel names to (success, error_message) tuples
        """
        results = {}
        
        # Send Email
        if ChannelEnum.EMAIL in channels and recipient.recipient_email:
            success, error = await self.send_email(
                recipient.recipient_email,
                title,
                self._format_email_body(title, content)
            )
            results[ChannelEnum.EMAIL.value] = (success, error)
            
            if success:
                recipient.email_status = DeliveryStatus.SENT
                recipient.email_sent_at = datetime.utcnow()
            else:
                recipient.email_status = DeliveryStatus.FAILED
                recipient.email_error = error
        
        # Send SMS
        if ChannelEnum.SMS in channels and recipient.recipient_phone:
            success, error = await self.send_sms(recipient.recipient_phone, content)
            results[ChannelEnum.SMS.value] = (success, error)
            
            if success:
                recipient.sms_status = DeliveryStatus.SENT
                recipient.sms_sent_at = datetime.utcnow()
            else:
                recipient.sms_status = DeliveryStatus.FAILED
                recipient.sms_error = error
        
        # Send WhatsApp
        if ChannelEnum.WHATSAPP in channels and recipient.recipient_phone:
            success, error = await self.send_whatsapp(recipient.recipient_phone, content)
            results[ChannelEnum.WHATSAPP.value] = (success, error)
            
            if success:
                recipient.whatsapp_status = DeliveryStatus.SENT
                recipient.whatsapp_sent_at = datetime.utcnow()
            else:
                recipient.whatsapp_status = DeliveryStatus.FAILED
                recipient.whatsapp_error = error
        
        db.commit()
        return results
    
    def _format_email_body(self, title: str, content: str) -> str:
        """Format email body as HTML"""
        return f"""
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <style>
                body {{ font-family: Arial, sans-serif; direction: rtl; text-align: right; }}
                .container {{ max-width: 600px; margin: 0 auto; padding: 20px; background-color: #f5f5f5; }}
                .header {{ background-color: #1976d2; color: white; padding: 20px; text-align: center; border-radius: 5px 5px 0 0; }}
                .content {{ background-color: white; padding: 20px; }}
                .footer {{ background-color: #f5f5f5; padding: 10px; text-align: center; font-size: 12px; color: #999; }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>{title}</h1>
                </div>
                <div class="content">
                    <p>{content.replace(chr(10), '<br>')}</p>
                </div>
                <div class="footer">
                    <p>© 2025 Yaman Workshop System</p>
                </div>
            </div>
        </body>
        </html>
        """

# Global instance
notification_service = NotificationSendingService()