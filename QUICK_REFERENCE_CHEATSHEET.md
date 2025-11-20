# ⚡ Yemen Hybrid System - Quick Reference Cheatsheet

## 🚀 START HERE (One Command)

### Option 1: Automated Setup
```powershell
powershell -ExecutionPolicy Bypass -File START_COMPLETE_SETUP.ps1
```

### Option 2: Quick Start (2 Steps)
```bash
# Terminal 1: Backend
cd backend && docker-compose up --build

# Terminal 2: Frontend
cd frontend/yaman_hybrid_flutter_app && flutter run -d chrome
```

---

## 🔑 Login Credentials
```
Username: admin
Password: admin123
```

---

## 📍 Service Endpoints

| Service | URL | Docs |
|---------|-----|------|
| **User Management** | `http://localhost:8001` | `/docs` |
| **Services** | `http://localhost:8002` | `/docs` |
| **Work Orders** | `http://localhost:8003` | `/docs` |
| **Chat** | `http://localhost:8004` | `/docs` |
| **AI Chatbot** | `http://localhost:8005` | `/docs` |
| **Reports** | `http://localhost:8006` | `/docs` |
| **Database** | `localhost:5433` | `psql` |
| **Cache** | `localhost:6379` | `redis-cli` |

---

## 🐳 Docker Commands

```bash
# Start services
docker-compose up -d          # Background
docker-compose up             # With logs

# Stop services
docker-compose down           # Graceful
docker-compose down -v        # Remove volumes (reset)

# Check status
docker-compose ps             # All services
docker-compose ps [service]   # One service

# View logs
docker-compose logs           # All
docker-compose logs -f        # Follow
docker-compose logs -f [svc]  # Specific service

# Restart service
docker-compose restart [service]

# Database access
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db
```

---

## 📱 Flutter Commands

```bash
# Setup
flutter clean                 # Clean build
flutter pub get              # Get deps
dart run build_runner build  # Generate code

# Run
flutter run -d chrome        # Web
flutter run -d android       # Android
flutter run -d ios           # iOS
flutter run -d [device_id]   # Specific device

# Build
flutter build apk --release
flutter build ios --release
flutter build web --release

# Debug
flutter analyze              # Check code
flutter logs                 # View logs
flutter devices              # List devices
flutter doctor -v            # Full diagnostics
```

---

## 🧪 Quick Tests

```bash
# Test Login
curl -X POST http://localhost:8001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# Test Database
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db -c "SELECT 1;"

# Test Redis
docker exec -it yaman_redis redis-cli ping

# Check API Docs
curl http://localhost:8001/docs

# Test WebSocket
wscat -c ws://localhost:8004/ws/test
```

---

## ⚡ Development Workflow

```bash
# Terminal 1: Monitor Backend
docker-compose logs -f

# Terminal 2: Development
cd frontend/yaman_hybrid_flutter_app
flutter run -d chrome

# Terminal 3: Watch Tests
watch -n 2 'docker-compose ps'
```

---

## 🆘 Common Issues

| Issue | Solution |
|-------|----------|
| Port in use | `netstat -ano \| findstr :8001` then `taskkill /PID [PID] /F` |
| DB won't connect | `docker-compose down -v && docker-compose up postgres` |
| Build fails | `flutter clean && flutter pub get` |
| Can't find devices | `flutter devices` and `adb kill-server && adb start-server` |
| Code gen issues | `dart run build_runner build --delete-conflicting-outputs` |
| Permission denied | `docker-compose down` then restart with admin rights |

---

## 📊 File Locations

```
Project Root:
├── frontend/yaman_hybrid_flutter_app/
│   ├── lib/                    # Source code
│   ├── pubspec.yaml           # Dependencies
│   └── analysis_options.yaml  # Lint rules
├── backend/
│   ├── .env                   # Config
│   ├── docker-compose.yml     # Services
│   ├── services/              # Microservices
│   └── database/              # Schemas
└── database/                  # Init scripts
```

---

## 💾 Database Management

```bash
# Backup
docker exec yaman_postgres pg_dump -U yaman_user yaman_workshop_db > backup.sql

# Restore
docker exec -i yaman_postgres psql -U yaman_user yaman_workshop_db < backup.sql

# Query
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# Connection String
postgresql://yaman_user:yaman_password123@localhost:5433/yaman_workshop_db
```

---

## 🔍 Monitoring

```bash
# CPU/Memory
docker stats

# Network
docker network ls
docker network inspect yaman_network

# Volumes
docker volume ls
docker volume inspect yaman_postgres_data

# Running processes
docker ps -a
```

---

## 📝 Configuration Files

```bash
# Edit environment
nano backend/.env

# Edit Docker compose
nano backend/docker-compose.yml

# Edit Flutter pubspec
nano frontend/yaman_hybrid_flutter_app/pubspec.yaml

# Edit main app config
nano frontend/yaman_hybrid_flutter_app/lib/main.dart
```

---

## 🚀 Build for Production

```bash
# Web
flutter build web --release
# Output: build/web/

# Android APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/

# Android App Bundle
flutter build appbundle --release
# Output: build/app/outputs/bundle/

# iOS
flutter build ios --release
# Output: build/ios/iphoneos/
```

---

## 📱 Device Management

```bash
# List all devices
flutter devices

# List only Android devices
adb devices

# List only iOS devices (macOS)
instruments -s devices

# Start Android emulator
emulator -avd [emulator_name]

# Kill emulator
adb emu kill
```

---

## 🌐 Network Debugging

```bash
# Check if service is running
curl http://localhost:8001/

# Get API documentation
curl http://localhost:8001/docs

# Test authentication
curl -X POST http://localhost:8001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}'

# Monitor network traffic (macOS/Linux)
tcpdump -i any -n port 8001
```

---

## 🔐 Security Notes

```bash
# Change default password (in production)
# Edit: backend/services/user_management/

# Update SECRET_KEY
GENERATE NEW: openssl rand -hex 32

# Update database password
# Edit: backend/.env
# POSTGRES_PASSWORD=

# SSL certificates
# Place in: backend/nginx/ssl/
```

---

## 📈 Performance Tips

```bash
# Profile Flutter app
flutter run --profile

# Build for performance (iOS)
flutter build ios --release --split-debug-info

# Optimize images
flutter pub global run image_to_webp:convert

# Check performance
devtools  # Then navigate to Performance tab
```

---

## 📚 Documentation Links

- [Flutter Docs](https://flutter.dev/docs)
- [FastAPI Docs](https://fastapi.tiangolo.com)
- [Docker Docs](https://docs.docker.com)
- [PostgreSQL Docs](https://www.postgresql.org/docs)
- [Riverpod Docs](https://riverpod.dev)

---

## 💡 Pro Tips

1. **Use VS Code Terminal Split**: Run backend and frontend side-by-side
2. **Enable hot reload**: Saves time during development
3. **Use DevTools**: `flutter pub global run devtools`
4. **Monitor logs**: Keep `docker-compose logs -f` visible
5. **Commit frequently**: Use Git to track changes
6. **Test offline**: Toggle airplane mode for offline testing
7. **Use Profile mode**: For better performance diagnostics

---

## ✅ Health Check Script

```bash
#!/bin/bash
echo "🏥 System Health Check"

echo "✓ Docker services..."
docker-compose ps

echo "✓ Database..."
curl -s http://localhost:8001/health

echo "✓ Redis..."
docker exec -it yaman_redis redis-cli ping

echo "✓ APIs..."
for port in 8001 8002 8003 8004 8005 8006; do
  curl -s http://localhost:$port/health || echo "❌ Port $port"
done

echo "✓ Complete!"
```

---

## 🎯 Quick Decision Tree

```
Need to...?

→ Start Development
  └─ docker-compose up
  └─ flutter run -d chrome

→ Test Backend
  └─ curl http://localhost:8001/docs

→ Debug Issue
  └─ docker-compose logs -f
  └─ flutter logs

→ Deploy
  └─ flutter build web --release
  └─ docker build -t app:latest .

→ Reset Everything
  └─ docker-compose down -v
  └─ flutter clean
```

---

## 📞 Get Help

```bash
# Check system
flutter doctor -v

# See all errors
flutter analyze

# Get dependencies info
flutter pub outdated

# Check connectivity
ping localhost:8001

# View detailed logs
docker-compose logs --tail=100 user_management
```

---

**Last Updated**: 2025-01-14 | **Version**: 1.0 | **Status**: ✅ Production Ready

Print this page for quick reference! 📋