@echo off
setlocal EnableExtensions

:: ============================================================
:: Antigravity Proxy Launcher (No TUN Required)
:: ============================================================
:: Edit AG_PORT to match your local VPN/proxy HTTP port
:: (e.g. Clash: 7890, v2rayN: 10809, Sing-box: 2080)
:: ============================================================

set "AG_PORT=7890"
set "AG_PROXY=http://127.0.0.1:%AG_PORT%"
set "AG_APP=%LOCALAPPDATA%\Programs\antigravity"

:: --- 1. Check if Antigravity.exe exists ---
if not exist "%AG_APP%\Antigravity.exe" (
    echo [ERROR] Antigravity.exe not found at:
    echo         %AG_APP%\Antigravity.exe
    echo         Please update AG_APP in this script to your install path.
    pause
    exit /b 1
)

:: --- 2. Check if local proxy port is listening ---
netstat -ano | findstr /R /C:":%AG_PORT% .*LISTENING" >nul 2>&1
if errorlevel 1 (
    echo [WARN] Local proxy port 127.0.0.1:%AG_PORT% is not listening.
    echo        Please start your VPN/proxy client first, or update AG_PORT.
    pause
    exit /b 1
)

:: --- 3. Inject process-scoped proxy environment variables (for Go backend) ---
set "HTTP_PROXY=%AG_PROXY%"
set "HTTPS_PROXY=%AG_PROXY%"
set "ALL_PROXY=%AG_PROXY%"
set "NO_PROXY=localhost,127.0.0.1,::1,0.0.0.0"

:: --- 4. Launch Antigravity with Chromium proxy flags ---
cd /d "%AG_APP%"
start "" "%AG_APP%\Antigravity.exe" "--proxy-server=%AG_PROXY%" "--proxy-bypass-list=localhost;127.0.0.1;::1"

exit /b 0
