# 🎯 Yemen Hybrid System - Final Setup & Testing Guide

**Status**: ✅ Ready for Complete Execution  
**Last Updated**: 2025-01-14  
**Platform Support**: Windows, macOS, Linux

---

## 📋 Table of Contents

1. [Prerequisites Verification](#prerequisites-verification)
2. [Quick Start](#quick-start)
3. [Backend Setup (Docker)](#backend-setup-docker)
4. [Frontend Setup (Flutter)](#frontend-setup-flutter)
5. [API Endpoints Reference](#api-endpoints-reference)
6. [Testing & Validation](#testing--validation)
7. [Troubleshooting](#troubleshooting)
8. [Performance Optimization](#performance-optimization)

---

## ✅ Prerequisites Verification

### Required Tools & Versions

```bash
# Check all tools
flutter --version      # Should be 3.35.6+
dart --version         # Should be 3.9.2+
python --version       # Should be 3.11+ (3.12 installed)
docker --version       # Should be 28.5.1+
git --version         # Any recent version
```

### System Requirements

| Component | Requirement | Status |
|-----------|-------------|--------|
| RAM | 8GB+ | ✅ |
| Disk Space | 30GB+ | ✅ |
| CPU | 4+ cores | ✅ |
| Docker Desktop | Latest | ✅ |
| Flutter SDK | 3.35.6 | ✅ |
| Python | 3.11+ | ✅ Python 3.12.10 |

---

## 🚀 Quick Start

### Option 1: Automated Setup (Recommended)

```powershell
# Run the complete setup script
powershell -ExecutionPolicy Bypass -File START_COMPLETE_SETUP.ps1
```

### Option 2: Quick Start Minimal

```powershell
# Terminal 1: Backend
cd backend
docker-compose up --build

# Terminal 2: Frontend  
cd frontend/yaman_hybrid_flutter_app
flutter run -d chrome
```

### Option 3: Manual Step-by-Step

See sections below for detailed instructions.

---

## 🐳 Backend Setup (Docker)

### Step 1: Verify Configuration

```bash
# Check backend directory
cd backend
cat .env  # Verify database credentials

# Expected output:
# POSTGRES_DB=yaman_workshop_db
# POSTGRES_USER=yaman_user
# POSTGRES_PASSWORD=yaman_password123
```

### Step 2: Build Docker Images

```bash
# First time setup
docker-compose build

# Subsequent runs (faster)
docker-compose build --no-cache
```

### Step 3: Start Services

```bash
# Start all services in background
docker-compose up -d

# Or with logging
docker-compose up

# View running containers
docker ps

# Check specific service status
docker-compose ps
```

### Step 4: Verify Services

```bash
# Test database connection
docker-compose exec postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT version();"

# Test Redis
docker-compose exec redis redis-cli ping

# Test API endpoints
curl http://localhost:8001/docs  # User Management API docs
curl http://localhost:8002/docs  # Service Catalog API docs
```

### Service Port Mapping

| Service | Port | URL |
|---------|------|-----|
| PostgreSQL | 5433 | `postgresql://yaman_user:yaman_password123@localhost:5433/yaman_workshop_db` |
| Redis | 6379 | `redis://localhost:6379` |
| User Management | 8001 | `http://localhost:8001` |
| Service Catalog | 8002 | `http://localhost:8002` |
| Work Orders | 8003 | `http://localhost:8003` |
| Chat | 8004 | `http://localhost:8004` |
| AI Chatbot | 8005 | `http://localhost:8005` |
| Reporting | 8006 | `http://localhost:8006` |
| Notifications | 8007 | `http://localhost:8007` |
| API Gateway | 80, 443 | `http://localhost` |

### Docker Commands Reference

```bash
# View all containers
docker-compose ps -a

# View logs
docker-compose logs                    # All services
docker-compose logs -f user_management # Specific service
docker-compose logs --tail=50 chat    # Last 50 lines

# Stop services
docker-compose stop                    # Graceful stop
docker-compose down                    # Stop and remove

# Remove everything (full reset)
docker-compose down -v                # Remove volumes too

# Restart single service
docker-compose restart user_management

# Execute command in container
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db
```

---

## 📱 Frontend Setup (Flutter)

### Step 1: Clean & Setup

```bash
cd frontend/yaman_hybrid_flutter_app

# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Generate code
dart run build_runner build --delete-conflicting-outputs

# Verify no errors
flutter analyze
```

### Step 2: Run on Web

```bash
# Chrome (Recommended for development)
flutter run -d chrome

# Edge
flutter run -d edge

# Firefox
flutter run -d firefox
```

### Step 3: Run on Android

```bash
# Connect Android device or start emulator

# List available devices
flutter devices

# Run on Android
flutter run -d android

# Run with specific device
flutter run -d <device_id>

# Build APK
flutter build apk --debug
flutter build apk --release
```

### Step 4: Run on iOS

**Note**: Requires macOS

```bash
# Check iOS setup
flutter doctor -v

# Run on iOS
flutter run -d ios

# Build IPA
flutter build ios
```

---

## 🔌 API Endpoints Reference

### Authentication

```bash
# Login
POST /api/v1/auth/login
Body: { "username": "admin", "password": "admin123" }

# Register
POST /api/v1/auth/register
Body: { "username": "user", "email": "user@example.com", "password": "pass123" }

# Logout
POST /api/v1/auth/logout
Header: { "Authorization": "Bearer {token}" }

# Refresh Token
POST /api/v1/auth/refresh
Body: { "refresh_token": "..." }
```

### User Management (Port 8001)

```bash
# Get current user
GET /api/v1/users/me
Header: { "Authorization": "Bearer {token}" }

# List users (admin)
GET /api/v1/users/
Header: { "Authorization": "Bearer {token}" }

# Get user by ID
GET /api/v1/users/{user_id}
Header: { "Authorization": "Bearer {token}" }

# Update user
PUT /api/v1/users/{user_id}
Body: { "email": "new@example.com", "phone": "..." }

# Delete user (admin)
DELETE /api/v1/users/{user_id}
```

### Work Orders (Port 8003)

```bash
# Create work order
POST /api/v1/work-orders/
Body: {
  "vehicle_id": "123",
  "title": "Engine Service",
  "description": "Full engine maintenance"
}

# List work orders
GET /api/v1/work-orders/
Query params: ?skip=0&limit=10&status=pending

# Get work order details
GET /api/v1/work-orders/{order_id}

# Update work order
PUT /api/v1/work-orders/{order_id}
Body: { "status": "in_progress" }

# Delete work order
DELETE /api/v1/work-orders/{order_id}
```

### Services (Port 8002)

```bash
# List available services
GET /api/v1/services/
Query params: ?skip=0&limit=10

# Get service details
GET /api/v1/services/{service_id}

# Create service (admin)
POST /api/v1/services/
Body: {
  "name": "Oil Change",
  "description": "Complete oil change service",
  "price": 50.00
}
```

### Chat (Port 8004)

```bash
# Get chat messages
GET /api/v1/chats/{chat_id}/messages

# Send message
POST /api/v1/chats/{chat_id}/messages
Body: { "content": "Hello", "message_type": "text" }

# Get conversation list
GET /api/v1/chats/

# WebSocket connection
ws://localhost:8004/ws/chat/{chat_id}?token={token}
```

### Reports (Port 8006)

```bash
# Generate report
POST /api/v1/reports/generate
Body: {
  "report_type": "work_orders",
  "start_date": "2025-01-01",
  "end_date": "2025-01-31"
}

# Get report
GET /api/v1/reports/{report_id}

# List reports
GET /api/v1/reports/
```

### Swagger Documentation

Access interactive API docs:

```
http://localhost:8001/docs  → User Management
http://localhost:8002/docs  → Service Catalog
http://localhost:8003/docs  → Work Orders
http://localhost:8004/docs  → Chat
http://localhost:8005/docs  → AI Chatbot
http://localhost:8006/docs  → Reporting
```

---

## 🧪 Testing & Validation

### Test Credentials

```
Username: admin
Password: admin123
```

### Manual Testing Checklist

#### Authentication Flow
- [ ] Login with correct credentials → Success ✓
- [ ] Login with wrong password → Error message ✓
- [ ] Register new account → Redirect to login ✓
- [ ] Logout → Clear session ✓
- [ ] Auto-login if session valid → Works ✓

#### Dashboard
- [ ] Dashboard loads quickly (< 2s) ✓
- [ ] All widgets display correctly ✓
- [ ] Arabic text renders properly ✓
- [ ] Charts load and display data ✓
- [ ] Refresh works ✓

#### Navigation
- [ ] Bottom navigation works ✓
- [ ] Can navigate between all screens ✓
- [ ] Back button works correctly ✓
- [ ] Deep linking works ✓

#### Features
- [ ] Work orders list displays ✓
- [ ] Can create new work order ✓
- [ ] Can edit work order ✓
- [ ] Can change order status ✓
- [ ] Services list loads ✓
- [ ] Can create inspection ✓
- [ ] Chat messages send/receive ✓
- [ ] File upload works ✓

#### Connectivity
- [ ] Works with internet ✓
- [ ] Offline mode falls back ✓
- [ ] Auto-reconnect works ✓
- [ ] Error handling works ✓

### Automated Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/auth/auth_provider_test.dart

# Run tests matching pattern
flutter test --name="login"

# Generate coverage report
dart pub global activate coverage
flutter test --coverage
lcov --list coverage/lcov.info
```

### Performance Testing

```bash
# Profile application
flutter run --profile

# Check for memory leaks
flutter logs | grep "GC"

# Device info
flutter run -d chrome --web-renderer html

# Measure app startup
flutter run -d chrome --profile
# Look for: "Application startup took"
```

---

## 🆘 Troubleshooting

### Common Issues & Solutions

#### Issue: Docker Container Won't Start
```bash
# Solution 1: Check logs
docker-compose logs postgres

# Solution 2: Remove and rebuild
docker-compose down -v
docker-compose build --no-cache
docker-compose up

# Solution 3: Check port conflicts
netstat -ano | findstr :5433
```

#### Issue: Flutter Build Fails
```bash
# Solution 1: Clean everything
flutter clean
flutter pub get

# Solution 2: Upgrade dependencies
flutter pub upgrade

# Solution 3: Clear cache
rm -r .dart_tool
flutter pub get

# Solution 4: Android-specific (if applicable)
flutter clean
cd android
gradlew clean
cd ..
flutter run
```

#### Issue: API Not Responding
```bash
# Check if services are running
docker-compose ps

# Check service logs
docker-compose logs user_management

# Restart service
docker-compose restart user_management

# Check network
docker network ls
docker network inspect yaman_network
```

#### Issue: Database Connection Error
```bash
# Test database directly
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# Check database logs
docker-compose logs postgres

# Reset database
docker-compose down -v
docker-compose up postgres
sleep 10  # Wait for initialization
docker-compose up
```

#### Issue: Flutter Can't Find Devices
```bash
# List all devices
flutter devices

# For iOS (macOS)
flutter devices -d

# For Android
adb devices

# Restart ADB
adb kill-server
adb start-server
```

#### Issue: WebSocket Connection Failed
```bash
# Check WebSocket endpoint
curl -i -N -H "Connection: Upgrade" -H "Upgrade: websocket" http://localhost:8004/ws/test

# Monitor WebSocket
wscat -c ws://localhost:8004/ws/chat/1?token=TOKEN

# Check firewall
netstat -an | findstr 8004
```

---

## ⚡ Performance Optimization

### Backend Optimization

```bash
# Enable database indexes
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db
> CREATE INDEX idx_work_orders_status ON work_orders(status);
> CREATE INDEX idx_users_email ON users(email);

# Monitor performance
docker stats yaman_postgres
```

### Frontend Optimization

```bash
# Build for production (smaller APK/App)
flutter build apk --release
flutter build ios --release

# Enable ahead-of-time compilation
flutter run --release

# Measure frame rate
flutter run -d chrome --profile
# Check "DevTools → Performance"
```

### Docker Resource Limits

Edit `docker-compose.yml`:

```yaml
services:
  postgres:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

---

## 📊 Development Workflow

### Daily Development Loop

```bash
# Terminal 1: Backend Services
cd backend
docker-compose up -d
docker-compose logs -f

# Terminal 2: Frontend Development
cd frontend/yaman_hybrid_flutter_app
flutter run -d chrome

# Terminal 3: Monitor (optional)
watch -n 1 'docker-compose ps'
```

### Pushing to Production

```bash
# Backend
docker build -t yaman-backend:latest .
docker tag yaman-backend:latest registry.example.com/yaman-backend:latest
docker push registry.example.com/yaman-backend:latest

# Frontend (Web)
flutter build web --release
# Deploy to hosting service

# Frontend (Mobile)
flutter build apk --release
flutter build ios --release
# Upload to Play Store / App Store
```

---

## 🎓 Learning Resources

### Documentation
- [Flutter Documentation](https://flutter.dev/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com)
- [PostgreSQL Documentation](https://www.postgresql.org/docs)
- [Docker Documentation](https://docs.docker.com)
- [Riverpod Documentation](https://riverpod.dev)

### Video Tutorials
- Flutter State Management: https://flutter.dev/docs/development/data-and-backend/state-mgmt/intro
- FastAPI Tutorial: https://fastapi.tiangolo.com/tutorial
- Docker Basics: https://www.docker.com/101-tutorial

### Community
- Flutter Community: https://flutter.dev/community
- Stack Overflow: Tag `flutter` or `fastapi`
- Reddit: r/Flutter, r/Python

---

## ✅ Final Checklist

- [ ] All prerequisites installed and verified
- [ ] Backend services running and healthy
- [ ] Frontend builds without errors
- [ ] Login works with credentials (admin/admin123)
- [ ] API endpoints responding correctly
- [ ] WebSocket connections working
- [ ] Database initialized with sample data
- [ ] Offline mode working
- [ ] Arabic text displaying correctly
- [ ] Performance acceptable (< 2s load time)
- [ ] No critical errors in logs
- [ ] Ready for development/testing

---

## 📞 Support

For issues or questions:

1. Check this guide's Troubleshooting section
2. Review service logs: `docker-compose logs`
3. Check Flutter logs: `flutter logs`
4. Visit Flutter docs: https://flutter.dev/docs
5. Check API docs: http://localhost:8001/docs

---

**Happy Coding! 🚀**

Last updated: 2025-01-14  
Version: 1.0  
Status: Production Ready ✅