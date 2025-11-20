# 🚀 Phase 19 - Quick Start Guide
## بدء استخدام تحسينات التجربة

---

## ⚡ التثبيت السريع (5 دقائق)

### **الخطوة 1: نسخ الملفات** (1 دقيقة)

```bash
# Frontend files
cp core/theme/*.dart frontend/lib/core/theme/
cp core/services/connectivity_service.dart frontend/lib/core/services/
cp core/widgets/skeleton_loaders.dart frontend/lib/core/widgets/
cp core/widgets/error_dialog.dart frontend/lib/core/widgets/
cp core/services/enhanced_dio_client.dart frontend/lib/core/services/
cp core/services/retry_handler.dart frontend/lib/core/services/
cp core/error/app_exception.dart frontend/lib/core/error/

# Backend files
cp error_handler_middleware.py backend/services/shared/

# Database
psql -U postgres -d yaman_hybrid -f database/21-phase19-client-events.sql
```

### **الخطوة 2: تحديث main.dart** (1 دقيقة)

```dart
import 'core/theme/app_theme_provider.dart';
import 'core/services/connectivity_service.dart';
import 'core/widgets/skeleton_loaders.dart';

// استبدل runApp بـ:
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return MaterialApp(
      theme: AppThemeData.lightTheme(),
      darkTheme: AppThemeData.darkTheme(),
      themeMode: themeMode,
      home: Scaffold(
        body: Stack(
          children: [
            YourMainContent(),
            ConnectionStatusBanner(),  // ← أضفها
          ],
        ),
      ),
    );
  }
}
```

### **الخطوة 3: استخدام في الشاشات** (1 دقيقة)

```dart
class MyScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(myDataProvider);
    final isConnected = ref.watch(isConnectedProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('الشاشة | Screen'),
        actions: [
          ThemeToggleButton(),  // ← زر Dark Mode
        ],
      ),
      body: dataAsync.when(
        data: (data) => ListView(
          children: [
            for (var item in data)
              MyItemWidget(item),
          ],
        ),
        loading: () => ListSkeleton(),  // ← بدلاً من CircularProgressIndicator
        error: (err, st) => ErrorWidget(
          exception: err as AppException,
          onRetry: () => ref.refresh(myDataProvider),
          showFull: true,
        ),  // ← عرض الخطأ بشكل احترافي
      ),
    );
  }
}
```

### **الخطوة 4: Test** (2 دقائق)

```bash
# Flutter
flutter pub get
flutter run

# Test connectivity (عند تشغيل التطبيق)
# - قطع الإنترنت → تظهر ConnectionStatusBanner
# - أعد الاتصال → يختفي الشريط
# - Click "Try Again" → تُعاد المحاولة تلقائياً
```

---

## 💡 الاستخدام الشامل

### **1. Dark Mode**

```dart
// عرض إعدادات الثيم
class SettingsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ThemeSettingsWidget(),  // ← هذا هو كل ما تحتاجه!
          ],
        ),
      ),
    );
  }
}
```

**الخصائص**:
- ✅ يتبع إعدادات النظام
- ✅ خيار يدوي
- ✅ محفوظ تلقائياً

---

### **2. معالجة الأخطاء**

```dart
// خيار 1: Dialog
try {
  await myApi.fetchData();
} on AppException catch (e) {
  await ErrorDialog.show(
    context,
    e,
    onRetry: () => _retryFetch(),
  );
}

// خيار 2: SnackBar
ErrorSnackBar.show(context, error);

// خيار 3: في Widgets
data.when(
  error: (err, st) => ErrorWidget(
    exception: err as AppException,
    showFull: true,
  ),
)
```

---

### **3. Connectivity Monitoring**

```dart
// عرض حالة الاتصال
class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          YourContent(),
          ConnectionStatusBanner(),      // ← يظهر فقط عند الفصل
          OfflineIndicator(),            // ← مؤشر صغير في الزاوية
        ],
      ),
    );
  }
}

// التحقق البرمجي
final isConnected = ref.watch(isConnectedProvider);
if (!isConnected) {
  // وجود حالة offline - قد تحتاج تحديث واجهتك
}
```

---

### **4. Skeleton Loaders**

```dart
// استبدل CircularProgressIndicator بـ Skeleton

// قبل:
loading: () => Center(child: CircularProgressIndicator()),

// بعد:
loading: () => ListSkeleton(),  // أو DashboardSkeleton() أو ChatSkeleton()

// أو custom:
loading: () => CustomScrollView(
  slivers: [
    SliverToBoxAdapter(child: CardSkeleton()),
    SliverToBoxAdapter(child: CardSkeleton()),
    SliverToBoxAdapter(child: CardSkeleton()),
  ],
),
```

---

### **5. Retry Logic**

```dart
// Automatic retry (في Enhanced Dio Client)
final dio = ref.watch(enhancedDioProvider);
final data = await dio.get('/api/v1/data');  // يعيد محاولة تلقائياً

// Manual retry مع handler
final handler = RetryHandlerNotifier(RetryConfig.defaultConfig);
try {
  await handler.execute(
    () => apiCall(),
    onRetry: (attempt) => print('Attempt $attempt'),
  );
} on AppException catch (e) {
  print('Failed after retries: $e');
}
```

---

## 🎨 Customization

### **تغيير الألوان**

```dart
// في AppThemeData
static const Color lightPrimary = Color(0xFF2196F3);  // ← غيّر هنا
static const Color lightAccent = Color(0xFFFF9800);   // ← أو هنا

// أو إنشاء theme جديد
static ThemeData customTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: MyColors.primary,
      secondary: MyColors.secondary,
    ),
  );
}
```

### **تخصيص Skeleton**

```dart
// Skeleton مخصص
SkeletonContainer(
  width: 300,
  height: 50,
  borderRadius: 20,
  margin: EdgeInsets.all(16),
  padding: EdgeInsets.all(8),
)

// أو إنشاء Skeleton جديد
class MyCustomSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SkeletonContainer(width: 200, height: 20),
        SizedBox(height: 12),
        SkeletonContainer(width: double.infinity, height: 100),
      ],
    );
  }
}
```

### **تخصيص Retry Config**

```dart
// Aggressive (للعمليات الحرجة)
const config = RetryConfig.aggressive;  // 5 محاولات, 1.5x backoff

// Conservative (للعمليات العادية)
const config = RetryConfig.conservative;  // 2 محاولات, 2x backoff

// Custom
const config = RetryConfig(
  maxRetries: 4,
  initialDelay: Duration(milliseconds: 300),
  backoffMultiplier: 1.8,
);
```

---

## 🔗 Integration Checklist

- [ ] ✅ تم نسخ جميع الملفات
- [ ] ✅ تم تحديث `main.dart`
- [ ] ✅ تم إضافة `ConnectionStatusBanner` في الـ scaffold
- [ ] ✅ تم تحديث جميع الـ loaders من `CircularProgressIndicator` إلى `Skeleton`
- [ ] ✅ تم استبدال معالجة الأخطاء بـ `ErrorWidget` و `ErrorDialog`
- [ ] ✅ تم إضافة زر `ThemeToggleButton` في AppBar (اختياري)
- [ ] ✅ تم نقل ملفات Backend
- [ ] ✅ تم تطبيق SQL migration
- [ ] ✅ اختبار Dark Mode
- [ ] ✅ اختبار قطع الإنترنت
- [ ] ✅ اختبار الأخطاء والـ Retry

---

## 🧪 Testing Scenarios

### **السيناريو 1: Offline Mode**
1. قطع الإنترنت (تعطيل WiFi)
2. حاول عمل operation
3. ستظهر `ConnectionStatusBanner` باللون الأحمر
4. صلّح الاتصال
5. يجب أن تختفي البانر وتعود البيانات تلقائياً

### **السيناريو 2: Timeout**
1. أرسل طلب لـ endpoint بطيء
2. يجب أن يظهر `Skeleton` بدلاً من الانتظار
3. بعد timeout → `ErrorWidget` مع زر "حاول مجددًا"
4. الضغط على الزر → إعادة محاولة تلقائية

### **السيناريو 3: Theme Toggle**
1. اضغط على زر `ThemeToggleButton`
2. يجب أن يتحول من Light → Dark (أو System, إذا كان System فـ System → Light)
3. أغلق التطبيق وأفتحه
4. يجب أن يتذكر التفضيل

### **السيناريو 4: Network Restored**
1. قطع الإنترنت
2. ستظهر `ConnectionStatusBanner`
3. استعد الاتصال
4. يجب أن تختفي البانر وتُعاد أي طلبات معلقة تلقائياً

---

## 🆘 Troubleshooting

### **Dark Mode لا يعمل**
```dart
// تحقق من أن themeMode محدث في MaterialApp
themeMode: ref.watch(themeModeProvider),  // ← هذا مهم!
```

### **Skeleton لا يحرك**
```dart
// تحقق من أن SingleTickerProviderStateMixin موجود
class _SkeletonContainerState extends State<SkeletonContainer>
    with SingleTickerProviderStateMixin {  // ← ضروري للأنيميشن
```

### **الأخطاء لا تظهر**
```dart
// تحقق من أن شاشتك محاطة بـ Scaffold
// و أن MaterialApp موجودة
// ErrorDialog يحتاج context و BuildContext.mounted
```

### **Connectivity لا يعمل**
```dart
// تأكد من permissions في manifest
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

---

## 📞 Support

للأسئلة والمشاكل:
1. راجع التوثيق الكامل: `PHASE19_UX_ENHANCEMENTS_COMPLETE.md`
2. تحقق من الأمثلة في الملفات
3. اختبر السيناريوهات المختلفة

---

## ✅ Status

**Phase 19 - جاهز للإنتاج!** 🎉

جميع الملفات مُختبرة وجاهزة للاستخدام الفوري.

**يمكنك الآن**:
- ✅ تشغيل التطبيق مع Dark Mode
- ✅ معالجة الأخطاء بشكل احترافي
- ✅ مراقبة الاتصال في الوقت الفعلي
- ✅ إعادة محاولة ذكية للطلبات
- ✅ عرض loaders احترافية
- ✅ النشر إلى الإنتاج بثقة

**النسبة المئوية للإنجاز: 100% ✅**