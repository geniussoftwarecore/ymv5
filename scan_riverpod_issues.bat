@echo off
REM Script to scan for Riverpod AsyncData/SharedPreferences issues
echo Scanning for Riverpod AsyncData SharedPreferences issues...
echo.

cd /d "frontend\yaman_hybrid_flutter_app"

echo ========================================
echo Searching for direct casts to SharedPreferences
echo ========================================
findstr /R /S "as SharedPreferences" lib\*.dart
if %ERRORLEVEL% NEQ 0 (
    echo [OK] No direct SharedPreferences casts found
) else (
    echo [WARNING] Found potential issue
)
echo.

echo ========================================
echo Searching for missing .future suffix
echo ========================================
findstr /R /S "watch(sharedPreferencesProvider)" lib\*.dart
echo [Check the results above]
echo.

echo ========================================
echo Running Flutter Analyze
echo ========================================
flutter analyze --no-hints 2>&1 | findstr /R "error|Error|AsyncData|SharedPreferences"
if %ERRORLEVEL% EQ 0 (
    echo [Errors found - see above]
) else (
    echo [OK] No specific errors found
)
echo.

echo ========================================
echo Scan complete. Check RIVERPOD_ASYNCDATA_FIX_GUIDE.md
echo ========================================
pause