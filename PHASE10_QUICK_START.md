# 🚀 المرحلة العاشرة: دليل البدء السريع
## RBAC System - Phase 10 Quick Start

**التاريخ**: 2025-01-15  
**الوقت المتوقع للتطبيق**: 15-20 دقيقة  
**المستوى**: متقدم

---

## ⚡ 3 خطوات فقط للبدء

### 1️⃣ تطبيق قاعدة البيانات (2 دقيقة)

```bash
# أولاً: دخول Docker container للـ Database
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid

# ثانياً: تطبيق الـ SQL schema
psql -U postgres -d yaman_hybrid -f database/init-scripts/12-rbac-system.sql

# تحقق من التطبيق
SELECT COUNT(*) FROM roles;
-- النتيجة المتوقعة: 5 (الأدوار الثابتة)
```

**ماذا تم تطبيقه:**
✅ 5 جداول RBAC  
✅ 3 Views للإحصائيات  
✅ 4 Helper Functions  
✅ 5 أدوار ثابتة  
✅ 15 صلاحية أولية  

---

### 2️⃣ تحديث Backend (5 دقائق)

```bash
# انسخ الملفات إلى user_management service
cp rbac_models.py backend/services/user_management/
cp rbac_crud.py backend/services/user_management/
cp rbac_dependencies.py backend/services/user_management/
cp rbac_endpoints.py backend/services/user_management/
```

**تحديث `main.py`:**

```python
from .rbac_endpoints import router as rbac_router

app.include_router(rbac_router)
```

**إعادة تشغيل الخدمة:**

```bash
cd backend
docker-compose down user_management
docker-compose build user_management
docker-compose up -d user_management

# تحقق
docker-compose logs -f user_management
```

---

### 3️⃣ تحديث Frontend (5 دقائق)

```bash
# انسخ الملفات
cp lib/core/providers/rbac_provider.dart frontend/yaman_hybrid_flutter_app/lib/core/providers/
cp lib/core/widgets/rbac_widgets.dart frontend/yaman_hybrid_flutter_app/lib/core/widgets/
cp -r lib/features/admin frontend/yaman_hybrid_flutter_app/lib/features/
```

**تحديث `pubspec.yaml`:**

```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  jwt_decoder: ^2.0.1
  dio: ^5.4.0
  shared_preferences: ^2.2.2
```

**تطبيق التحديثات:**

```bash
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run
```

---

## 🧪 اختبر الـ API مباشرة

### الحصول على جميع الأدوار

```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
     http://localhost:8001/api/v1/rbac/roles
```

**النتيجة المتوقعة:**
```json
[
  {
    "id": 1,
    "name": "engineer",
    "type": "static",
    "is_active": true,
    "permissions": [...]
  },
  ...
]
```

### التحقق من صلاحية المستخدم

```bash
curl -H "Authorization: Bearer YOUR_TOKEN" \
     "http://localhost:8001/api/v1/rbac/users/1/permissions"
```

### إنشاء دور جديد

```bash
curl -X POST \
     -H "Authorization: Bearer YOUR_TOKEN" \
     -H "Content-Type: application/json" \
     -d '{
       "name": "auditor",
       "description": "مدقق الحسابات",
       "type": "dynamic"
     }' \
     http://localhost:8001/api/v1/rbac/roles
```

### إضافة صلاحية إلى دور

```bash
# أضف صلاحية ID 1 إلى الدور ID 1
curl -X POST \
     -H "Authorization: Bearer YOUR_TOKEN" \
     http://localhost:8001/api/v1/rbac/roles/1/permissions/1
```

---

## 🎨 استخدام في Flutter

### استخدام الـ Provider

```dart
// في أي widget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // احصل على المستخدم الحالي
    final user = ref.watch(currentUserProvider);
    final isAdmin = user?.isAdmin ?? false;
    final roles = user?.roles ?? [];
    
    return Text("الأدوار: ${roles.map((r) => r.name).join(', ')}");
  }
}
```

### استخدام Role Guard

```dart
// أخفِ المحتوى إذا لم يكن للمستخدم الدور
RoleGuard(
  requiredRole: 'admin',
  child: AdminPanel(),
  fallback: Text('غير مصرح'),
)
```

### استخدام Permission Button

```dart
// زر يظهر فقط للمستخدمين الذين لديهم الصلاحية
PermissionButton(
  requiredPermission: 'create_inspection',
  label: 'إنشاء فحص',
  onPressed: () => createInspection(),
)
```

### الذهاب إلى صفحة الإدارة

```dart
// في GoRouter
context.go('/admin/roles');

// النتيجة: صفحة إدارة الأدوار الكاملة
```

---

## 🔍 التحقق من التطبيق

### قائمة فحص (Checklist)

- [ ] تطبيق قاعدة البيانات بنجاح
- [ ] تشغيل Backend بدون أخطاء
- [ ] عرض الأدوار في Frontend
- [ ] إخفاء الأزرار غير المصرح بها
- [ ] استطاعة إنشاء دور جديد (كمدير)
- [ ] استطاعة إسناد دور إلى مستخدم
- [ ] سجل التدقيق يتم تحديثه

### أوامر فحص سريعة

```bash
# 1. فحص جداول قاعدة البيانات
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "\dt rbac*"

# 2. فحص الأدوار الافتراضية
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "SELECT * FROM roles LIMIT 5;"

# 3. فحص الصلاحيات
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "SELECT COUNT(*) FROM permissions;"

# 4. فحص صلاحيات المستخدم
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -c "SELECT user_has_permission(1, 'manage_roles');"

# 5. فحص سجل التدقيق
docker exec yaman_postgres psql -U postgres -d yaman_hub -c "SELECT COUNT(*) FROM rbac_audit_log;"
```

---

## 📊 الأدوار والصلاحيات الافتراضية

### الأدوار الـ 5

| الدور | الأيقونة | الصلاحيات |
|------|--------|---------|
| engineer | 👨‍🔧 | create/edit/delete_inspection, view_reports |
| sales | 🧑‍💼 | create/edit/delete_service, create/edit_user |
| supervisor | 👨‍🏫 | الكل ما عدا manage_roles |
| customer | 👤 | rate_service, view_ratings, view_reports |
| admin | 👨‍💼 | الكل |

### الصلاحيات الـ 15

**User Management (3)**
- create_user
- edit_user
- delete_user

**Services (3)**
- create_service
- edit_service
- delete_service

**Inspections (3)**
- create_inspection
- edit_inspection
- delete_inspection

**Reports (2)**
- view_reports
- export_reports

**Delivery (2)**
- rate_service
- view_ratings

**System (2)**
- manage_roles
- view_audit_log

---

## 🛠️ حل المشاكل

### مشكلة: "Permission denied" في API

**الحل:**
```bash
# 1. تحقق من Token
jwt_decode "YOUR_TOKEN"

# 2. تحقق من صلاحيات المستخدم
SELECT user_has_permission(1, 'manage_roles');

# 3. تحقق من أدوار المستخدم
SELECT * FROM user_roles WHERE user_id = 1;
```

### مشكلة: لا تظهر الأدوار في Flutter

**الحل:**
```dart
// أضف debugging
print(ref.watch(currentUserProvider));
print(ref.watch(allRolesProvider));

// تأكد من تحديث الـ Provider
ref.refresh(rbacProvider);
```

### مشكلة: Database connection error

**الحل:**
```bash
# تحقق من اتصال Database
docker-compose logs postgres

# أعد تشغيل الخدمة
docker-compose down
docker-compose up -d
```

---

## 📚 الوثائق الكاملة

للتفاصيل الكاملة، اقرأ:  
📄 **`PHASE10_RBAC_IMPLEMENTATION.md`** - التوثيق الشامل

---

## ✅ ما يجب تذكره

```markdown
✅ النظام مبني على RBAC (Role-Based Access Control)
✅ 5 أدوار ثابتة + دعم للأدوار الديناميكية
✅ 15 صلاحية أولية (قابلة للزيادة)
✅ Protected with JWT + Permission checks
✅ Frontend Guards لإخفاء المحتوى
✅ Audit logging لكل التغييرات
✅ يدعم العربية وRTL بالكامل
```

---

## 🎯 الخطوات التالية

1. **تطبيق النظام** (ما عليك البدء!)
2. **اختبار الـ API**
3. **اختبار الـ Frontend**
4. **توسيع الصلاحيات حسب الحاجة**
5. **تدريب الفريق على الاستخدام**

---

**🎉 كل شيء جاهز! ابدأ الآن!**

```bash
# خطوة واحدة: تطبيق الـ SQL
docker exec yaman_postgres psql -U postgres -d yaman_hybrid -f database/init-scripts/12-rbac-system.sql

# والباقي سيتبع!
```

---

**تم الإنشاء**: 2025-01-15  
**المرحلة**: Phase 10  
**الحالة**: ✅ جاهز للاستخدام الفوري