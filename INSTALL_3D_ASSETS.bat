@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0INSTALL_3D_ASSETS.ps1"
if errorlevel 1 (
  echo.
  echo Asset installation failed. The previous working files were not intentionally removed.
  pause
  exit /b 1
)
echo.
pause
