@echo off
REM ============================================================================
REM 🚀 سكريبت بسيط لتشغيل المشروع محليًا على Windows
REM ============================================================================

setlocal enabledelayedexpansion

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║  🚀 نظام إدارة ورش يمن الهجين - تشغيل محلي               ║
echo ║     Yaman Hybrid Workshop Management System              ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

REM التحقق من Docker
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ خطأ: Docker غير مثبت
    echo.
    echo الحل:
    echo 1. قم بتحميل Docker Desktop من: https://www.docker.com/products/docker-desktop/
    echo 2. أعد تشغيل الكمبيوتر بعد التثبيت
    echo 3. أعد تشغيل هذا السكريبت
    echo.
    pause
    exit /b 1
)

echo ✓ Docker متاح
echo.

echo اختر الخيار:
echo.
echo 1. تشغيل كامل (Backend + Flutter)
echo 2. تشغيل Backend فقط
echo 3. تشغيل Flutter فقط
echo 4. إيقاف الخدمات
echo 5. حذف البيانات والبدء من جديد
echo.

set /p choice="أدخل رقم الخيار (1-5): "

if "%choice%"=="1" (
    echo.
    echo 🚀 بدء التشغيل الكامل...
    echo.
    powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1
    goto :end
)

if "%choice%"=="2" (
    echo.
    echo 🚀 بدء Backend فقط...
    echo.
    powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -SkipFlutter
    goto :end
)

if "%choice%"=="3" (
    echo.
    echo 🚀 بدء Flutter فقط...
    echo.
    powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -SkipBackend
    goto :end
)

if "%choice%"=="4" (
    echo.
    echo ⛔ إيقاف الخدمات...
    echo.
    powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -StopOnly
    goto :end
)

if "%choice%"=="5" (
    echo.
    echo 🔄 حذف البيانات والبدء من جديد...
    echo.
    powershell -ExecutionPolicy Bypass -File RUN_PROJECT_WINDOWS.ps1 -CleanStart
    goto :end
)

echo ❌ خيار غير صحيح
pause
exit /b 1

:end
echo.
pause