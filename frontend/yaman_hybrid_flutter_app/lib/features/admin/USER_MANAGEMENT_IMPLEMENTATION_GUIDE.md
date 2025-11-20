# 🎯 User Management System - Implementation Guide

## 📋 Overview

This comprehensive guide covers the User Management feature implementation for Phase 3 of the Yaman Hybrid Workshop System. The system includes:

- ✅ **Adaptive Layout**: DataTable for desktop/tablet, List tiles for mobile
- ✅ **Full CRUD Operations**: Create, Read, Update, Delete users
- ✅ **Soft Delete**: Disable users with `is_active = false`
- ✅ **Hard Delete**: Permanent deletion for Super Admin only
- ✅ **Advanced Filtering**: By role, status, and search query
- ✅ **Pagination**: Full pagination support
- ✅ **Validation**: Frontend and backend validation
- ✅ **RTL Support**: Full Arabic RTL support

---

## 📁 Project Structure

```
features/admin/
├── data/
│   ├── models/
│   │   ├── user_model.dart              # User data models & enums
│   │   └── index.dart                   # Model exports
│   └── repositories/
│       └── user_repository.dart         # API communication layer
├── presentation/
│   ├── pages/
│   │   └── users_management_page.dart   # Main page
│   ├── widgets/
│   │   ├── user_status_badge.dart       # Status & role badges
│   │   ├── users_data_table.dart        # Desktop table view
│   │   ├── users_list_tiles.dart        # Mobile list view
│   │   ├── user_form_modal.dart         # Add/Edit form dialog
│   │   └── confirmation_dialogs.dart    # Confirmation dialogs
│   └── providers/
│       └── user_providers.dart          # State management (Riverpod)
└── USER_MANAGEMENT_IMPLEMENTATION_GUIDE.md
```

---

## 🚀 Integration Steps

### Step 1: Update Backend API Base URL

Edit `lib/shared/services/dio_client.dart`:

```dart
static BaseOptions _getBaseOptions() {
  return BaseOptions(
    baseUrl: 'http://your-api-url:8001', // Update with your API
    // ... rest of config
  );
}
```

### Step 2: Update Navigation Routes

Add to your routing configuration (e.g., `main.dart` or router):

```dart
import 'package:yaman_hybrid_flutter_app/features/admin/presentation/pages/users_management_page.dart';

// In your router configuration:
GoRoute(
  path: '/admin/users',
  name: 'users_management',
  builder: (context, state) => const UsersManagementPage(),
),
```

### Step 3: Update Main App

Ensure Riverpod is set up in your main app:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
```

### Step 4: Update Authentication Token

When user logs in, update the DioClient with the auth token:

```dart
import 'package:yaman_hybrid_flutter_app/shared/services/dio_client.dart';

// After successful login:
DioClient.setAuthToken(jwtToken);
```

---

## 📱 Features Description

### User List Display

**Desktop/Tablet** (>= 600 width):
- Interactive DataTable with columns: ID, Name, Email, Phone, Role, Status, Actions
- Sortable columns
- Row selection with checkbox
- Pagination controls
- Adjustable page size (10, 25, 50, 100)

**Mobile** (< 600 width):
- Card-based list tiles
- Swipe-friendly design
- Quick action menu (3-dot icon)
- Responsive padding and fonts

### Search & Filtering

- **Search**: Real-time search by name, email, or username
- **Role Filter**: Filter by Admin, Supervisor, Engineer, Sales, Customer
- **Status Filter**: Filter by Active, Inactive, Suspended, Pending
- **Combined Filters**: Apply multiple filters simultaneously
- **Reset Button**: Clear all filters with one click

### User Actions

#### Add User
- Modal form with validation
- Required fields: Email, Username, Full Name, Password
- Optional fields: Phone, Address
- Role selection (default: Customer)
- Status selection (default: Pending)
- Password strength requirements:
  - Minimum 8 characters
  - Must contain uppercase letter
  - Must contain lowercase letter
  - Must contain number

#### Edit User
- Pre-filled form with current data
- All fields editable except password
- Same validation rules
- Can change role and status

#### Disable/Enable User (Soft Delete)
- Toggles `is_active` field
- Confirmation dialog with user details
- User cannot login when disabled
- Can be re-enabled later

#### Delete Permanently (Hard Delete)
- Requires confirmation with user details
- Requires user to type "حذف [Full Name]" to confirm
- Only available for Super Admin
- Cannot be undone
- Shows clear warning

### User Statuses

- **Active (نشط)**: Green badge, user can login
- **Inactive (غير نشط)**: Orange badge
- **Suspended (معلق)**: Red badge, user is blocked
- **Pending (قيد الانتظار)**: Blue badge, awaiting verification
- **Disabled (معطّل)**: Gray badge when `is_active = false`

### User Roles

- **Admin (مسؤول)**: Full access, can manage users, red badge
- **Supervisor (مشرف)**: Can view reports, purple badge
- **Engineer (مهندس)**: Can manage work orders, blue badge
- **Sales (مبيعات)**: Can manage quotes, green badge
- **Customer (عميل)**: Can view own data, gray badge

---

## 🔐 Authorization & Permissions

### Backend Authorization

The backend enforces authorization through dependency injection:

- `get_current_supervisor_user`: Can view users list and stats
- `get_current_admin_user`: Can create, update, delete users
- Role-based access control (RBAC) on all endpoints

### Frontend Authorization

```dart
// Check current user role
final currentUser = ref.watch(currentUserProvider);
final canManageUsers = currentUser?.role == UserRole.admin;
final canDeletePermanently = currentUser?.role == UserRole.admin;
```

---

## 📊 State Management (Riverpod)

### Core Providers

#### `userRepositoryProvider`
- Initializes UserRepository with DioClient
- Provides API communication layer

#### `usersListProvider`
- StateNotifier managing list of users
- Methods: `fetchUsers()`, `addUser()`, `removeUser()`, `updateUserInList()`

#### `paginationProvider`
- Manages pagination state
- Methods: `setPage()`, `setPageSize()`, `setSearchQuery()`, `setRoleFilter()`, `setStatusFilter()`, `resetFilters()`

#### `userFormProvider`
- Manages form submission state
- Methods: `createUser()`, `updateUser()`, `disableUser()`, `deleteUserPermanently()`, `resetState()`

#### `userStatsProvider`
- FutureProvider fetching user statistics
- Returns map with user counts by role/status

#### `selectedUserProvider`
- StateProvider tracking currently selected user

#### `canDeletePermanentlyProvider`
- Derived provider checking if current user is Super Admin

---

## 🎨 UI Components

### UserStatusBadge
Displays colored badge for user status with icon.

```dart
UserStatusBadge(
  status: user.status,
  isActive: user.isActive,
)
```

### RoleBadge
Displays colored badge for user role.

```dart
RoleBadge(role: user.role)
```

### VerificationBadge
Displays verification status.

```dart
VerificationBadge(isVerified: user.isVerified)
```

### UsersDataTable
Displays users in DataTable format for desktop.

```dart
UsersDataTable(
  users: users,
  currentPage: pagination.page,
  pageSize: pagination.pageSize,
  totalPages: totalPages,
  isLoading: false,
  onPageChanged: (page) {},
  onPageSizeChanged: (size) {},
  onEdit: (user) {},
  onDisable: (user) {},
  onDelete: (user) {},
)
```

### UsersListTiles
Displays users as list tiles for mobile.

```dart
UsersListTiles(
  users: users,
  isLoading: false,
  onEdit: (user) {},
  onDisable: (user) {},
  onDelete: (user) {},
)
```

### UserFormModal
Modal dialog for adding/editing users.

```dart
UserFormModal(
  user: optionalUserToEdit,
  onSuccess: () {
    // Refresh list
  },
)
```

### Confirmation Dialogs
- `DisableUserConfirmationDialog`: Soft delete confirmation
- `DeleteUserConfirmationDialog`: Hard delete confirmation with confirmation text
- `SuccessDialog`: Success message
- `ErrorDialog`: Error message

---

## 🔄 API Integration

### Endpoints Used

All endpoints require authentication (Bearer token in header).

#### GET `/api/v1/users`
**Purpose**: Fetch users list with pagination and filters

**Query Parameters**:
```
skip: int (default: 0)
limit: int (default: 100, max: 100)
role?: UserRole (Admin, Supervisor, Engineer, Sales, Customer)
status?: UserStatus (Active, Inactive, Suspended, Pending)
search?: string (search by name, email, username)
```

**Response** (200 OK):
```json
[
  {
    "id": 1,
    "email": "user@example.com",
    "username": "username",
    "full_name": "Full Name",
    "phone": "+967712345678",
    "address": "Address",
    "role": "Admin",
    "status": "Active",
    "is_active": true,
    "is_verified": true,
    "created_at": "2024-01-14T10:00:00",
    "updated_at": "2024-01-14T10:00:00",
    "last_login": "2024-01-14T10:00:00",
    "profile_image": null,
    "notes": null
  }
]
```

#### POST `/api/v1/users`
**Purpose**: Create new user

**Request Body**:
```json
{
  "email": "new@example.com",
  "username": "newuser",
  "full_name": "New User",
  "password": "SecurePass123",
  "phone": "+967712345678",
  "address": "Address",
  "role": "Engineer",
  "status": "Active"
}
```

**Response** (201 Created):
```json
{
  "id": 1,
  "email": "new@example.com",
  ...
}
```

**Error Responses**:
- 400: Email or username already registered
- 401: Unauthorized
- 403: Only admins can create users

#### PUT `/api/v1/users/{user_id}`
**Purpose**: Update user

**Request Body** (all fields optional):
```json
{
  "email": "updated@example.com",
  "username": "updateduser",
  "full_name": "Updated Name",
  "phone": "+967712345678",
  "address": "New Address",
  "role": "Supervisor",
  "status": "Suspended",
  "is_active": false,
  "is_verified": true,
  "profile_image": "url",
  "notes": "Some notes"
}
```

**Response** (200 OK):
```json
{
  "id": 1,
  "email": "updated@example.com",
  ...
}
```

#### DELETE `/api/v1/users/{user_id}`
**Purpose**: Delete user permanently

**Response** (200 OK):
```json
{
  "message": "تم حذف المستخدم بنجاح"
}
```

**Error Responses**:
- 404: User not found
- 400: Cannot delete own account
- 403: Only admins can delete users

#### GET `/api/v1/users/stats/overview`
**Purpose**: Get user statistics

**Response** (200 OK):
```json
{
  "total_users": 50,
  "active_users": 45,
  "admin_count": 2,
  "supervisor_count": 5,
  "engineer_count": 20,
  "sales_count": 15,
  "customer_count": 8
}
```

---

## 🛡️ Error Handling

### Network Errors

```dart
DioExceptionType.connectionTimeout → "انتهت مهلة انتظار الاتصال"
DioExceptionType.sendTimeout → "انتهت مهلة انتظار الإرسال"
DioExceptionType.receiveTimeout → "انتهت مهلة انتظار الاستقبال"
DioExceptionType.connectionError → "خطأ في الاتصال بالإنترنت"
```

### HTTP Status Errors

```dart
400 Bad Request → Shows detailed error message
401 Unauthorized → "جلستك انتهت، يرجى تسجيل الدخول مرة أخرى"
403 Forbidden → "ليس لديك صلاحيات كافية لتنفيذ هذا الإجراء"
404 Not Found → "المستخدم غير موجود"
500 Server Error → "خطأ في السيرفر"
```

### User Feedback

All operations show:
- Loading states with spinner
- Success snackbars with checkmark
- Error snackbars with red background
- Form validation errors inline

---

## 🧪 Testing Checklist

### Add User
- [ ] Fill form with valid data → User created
- [ ] Invalid email format → Shows error
- [ ] Weak password → Shows error
- [ ] Username < 3 chars → Shows error
- [ ] Phone number validation → Works correctly
- [ ] Select role and status → Saved correctly

### Edit User
- [ ] Pre-fill form correctly
- [ ] Update fields → Saved correctly
- [ ] Cannot change password via edit
- [ ] Status change works
- [ ] Role change works

### Disable User
- [ ] Click disable → Shows confirmation
- [ ] Confirmation shows user details
- [ ] Confirm → User disabled (is_active = false)
- [ ] Re-enable works
- [ ] User cannot login when disabled

### Delete User
- [ ] Show confirmation dialog
- [ ] Require confirmation text input
- [ ] Cannot delete without typing
- [ ] Confirm deletion → User removed from list
- [ ] Show success message

### Search & Filter
- [ ] Search by name → Results filtered
- [ ] Search by email → Results filtered
- [ ] Filter by role → Shows only selected role
- [ ] Filter by status → Shows only selected status
- [ ] Combine filters → Both filters apply
- [ ] Reset filters → All filters cleared

### Pagination
- [ ] First page loads with 10 items
- [ ] Change page size → Updates
- [ ] Next page button → Works
- [ ] Previous page button → Works
- [ ] Last page reached → Next button disabled

### Responsive Design
- [ ] Desktop (>= 600): Shows DataTable
- [ ] Tablet (>= 600): Shows DataTable
- [ ] Mobile (< 600): Shows List Tiles
- [ ] Mobile: Quick actions menu works

### Error Handling
- [ ] Network error → Shows error message
- [ ] Server error → Shows error message
- [ ] 401 Unauthorized → Redirect to login
- [ ] 403 Forbidden → Shows permission error
- [ ] Invalid data → Shows field errors

---

## 📚 Related Documentation

- **Backend API**: See `backend/services/user_management/README.md`
- **Database Schema**: See `database/init-scripts/01-init-database.sql`
- **Authentication**: See `AUTH_SYSTEM_ARCHITECTURE.md`

---

## 💡 Future Enhancements

- [ ] Bulk user import (CSV/Excel)
- [ ] User email verification system
- [ ] Two-factor authentication (2FA)
- [ ] User activity logs
- [ ] Batch actions (enable/disable multiple users)
- [ ] User export (CSV/PDF)
- [ ] Advanced search with multiple fields
- [ ] User avatar upload
- [ ] Role permissions management
- [ ] User backup and restore

---

## 🐛 Troubleshooting

### Users list is empty
- Check API base URL in `dio_client.dart`
- Verify authentication token is set
- Check browser console for network errors
- Ensure backend is running on correct port

### Cannot create user
- Verify admin role permission
- Check password strength (8+ chars, uppercase, lowercase, numbers)
- Ensure email is not already registered
- Check backend for validation errors

### Buttons disabled
- Check if loading state is true
- Verify user has admin role
- Check for form validation errors

### Form validation not working
- Verify all validators are implemented
- Check regex patterns in `user_model.dart`
- Ensure TextFormField validators are set

---

## 📞 Support

For issues or questions, refer to:
1. Backend API documentation
2. Flutter Riverpod documentation
3. Dio documentation
4. This implementation guide

---

## ✅ Implementation Status

- [x] Data Models (UserModel, Enums, Requests)
- [x] Repository Pattern (API communication)
- [x] State Management (Riverpod providers)
- [x] UI Components (Badges, Tables, Lists)
- [x] Forms with Validation
- [x] Confirmation Dialogs
- [x] Search & Filtering
- [x] Pagination
- [x] Responsive Design (Adaptive Layout)
- [x] Error Handling
- [x] Loading States
- [x] Success/Error Messages
- [x] RTL Support

**Status**: ✅ Phase 3 - User Management System COMPLETE

---

**Last Updated**: January 2025
**Version**: 1.0.0
**Author**: Yaman Development Team