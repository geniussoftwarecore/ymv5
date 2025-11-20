# ================================
# معالج تكامل OpenAI ChatGPT
# OpenAI ChatGPT Handler
# ================================

import os
import time
import json
from typing import Dict, List, Optional, Tuple
import openai

# تكوين مفتاح OpenAI API
openai.api_key = os.getenv("OPENAI_API_KEY", "")


class ChatGPTHandler:
    """معالج تكامل ChatGPT مع OpenAI"""

    def __init__(
        self,
        model: str = "gpt-3.5-turbo",
        temperature: float = 0.7,
        max_tokens: int = 500,
        timeout: int = 30
    ):
        """
        تهيئة معالج ChatGPT
        
        Args:
            model: نموذج ChatGPT (gpt-3.5-turbo, gpt-4)
            temperature: درجة الإبداع (0-2)
            max_tokens: الحد الأقصى للرموز في الرد
            timeout: مهلة انتظار الرد (ثانية)
        """
        self.model = model
        self.temperature = temperature
        self.max_tokens = max_tokens
        self.timeout = timeout

    def generate_response(
        self,
        user_message: str,
        system_prompt: str,
        conversation_history: List[Dict] = None,
        language: str = "ar"
    ) -> Tuple[str, int, int]:
        """
        توليد رد من ChatGPT
        
        Args:
            user_message: رسالة المستخدم
            system_prompt: رسالة النظام
            conversation_history: سجل المحادثة السابقة
            language: اللغة
            
        Returns:
            Tuple[response_text, tokens_used, response_time_ms]
        """
        try:
            # إنشاء قائمة الرسائل
            messages = []
            
            # إضافة رسالة النظام
            messages.append({
                "role": "system",
                "content": system_prompt
            })
            
            # إضافة سجل المحادثة
            if conversation_history:
                messages.extend(conversation_history)
            
            # إضافة رسالة المستخدم الحالية
            messages.append({
                "role": "user",
                "content": user_message
            })
            
            # قياس الوقت
            start_time = time.time()
            
            # استدعاء OpenAI API
            response = openai.ChatCompletion.create(
                model=self.model,
                messages=messages,
                temperature=self.temperature,
                max_tokens=self.max_tokens,
                timeout=self.timeout
            )
            
            # حساب الوقت المستغرق
            response_time_ms = int((time.time() - start_time) * 1000)
            
            # استخراج الرد
            reply_text = response['choices'][0]['message']['content']
            
            # حساب عدد الرموز المستخدمة
            tokens_used = response['usage']['total_tokens']
            
            return reply_text, tokens_used, response_time_ms
            
        except openai.error.AuthenticationError:
            raise Exception("❌ خطأ في المصادقة: تحقق من مفتاح OpenAI API")
        except openai.error.RateLimitError:
            raise Exception("❌ تم تجاوز حد المعدل: يرجى المحاولة لاحقاً")
        except openai.error.APIError as e:
            raise Exception(f"❌ خطأ في API: {str(e)}")
        except Exception as e:
            raise Exception(f"❌ خطأ في توليد الرد: {str(e)}")

    def generate_summary(
        self,
        conversation_history: List[Dict],
        language: str = "ar"
    ) -> str:
        """
        توليد ملخص للمحادثة
        
        Args:
            conversation_history: سجل المحادثة
            language: اللغة
            
        Returns:
            ملخص المحادثة
        """
        try:
            if language == "ar":
                system_prompt = "أنت متخصص في تلخيص المحادثات. قم بتلخيص المحادثة التالية بشكل دقيق وموجز باللغة العربية."
            else:
                system_prompt = "You are an expert at summarizing conversations. Please provide a concise summary of the following conversation in English."
            
            # جمع نصوص المحادثة
            messages_text = ""
            for msg in conversation_history:
                role = "العميل" if language == "ar" else "Customer" if msg['role'] == "user" else "المساعد" if language == "ar" else "Assistant"
                messages_text += f"{role}: {msg['content']}\n"
            
            summary_response = openai.ChatCompletion.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": f"تلخيص المحادثة:\n{messages_text}" if language == "ar" else f"Summarize the conversation:\n{messages_text}"}
                ],
                temperature=0.5,
                max_tokens=200
            )
            
            return summary_response['choices'][0]['message']['content']
            
        except Exception as e:
            print(f"❌ خطأ في توليد الملخص: {str(e)}")
            return ""

    def detect_language(self, text: str) -> str:
        """
        كشف لغة النص
        
        Args:
            text: النص
            
        Returns:
            رمز اللغة (ar, en, etc.)
        """
        try:
            # استخدام OpenAI للكشف عن اللغة
            response = openai.ChatCompletion.create(
                model="gpt-3.5-turbo",
                messages=[
                    {"role": "system", "content": "أنت متخصص في كشف اللغات. أرجع فقط رمز اللغة ISO 639-1."},
                    {"role": "user", "content": f"كشف لغة النص التالي: {text[:100]}"}
                ],
                temperature=0.1,
                max_tokens=10
            )
            
            language_code = response['choices'][0]['message']['content'].strip().lower()
            
            # التحقق من صحة الرمز
            if language_code in ['ar', 'en', 'fr', 'de', 'es', 'zh', 'ja']:
                return language_code
            
            # القيمة الافتراضية
            return "ar" if any(c in text for c in 'ابجدهوزحطيكلمنسعفصقرشتثخذضظغ') else "en"
            
        except Exception as e:
            print(f"⚠️ خطأ في كشف اللغة: {str(e)}")
            # تخمين بناءً على الأحرف
            return "ar" if any(c in text for c in 'ابجدهوزحطيكلمنسعفصقرشتثخذضظغ') else "en"

    def extract_entities(
        self,
        text: str,
        language: str = "ar"
    ) -> Dict:
        """
        استخراج الكيانات (الأشخاص، الأماكن، الخدمات، إلخ)
        
        Args:
            text: النص
            language: اللغة
            
        Returns:
            قاموس الكيانات المستخرجة
        """
        try:
            if language == "ar":
                system_prompt = "أنت متخصص في استخراج المعلومات. استخرج الكيانات المهمة من النص التالي (أسماء، خدمات، مشاكل، أرقام) وأرجعها بتنسيق JSON."
            else:
                system_prompt = "You are an expert in information extraction. Extract important entities from the following text (names, services, issues, numbers) and return them as JSON."
            
            response = openai.ChatCompletion.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": text}
                ],
                temperature=0.3,
                max_tokens=300
            )
            
            # محاولة تحليل JSON
            response_text = response['choices'][0]['message']['content']
            try:
                entities = json.loads(response_text)
                return entities
            except json.JSONDecodeError:
                # إذا فشل التحليل، أرجع النص الخام
                return {"raw": response_text}
            
        except Exception as e:
            print(f"❌ خطأ في استخراج الكيانات: {str(e)}")
            return {}

    def sentiment_analysis(
        self,
        text: str,
        language: str = "ar"
    ) -> Dict:
        """
        تحليل المشاعر في النص
        
        Args:
            text: النص
            language: اللغة
            
        Returns:
            قاموس يحتوي على: sentiment (positive/negative/neutral), score (0-1), explanation
        """
        try:
            if language == "ar":
                system_prompt = "قم بتحليل المشاعر في النص التالي. أرجع النتيجة بصيغة JSON تتضمن: sentiment (إيجابي/سلبي/محايد)، score (0-1)، explanation."
            else:
                system_prompt = "Analyze the sentiment of the following text. Return the result as JSON with: sentiment (positive/negative/neutral), score (0-1), explanation."
            
            response = openai.ChatCompletion.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": text}
                ],
                temperature=0.3,
                max_tokens=100
            )
            
            response_text = response['choices'][0]['message']['content']
            try:
                analysis = json.loads(response_text)
                return analysis
            except json.JSONDecodeError:
                return {"raw": response_text}
            
        except Exception as e:
            print(f"❌ خطأ في تحليل المشاعر: {str(e)}")
            return {"error": str(e)}

    def get_model_info(self) -> Dict:
        """الحصول على معلومات النموذج الحالي"""
        return {
            "model": self.model,
            "temperature": self.temperature,
            "max_tokens": self.max_tokens,
            "timeout": self.timeout
        }

    @staticmethod
    def validate_api_key() -> bool:
        """التحقق من صحة مفتاح OpenAI API"""
        try:
            response = openai.ChatCompletion.create(
                model="gpt-3.5-turbo",
                messages=[
                    {"role": "system", "content": "You are a helpful assistant."},
                    {"role": "user", "content": "Hello"}
                ],
                max_tokens=5
            )
            return True
        except openai.error.AuthenticationError:
            return False
        except Exception:
            return False