@echo off
setlocal
echo ============================================================
echo   TV Broadcast Simulator - Start Everything
echo ============================================================
echo.

REM ── Step 1: Build backend if WAR is missing ──────────────────
if not exist "%~dp0backend\target\tv-broadcast-simulator.war" (
    echo [1/4] WAR not found - building backend first...
    call "%~dp0build-backend.bat"
) else (
    echo [1/4] WAR already built - skipping build.
)

REM ── Step 2: Start Tomcat backend ─────────────────────────────
echo [2/4] Starting Tomcat backend on port 8085...
start "Tomcat Backend - Port 8085" cmd /k call "%~dp0run-backend.bat"

REM ── Step 3: Start React frontend ─────────────────────────────
echo [3/4] Starting React PWA Remote on port 5173...
timeout /t 3 /nobreak >nul
start "React Remote - Port 5173" cmd /k call "%~dp0run-frontend.bat"

REM ── Step 4: Wait and open browsers ───────────────────────────
echo [4/4] Waiting 15 seconds for servers to start...
timeout /t 15 /nobreak >nul

echo.
echo Opening browsers...
start http://localhost:8085/tv-simulator/
start http://localhost:8085/tv-simulator/client-player.jsp
start http://localhost:8085/tv-simulator/client-player.jsp
start http://localhost:5173/

echo.
echo ============================================================
echo   ALL SERVERS RUNNING
echo   Admin Dashboard :  http://localhost:8085/tv-simulator/
echo   TV Client (x2)  :  http://localhost:8085/tv-simulator/client-player.jsp
echo   PWA Remote      :  http://localhost:5173/
echo   Default login   :  admin / admin123
echo ============================================================
pause
