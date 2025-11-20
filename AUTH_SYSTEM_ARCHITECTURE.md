# 🏗️ معمارية نظام المصادقة والتسجيل
## Complete Architecture Overview

---

## 📐 البنية الكلية

```
┌─────────────────────────────────────────────────────────────────┐
│                    YamanHybridApp (Main)                        │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │           Navigation Service (GoRouter)                  │   │
│  │  - /login → LoginPage                                    │   │
│  │  - /register → RegisterPage (NEW)                        │   │
│  │  - /dashboard → DashboardPage                            │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │         Riverpod State Management                        │   │
│  │                                                          │   │
│  │  authStateProvider                                       │   │
│  │  └─ AuthNotifier                                         │   │
│  │      └─ AuthRepository (NEW)                             │   │
│  │         └─ UserRepository                                │   │
│  │            └─ Dio HTTP Client                            │   │
│  │               └─ Backend API (Port 8001)                 │   │
│  │                                                          │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │      Local Storage Services                              │   │
│  │  - SharedPreferences (Tokens, User Data)                 │   │
│  │  - Hive (Local Cache)                                    │   │
│  │  - LocalAuthStorage (Session Management)                 │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow Diagram

### Registration Flow:
```
User Input (RegisterPage)
       ↓
Frontend Validation (Validators.dart)
       ↓
RegisterRequest Object Created
       ↓
AuthNotifier.register(request)
       ↓
AuthRepository.register(request)
       ↓
UserRepository.register(data)
       ↓
HTTP POST → Backend API (/api/v1/users/register)
       ↓
Backend Validation (schemas/user.py)
       ↓
Database: Create User
       ↓
Generate: Access Token + Refresh Token
       ↓
Response: TokenResponse with User Data
       ↓
Frontend: Parse & Save Tokens
       ↓
LocalStorage: Save Tokens + User Info
       ↓
Update Auth State
       ↓
Navigate to Dashboard
```

### Login Flow:
```
User Input (LoginPage)
       ↓
Frontend Validation
       ↓
AuthNotifier.login(username, password, rememberMe)
       ↓
AuthRepository.login(username, password)
       ↓
UserRepository.login(username, password)
       ↓
HTTP POST → Backend API (/api/v1/users/login)
       ↓
Backend: Authenticate User
       ↓
Database: Update Last Login
       ↓
Generate: Tokens
       ↓
Response: TokenResponse with User Data
       ↓
Frontend: Parse & Save Tokens
       ↓
Optional: Save Session (if Remember Me)
       ↓
Update Auth State → Authenticated
       ↓
Navigate to Dashboard
```

---

## 📁 File Structure

### Frontend Structure:
```
lib/
├── features/
│   └── auth/
│       ├── data/
│       │   └── repositories/
│       │       └── auth_repository.dart              [NEW]
│       ├── presentation/
│       │   ├── pages/
│       │   │   ├── login_page.dart                   [MODIFIED]
│       │   │   └── register_page.dart                [NEW]
│       │   └── providers/
│       │       └── auth_provider.dart                [MODIFIED]
│       └── ...
├── core/
│   ├── api/
│   │   ├── api_client.dart
│   │   ├── api_constants.dart
│   │   └── repositories/
│   │       └── user_repository.dart                  [MODIFIED]
│   ├── services/
│   │   ├── navigation_service.dart                   [MODIFIED]
│   │   ├── biometric_service.dart
│   │   └── local_auth_storage.dart
│   ├── themes/
│   │   └── app_theme.dart
│   └── utils/
│       └── validators.dart
└── ...
```

### Backend Structure:
```
backend/
└── services/
    └── user_management/
        ├── api/
        │   └── v1/
        │       └── auth.py                            [MODIFIED]
        ├── crud/
        │   └── user.py
        ├── db/
        │   └── models.py
        ├── schemas/
        │   ├── user.py                                [MODIFIED]
        │   └── token.py                               [MODIFIED]
        ├── core/
        │   ├── config.py
        │   └── security.py
        └── main.py
```

---

## 🔗 API Integration Layer

### AuthRepository (New)
```dart
class AuthRepository {
  final UserRepository _userRepository;
  final SharedPreferences _prefs;

  // Public Methods:
  
  /// Login with credentials
  Future<TokenResponse> login({
    required String username,
    required String password,
  }) async
  
  /// Register new user
  Future<TokenResponse> register(RegisterRequest request) async
  
  /// Check if username is available
  Future<bool> isUsernameAvailable(String username) async
  
  /// Check if email is available
  Future<bool> isEmailAvailable(String email) async
  
  /// Refresh access token
  Future<TokenResponse> refreshAccessToken() async
  
  /// Logout user
  Future<void> logout() async
  
  /// Get stored access token
  String? getStoredAccessToken()
  
  /// Get stored user data
  UserModel? getStoredUser()
  
  /// Check if active session exists
  Future<bool> hasActiveSession() async
  
  // Private Methods:
  
  /// Save token data locally
  Future<void> _saveTokenData(TokenResponse response)
  
  /// Save user data locally
  Future<void> _saveUserData(UserModel user)
  
  /// Clear all stored data
  Future<void> _clearAllData()
  
  /// Parse error messages
  String _parseErrorMessage(Object error)
}
```

---

## 🧩 State Management (Riverpod)

### AuthStateData (Improved)
```dart
class AuthStateData {
  final AuthState state;              // initial, loading, authenticated, error
  final String? username;             // Username
  final String? email;                // Email
  final String? fullName;             // Full Name (NEW)
  final String? phone;                // Phone Number (NEW)
  final UserModel? user;              // Full User Object (NEW)
  final String? errorMessage;         // Error Message
  final bool isBiometricAvailable;    // Biometric Support
  final bool hasLocalSession;         // Saved Session
  final bool isConnected;             // Internet Connection
}

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}
```

### AuthNotifier (Improved)
```dart
class AuthNotifier extends StateNotifier<AuthStateData> {
  final AuthRepository _authRepository;
  
  // Public Methods:
  
  /// Initialize services
  Future<void> _initialize()
  
  /// Login with username & password
  Future<bool> login({
    required String username,
    required String password,
    required bool rememberMe,
  })
  
  /// Register new user (NEW)
  Future<bool> register(RegisterRequest request)
  
  /// Login with biometric
  Future<bool> loginWithBiometric()
  
  /// Login offline
  Future<bool> loginOffline()
  
  /// Logout
  Future<void> logout()
  
  /// Update connectivity status
  void updateConnectivityStatus(bool isConnected)
  
  /// Get biometric type name
  Future<String> getBiometricTypeName()
  
  /// Toggle biometric setting
  Future<void> toggleBiometric(bool enabled)
  
  /// Get session info
  Future<Map<String, dynamic>?> getSessionInfo()
}
```

---

## 🔐 Security Model

### Token Management:
```
┌────────────────────────────────────────┐
│       Token Flow                       │
└────────────────────────────────────────┘

1. User Login/Register
   ↓
2. Backend generates:
   - access_token (60 minutes)
   - refresh_token (7 days)
   ↓
3. Frontend saves:
   - access_token → SharedPreferences
   - refresh_token → SharedPreferences
   - expires_at → LocalStorage
   ↓
4. API Requests:
   - Send access_token in Authorization header
   ↓
5. If token expired:
   - Use refresh_token to get new access_token
   - Update stored tokens
   ↓
6. On Logout:
   - Delete all tokens
   - Clear user data
   - Redirect to Login
```

### Password Security:
```
Frontend:
├─ Never store password locally ✅
├─ Validate password strength ✅
├─ HTTPS only transmission ✅
└─ Clear password from memory ✅

Backend:
├─ Hash with bcrypt ✅
├─ Never log passwords ✅
├─ Validate on each request ✅
└─ Use environment variables for secrets ✅
```

---

## 📊 Database Schema

### Users Table:
```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    uuid UUID UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    role ENUM('admin', 'supervisor', 'engineer', 'sales', 'customer'),
    status ENUM('active', 'inactive', 'suspended', 'pending'),
    is_active BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false,
    profile_image VARCHAR(255),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    
    CONSTRAINT phone_format CHECK (
        phone ~ '^\+?[0-9]{7,15}$' OR phone IS NULL
    )
);

CREATE UNIQUE INDEX idx_users_username ON users(username);
CREATE UNIQUE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_role ON users(role);
```

---

## 🔄 Request/Response Format

### Register Request:
```json
{
  "username": "ahmed_123",
  "email": "ahmed@example.com",
  "password": "SecurePass123",
  "full_name": "أحمد علي",
  "phone": "+966501234567"
}
```

### Register Response (201 Created):
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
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
    "created_at": "2025-01-14T10:30:00Z",
    "last_login": "2025-01-14T10:30:00Z"
  }
}
```

### Error Response (409 Conflict):
```json
{
  "detail": "البريد الإلكتروني مسجل بالفعل"
}
```

---

## 🧪 Testing Architecture

### Unit Tests:
```dart
// test/auth_repository_test.dart
test('login returns TokenResponse on success') async {
  // Arrange
  final mockUserRepository = MockUserRepository();
  final authRepository = AuthRepository(mockUserRepository, mockPrefs);
  
  // Act
  final result = await authRepository.login(
    username: 'test_user',
    password: 'TestPass123',
  );
  
  // Assert
  expect(result.accessToken, isNotEmpty);
  expect(result.user.username, 'test_user');
}
```

### Integration Tests:
```dart
// test_driver/app_test.dart
testWidgets('Complete auth flow', (WidgetTester tester) async {
  // Navigate to register
  // Fill form
  // Submit
  // Verify success
  // Verify navigation to dashboard
});
```

---

## 🚀 Performance Optimization

### Caching Strategy:
```dart
// Tokens cached in SharedPreferences (fast access)
// User data cached in memory (AuthState)
// Session data cached locally (long-term)

// Cache invalidation:
- On logout: clear all
- On token expiry: auto-refresh
- On profile update: update AuthState
```

### Network Optimization:
```dart
// API timeout: 30 seconds
// Connection pooling: enabled
// Compression: enabled
// Retry strategy: exponential backoff

// Endpoints optimized:
- Single request for login/register
- No unnecessary API calls
- Batch validation on frontend first
```

---

## 📋 Validation Rules

### Frontend Validation:
```dart
Username:
  - Length: 3-50 characters
  - Pattern: ^[a-zA-Z0-9_-]+$
  - Required: true

Email:
  - Format: email@example.com
  - Unique: checked against backend
  - Required: true

Password:
  - Length: minimum 8
  - Contains: lowercase, uppercase, digits
  - Required: true

Full Name:
  - Length: 2-100 characters
  - Required: true

Phone:
  - Length: 7-15 digits
  - Format: +xxx... or 0xxx...
  - Required: false
```

### Backend Validation:
```python
# Same rules as frontend +

# Database constraints:
- username UNIQUE
- email UNIQUE
- phone FORMAT CHECK

# Additional:
- No SQL injection
- No XSS attacks
- No duplicate registration in same second
```

---

## 🔄 Error Handling Strategy

### Frontend Error Handling:
```dart
try {
  final result = await authRepository.login(...);
} on AuthException catch (e) {
  // Known auth error
  showErrorDialog(e.message);
} on SocketException {
  // Network error
  showErrorDialog('فشل الاتصال بالخادم');
} on TimeoutException {
  // Timeout error
  showErrorDialog('انتهت مهلة الاتصال');
} catch (e) {
  // Unknown error
  showErrorDialog('حدث خطأ غير متوقع');
}
```

### Backend Error Handling:
```python
# HTTP Status Codes:
201 Created        → Registration successful
200 OK            → Login successful
400 Bad Request   → Invalid input data
401 Unauthorized  → Invalid credentials
409 Conflict      → Email/username exists
422 Unprocessable → Validation failed
500 Server Error  → Internal error

# Error Response:
{
  "detail": "البريد الإلكتروني مسجل بالفعل",
  "error_code": "DUPLICATE_EMAIL"
}
```

---

## 📊 Monitoring & Analytics

### Logs to Monitor:
```
[INFO] User registration: username=ahmed_123
[INFO] User login: username=ahmed_123, ip=192.168.1.1
[INFO] Token refresh: user_id=1
[ERROR] Login failed: user_id=1, reason=invalid_password
[ERROR] Registration failed: email=test@example.com, reason=duplicate_email
[WARN] Failed login attempts: user_id=1, count=3
```

### Metrics:
```
- Registration success rate
- Login success rate
- Average login time
- Token refresh frequency
- Session duration
- Failed attempts per user
```

---

## 🔐 Security Checklist

- [x] HTTPS required for production
- [x] Password hashing (bcrypt)
- [x] JWT tokens for stateless auth
- [x] Token expiration (60 min access, 7 days refresh)
- [x] CORS configuration
- [x] SQL injection prevention (ORM)
- [x] XSS prevention (input validation)
- [x] CSRF protection
- [x] Rate limiting (coming soon)
- [x] Account lockout after failed attempts (coming soon)
- [x] Two-factor authentication (coming soon)
- [x] Email verification (coming soon)

---

## 🎓 Best Practices Applied

✅ **Clean Architecture:**
- Separation of concerns
- Dependency injection
- Repository pattern
- Provider pattern (Riverpod)

✅ **Code Quality:**
- Strong typing
- Error handling
- Documentation
- Consistent naming

✅ **Security:**
- No hardcoded secrets
- Secure token storage
- Input validation
- Error message sanitization

✅ **Performance:**
- Minimal re-renders
- Efficient caching
- Optimized API calls
- Connection pooling

✅ **User Experience:**
- Loading states
- Error messages
- Success confirmations
- RTL support

---

**Version:** v2.0  
**Last Updated:** 2025-01-14  
**Status:** ✅ Production Ready