# Flutter Theatre Booking App Launcher
# This script helps locate and run Flutter

Write-Host "=== Theatre Booking App Launcher ===" -ForegroundColor Cyan
Write-Host ""

# Check if Flutter is in PATH
$flutterPath = Get-Command flutter -ErrorAction SilentlyContinue

if ($flutterPath) {
    Write-Host "✓ Flutter found at: $($flutterPath.Source)" -ForegroundColor Green
    $flutterCmd = "flutter"
} else {
    Write-Host "✗ Flutter not found in PATH" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Searching for Flutter in common locations..." -ForegroundColor Yellow
    
    # Common Flutter installation paths
    $commonPaths = @(
        "$env:LOCALAPPDATA\flutter\bin\flutter.bat",
        "C:\flutter\bin\flutter.bat",
        "C:\src\flutter\bin\flutter.bat",
        "$env:USERPROFILE\flutter\bin\flutter.bat",
        "$env:USERPROFILE\AppData\Local\flutter\bin\flutter.bat"
    )
    
    $found = $false
    foreach ($path in $commonPaths) {
        if (Test-Path $path) {
            Write-Host "✓ Found Flutter at: $path" -ForegroundColor Green
            $flutterCmd = $path
            $found = $true
            break
        }
    }
    
    if (-not $found) {
        Write-Host ""
        Write-Host "Flutter not found. Please:" -ForegroundColor Red
        Write-Host "1. Install Flutter from: https://docs.flutter.dev/get-started/install/windows" -ForegroundColor Yellow
        Write-Host "2. Or provide the Flutter path when prompted" -ForegroundColor Yellow
        Write-Host ""
        $customPath = Read-Host "Enter Flutter path (or press Enter to exit)"
        if ($customPath -and (Test-Path "$customPath\bin\flutter.bat")) {
            $flutterCmd = "$customPath\bin\flutter.bat"
            $found = $true
        } else {
            Write-Host "Invalid path. Exiting." -ForegroundColor Red
            exit 1
        }
    }
}

Write-Host ""
Write-Host "Navigating to project directory..." -ForegroundColor Cyan
Set-Location "D:\Booking App-Flutter"

Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Cyan
& $flutterCmd pub get

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error installing dependencies!" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Launching app on Chrome..." -ForegroundColor Cyan
Write-Host "The app will open in your default browser." -ForegroundColor Yellow
Write-Host ""

& $flutterCmd run -d chrome

