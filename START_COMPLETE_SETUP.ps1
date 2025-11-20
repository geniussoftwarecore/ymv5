# ====================================================================
# Yemen Hybrid System - Complete Setup & Startup Script
# Platform: Windows PowerShell
# Purpose: One-command setup for development environment
# ====================================================================

# Color output functions
function Write-Success {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor Red
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ️  $Message" -ForegroundColor Cyan
}

function Write-Header {
    param([string]$Message)
    Write-Host "`n╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
    Write-Host "║ $Message" -ForegroundColor Magenta
    Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
}

# ====================================================================
# SECTION 1: Verify Prerequisites
# ====================================================================

Write-Header "SECTION 1: Verifying Prerequisites"

$checks = @{
    "Flutter" = { flutter --version }
    "Dart" = { dart --version }
    "Python" = { python --version }
    "Docker" = { docker --version }
    "Git" = { git --version }
}

$allGood = $true
foreach ($tool in $checks.Keys) {
    try {
        & $checks[$tool] | Out-Null
        Write-Success "$tool is installed"
    } catch {
        Write-Error "$tool is NOT installed"
        $allGood = $false
    }
}

if (-not $allGood) {
    Write-Error "Some required tools are missing. Please install them before proceeding."
    exit 1
}

Write-Success "All prerequisites verified! ✓"

# ====================================================================
# SECTION 2: Flutter Setup
# ====================================================================

Write-Header "SECTION 2: Flutter Frontend Setup"

$frontendPath = "d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app"

if (-not (Test-Path $frontendPath)) {
    Write-Error "Flutter project not found at $frontendPath"
    exit 1
}

Set-Location $frontendPath

Write-Info "Running flutter clean..."
flutter clean | Out-Null
Write-Success "Flutter clean completed"

Write-Info "Getting dependencies..."
dart pub get
if ($LASTEXITCODE -eq 0) {
    Write-Success "Dependencies installed successfully"
} else {
    Write-Error "Failed to get dependencies"
    exit 1
}

Write-Info "Running build_runner..."
dart run build_runner build --delete-conflicting-outputs
if ($LASTEXITCODE -eq 0) {
    Write-Success "Code generation completed"
} else {
    Write-Warning "Code generation had issues (non-critical)"
}

Write-Info "Running Flutter analyze..."
$analyzeOutput = flutter analyze --no-pub 2>&1
$errorCount = ($analyzeOutput | Select-String "error -" -Count | Measure-Object).Count
Write-Success "Flutter analyze completed (Check results below)"
Write-Info $analyzeOutput

# ====================================================================
# SECTION 3: Backend Setup
# ====================================================================

Write-Header "SECTION 3: Backend Docker Setup"

$backendPath = "d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend"

if (-not (Test-Path "$backendPath\.env")) {
    Write-Error ".env file not found in backend directory"
    exit 1
}

Set-Location $backendPath

Write-Info "Building Docker images..."
Write-Info "This may take several minutes on first run..."

docker-compose build
if ($LASTEXITCODE -ne 0) {
    Write-Error "Docker build failed"
    exit 1
}

Write-Success "Docker images built successfully"

# ====================================================================
# SECTION 4: Display Next Steps
# ====================================================================

Write-Header "SETUP COMPLETED SUCCESSFULLY ✓"

$nextSteps = @"
🚀 To start developing, follow these steps:

STEP 1: Start Backend Services (Terminal 1)
    cd $backendPath
    docker-compose up

STEP 2: Run Flutter Web (Terminal 2)
    cd $frontendPath
    flutter run -d chrome

STEP 3: Test the Application
    • Navigate to: http://localhost
    • Login with: admin / admin123
    • Check backend logs: docker-compose logs -f

STEP 4: Additional Commands

    View Logs:
        docker-compose logs [service_name]
        flutter logs

    Stop Services:
        docker-compose down

    Reset Everything:
        docker-compose down -v
        flutter clean

    Device Management:
        flutter devices
        flutter run -d [device_id]

📱 Supported Platforms:
    • Web (Chrome): flutter run -d chrome
    • Android: flutter run -d android
    • iOS: flutter run -d ios (macOS only)

🧪 Running Tests:
    flutter test
    flutter test --coverage

📊 Analytics:
    dart pub global activate coverage
    flutter test --coverage
    
⚙️  Configuration Files:
    • Frontend: $frontendPath/pubspec.yaml
    • Backend: $backendPath/.env
    • Database: $backendPath/database/init-scripts/

🆘 Troubleshooting:

    Problem: Docker can't connect to database
    Solution: docker-compose down -v and docker-compose up postgres

    Problem: Port already in use
    Solution: netstat -ano | findstr :8001 then taskkill /PID [PID] /F

    Problem: Flutter build fails
    Solution: flutter clean then flutter pub get then dart run build_runner build

    Problem: Dependencies conflict
    Solution: flutter pub upgrade

📞 Support Resources:
    • Flutter Docs: https://flutter.dev/docs
    • FastAPI Docs: http://localhost:8001/docs (after running backend)
    • PostgreSQL: psql -U yaman_user -d yaman_workshop_db -h localhost -p 5433

✅ Happy coding! Remember to commit your changes regularly.
"@

Write-Info $nextSteps
Write-Success "Setup script completed at $(Get-Date)"