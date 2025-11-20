# ============================================================================
# Yaman Hybrid Workshop System - Windows Firewall Port Opener
# This script opens all necessary ports for Android phone connectivity
# ============================================================================
# IMPORTANT: Run this script as Administrator!
# ============================================================================

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "❌ ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host ""
    Write-Host "How to run as Administrator:"
    Write-Host "1. Press Windows Key + X"
    Write-Host "2. Select 'Windows PowerShell (Admin)' or 'Terminal (Admin)'"
    Write-Host "3. Navigate to this script location"
    Write-Host "4. Run: .\OPEN_FIREWALL_PORTS.ps1"
    Write-Host ""
    exit 1
}

Write-Host "🔥 Opening Firewall Ports for Yaman Hybrid Workshop System..." -ForegroundColor Cyan
Write-Host ""

# Define ports for each service
$services = @(
    @{Name="User Management"; Port=8001},
    @{Name="Service Catalog"; Port=8002},
    @{Name="Work Order Management"; Port=8003},
    @{Name="Chat Service"; Port=8004},
    @{Name="AI Chatbot"; Port=8005},
    @{Name="Reporting Service"; Port=8006},
    @{Name="Inspection Service"; Port=8007},
    @{Name="Quotes Service"; Port=8008},
    @{Name="API Gateway (Nginx)"; Port=80},
    @{Name="PostgreSQL Database"; Port=5433}
)

$successCount = 0
$failureCount = 0

# Open ports
foreach ($service in $services) {
    $ruleName = "Allow Yaman $($service.Name) (Port $($service.Port))"
    
    try {
        # Check if rule already exists
        $existingRule = Get-NetFirewallRule -DisplayName $ruleName -ErrorAction SilentlyContinue
        
        if ($existingRule) {
            Write-Host "✓ Already exists: $($service.Name) (Port $($service.Port))" -ForegroundColor Yellow
        } else {
            # Create new rule
            New-NetFirewallRule `
                -DisplayName $ruleName `
                -Direction Inbound `
                -Action Allow `
                -Protocol TCP `
                -LocalPort $service.Port `
                -ErrorAction Stop | Out-Null
            
            Write-Host "✅ Opened: $($service.Name) (Port $($service.Port))" -ForegroundColor Green
            $successCount++
        }
    } catch {
        Write-Host "❌ Failed: $($service.Name) (Port $($service.Port)) - $($_.Exception.Message)" -ForegroundColor Red
        $failureCount++
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "Summary:" -ForegroundColor Cyan
Write-Host "  ✅ Successfully opened/verified: $successCount ports" -ForegroundColor Green
Write-Host "  ❌ Failed: $failureCount ports" -ForegroundColor Red
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan

Write-Host ""
Write-Host "🔍 Verifying ports are listening..." -ForegroundColor Cyan
Write-Host ""

# Verify ports
$openPorts = 0
$closedPorts = 0

foreach ($service in $services) {
    try {
        $connection = Test-NetConnection -ComputerName 127.0.0.1 -Port $service.Port -WarningAction SilentlyContinue
        
        if ($connection.TcpTestSucceeded) {
            Write-Host "✅ Port $($service.Port) ($($service.Name)): LISTENING" -ForegroundColor Green
            $openPorts++
        } else {
            Write-Host "⏳ Port $($service.Port) ($($service.Name)): Not yet listening (Docker services might not be running)" -ForegroundColor Yellow
            $closedPorts++
        }
    } catch {
        Write-Host "⏳ Port $($service.Port) ($($service.Name)): Check inconclusive" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "Port Verification Results:" -ForegroundColor Cyan
Write-Host "  ✅ Listening: $openPorts ports" -ForegroundColor Green
Write-Host "  ⏳ Not listening: $closedPorts ports (Check if Docker is running)" -ForegroundColor Yellow
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan

Write-Host ""
Write-Host "📝 Next Steps:" -ForegroundColor Magenta
Write-Host "1. Make sure Docker services are running:"
Write-Host "   docker-compose ps"
Write-Host ""
Write-Host "2. Verify your PC IP is 192.168.0.161 (check: ipconfig)"
Write-Host ""
Write-Host "3. Clean and rebuild Flutter app:"
Write-Host "   flutter clean"
Write-Host "   flutter pub get"
Write-Host "   flutter run"
Write-Host ""
Write-Host "4. From Android phone, test connectivity:"
Write-Host "   http://192.168.0.161:8001/api/v1/users/ping"
Write-Host ""
Write-Host "5. If still not working, check:"
Write-Host "   - Is phone on the same network?"
Write-Host "   - Are Docker services running? (docker-compose up -d)"
Write-Host "   - Is the app using correct IP (192.168.0.161, not 10.0.2.2)?"
Write-Host ""

Write-Host "✅ Firewall configuration complete!" -ForegroundColor Green