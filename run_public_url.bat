@echo off
title MediPilot - Public Cloudflare Link
cd /d "%~dp0"

echo ================================================================
echo           MediPilot Healthcare Copilot - Public URL
echo ================================================================
echo.

if not exist "cloudflared.exe" (
    echo [*] Downloading Cloudflare runner...
    .venv\Scripts\python.exe -c "import urllib.request; urllib.request.urlretrieve('https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe', 'cloudflared.exe')"
)

echo [*] Starting Backend Server in background...
start "MediPilot Backend" cmd /k "cd /d "%~dp0" && title MediPilot Backend && .venv\Scripts\python.exe app_free.py"
timeout /t 3 >nul

echo [*] Generating your secure public HTTPS URL...
echo ================================================================
cloudflared.exe tunnel --url http://127.0.0.1:8080
