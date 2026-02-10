@echo off
title Buckshot Roulette Accessibility Mod Installer
echo ============================================
echo  Buckshot Roulette Accessibility Mod
echo  Delta Patch Installer
echo ============================================
echo.

:: Check if running from correct location
if not exist "%~dp0xdelta3-3.1.0-x86_64.exe" (
    echo ERROR: xdelta3 not found. Make sure all files are extracted.
    pause
    exit /b 1
)

if not exist "%~dp0accessibility.patch" (
    echo ERROR: accessibility.patch not found.
    pause
    exit /b 1
)

:: Find game
set "GAME_PATH="
if exist "C:\Program Files (x86)\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe" (
    set "GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows"
)
if exist "C:\Program Files\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe" (
    set "GAME_PATH=C:\Program Files\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows"
)
if exist "D:\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe" (
    set "GAME_PATH=D:\Steam\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows"
)
if exist "D:\SteamLibrary\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows\Buckshot Roulette.exe" (
    set "GAME_PATH=D:\SteamLibrary\steamapps\common\Buckshot Roulette\Buckshot Roulette_windows"
)

if "%GAME_PATH%"=="" (
    echo Could not find Buckshot Roulette automatically.
    echo.
    echo Please drag and drop "Buckshot Roulette.exe" here:
    set /p GAME_EXE=
    for %%I in ("%GAME_EXE%") do set "GAME_PATH=%%~dpI"
)

echo Found game at: %GAME_PATH%
echo.

:: Create backup
if not exist "%GAME_PATH%\Buckshot Roulette_BACKUP.exe" (
    echo Creating backup...
    copy "%GAME_PATH%\Buckshot Roulette.exe" "%GAME_PATH%\Buckshot Roulette_BACKUP.exe"
    echo Backup created.
) else (
    echo Backup already exists.
)
echo.

:: Apply patch
echo Applying accessibility patch...
echo This may take a minute...
"%~dp0xdelta3-3.1.0-x86_64.exe" -d -f -s "%GAME_PATH%\Buckshot Roulette_BACKUP.exe" "%~dp0accessibility.patch" "%GAME_PATH%\Buckshot Roulette.exe"

if errorlevel 1 (
    echo.
    echo ERROR: Patch failed. Make sure you have the correct game version.
    echo Try verifying game files through Steam and running again.
    pause
    exit /b 1
)

:: Copy override.cfg
echo Copying TTS config...
copy "%~dp0override.cfg" "%GAME_PATH%\override.cfg" >nul

echo.
echo ============================================
echo  Installation Complete!
echo ============================================
echo.
echo Launch the game normally. You should hear
echo "Accessibility enabled" after startup.
echo.
echo Shortcuts: F1=Status, F2=Repeat, F3=Toggle
echo.
echo To restore original: rename BACKUP.exe
echo.
pause
