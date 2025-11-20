#Requires -Version 5.0
<#
.SYNOPSIS
Scan Dart codebase for Riverpod AsyncData/SharedPreferences type casting issues

.DESCRIPTION
This script searches for problematic patterns that could cause the error:
"'AsyncData<SharedPreferences>' is not a subtype of type 'SharedPreferences' in type cast"

.EXAMPLE
PS> .\scan-riverpod-asyncdata.ps1

#>

$ErrorActionPreference = "Continue"
$projectRoot = Get-Location
$libPath = Join-Path $projectRoot "frontend/yaman_hybrid_flutter_app/lib"

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "Riverpod AsyncData Issue Scanner" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check if lib directory exists
if (-not (Test-Path $libPath)) {
    Write-Host "ERROR: lib directory not found at: $libPath" -ForegroundColor Red
    exit 1
}

$issuesFound = 0

# Pattern 1: Direct cast to SharedPreferences
Write-Host "Searching for direct casts to SharedPreferences..." -ForegroundColor Yellow
$pattern1 = "as SharedPreferences"
$results = Get-ChildItem -Path $libPath -Recurse -Include "*.dart" -ErrorAction SilentlyContinue | 
    Select-String -Pattern $pattern1 -ErrorAction SilentlyContinue

if ($results) {
    Write-Host "FOUND $($results.Count) issue(s) - Direct SharedPreferences casts:" -ForegroundColor Red
    $results | ForEach-Object {
        Write-Host "   File: $($_.Filename)" -ForegroundColor Red
        Write-Host "   Line $($_.LineNumber): $($_.Line.Trim())" -ForegroundColor Red
        Write-Host ""
    }
    $issuesFound += $results.Count
} else {
    Write-Host "OK: No direct casts found" -ForegroundColor Green
}

Write-Host ""

# Pattern 2: watch(sharedPreferencesProvider) without .future
Write-Host "Searching for watch(sharedPreferencesProvider) without .future..." -ForegroundColor Yellow
$dartFiles = Get-ChildItem -Path $libPath -Recurse -Include "*.dart" -ErrorAction SilentlyContinue

$problematicLines = @()
foreach ($file in $dartFiles) {
    $content = Get-Content $file.FullName -Raw
    
    # Find matches of ref.watch(sharedPreferencesProvider)
    $matches = [regex]::Matches($content, 'ref\.watch\(sharedPreferencesProvider\)(?!\.future)')
    
    if ($matches.Count -gt 0) {
        # Get line numbers
        $lines = $content -split "`n"
        $lineNum = 1
        foreach ($line in $lines) {
            if ($line -match 'ref\.watch\(sharedPreferencesProvider\)(?!\.future)') {
                $problematicLines += @{
                    File = $file.FullName
                    Line = $lineNum
                    Content = $line.Trim()
                }
            }
            $lineNum++
        }
    }
}

if ($problematicLines.Count -gt 0) {
    Write-Host "FOUND $($problematicLines.Count) potential issue(s) - Missing .future suffix:" -ForegroundColor Red
    $problematicLines | ForEach-Object {
        Write-Host "   File: $($_.File)" -ForegroundColor Red
        Write-Host "   Line $($_.Line): $($_.Content)" -ForegroundColor Red
        Write-Host "   Suggestion: Add '.future' suffix or use .when()/.maybeWhen()" -ForegroundColor Yellow
        Write-Host ""
    }
    $issuesFound += $problematicLines.Count
} else {
    Write-Host "OK: No missing .future suffix patterns found" -ForegroundColor Green
}

Write-Host ""

# Pattern 3: Likely problematic type casting patterns
Write-Host "Searching for potential AsyncValue type casting issues..." -ForegroundColor Yellow
$typecastPatterns = @(
    "as AsyncValue",
    "as AsyncData",
    "as AsyncError",
    "as AsyncLoading"
)

$typecastIssues = @()
foreach ($pattern in $typecastPatterns) {
    $results = Get-ChildItem -Path $libPath -Recurse -Include "*.dart" -ErrorAction SilentlyContinue | 
        Select-String -Pattern $pattern -ErrorAction SilentlyContinue
    
    if ($results) {
        $results | ForEach-Object {
            $typecastIssues += @{
                File = $_.Filename
                Line = $_.LineNumber
                Content = $_.Line.Trim()
                Pattern = $pattern
            }
        }
    }
}

if ($typecastIssues.Count -gt 0) {
    Write-Host "WARNING: Found $($typecastIssues.Count) AsyncValue type casting pattern(s) - Review these:" -ForegroundColor Yellow
    $typecastIssues | ForEach-Object {
        Write-Host "   File: $($_.File)" -ForegroundColor Yellow
        Write-Host "   Line $($_.Line): $($_.Content)" -ForegroundColor Yellow
        Write-Host ""
    }
    $issuesFound += $typecastIssues.Count
} else {
    Write-Host "OK: No AsyncValue type casting patterns found" -ForegroundColor Green
}

Write-Host ""

# Summary
Write-Host "====================================" -ForegroundColor Cyan
if ($issuesFound -eq 0) {
    Write-Host "SUCCESS - No issues found!" -ForegroundColor Green
    Write-Host "Your Riverpod SharedPreferences usage appears correct." -ForegroundColor Green
} else {
    Write-Host "COMPLETE - $issuesFound issue(s) found!" -ForegroundColor Red
    Write-Host "Please review the issues above and fix them according to the guide." -ForegroundColor Red
}
Write-Host "====================================" -ForegroundColor Cyan

Write-Host ""
Write-Host "For more information, see: DIAGNOSTIC_ASYNCDATA_FIX.md" -ForegroundColor Cyan
Write-Host "Detailed guide: RIVERPOD_ASYNCDATA_FIX_GUIDE.md" -ForegroundColor Cyan

exit $issuesFound