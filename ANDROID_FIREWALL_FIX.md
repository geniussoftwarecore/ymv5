# Android Phone Connection - Firewall Configuration & Fixes

## Problem Summary

**Error Message**: "خطأ غير متوقع" / "Unexpected Error" or `'AsyncData<SharedPreferences>' is not a subtype of type 'SharedPreferences'`

This occurs when:
1. Running the Flutter app on a physical Android phone
2. The app tries to authenticate with the backend services
3. Either the backend is not accessible OR there are SharedPreferences async initialization issues

## Solutions Implemented

### 1. ✅ Fixed AsyncData Type Casting Error

**File**: `lib/features/auth/presentation/providers/auth_provider.dart`

**Problem**: The `authStateProvider` was trying to cast `AsyncValue<SharedPreferences>` directly to `SharedPreferences`, causing a type error.

**Solution**: 
- Changed from synchronous async provider watching to synchronous initialization
- Created `_createSync()` factory method to initialize AuthNotifier synchronously
- Moved SharedPreferences loading to `_initializeAsync()` with proper error handling
- This prevents the "AuthRepository is loading" error while still loading async resources properly

### 2. 🔥 Windows Firewall Configuration

**You must open these ports on Windows Firewall for the app to connect from physical Android phones:**

#### Backend Microservices (FastAPI):
| Service | Port | Protocol | Direction |
|---------|------|----------|-----------|
| User Management | 8001 | TCP | Inbound |
| Service Catalog | 8002 | TCP | Inbound |
| Work Order Management | 8003 | TCP | Inbound |
| Chat Service | 8004 | TCP | Inbound |
| AI Chatbot | 8005 | TCP | Inbound |
| Reporting | 8006 | TCP | Inbound |
| Inspection | 8007 | TCP | Inbound |
| Quotes | 8008 | TCP | Inbound |

#### Other Services:
| Service | Port | Protocol | Direction |
|---------|------|----------|-----------|
| API Gateway (Nginx) | 80 | TCP | Inbound |
| PostgreSQL Database | 5433 | TCP | Inbound |

### 3. How to Open Ports in Windows Firewall

#### Option A: Using Command Prompt (Recommended)

Run these commands in Command Prompt as **Administrator**:

```batch
# User Management Service
netsh advfirewall firewall add rule name="Allow Yaman Port 8001" dir=in action=allow protocol=tcp localport=8001

# Service Catalog
netsh advfirewall firewall add rule name="Allow Yaman Port 8002" dir=in action=allow protocol=tcp localport=8002

# Work Orders
netsh advfirewall firewall add rule name="Allow Yaman Port 8003" dir=in action=allow protocol=tcp localport=8003

# Chat Service
netsh advfirewall firewall add rule name="Allow Yaman Port 8004" dir=in action=allow protocol=tcp localport=8004

# AI Chatbot
netsh advfirewall firewall add rule name="Allow Yaman Port 8005" dir=in action=allow protocol=tcp localport=8005

# Reporting
netsh advfirewall firewall add rule name="Allow Yaman Port 8006" dir=in action=allow protocol=tcp localport=8006

# Inspection
netsh advfirewall firewall add rule name="Allow Yaman Port 8007" dir=in action=allow protocol=tcp localport=8007

# Quotes
netsh advfirewall firewall add rule name="Allow Yaman Port 8008" dir=in action=allow protocol=tcp localport=8008

# API Gateway
netsh advfirewall firewall add rule name="Allow Yaman Port 80" dir=in action=allow protocol=tcp localport=80

# PostgreSQL
netsh advfirewall firewall add rule name="Allow Yaman Port 5433" dir=in action=allow protocol=tcp localport=5433
```

#### Option B: Using PowerShell (Elevated)

```powershell
# Run as Administrator
$ports = @(8001, 8002, 8003, 8004, 8005, 8006, 8007, 8008, 80, 5433)

foreach ($port in $ports) {
    New-NetFirewallRule -DisplayName "Allow Yaman Port $port" -Direction Inbound -Action Allow -Protocol TCP -LocalPort $port
}
```

#### Option C: Using Firewall GUI

1. Open **Windows Defender Firewall**
2. Click **"Allow an app through firewall"**
3. Click **"Change settings"** (may need admin permission)
4. Click **"Allow another app"**
5. Click **"Browse"** and navigate to `docker.exe` or your app executable
6. Select and click **"Add"**

### 4. Verify Ports Are Open

Open PowerShell and run:

```powershell
# Check if ports are listening
$ports = @(8001, 8002, 8003, 8004, 8005, 8006, 8007, 8008, 80, 5433)

foreach ($port in $ports) {
    $connection = Test-NetConnection -ComputerName 127.0.0.1 -Port $port
    if ($connection.TcpTestSucceeded) {
        Write-Host "✅ Port $port: OPEN" -ForegroundColor Green
    } else {
        Write-Host "❌ Port $port: CLOSED" -ForegroundColor Red
    }
}
```

### 5. Test Connection from Android Phone

After opening firewall ports:

1. **Get your PC's IP address** (already set to `192.168.0.161`)
2. **Ensure Docker services are running**:
   ```powershell
   docker-compose ps
   ```
3. **From phone, open browser and test**:
   ```
   http://192.168.0.161:8001/api/v1/users/ping
   ```
   You should get a response (even if it's an auth error, that's OK)

## Troubleshooting Checklist

- [ ] Windows Firewall ports are opened (8001-8008, 80, 5433)
- [ ] Docker containers are running: `docker-compose ps`
- [ ] PC IP is correctly configured: `192.168.0.161`
- [ ] Phone and PC are on the same network
- [ ] Phone has internet connectivity
- [ ] Flutter app configuration uses IP `192.168.0.161` (not `10.0.2.2`)
- [ ] Run `flutter clean` and `flutter pub get` after fixes
- [ ] Rebuild Flutter app with `flutter build apk` or `flutter run`

## Next Steps

1. ✅ Code fix applied - no more SharedPreferences AsyncData errors
2. Open firewall ports using commands above
3. Verify Docker services are running
4. Clean and rebuild Flutter app
5. Run app on physical Android phone
6. App should now connect successfully to backend services

## Additional Notes

- `192.168.0.161` is your PC's local network IP (for physical devices)
- `10.0.2.2` is only for Android emulator (don't use for physical phones)
- WebSocket connections for chat also use the same IP on port 8004
- If ports still don't work, check if another application is using these ports

---

**Status**: ✅ AsyncData type casting error fixed  
**Action Required**: Open firewall ports using commands above  
**Last Updated**: 2025-01-20