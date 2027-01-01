@echo off
chcp 65001 >nul

set "SCRIPT_DIR=%~dp0"

rem Detect the Play.bat worker by command line (works in Windows Terminal and conhost)
powershell -nop -c "if (Get-CimInstance Win32_Process -Filter \"Name='cmd.exe'\" | Where-Object { $_.CommandLine -match 'Play\.bat\W+min\b' }) { exit 0 } else { exit 1 }"
if not errorlevel 1 (
    start "" chrome "https://www.youtube.com/?autoresume=1&shut=12:20"
    exit /b
)

call "%SCRIPT_DIR%Cast.bat"

call "%SCRIPT_DIR%Play.bat"