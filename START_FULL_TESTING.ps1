# ====================================================================
# FULL APPLICATION STARTUP SCRIPT - سكريبت تشغيل التطبيق الكامل
# ====================================================================
# هذا السكريبت يقوم بـ:
# 1. التحقق من المتطلبات (Docker, Docker Compose, Flutter)
# 2. نسخ ملفات البيئة
# 3. بناء وتشغيل جميع الخدمات
# 4. فتح المتصفح على الصفحة الرئيسية

param(
    [Parameter(Mandatory = $false)]
    [string]$Mode = "docker",  # docker, local, frontend
    [Parameter(Mandatory = $false)]
    [switch]$Help
)

# ====================================================================
# CONFIGURATION - الإعدادات
# ====================================================================

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$BackendDir = Join-Path $ProjectRoot "backend"
$FrontendDir = Join-Path $ProjectRoot "frontend\yaman_hybrid_flutter_app"
$DatabaseDir = Join-Path $ProjectRoot "database"

$Colors = @{
    Success = "Green"
    Error   = "Red"
    Warning = "Yellow"
    Info    = "Cyan"
}

# ====================================================================
# FUNCTIONS - الدوال المساعدة
# ====================================================================

function Write-Header {
    param([string]$Text)
    Write-Host "`n" + ("=" * 70) -ForegroundColor $Colors.Info
    Write-Host "  $Text" -ForegroundColor $Colors.Info
    Write-Host ("=" * 70) -ForegroundColor $Colors.Info + "`n"
}

function Write-Success {
    param([string]$Text)
    Write-Host "✅ $Text" -ForegroundColor $Colors.Success
}

function Write-Error-Msg {
    param([string]$Text)
    Write-Host "❌ $Text" -ForegroundColor $Colors.Error
}

function Write-Warning-Msg {
    param([string]$Text)
    Write-Host "⚠️  $Text" -ForegroundColor $Colors.Warning
}

function Write-Info-Msg {
    param([string]$Text)
    Write-Host "ℹ️  $Text" -ForegroundColor $Colors.Info
}

function Check-Command {
    param([string]$Command)
    try {
        if (Get-Command $Command -ErrorAction Stop) {
            return $true
        }
    }
    catch {
        return $false
    }
}

function Show-Help {
    Write-Host @"
╔════════════════════════════════════════════════════════════════════╗
║     YAMAN HYBRID WORKSHOP - FULL APPLICATION STARTUP SCRIPT       ║
║              سكريبت تشغيل تطبيق يمن الهجين الكامل               ║
╚════════════════════════════════════════════════════════════════════╝

الاستخدام:
  .\START_FULL_TESTING.ps1 [-Mode <docker|local|frontend>] [-Help]

الخيارات:
  -Mode docker    | تشغيل باستخدام Docker Compose (الموصى به)
  -Mode local     | تشغيل محلي مع Python و PostgreSQL
  -Mode frontend  | تشغيل Frontend فقط بدون Backend
  -Help           | عرض هذه الرسالة

أمثلة:
  .\START_FULL_TESTING.ps1                      # تشغيل مع Docker
  .\START_FULL_TESTING.ps1 -Mode local          # تشغيل محلي
  .\START_FULL_TESTING.ps1 -Mode frontend       # Frontend فقط
  .\START_FULL_TESTING.ps1 -Help                # عرض المساعدة

متطلبات Docker Mode:
  - Docker Desktop
  - Docker Compose
  - 4GB RAM متاح

متطلبات Local Mode:
  - Python 3.11+
  - PostgreSQL 13+
  - Flutter SDK

"@
}

# ====================================================================
# MAIN SCRIPT - البرنامج الرئيسي
# ====================================================================

if ($Help) {
    Show-Help
    exit 0
}

Write-Header "🚀 تشغيل تطبيق يمن الهجين - YAMAN HYBRID APPLICATION"
Write-Info-Msg "Mode: $Mode"
Write-Info-Msg "Project Root: $ProjectRoot"

# ====================================================================
# STEP 1: التحقق من المتطلبات
# ====================================================================

Write-Header "الخطوة 1: التحقق من المتطلبات"

if ($Mode -eq "docker") {
    Write-Info-Msg "التحقق من Docker..."
    
    if (-not (Check-Command "docker")) {
        Write-Error-Msg "Docker غير مثبت! يرجى تثبيت Docker Desktop أولاً"
        Write-Info-Msg "التحميل من: https://www.docker.com/products/docker-desktop"
        exit 1
    }
    Write-Success "Docker مثبت"
    
    if (-not (Check-Command "docker-compose")) {
        Write-Error-Msg "Docker Compose غير مثبت!"
        exit 1
    }
    Write-Success "Docker Compose مثبت"
    
    # التحقق من تشغيل Docker
    try {
        docker ps > $null 2>&1
        Write-Success "Docker يعمل بشكل طبيعي"
    }
    catch {
        Write-Error-Msg "Docker غير مشغل! يرجى تشغيل Docker Desktop"
        exit 1
    }
}

if ($Mode -eq "local") {
    Write-Info-Msg "التحقق من Python..."
    if (-not (Check-Command "python")) {
        Write-Error-Msg "Python غير مثبت!"
        exit 1
    }
    Write-Success "Python مثبت"
    
    Write-Info-Msg "التحقق من PostgreSQL..."
    if (-not (Check-Command "psql")) {
        Write-Error-Msg "PostgreSQL غير مثبت!"
        exit 1
    }
    Write-Success "PostgreSQL مثبت"
}

if ($Mode -in @("local", "frontend")) {
    Write-Info-Msg "التحقق من Flutter..."
    if (-not (Check-Command "flutter")) {
        Write-Error-Msg "Flutter غير مثبت!"
        exit 1
    }
    Write-Success "Flutter مثبت"
}

# ====================================================================
# STEP 2: نسخ ملفات البيئة
# ====================================================================

Write-Header "الخطوة 2: تحضير ملفات البيئة"

if ($Mode -in @("docker", "local")) {
    $EnvFile = Join-Path $BackendDir ".env"
    $EnvExampleFile = Join-Path $ProjectRoot ".env.example"
    
    if (-not (Test-Path $EnvFile)) {
        if (Test-Path $EnvExampleFile) {
            Write-Info-Msg "نسخ .env.example إلى .env"
            Copy-Item $EnvExampleFile $EnvFile
            Write-Success "تم إنشاء ملف .env"
        }
        else {
            Write-Warning-Msg "لم يتم العثور على .env.example"
        }
    }
    else {
        Write-Success "ملف .env موجود بالفعل"
    }
}

# ====================================================================
# STEP 3: التشغيل
# ====================================================================

if ($Mode -eq "docker") {
    Write-Header "الخطوة 3: تشغيل الخدمات مع Docker Compose"
    
    Push-Location $BackendDir
    
    Write-Info-Msg "بناء الحاويات (قد يستغرق 5-10 دقائق)..."
    docker-compose build
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Msg "فشل بناء الحاويات"
        Pop-Location
        exit 1
    }
    Write-Success "تم بناء الحاويات بنجاح"
    
    Write-Info-Msg "تشغيل الخدمات..."
    docker-compose up -d
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error-Msg "فشل تشغيل الخدمات"
        Pop-Location
        exit 1
    }
    Write-Success "تم تشغيل الخدمات"
    
    Pop-Location
    
    Write-Info-Msg "انتظار تشغيل قاعدة البيانات (30 ثانية)..."
    Start-Sleep -Seconds 30
    
    Write-Header "الخدمات المشغلة"
    Write-Host ""
    docker-compose ps
    Write-Host ""
    
    Write-Header "روابط الخدمات"
    Write-Host @"
📌 بوابة API: http://localhost
📌 خدمة المستخدمين: http://localhost:8001/docs
📌 كتالوج الخدمات: http://localhost:8002/docs
📌 أوامر العمل: http://localhost:8003/docs
📌 الدردشة: http://localhost:8004/docs
📌 الروبوت الذكي: http://localhost:8005/docs
📌 التقارير: http://localhost:8006/docs
📌 الإشعارات: http://localhost:8007/docs
📌 قاعدة البيانات: localhost:5433
📌 Redis: localhost:6379
"@
}

elseif ($Mode -eq "local") {
    Write-Header "الخطوة 3: تشغيل محلي"
    Write-Warning-Msg "يجب تشغيل كل خدمة في نافذة PowerShell منفصلة"
    Write-Info-Msg "التفاصيل الكاملة متوفرة في: RUN_WITH_DUMMY_DATA.md"
}

elseif ($Mode -eq "frontend") {
    Write-Header "الخطوة 3: تشغيل Frontend"
    
    Push-Location $FrontendDir
    
    Write-Info-Msg "تحديث الحزم..."
    flutter pub get
    
    Write-Info-Msg "بناء الكود المولد..."
    dart run build_runner build
    
    Write-Info-Msg "تشغيل التطبيق..."
    flutter run -d web
    
    Pop-Location
}

# ====================================================================
# STEP 4: الرسالة النهائية
# ====================================================================

Write-Header "✅ تم التشغيل بنجاح!"

if ($Mode -eq "docker") {
    Write-Host @"
🎉 تم تشغيل جميع الخدمات بنجاح!

البيانات الوهمية:
  👤 مستخدم Admin: admin@yaman.com / password123
  👤 مستخدم عميل: customer1@email.com / password123
  👤 مستخدم فني: engineer1@workshop.com / password123

الخطوات التالية:
  1. افتح متصفح وانتقل إلى: http://localhost:8001/docs
  2. جرب تسجيل الدخول بالبيانات أعلاه
  3. اختبر الخدمات المختلفة من خلال Swagger UI

لإيقاف الخدمات:
  docker-compose down

لعرض السجلات:
  docker-compose logs -f [service_name]

"@
}

Write-Host "📚 للمزيد من المعلومات، اقرأ: RUN_WITH_DUMMY_DATA.md" -ForegroundColor Cyan
Write-Host ""