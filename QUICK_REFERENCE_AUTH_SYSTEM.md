# 🚀 Quick Reference - نظام المصادقة

## التطبيق الفوري للنظام الجديد

### 1️⃣ تشغيل النظام

#### Backend - تشغيل User Management Service:
```bash
cd backend/services/user_management
python -m uvicorn main:app --host 0.0.0.0 --port 8001 --reload
```

#### Frontend - تشغيل التطبيق:
```bash
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run
```

---

## 📱 الشاشات الجديدة

### 1. Login Page (محسّنة) ✅
**المسار:** `/login`

**الميزات:**
- ✅ تسجيل دخول بـ Username + Password
- ✅ تسجيل دخول بالبصمة
- ✅ تسجيل دخول أوفلاين
- ✅ رابط "إنشاء حساب جديد"
- ✅ رابط "نسيت كلمة المرور"

**الحقول:**
```
┌─────────────────────────────┐
│ اسم المستخدم               │
│ ••••••••••••• (كلمة المرور)  │
│ ☑ تذكرني                   │
│ ────────────────────────────│
│ [تسجيل دخول]                │
│ [تسجيل دخول بالبصمة]        │
│────────────────────────────│
│ ليس لديك حساب؟             │
│ [إنشاء حساب جديد]           │
└─────────────────────────────┘
```

---

### 2. Registration Page (جديدة) ✨
**المسار:** `/register`

**الحقول المطلوبة:**
```
┌──────────────────────────────┐
│ اسم المستخدم (3-50 حرف)      │
│ الاسم الكامل                 │
│ البريد الإلكتروني            │
│ رقم الهاتف (اختياري)         │
│ كلمة المرور (8+ أحرف)        │
│ تأكيد كلمة المرور             │
│ ☑ أوافق على الشروط           │
│──────────────────────────────│
│ [إنشاء حساب]                 │
│──────────────────────────────│
│ هل لديك حساب بالفعل؟         │
│ [تسجيل دخول]                 │
└──────────────────────────────┘
```

---

## 🔌 API Endpoints

### Registration
```http
POST /api/v1/users/register
Content-Type: application/json

{
  "username": "ahmed_123",          # 3-50 حرف
  "email": "ahmed@example.com",     # بريد فريد
  "password": "SecurePass123",      # 8+ حرف (حروف صغيرة + كبيرة + أرقام)
  "full_name": "أحمد علي",          # 2-100 حرف
  "phone": "+966501234567"          # 7-15 رقم (اختياري)
}

Response: 201 Created
{
  "access_token": "...",
  "refresh_token": "...",
  "token_type": "bearer",
  "expires_in": 3600,
  "user_id": 1,
  "username": "ahmed_123",
  "role": "customer",
  "user": {
    "id": 1,
    "username": "ahmed_123",
    "email": "ahmed@example.com",
    "full_name": "أحمد علي",
    "phone": "+966501234567",
    "role": "customer",
    "is_active": true,
    "is_verified": false,
    "created_at": "2025-01-14T10:30:00Z"
  }
}
```

### Login
```http
POST /api/v1/users/login
Content-Type: application/x-www-form-urlencoded

username=ahmed_123&password=SecurePass123

Response: 200 OK
(نفس هيكل التسجيل)
```

### Check Username Availability
```http
GET /api/v1/users/check-username/ahmed_123

Response: 200 OK
{
  "available": false,
  "username": "ahmed_123"
}
```

### Check Email Availability
```http
GET /api/v1/users/check-email/ahmed@example.com

Response: 200 OK
{
  "available": false,
  "email": "ahmed@example.com"
}
```

### Logout
```http
POST /api/v1/users/logout
Authorization: Bearer <access_token>

Response: 200 OK
{
  "message": "تم تسجيل الخروج بنجاح"
}
```

---

## 💻 أمثلة الكود - Flutter

### تسجيل مستخدم جديد:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yaman_hybrid_flutter_app/features/auth/data/repositories/auth_repository.dart';
import 'package:yaman_hybrid_flutter_app/features/auth/presentation/providers/auth_provider.dart';

// في RegisterPage:
void _handleRegister() async {
  final registerRequest = RegisterRequest(
    username: usernameController.text.trim(),
    email: emailController.text.trim(),
    password: passwordController.text,
    fullName: fullNameController.text.trim(),
    phone: phoneController.text.trim(),
  );

  final authNotifier = ref.read(authStateProvider.notifier);
  final success = await authNotifier.register(registerRequest);

  if (success) {
    context.go('/dashboard');
  } else {
    final authState = ref.read(authStateProvider);
    showErrorDialog(authState.errorMessage ?? 'فشل التسجيل');
  }
}
```

### تسجيل دخول:
```dart
void _handleLogin() async {
  final authNotifier = ref.read(authStateProvider.notifier);
  final success = await authNotifier.login(
    username: usernameController.text.trim(),
    password: passwordController.text,
    rememberMe: _rememberMe,
  );

  if (success) {
    context.go('/dashboard');
  } else {
    final authState = ref.read(authStateProvider);
    showErrorDialog(authState.errorMessage ?? 'فشل تسجيل الدخول');
  }
}
```

### الوصول إلى بيانات المستخدم:
```dart
// في أي Widget:
Widget build(BuildContext context, WidgetRef ref) {
  final authState = ref.watch(authStateProvider);

  return Column(
    children: [
      Text('مرحباً ${authState.username}'),
      Text('البريد: ${authState.email}'),
      Text('الهاتف: ${authState.phone}'),
      Text('الدور: ${authState.user?.role ?? "عميل"}'),
    ],
  );
}
```

### التحقق من وجود جلسة نشطة:
```dart
// في App Initialization:
void _checkAuthStatus() async {
  final authNotifier = ref.read(authStateProvider.notifier);
  final hasSession = await authNotifier._authRepository.hasActiveSession();

  if (hasSession) {
    context.go('/dashboard');
  } else {
    context.go('/login');
  }
}
```

---

## 🔐 متطلبات الأمان

### Validation على Frontend:
```dart
// اسم المستخدم
- 3-50 حرف
- حروف وأرقام وشرطة تحتية فقط
- لا مسافات أو رموز خاصة

// البريد الإلكتروني
- صيغة صحيحة: user@example.com
- لا يسمح بالمسافات

// كلمة المرور
- 8 أحرف على الأقل
- يجب حروف صغيرة (a-z)
- يجب حروف كبيرة (A-Z)
- يجب أرقام (0-9)

// رقم الهاتف
- 7-15 رقم
- يسمح بـ + في البداية
- يسمح بالمسافات والشرطات
```

### Validation على Backend:
```python
# نفس التحقق + إضافة:
- التحقق من فريدية البريد والاسم
- التحقق من قوة الكلمة المرورية (regex)
- معالجة أخطاء قاعدة البيانات
```

---

## 🌈 الألوان والتصميم

### Color Palette:
```dart
Primary Green: #2E7D32       // الأخضر الأساسي
Light Green: #4CAF50         // أخضر فاتح
Dark Green: #1B5E20          // أخضر داكن
Error Red: #D32F2F           // الأحمر للأخطاء
Success Green: #388E3C       // الأخضر للنجاح
White: #FFFFFF               // أبيض
```

### استخدام الألوان:
```dart
// أزرار رئيسية
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Theme.of(context).colorScheme.primary, // أخضر
  ),
)

// الأخطاء
TextStyle(
  color: Theme.of(context).colorScheme.error, // أحمر
)

// نصوص ثانوية
TextStyle(
  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
)
```

---

## 📊 Error Handling

### HTTP Status Codes:
```
201 Created        → تم التسجيل بنجاح
200 OK            → تم تسجيل الدخول بنجاح
400 Bad Request   → بيانات غير صحيحة
401 Unauthorized  → بيانات المصادقة غير صحيحة
403 Forbidden     → المستخدم معطّل/مقفول
404 Not Found     → المستخدم غير موجود
409 Conflict      → البريد/الاسم مستخدم بالفعل
422 Unprocessable → خطأ في validation
500 Server Error  → خطأ على الخادم
```

### معالجة الأخطاء:
```dart
try {
  final response = await authNotifier.login(
    username: username,
    password: password,
    rememberMe: false,
  );

  if (response) {
    // نجح
  }
} on AuthException catch (e) {
  // خطأ معروف
  showErrorDialog(e.message);
} catch (e) {
  // خطأ غير متوقع
  showErrorDialog('حدث خطأ غير متوقع');
}
```

---

## 🧪 Testing Scenarios

### سيناريو 1: تسجيل جديد
```
1. افتح التطبيق → Login Page
2. اضغط "إنشاء حساب جديد"
3. ملئ النموذج:
   - Username: test_user_001
   - Full Name: أحمد علي
   - Email: test@example.com
   - Phone: 0501234567
   - Password: SecurePass123
4. اضغط "إنشاء حساب"
5. ✅ يجب الذهاب إلى Dashboard
```

### سيناريو 2: تسجيل دخول
```
1. Login Page
2. أدخل البيانات:
   - Username: test_user_001
   - Password: SecurePass123
3. اضغط "تسجيل دخول"
4. ✅ يجب الذهاب إلى Dashboard
```

### سيناريو 3: Validation Errors
```
1. حاول التسجيل برقم هاتف قصير: 123
   ✅ يجب رسالة: "رقم الهاتف غير صحيح"

2. حاول التسجيل بـ password ضعيف: test
   ✅ يجب رسالة: "كلمة المرور يجب أن تكون 8 أحرف على الأقل"

3. حاول استخدام بريد موجود
   ✅ يجب رسالة: "البريد الإلكتروني مسجل بالفعل"
```

---

## 📞 الدعم الفني

### أسئلة متكررة:

**Q: كيف أختبر API بدون Frontend؟**
```bash
# استخدم Postman أو curl:
curl -X POST http://localhost:8001/api/v1/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "test_user",
    "email": "test@example.com",
    "password": "SecurePass123",
    "full_name": "Test User",
    "phone": "0501234567"
  }'
```

**Q: كيف أعيد تعيين كلمة المرور؟**
- Endpoint للتعديل قريباً: `PUT /api/v1/users/change-password`

**Q: هل يمكن تسجيل دخول من جهازين؟**
- نعم! كل جهاز يحصل على refresh token منفصل

**Q: كم مدة صلاحية التوكن؟**
- Access Token: 60 دقيقة
- Refresh Token: 7 أيام

---

## 🎯 الخطوات التالية

### Coming Soon:
- [ ] Password Reset Flow
- [ ] Email Verification
- [ ] Two-Factor Authentication
- [ ] Social Login (Google, Apple)
- [ ] Advanced User Profiles
- [ ] Role-Based Access Control

---

**آخر تحديث:** 2025-01-14  
**الإصدار:** v2.0  
**الحالة:** ✅ Ready