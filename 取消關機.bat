@echo off
shutdown /a
taskkill /fi "windowtitle eq YTAutoShutdown" /im cmd.exe /f >nul 2>&1
echo Cancelled.
timeout /t 2 >nul
