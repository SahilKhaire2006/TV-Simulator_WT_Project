@echo off
setlocal
title TV Broadcast Simulator - Startup
color 0A

echo.
echo  ============================================================
echo    TV Broadcast Simulator - Starting Everything
echo  ============================================================
echo.

set "ROOT=%~dp0"
set "MAVEN=%ROOT%.tools\apache-maven-3.9.6\bin\mvn.cmd"
set "CATALINA_HOME=%ROOT%.tools\apache-tomcat-10.1.20"
set "JAVA_HOME=C:\Program Files\Java\jdk-21"
set "FRONTEND=%ROOT%frontend-remote"

REM ── Step 1: Build WAR if missing ─────────────────────────────
if not exist "%ROOT%backend\target\tv-broadcast-simulator.war" (
    echo [1/4] WAR not found - building backend...
    cd /d "%ROOT%backend"
    call "%MAVEN%" clean package -DskipTests -q
    if %ERRORLEVEL% neq 0 (
        echo [ERROR] Build failed! Check Java and Maven installation.
        pause
        exit /b 1
    )
    echo [1/4] Build successful.
) else (
    echo [1/4] WAR already exists - skipping build.
)

REM ── Step 2: Deploy WAR to Tomcat ─────────────────────────────
echo [2/4] Deploying WAR to Tomcat...
copy /Y "%ROOT%backend\target\tv-broadcast-simulator.war" "%CATALINA_HOME%\webapps\tv-simulator.war" >nul
echo [2/4] WAR deployed to webapps\tv-simulator.war

REM ── Step 3: Kill any existing Tomcat on 8085 ─────────────────
netstat -ano | findstr /R ":8085 .*LISTENING" >nul
if %ERRORLEVEL% equ 0 (
    echo [3/4] Stopping existing Tomcat on port 8085...
    for /f "tokens=5" %%a in ('netstat -ano ^| findstr /R ":8085 .*LISTENING"') do (
        taskkill /PID %%a /F >nul 2>&1
    )
    timeout /t 3 /nobreak >nul
)

REM ── Step 4: Start Tomcat in background window ────────────────
echo [3/4] Starting Tomcat backend on port 8085...
start "Tomcat Backend - DO NOT CLOSE" cmd /c ""%CATALINA_HOME%\bin\catalina.bat" run"

REM ── Step 5: Start React frontend in background window ────────
echo [4/4] Starting React PWA Remote on port 5173...
start "React Remote - DO NOT CLOSE" cmd /k "cd /d "%FRONTEND%" && npm run dev"

REM ── Step 6: Wait for Tomcat to be ACTUALLY ready ─────────────
echo.
echo  Waiting for Tomcat to start... (this takes 20-30 seconds)
echo  Please wait, do NOT close any windows...
echo.

:WAIT_LOOP
timeout /t 3 /nobreak >nul
netstat -ano | findstr /R ":8085 .*LISTENING" >nul
if %ERRORLEVEL% neq 0 (
    echo  Still starting Tomcat...
    goto WAIT_LOOP
)

REM Extra 8 seconds for WAR to fully deploy after port opens
echo  Port 8085 is open - waiting for WAR deployment...
timeout /t 8 /nobreak >nul

REM ── Step 7: Open browsers ────────────────────────────────────
echo.
echo  Opening browsers...
start "" "http://localhost:8085/tv-simulator/"
timeout /t 2 /nobreak >nul
start "" "http://localhost:8085/tv-simulator/client-player.jsp"
timeout /t 1 /nobreak >nul
start "" "http://localhost:8085/tv-simulator/client-player.jsp"
timeout /t 1 /nobreak >nul
start "" "http://localhost:5173/"

echo.
echo  ============================================================
echo    ALL SERVERS RUNNING
echo.
echo    Admin Dashboard : http://localhost:8085/tv-simulator/
echo    TV Client       : http://localhost:8085/tv-simulator/client-player.jsp
echo    PWA Remote      : http://localhost:5173/
echo    Vercel Remote   : https://tv-simulator-wt-project-xiha.vercel.app
echo.
echo    Default Login   : admin / admin123
echo.
echo    DO NOT CLOSE the Tomcat or React windows!
echo  ============================================================
echo.
pause
