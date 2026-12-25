@echo off
chcp 65001 >nul
where godot >nul 2>nul
if %errorlevel%==0 (
  godot --path "%~dp0" --editor
  exit /b
)
where godot4 >nul 2>nul
if %errorlevel%==0 (
  godot4 --path "%~dp0" --editor
  exit /b
)
echo Godot 4 не найден. Установи Godot Engine 4.x Standard и открой project.godot.
pause
