# ============================================================================
# 🏥 Yaman System Health Check Script
# ============================================================================

$ErrorActionPreference = "Continue"

Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "🏥 Yaman Hybrid System - Health Check" -ForegroundColor Cyan
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Check Docker
Write-Host "🐳 Docker Status:" -ForegroundColor Yellow
try {
    $docker_version = docker --version
    Write-Host "✅ Docker: $docker_version" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker not available" -ForegroundColor Red
}

# Check Docker Compose
Write-Host ""
Write-Host "🐳 Docker Compose Status:" -ForegroundColor Yellow
try {
    $compose_version = docker-compose --version
    Write-Host "✅ Docker Compose: $compose_version" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker Compose not available" -ForegroundColor Red
}

# Check containers
Write-Host ""
Write-Host "📦 Running Containers:" -ForegroundColor Yellow
docker-compose ps

# Check services health
Write-Host ""
Write-Host "🔍 Services Health Check:" -ForegroundColor Yellow

$services = @(
    @{name="User Management"; port=8001},
    @{name="Service Catalog"; port=8002},
    @{name="Work Orders"; port=8003},
    @{name="Chat"; port=8004},
    @{name="AI Chatbot"; port=8005},
    @{name="Reporting"; port=8006},
    @{name="Notifications"; port=8007}
)

foreach ($service in $services) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:$($service.port)/docs" -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "✅ $($service.name) (port $($service.port)) - Running" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "⚠️  $($service.name) (port $($service.port)) - Not responding" -ForegroundColor Yellow
    }
}

# Check database
Write-Host ""
Write-Host "🗄️  Database Status:" -ForegroundColor Yellow
try {
    $db_check = docker exec yaman_postgres pg_isready -U yaman_user 2>&1
    Write-Host "✅ PostgreSQL - Running (accepting connections)" -ForegroundColor Green
}
catch {
    Write-Host "❌ PostgreSQL - Not responding" -ForegroundColor Red
}

# Check Redis
Write-Host ""
Write-Host "⚡ Cache Status:" -ForegroundColor Yellow
try {
    $redis_check = docker exec yaman_redis redis-cli ping 2>&1
    Write-Host "✅ Redis - Running" -ForegroundColor Green
}
catch {
    Write-Host "⚠️  Redis - Not responding" -ForegroundColor Yellow
}

# Disk usage
Write-Host ""
Write-Host "💾 Docker Disk Usage:" -ForegroundColor Yellow
docker system df

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "✨ Health check complete!" -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan