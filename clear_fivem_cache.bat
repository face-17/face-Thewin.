@echo off
title Face / Thewin — FiveM Cache Cleaner 🗑️
color 0b
echo ===================================================
echo     Face / Thewin — FiveM Cache Cleaner
echo ===================================================
echo.
echo [1/3] Closing FiveM if it is running...
taskkill /f /im FiveM.exe >nul 2>&1
timeout /t 1 /nobreak >nul

set "fivem_path=%localappdata%\FiveM\FiveM.app"

if not exist "%fivem_path%" (
    echo [!] FiveM app folder not found at:
    echo %fivem_path%
    echo Please make sure FiveM is installed in your local appdata.
    echo.
    pause
    exit /b
)

echo.
echo [2/3] Cleaning cache and log folders...
if exist "%fivem_path%\cache\Browser" (
    rmdir /s /q "%fivem_path%\cache\Browser"
    echo - Browser cache removed
)
if exist "%fivem_path%\cache\SubProcess" (
    rmdir /s /q "%fivem_path%\cache\SubProcess"
    echo - SubProcess cache removed
)
if exist "%fivem_path%\cache\priv" (
    rmdir /s /q "%fivem_path%\cache\priv"
    echo - Priv cache removed
)
if exist "%fivem_path%\cache\servers" (
    rmdir /s /q "%fivem_path%\cache\servers"
    echo - Servers cache removed
)
if exist "%fivem_path%\data\cache" (
    rmdir /s /q "%fivem_path%\data\cache"
    echo - Data cache removed
)
if exist "%fivem_path%\data\server-cache" (
    rmdir /s /q "%fivem_path%\data\server-cache"
    echo - Server cache removed
)
if exist "%fivem_path%\data\server-cache-priv" (
    rmdir /s /q "%fivem_path%\data\server-cache-priv"
    echo - Server-priv cache removed
)
if exist "%fivem_path%\logs" (
    rmdir /s /q "%fivem_path%\logs"
    echo - Logs folder cleared
)
if exist "%fivem_path%\crashes" (
    rmdir /s /q "%fivem_path%\crashes"
    echo - Crash dumps cleared
)

echo.
echo [3/3] Done! Optimization complete.
echo.
echo ===================================================
echo     FiveM Cache Cleaned Successfully! ✨
echo ===================================================
echo.
pause
