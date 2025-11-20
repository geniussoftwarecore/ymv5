# 🚀 Complete Local Setup - Yaman Hybrid System

## ✅ What's Already Running

Your database and Redis are **ALREADY RUNNING AND HEALTHY**:

- ✅ PostgreSQL: `localhost:5433` (Container: `yaman_postgres`)
- ✅ Redis: `localhost:6379` (Container: `yaman_redis`)

## 🎯 Next Steps to Get Everything Running

### Option A: Run Backend Services with Docker (RECOMMENDED)

This is the fastest and most reliable way:

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend

# Build microservices (takes 5-10 minutes first time, then cached)
docker-compose build

# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

**Services will be available at:**
- User Management: http://localhost:8001/docs
- Service Catalog: http://localhost:8002/docs
- Work Orders: http://localhost:8003/docs
- Chat: http://localhost:8004/docs
- AI Chatbot: http://localhost:8005/docs
- Reporting: http://localhost:8006/docs
- Notifications: http://localhost:8007/docs

---

### Option B: Run Frontend (Flutter)

```powershell
# Terminal 1 - Backend is running (from Option A)

# Terminal 2 - Start Flutter
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app

flutter pub get
flutter run

# Choose your platform:
# 1 = Chrome (Web)
# 2 = Android Emulator
# 3 = iOS Simulator
# 4 = Windows Desktop
```

---

### Option C: View Database

```powershell
# Connect to PostgreSQL
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db

# List tables
\dt

# Query users
SELECT * FROM auth.users;

# Exit
\q
```

---

### Option D: Stop Everything

```powershell
# From backend directory:
docker-compose down

# To also remove volumes (WARNING: deletes data):
docker-compose down -v
```

---

## 🔧 Troubleshooting

### "Cannot connect to Docker daemon"
- Make sure Docker Desktop is running

### "Port 8001 already in use"
```powershell
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### "Services keep restarting"
```powershell
docker-compose logs -f user_management
# Check the error and fix it
```

### "Database connection refused"
```powershell
docker-compose ps  # Verify yaman_postgres is running

# If not, start just the DB:
docker-compose up -d postgres redis
```

---

## 📊 Current Status

| Component | Status | Location |
|-----------|--------|----------|
| PostgreSQL | ✅ Running | localhost:5433 |
| Redis | ✅ Running | localhost:6379 |
| Backend Services | ⏳ Ready to start | Docker |
| Frontend | ✅ Ready to run | Flutter |

---

## 🎓 Tips for Development

### Watch logs in real-time:
```powershell
docker-compose logs -f
```

### Watch specific service:
```powershell
docker-compose logs -f user_management
```

### Restart a service:
```powershell
docker-compose restart user_management
```

### Run one-off command:
```powershell
docker-compose exec user_management bash
```

### Remove containers but keep data:
```powershell
docker-compose down
```

### Full cleanup (WARNING: deletes everything):
```powershell
docker-compose down -v
```

---

##  Next - What to Do Now

1. **Start the backend:**
   ```powershell
   cd backend
   docker-compose build    # Takes 5-10 min first time
   docker-compose up -d
   ```

2. **Wait for services to start** (check with `docker-compose ps`)

3. **Test API:**
   - Open http://localhost:8001/docs in browser

4. **Run Flutter:**
   ```powershell
   cd frontend/yaman_hybrid_flutter_app
   flutter run
   ```

5. **Start developing!**

---

**Questions?** Check the Docker logs: `docker-compose logs -f`