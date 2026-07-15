@echo off
echo ========================================
echo   F1 Agent API Service
echo ========================================
echo.

REM Check if .env is configured
if not exist .env (
    echo [ERROR] .env file not found!
    echo Please create .env from .env template and set your API keys.
    pause
    exit /b 1
)

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found! Please install Python 3.10+
    pause
    exit /b 1
)

echo [1/2] Installing dependencies...
pip install -r requirements.txt -q
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install dependencies
    pause
    exit /b 1
)

echo [2/2] Starting F1 Agent API on http://localhost:8000
echo.
echo API Docs: http://localhost:8000/docs
echo Health:   http://localhost:8000/api/health
echo Chat:     POST http://localhost:8000/api/chat
echo.
python server.py

pause
