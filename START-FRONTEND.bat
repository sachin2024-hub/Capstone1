@echo off
title CDRRMO Frontend (Dashboard)
cd /d "%~dp0frontend\rapidrescue"
echo.
echo  CDRRMO - Starting the admin dashboard...
echo  Keep this window open while using the dashboard.
echo  The browser opens by itself. To stop, press Ctrl+C.
echo  The backend must also be running (START-CDRRMO.bat).
echo.
if not exist "node_modules\" (
    echo  First run: installing packages, please wait...
    call npm install
)
call npm run dev -- --open
pause
