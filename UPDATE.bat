@echo off
setlocal
title My Truck Simulator - Update

cd /d "%~dp0"
echo ==========================================
echo       MY TRUCK SIMULATOR - UPDATER
echo ==========================================
echo.
echo Downloading the latest version from GitHub...

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Stop'; $root = Split-Path -Parent '%~f0'; $temp = Join-Path $env:TEMP ('MyTruckSimulator-' + [guid]::NewGuid().ToString()); $zip = Join-Path $temp 'latest.zip'; $extract = Join-Path $temp 'extract'; $source = Join-Path $extract 'My-Truck-Simulator-main\ROADLIFE'; $target = Join-Path $root 'ROADLIFE'; $backup = Join-Path $root ('ROADLIFE_backup_' + (Get-Date -Format 'yyyyMMdd_HHmmss')); try { New-Item -ItemType Directory -Path $temp -Force | Out-Null; Invoke-WebRequest -Uri 'https://github.com/Squenzzex/My-Truck-Simulator/archive/refs/heads/main.zip' -OutFile $zip; Expand-Archive -LiteralPath $zip -DestinationPath $extract -Force; if (-not (Test-Path (Join-Path $source 'project.godot'))) { throw 'The downloaded archive does not contain ROADLIFE/project.godot.' }; if (Test-Path $target) { Move-Item -LiteralPath $target -Destination $backup }; try { Copy-Item -LiteralPath $source -Destination $target -Recurse -Force } catch { if (Test-Path $target) { Remove-Item -LiteralPath $target -Recurse -Force -ErrorAction SilentlyContinue }; if (Test-Path $backup) { Move-Item -LiteralPath $backup -Destination $target }; throw }; if (Test-Path $backup) { Remove-Item -LiteralPath $backup -Recurse -Force -ErrorAction SilentlyContinue }; Write-Host ''; Write-Host 'Update completed successfully.' -ForegroundColor Green; Write-Host 'Your Godot user:// saves are stored separately and are not touched.'; } finally { if (Test-Path $temp) { Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue } }"
if errorlevel 1 (
    echo.
    echo Update failed. Check your internet connection and try again.
) else (
    echo.
    echo My Truck Simulator is up to date.
)
echo.
pause
