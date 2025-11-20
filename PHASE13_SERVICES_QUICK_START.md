# 🚀 المرحلة 13: نظام إدارة الخدمات - دليل البدء السريع

## ⏱️ **الوقت المتوقع: 5 دقائق**

---

## 📋 **القائمة السريعة**

### 1️⃣ **قاعدة البيانات** (1 دقيقة)

```bash
# تنفيذ السكريبت
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid < \
  database/init-scripts/15-phase13-services-management.sql

# التحقق
docker exec -it yaman_postgres psql -U postgres -d yaman_hybrid << EOF
SELECT COUNT(*) FROM services;
SELECT COUNT(*) FROM service_categories;
SELECT COUNT(*) FROM discount_codes;
EOF
```

---

### 2️⃣ **Backend** (2 دقيقة)

#### **أ) نسخ الملفات**

```bash
# من جذر المشروع
cp backend/services/service_catalog/service_models_phase13.py \
   backend/services/service_catalog/service_models_phase13.py

cp backend/services/service_catalog/service_crud_phase13.py \
   backend/services/service_catalog/service_crud_phase13.py

cp backend/services/service_catalog/service_schemas_phase13.py \
   backend/services/service_catalog/service_schemas_phase13.py

cp backend/services/service_catalog/service_endpoints_phase13.py \
   backend/services/service_catalog/service_endpoints_phase13.py
```

#### **ب) تحديث `main.py` للخدمة**

أضف في `backend/services/service_catalog/main.py`:

```python
# الواردات (Imports)
from service_endpoints_phase13 import router as phase13_router

# في app creation
app = FastAPI(title="Service Catalog API")

# إضافة الموجهات
app.include_router(phase13_router)

# إضافة CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

#### **ج) إعادة تشغيل الخدمة**

```bash
docker-compose restart service_catalog

# التحقق من الأسجلات
docker-compose logs -f service_catalog | head -50
```

---

### 3️⃣ **Frontend** (1 دقيقة)

#### **أ) نسخ الملفات**

```bash
# الإنشاء الأولي للمجلدات إن لم تكن موجودة
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/services/models
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/services/providers
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/services/services
mkdir -p frontend/yaman_hybrid_flutter_app/lib/features/services/ui

# نسخ الملفات
cp service_models_phase13.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/services/models/

cp service_providers_phase13.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/services/providers/

cp service_service_phase13.dart \
   frontend/yaman_hybrid_flutter_app/lib/features/services/services/
```

#### **ب) تحديث `pubspec.yaml`**

تأكد من وجود هذه الحزم:

```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  dio: ^5.4.0
  equatable: ^2.0.0
  go_router: ^12.1.3
```

#### **ج) تشغيل Flutter**

```bash
cd frontend/yaman_hybrid_flutter_app

# الحصول على الحزم
flutter pub get

# تشغيل build_runner
dart run build_runner build

# تشغيل التطبيق
flutter run
```

---

## 🔌 **الاختبار السريع**

### **جرّب API مباشرة:**

```bash
# 1. الحصول على الخدمات
curl -X GET "http://localhost:8003/api/v1/services?limit=5" \
  -H "Authorization: Bearer YOUR_TOKEN"

# 2. إنشاء خدمة
curl -X POST "http://localhost:8003/api/v1/services" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "category_id": "UUID_HERE",
    "name_ar": "تغيير الزيت",
    "name_en": "Oil Change",
    "base_price": 150.00,
    "estimated_minutes": 45
  }'

# 3. حساب السعر
curl -X POST "http://localhost:8003/api/v1/services/calculate-pricing" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "service_id": "SERVICE_UUID",
    "quantity": 2
  }'
```

---

## 📱 **الواجهات المطلوب إنشاؤها**

### **1. ServicesPage** (الصفحة الرئيسية)

```dart
@riverpod
class ServicesPage extends _$ServicesPage {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final services = ref.watch(servicesProvider);
    
    return Scaffold(
      appBar: AppBar(title: Text('الخدمات')),
      body: services.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('خطأ: $err')),
        data: (data) => GridView.builder(
          itemCount: data.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (context, index) {
            final service = data[index];
            return ServiceCard(service: service);
          },
        ),
      ),
    );
  }
}
```

### **2. ServiceFormModal** (نموذج الإضافة/التعديل)

```dart
class ServiceFormModal extends StatefulWidget {
  final Service? service;
  const ServiceFormModal({this.service});
  
  @override
  State<ServiceFormModal> createState() => _ServiceFormModalState();
}

class _ServiceFormModalState extends State<ServiceFormModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameArController;
  late TextEditingController nameEnController;
  late TextEditingController priceController;
  
  @override
  void initState() {
    super.initState();
    nameArController = TextEditingController(
      text: widget.service?.nameAr ?? ''
    );
    nameEnController = TextEditingController(
      text: widget.service?.nameEn ?? ''
    );
    priceController = TextEditingController(
      text: widget.service?.basePrice.toString() ?? ''
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameArController,
                decoration: InputDecoration(labelText: 'الاسم بالعربية'),
              ),
              TextFormField(
                controller: nameEnController,
                decoration: InputDecoration(labelText: 'Name in English'),
              ),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'السعر'),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _submitForm(context),
                child: Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _submitForm(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      // عملية الحفظ هنا
      Navigator.pop(context);
    }
  }
  
  @override
  void dispose() {
    nameArController.dispose();
    nameEnController.dispose();
    priceController.dispose();
    super.dispose();
  }
}
```

### **3. ServiceDetailsView** (عرض التفاصيل)**

```dart
class ServiceDetailsView extends ConsumerWidget {
  final String serviceId;
  
  const ServiceDetailsView({required this.serviceId});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(serviceDetailProvider(serviceId));
    
    return service.when(
      loading: () => Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('خطأ: $err')),
      ),
      data: (service) => Scaffold(
        appBar: AppBar(title: Text(service?.displayName ?? '')),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // الصورة
              if (service?.primaryImage != null)
                Image.network(service!.primaryImage!),
              
              // البيانات الأساسية
              ListTile(
                title: Text('السعر'),
                subtitle: Text(service!.priceFormatted),
              ),
              ListTile(
                title: Text('المدة المتوقعة'),
                subtitle: Text(service.durationFormatted),
              ),
              
              // الفئة
              if (service.category != null)
                ListTile(
                  title: Text('الفئة'),
                  subtitle: Text(service.category!.displayName),
                ),
              
              // الأيقونات التفصيلية
              if (service.imageCount != null)
                ListTile(
                  title: Text('عدد الصور'),
                  subtitle: Text('${service.imageCount}'),
                ),
              
              if (service.availableEngineers != null)
                ListTile(
                  title: Text('الفنيون المتاحون'),
                  subtitle: Text('${service.availableEngineers}'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### **4. ServiceSearchBar** (شريط البحث)**

```dart
class ServiceSearchBar extends ConsumerWidget {
  const ServiceSearchBar();
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'ابحث عن خدمة...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onChanged: (query) {
          ref.read(searchQueryProvider.notifier).state = query;
        },
      ),
    );
  }
}
```

---

## ✅ **قائمة التحقق**

- [ ] تم تنفيذ السكريبت بنجاح
- [ ] Backend يعمل بلا أخطاء
- [ ] `http://localhost:8003/docs` متاح (Swagger UI)
- [ ] Flutter يتم تجميعه بدون أخطاء
- [ ] جميع الخدمات تظهر في التطبيق
- [ ] يمكن البحث عن خدمة
- [ ] يمكن إنشاء خدمة جديدة (مع صلاحيات)
- [ ] يمكن تعديل الخدمة
- [ ] يمكن حساب السعر مع الخصومات

---

## 🔗 **الروابط المهمة**

| الموضوع | الرابط |
|--------|------|
| API Docs | `http://localhost:8003/docs` |
| Backend | `http://localhost:8003` |
| Database | `postgres://localhost:5433` |

---

## 🆘 **استكشاف الأخطاء**

**المشكلة: `Module not found`**
```bash
# الحل: تثبيت الحزم المفقودة
pip install -e .
```

**المشكلة: `CORS Error`**
```python
# تأكد من وجود CORS middleware في main.py
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

**المشكلة: `No module named 'service_models_phase13'`**
```python
# تأكد من أن الملفات موجودة في نفس المجلد
# أو أضف المسار إلى sys.path
import sys
sys.path.append('.')
```

---

✨ **بهنيئة! المرحلة 13 جاهزة للاستخدام!** ✨