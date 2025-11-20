# ============================================================================
# 🚀 سكريبت تشغيل نظام إدارة ورش يمن الهجين محليًا
# ============================================================================
# المتطلبات: PowerShell 5.0 أو أعلى، Docker Desktop

param(
    [switch]$SkipDatabase = $false,
    [switch]$SkipBackend = $false,
    [switch]$SkipFlutter = $false,
    [switch]$CleanStart = $false,
    [switch]$StopOnly = $false
)

# الألوان للإخراج
$Colors = @{
    Success = 'Green'
    Error   = 'Red'
    Warning = 'Yellow'
    Info    = 'Cyan'
    Header  = 'Magenta'
}

function Write-Step {
    param([string]$Message, [string]$Type = 'Info')
    $symbol = @{
        'Info'    = '→'
        'Success' = '✓'
        'Error'   = '✗'
        'Warning' = '⚠'
        'Header'  = '═'
    }[$Type]
    
    Write-Host "$symbol " -ForegroundColor $Colors[$Type] -NoNewline
    Write-Host $Message -ForegroundColor $Colors[$Type]
}

function Write-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
    Write-Host "║  $Title" -ForegroundColor Magenta
    Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
    Write-Host ""
}

# ============================================================================
# التحقق من المتطلبات
# ============================================================================

Write-Header "🔍 التحقق من المتطلبات"

# التحقق من Docker
Write-Step "التحقق من Docker..." Info
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Step "Docker غير مثبت!" Error
    Write-Host "يرجى تحميل Docker Desktop من: https://www.docker.com/products/docker-desktop/" -ForegroundColor Red
    exit 1
}
Write-Step "Docker مثبت" Success

# التحقق من Docker Compose
Write-Step "التحقق من Docker Compose..." Info
if (-not (Get-Command docker-compose -ErrorAction SilentlyContinue)) {
    Write-Step "Docker Compose غير متاح!" Error
    exit 1
}
Write-Step "Docker Compose متاح" Success

# ============================================================================
# إيقاف الخدمات إذا كان مطلوبًا
# ============================================================================

if ($StopOnly) {
    Write-Header "⛔ إيقاف الخدمات"
    
    try {
        Write-Step "إيقاف جميع الحاويات..." Info
        Set-Location backend
        docker-compose down
        Write-Step "تم إيقاف الخدمات بنجاح" Success
    } catch {
        Write-Step "خطأ أثناء إيقاف الخدمات: $_" Error
    }
    exit 0
}

# ============================================================================
# بدء التشغيل
# ============================================================================

Write-Header "🚀 بدء تشغيل نظام إدارة ورش يمن الهجين"

$RootPath = Get-Location
$BackendPath = Join-Path $RootPath "backend"
$FrontendPath = Join-Path $RootPath "frontend\yaman_hybrid_flutter_app"

# ============================================================================
# المرحلة 1: تشغيل قاعدة البيانات و Backend
# ============================================================================

if (-not $SkipBackend) {
    Write-Header "🔧 تشغيل Backend (FastAPI + PostgreSQL)"
    
    try {
        Set-Location $BackendPath
        
        # تنظيف اختياري
        if ($CleanStart) {
            Write-Step "حذف البيانات القديمة..." Info
            docker-compose down -v
            Start-Sleep -Seconds 5
        } else {
            Write-Step "إيقاف الخدمات الموجودة..." Info
            docker-compose down
            Start-Sleep -Seconds 3
        }
        
        Write-Step "بناء وتشغيل الخدمات..." Info
        Write-Host "هذا قد يستغرق 5-10 دقائق في المرة الأولى..." -ForegroundColor Yellow
        
        docker-compose up --build -d
        
        if ($LASTEXITCODE -eq 0) {
            Write-Step "تم بدء الخدمات" Success
            Write-Host ""
            Write-Step "جاري انتظار جاهزية الخدمات..." Info
            Start-Sleep -Seconds 15
            
            # عرض حالة الخدمات
            Write-Step "حالة الخدمات:" Info
            docker-compose ps
            
            Write-Host ""
            Write-Step "نقاط الوصول المتاحة:" Success
            Write-Host "  • User Management:     http://localhost:8001/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • Service Catalog:     http://localhost:8002/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • Work Orders:         http://localhost:8003/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • Chat:                http://localhost:8004/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • AI Chatbot:          http://localhost:8005/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • Reporting:           http://localhost:8006/api/v1/docs" -ForegroundColor Cyan
            Write-Host "  • Database:            localhost:5433" -ForegroundColor Cyan
            Write-Host ""
        } else {
            Write-Step "فشل في بدء الخدمات!" Error
            Write-Host "استخدم الأمر للمزيد من المعلومات:" -ForegroundColor Yellow
            Write-Host "  docker-compose logs -f" -ForegroundColor Yellow
            exit 1
        }
    } catch {
        Write-Step "خطأ: $_" Error
        exit 1
    }
}

# ============================================================================
# المرحلة 2: تشغيل Flutter Frontend
# ============================================================================

if (-not $SkipFlutter) {
    Write-Header "📱 تشغيل Frontend (Flutter)"
    
    try {
        # التحقق من Flutter
        if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
            Write-Step "Flutter غير مثبت!" Error
            Write-Host "يرجى تثبيت Flutter من: https://flutter.dev/docs/get-started/install" -ForegroundColor Red
            Write-Host "بعد التثبيت، أعد تشغيل هذا السكريبت" -ForegroundColor Yellow
            exit 1
        }
        
        Write-Step "الانتقال إلى مجلد Flutter..." Info
        Set-Location $FrontendPath
        
        Write-Step "تحديث Flutter..." Info
        flutter upgrade --quiet
        
        Write-Step "تنظيف المشروع..." Info
        flutter clean
        
        Write-Step "تحميل المتطلبات..." Info
        flutter pub get
        
        Write-Step "تشغيل build_runner..." Info
        dart run build_runner build --delete-conflicting-outputs
        
        # التحقق من الأجهزة المتاحة
        Write-Step "الأجهزة المتاحة:" Info
        flutter devices
        
        Write-Host ""
        Write-Step "جاهز للتشغيل!" Success
        Write-Host ""
        Write-Host "لتشغيل التطبيق على محاكي:" -ForegroundColor Green
        Write-Host "  flutter run" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "أو على جهاز محدد:" -ForegroundColor Green
        Write-Host "  flutter run -d <device_id>" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "لتشغيل على الويب:" -ForegroundColor Green
        Write-Host "  flutter run -d chrome" -ForegroundColor Cyan
        Write-Host ""
        
    } catch {
        Write-Step "خطأ: $_" Error
        exit 1
    }
}

# ============================================================================
# الملخص
# ============================================================================

Write-Header "✅ تم بنجاح!"

Write-Host ""
Write-Host "📋 ملخص الخطوات التالية:" -ForegroundColor Green
Write-Host ""
Write-Host "1. 🔐 بيانات اعتبار الاختبار:" -ForegroundColor Yellow
Write-Host "   Username: admin" -ForegroundColor Cyan
Write-Host "   Password: admin123" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. 🚀 شغّل التطبيق:" -ForegroundColor Yellow

# التحقق من المحاكي/الجهاز
$devices = flutter devices 2>$null
if ($devices -like "*emulator*" -or $devices -like "*device*") {
    Write-Host "   flutter run" -ForegroundColor Cyan
} else {
    Write-Host "   بدأ محاكي Android أولاً ثم:" -ForegroundColor Red
    Write-Host "   flutter run -d emulator-5554" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "3. 🧪 اختبر الواجهة البرمجية:" -ForegroundColor Yellow
Write-Host "   يمكنك فتح http://localhost:8001/api/v1/docs في المتصفح" -ForegroundColor Cyan
Write-Host ""
Write-Host "4. 📊 شاهد السجلات:" -ForegroundColor Yellow
Write-Host "   docker-compose logs -f" -ForegroundColor Cyan
Write-Host ""
Write-Host "5. ⛔ لإيقاف الخدمات:" -ForegroundColor Yellow
Write-Host "   docker-compose down" -ForegroundColor Cyan
Write-Host ""

Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "✨ نتمنى لك تجربة تطوير سعيدة!" -ForegroundColor Magenta
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

# ============================================================================
# خيار تشغيل Flutter تلقائيًا (اختياري)
# ============================================================================

$runFlutter = Read-Host "هل تريد تشغيل التطبيق الآن؟ (y/n)"
if ($runFlutter -eq 'y' -or $runFlutter -eq 'Y') {
    Set-Location $FrontendPath
    flutter run
}