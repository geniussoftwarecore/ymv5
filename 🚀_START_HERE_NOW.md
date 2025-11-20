# 🚀 START HERE - Run Yaman Hybrid Locally

## ✅ Your System Status

✅ **PostgreSQL Database**: Running on `localhost:5433`  
✅ **Redis Cache**: Running on `localhost:6379`  
✅ **Backend Services**: Ready to deploy  
✅ **Flutter Frontend**: Ready to run  

---

## 🎯 Run Everything Now (3 Simple Steps)

### Step 1: Start the Backend Services

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend
docker-compose build
docker-compose up -d
```

**Wait 2-3 minutes** for services to fully start...

**Verify:**
```powershell
docker-compose ps
```

You should see all 10 containers running:
- postgres ✅
- redis ✅
- user_management ✅
- service_catalog ✅
- work_order_management ✅
- chat ✅
- ai_chatbot ✅
- reporting ✅
- notifications ✅
- api_gateway ✅

---

### Step 2: Test the APIs

Open in your browser:

```
http://localhost:8001/docs     ← User Management API
```

You should see the Swagger UI with all endpoints!

**Also try:**
- http://localhost:8002/docs
- http://localhost:8003/docs
- http://localhost:8004/docs
- http://localhost:8005/docs
- http://localhost:8006/docs
- http://localhost:8007/docs

---

### Step 3: Run the Flutter App

**In a NEW PowerShell window:**

```powershell
cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\frontend\yaman_hybrid_flutter_app

flutter pub get
flutter run

# Choose your platform when prompted:
# 1 = Chrome/Web (fastest)
# 2 = Android Emulator
# 3 = iOS Simulator
# 4 = Windows Desktop
```

---

## 🎉 YOU'RE DONE!

Your complete system is now running:

- ✅ 8 FastAPI microservices
- ✅ PostgreSQL database
- ✅ Redis cache
- ✅ Nginx API gateway
- ✅ Flutter frontend

---

##  Common Commands

### View Logs
```powershell
cd backend
docker-compose logs -f                    # All services
docker-compose logs -f user_management    # Specific service
```

### Stop Services
```powershell
docker-compose down
```

### Restart Everything
```powershell
docker-compose restart
```

### Access Database
```powershell
docker exec -it yaman_postgres psql -U yaman_user -d yaman_workshop_db
```

---

## 🆘 Issues?

### Services won't start?
```powershell
docker-compose logs -f
```
Look for errors in the logs.

### Port already in use?
```powershell
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### Docker won't start?
Make sure **Docker Desktop** is running!

---

## 📊 API Endpoints

| Service | Port | Documentation |
|---------|------|----------------|
| User Management | 8001 | http://localhost:8001/docs |
| Service Catalog | 8002 | http://localhost:8002/docs |
| Work Orders | 8003 | http://localhost:8003/docs |
| Chat | 8004 | http://localhost:8004/docs |
| AI Chatbot | 8005 | http://localhost:8005/docs |
| Reporting | 8006 | http://localhost:8006/docs |
| Notifications | 8007 | http://localhost:8007/docs |
| API Gateway | 80 | http://localhost/api |

---

## 📚 More Help

- Full setup guide: `RUN_LOCAL_SETUP.md`
- Docker guide: `README_DOCKER_SETUP.md`
- Quick start: `QUICK_START_DOCKER.md`

---

## 🎬 Quick Start Video (Steps)

1. Open PowerShell
2. Run: `cd d:\PROJECT\yemenheybridlast\v4\yaman_workshop_system_updated\backend`
3. Run: `docker-compose up -d --build`
4. Wait 2 minutes
5. Visit: http://localhost:8001/docs
6. 🎉 See the API docs!

---

**That's it! Your system is ready to go!** 🚀

See you in the APIs! 😎