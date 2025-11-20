# 🚀 البدء السريع - دقيقتان فقط!

**أسرع طريقة لتشغيل المشروع محليًا**

---

## ⚡ للمستعجلين (3 أوامر فقط)

### الخطوة الأولى: تشغيل Backend

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend
docker-compose up --build
```

**انتظر حتى ترى:**
```
✓ postgres (healthy)
✓ redis (running)
✓ user_management (running)
✓ service_catalog (running)
... إلخ
```

### الخطوة الثانية: تشغيل Flutter (في PowerShell جديد)

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### الخطوة الثالثة: تسجيل الدخول

```
بيانات الدخول:
Username: admin
Password: admin123
```

---

## ✅ تم! 🎉

البريد الإلكتروني الخاص بك يعمل الآن!

---

## 🆘 إذا حدث خطأ

### خطأ Docker:
```powershell
# تحقق من أن Docker يعمل
docker --version

# إذا لم يعمل:
# ابدأ Docker Desktop من البرامج
```

### خطأ Flutter:
```powershell
# حمّل Flutter:
# https://flutter.dev/docs/get-started/install/windows

# أضفه إلى PATH ثم أعد تشغيل PowerShell
flutter --version
```

### خطأ الاتصال:
```dart
// في lib/core/constants/api_constants.dart
// تأكد من استخدام هذا للمحاكي:
const API_BASE_URL = 'http://10.0.2.2:8001';

// أو IP الجهاز لجهاز حقيقي:
const API_BASE_URL = 'http://192.168.x.x:8001';  // احصل على IP من: ipconfig
```

---

## 📚 دليل مفصل

اقرأ هذه الملفات للمزيد من التفاصيل:

- 📖 **QUICKSTART_LOCAL_RUN.md** - دليل شامل بالخطوات
- 🔧 **SETUP_MANUAL_AR.md** - شرح يدوي كامل
- 🔧 **TROUBLESHOOTING_GUIDE.md** - حل المشاكل الشائعة

---

**لاسئلة أخرى، استخدم الملفات أعلاه!** 🚀
