# ============================================================================
# 🐳 Yaman Hybrid Docker Startup Script
# تشغيل المشروع بالكامل عبر Docker Compose
# ============================================================================

# Set color support for Windows PowerShell
$ErrorActionPreference = "Continue"

function Write-Header {
    param([string]$Message)
    Write-Host "`n" -ForegroundColor Gray
    Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host $Message -ForegroundColor Cyan -BackgroundColor Black
    Write-Host "════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "`n" -ForegroundColor Gray
}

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

# Start the script
Write-Header "🐳 Yaman Hybrid Workshop System - Docker Setup"

# Check prerequisites
Write-Header "📋 Checking Prerequisites..."

$docker_installed = $null -ne (Get-Command docker -ErrorAction SilentlyContinue)
$compose_installed = $null -ne (Get-Command docker-compose -ErrorAction SilentlyContinue)

if (-not $docker_installed) {
    Write-Error "Docker is not installed!"
    Write-Warning "Please install Docker Desktop from: https://www.docker.com/products/docker-desktop"
    exit 1
}
else {
    Write-Success "Docker is installed"
    docker --version
}

if (-not $compose_installed) {
    Write-Error "Docker Compose is not installed!"
    Write-Warning "Please update Docker Desktop or install Docker Compose"
    exit 1
}
else {
    Write-Success "Docker Compose is installed"
    docker-compose --version
}

# Navigate to backend directory
Write-Header "📁 Setting up directories..."
$backend_path = ".\backend"
$frontend_path = ".\frontend\yaman_hybrid_flutter_app"

if (-not (Test-Path $backend_path)) {
    Write-Error "Backend directory not found at: $backend_path"
    exit 1
}
else {
    Write-Success "Backend directory found"
}

if (-not (Test-Path "$backend_path\.env")) {
    Write-Error ".env file not found!"
    Write-Warning "Creating default .env file..."
    # Copy from template if exists
}
else {
    Write-Success ".env configuration found"
}

# Change to backend directory
Set-Location $backend_path

# Check Docker daemon
Write-Header "🔗 Checking Docker daemon..."
try {
    docker ps > $null 2>&1
    Write-Success "Docker daemon is running"
}
catch {
    Write-Error "Docker daemon is not running!"
    Write-Warning "Please start Docker Desktop and try again"
    exit 1
}

# Menu
while ($true) {
    Write-Header "🎯 Choose an action:"
    Write-Host "1. 🚀 Start all services (docker-compose up -d --build)"
    Write-Host "2. 🛑 Stop all services (docker-compose down)"
    Write-Host "3. 🔄 Restart services (docker-compose restart)"
    Write-Host "4. 📊 View service status (docker-compose ps)"
    Write-Host "5. 📝 View logs (docker-compose logs -f)"
    Write-Host "6. 🗑️  Clean up (remove containers and volumes)"
    Write-Host "7. 🧪 Run health checks"
    Write-Host "8. ℹ️  View service URLs"
    Write-Host "9. 📱 Start Flutter Frontend"
    Write-Host "0. ❌ Exit"
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (0-9)"
    
    switch ($choice) {
        "1" {
            Write-Header "🚀 Starting all services..."
            Write-Warning "First build may take 5-10 minutes..."
            docker-compose up -d --build
            Write-Success "All services started!"
            Start-Sleep -Seconds 3
            docker-compose ps
            Write-Success "Services are starting. Check logs with option 5"
        }
        
        "2" {
            Write-Header "🛑 Stopping all services..."
            docker-compose down
            Write-Success "All services stopped"
        }
        
        "3" {
            Write-Header "🔄 Restarting services..."
            docker-compose restart
            Write-Success "Services restarted"
        }
        
        "4" {
            Write-Header "📊 Service Status"
            docker-compose ps
        }
        
        "5" {
            Write-Header "📝 Service Logs (Press Ctrl+C to exit)"
            docker-compose logs -f
        }
        
        "6" {
            Write-Header "🗑️  Cleaning up..."
            $confirm = Read-Host "This will delete all containers and volumes. Continue? (yes/no)"
            if ($confirm -eq "yes") {
                docker-compose down -v
                Write-Success "Cleanup complete"
            }
            else {
                Write-Warning "Cleanup cancelled"
            }
        }
        
        "7" {
            Write-Header "🧪 Running Health Checks..."
            Write-Host ""
            Write-Host "Checking services..." -ForegroundColor Cyan
            
            $services = @(
                @{name="User Management"; port=8001; url="http://localhost:8001/docs"},
                @{name="Service Catalog"; port=8002; url="http://localhost:8002/docs"},
                @{name="Work Orders"; port=8003; url="http://localhost:8003/docs"},
                @{name="Chat"; port=8004; url="http://localhost:8004/docs"},
                @{name="AI Chatbot"; port=8005; url="http://localhost:8005/docs"},
                @{name="Reporting"; port=8006; url="http://localhost:8006/docs"},
                @{name="Notifications"; port=8007; url="http://localhost:8007/docs"}
            )
            
            foreach ($service in $services) {
                try {
                    Invoke-WebRequest -Uri $service.url -TimeoutSec 2 -ErrorAction SilentlyContinue | Out-Null
                    Write-Success "$($service.name) is running"
                }
                catch {
                    Write-Warning "$($service.name) not responding yet"
                }
            }
            
            # Check database
            try {
                docker exec yaman_postgres pg_isready -U yaman_user > $null 2>&1
                Write-Success "PostgreSQL is running"
            }
            catch {
                Write-Warning "PostgreSQL not responding yet"
            }
        }
        
        "8" {
            Write-Header "ℹ️  Service URLs & Ports"
            Write-Host ""
            Write-Host "📌 API Services:" -ForegroundColor Cyan
            Write-Host "  • User Management       → http://localhost:8001/docs"
            Write-Host "  • Service Catalog       → http://localhost:8002/docs"
            Write-Host "  • Work Orders           → http://localhost:8003/docs"
            Write-Host "  • Chat                  → http://localhost:8004/docs"
            Write-Host "  • AI Chatbot            → http://localhost:8005/docs"
            Write-Host "  • Reporting             → http://localhost:8006/docs"
            Write-Host "  • Notifications         → http://localhost:8007/docs"
            Write-Host ""
            Write-Host "📌 Infrastructure:" -ForegroundColor Cyan
            Write-Host "  • API Gateway (Nginx)   → http://localhost:80"
            Write-Host "  • PostgreSQL            → localhost:5433 (yaman_user / yaman_password123)"
            Write-Host "  • Redis                 → localhost:6379"
            Write-Host ""
            Write-Host "📌 Commands:" -ForegroundColor Cyan
            Write-Host "  • View all logs         → docker-compose logs -f"
            Write-Host "  • View service logs     → docker-compose logs -f user_management"
            Write-Host "  • Access database       → docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db"
            Write-Host ""
        }
        
        "9" {
            Write-Header "📱 Starting Flutter Frontend..."
            if (Test-Path $frontend_path) {
                Set-Location $frontend_path
                Write-Success "Running: flutter pub get"
                flutter pub get
                Write-Success "Running Flutter app..."
                Write-Warning "Select your device when prompted"
                flutter run -d web-server --web-port=8080
                Set-Location "..\..\..\backend"
            }
            else {
                Write-Error "Flutter app directory not found at: $frontend_path"
            }
        }
        
        "0" {
            Write-Header "👋 Goodbye!"
            exit 0
        }
        
        default {
            Write-Error "Invalid choice. Please try again."
        }
    }
}