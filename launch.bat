@echo off
echo === Theatre Booking App Launcher ===
echo.

cd /d "D:\Booking App-Flutter"

REM Check if Flutter is available
where flutter >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Flutter found in PATH
    goto :run
)

REM Try common Flutter paths
if exist "%LOCALAPPDATA%\flutter\bin\flutter.bat" (
    set FLUTTER_CMD=%LOCALAPPDATA%\flutter\bin\flutter.bat
    echo Found Flutter at: %FLUTTER_CMD%
    goto :run
)

if exist "C:\flutter\bin\flutter.bat" (
    set FLUTTER_CMD=C:\flutter\bin\flutter.bat
    echo Found Flutter at: %FLUTTER_CMD%
    goto :run
)

if exist "C:\src\flutter\bin\flutter.bat" (
    set FLUTTER_CMD=C:\src\flutter\bin\flutter.bat
    echo Found Flutter at: %FLUTTER_CMD%
    goto :run
)

echo.
echo ERROR: Flutter not found!
echo.
echo Please install Flutter from: https://docs.flutter.dev/get-started/install/windows
echo Or provide the Flutter installation path.
echo.
pause
exit /b 1

:run
if defined FLUTTER_CMD (
    set FLUTTER=%FLUTTER_CMD%
) else (
    set FLUTTER=flutter
)

echo.
echo Installing dependencies...
%FLUTTER% pub get

if %ERRORLEVEL% NEQ 0 (
    echo Error installing dependencies!
    pause
    exit /b 1
)

echo.
echo Launching app on Chrome...
echo.
%FLUTTER% run -d chrome

pause

