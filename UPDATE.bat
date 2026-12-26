@echo off
setlocal
title My Truck Simulator - Update

cd /d "%~dp0"
echo ==========================================
echo       MY TRUCK SIMULATOR - UPDATER
echo ==========================================
echo.

where git >nul 2>nul
if errorlevel 1 (
    echo Git was not found in PATH.
    echo Open Git Bash in this folder and run: git pull --ff-only origin main
    echo.
    pause
    exit /b 1
)

echo Checking for updates...
git -C "%~dp0" pull --ff-only origin main
if errorlevel 1 (
    echo.
    echo Update could not be completed.
    echo If you have local changes, save or commit them before updating.
    echo No local changes have been discarded.
    echo.
    pause
    exit /b 1
)

echo.
echo My Truck Simulator is up to date.
echo.
git -C "%~dp0" status --short
pause
