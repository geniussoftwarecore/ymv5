# ====================================================================
# Yemen Hybrid System - Quick Start (Windows)
# Fast 2-step startup for development
# ====================================================================

param(
    [string]$Mode = "web",  # web, android, ios
    [switch]$BackendOnly,
    [switch]$FrontendOnly,
    [switch]$BuildBackend
)

# Setup paths
$rootPath = "d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated"
$backendPath = "$rootPath\backend"
$frontendPath = "$rootPath\frontend\yaman_hybrid_flutter_app"

Write-Host "`n🚀 Yemen Hybrid System - Quick Start`n" -ForegroundColor Green

# Validate paths
if (-not (Test-Path $backendPath)) {
    Write-Host "❌ Backend path not found: $backendPath" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $frontendPath)) {
    Write-Host "❌ Frontend path not found: $frontendPath" -ForegroundColor Red
    exit 1
}

# BACKEND SETUP
if (-not $FrontendOnly) {
    Write-Host "=== STARTING BACKEND ===" -ForegroundColor Cyan
    Set-Location $backendPath
    
    if ($BuildBackend) {
        Write-Host "📦 Building Docker images..." -ForegroundColor Yellow
        docker-compose build
    }
    
    Write-Host "🔌 Starting services..." -ForegroundColor Yellow
    Write-Host "   Postgres: localhost:5433" -ForegroundColor Gray
    Write-Host "   User Management: localhost:8001" -ForegroundColor Gray
    Write-Host "   Service Catalog: localhost:8002" -ForegroundColor Gray
    Write-Host "   Work Orders: localhost:8003" -ForegroundColor Gray
    Write-Host "   Chat: localhost:8004" -ForegroundColor Gray
    Write-Host "   AI Chatbot: localhost:8005" -ForegroundColor Gray
    Write-Host "   Reporting: localhost:8006" -ForegroundColor Gray
    
    docker-compose up -d
    
    Write-Host "✅ Backend services started" -ForegroundColor Green
    Write-Host "📊 Check status: docker-compose ps" -ForegroundColor Gray
    Write-Host "📋 View logs: docker-compose logs -f" -ForegroundColor Gray
    
    if ($BackendOnly) {
        Write-Host "`n⏸️  Backend running. Press Ctrl+C to stop services." -ForegroundColor Yellow
        Write-Host "💡 To stop: docker-compose down" -ForegroundColor Yellow
        Read-Host "Press Enter"
        exit 0
    }
    
    Write-Host "⏳ Waiting for services to be ready (10s)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
}

# FRONTEND SETUP
if (-not $BackendOnly) {
    Write-Host "`n=== STARTING FRONTEND ===" -ForegroundColor Cyan
    Set-Location $frontendPath
    
    Write-Host "📱 Running Flutter on: $Mode" -ForegroundColor Yellow
    
    switch ($Mode) {
        "web" {
            Write-Host "🌐 Launching Chrome..." -ForegroundColor Yellow
            flutter run -d chrome
        }
        "android" {
            Write-Host "📱 Launching Android..." -ForegroundColor Yellow
            flutter run -d android
        }
        "ios" {
            Write-Host "🍎 Launching iOS..." -ForegroundColor Yellow
            flutter run -d ios
        }
        default {
            Write-Host "❌ Unknown platform: $Mode" -ForegroundColor Red
            Write-Host "Available: web, android, ios" -ForegroundColor Yellow
            exit 1
        }
    }
}

Write-Host "`n✅ Ready to test!`n" -ForegroundColor Green
Write-Host "Test Credentials:" -ForegroundColor Cyan
Write-Host "  Username: admin" -ForegroundColor Gray
Write-Host "  Password: admin123" -ForegroundColor Gray