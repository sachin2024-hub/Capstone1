@echo off
rem CDRRMO office PC: backend + dashboard. Does not change the mobile app link.
start "CDRRMO Backend" /d "%~dp0backend" cmd /k npm start
start "CDRRMO Dashboard" "%~dp0START-FRONTEND.bat"
