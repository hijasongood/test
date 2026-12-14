@echo off
if "%~1"=="min" goto :worker

rem ===== 階段一：計算、排定關機、顯示結果（可見視窗）=====
set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)
set /a closeAt=12*3600+20*60
set /a waitSec=closeAt-now

if %waitSec% LEQ 0 (
    echo It is already past 12:20. Nothing scheduled.
    pause
    exit /b
)

set /a shutWait=waitSec+60
shutdown /a >nul 2>&1
shutdown /s /t %shutWait% /c "Scheduled shutdown at 12:21"
if errorlevel 1 (
    echo.
    echo [FAILED] Shutdown was NOT scheduled. Chrome will not be opened.
    pause
    exit /b
)

set /a mins=shutWait/60
echo.
echo [OK] Shutdown scheduled at 12:21 (in about %mins% minutes).
echo      Chrome will be closed at 12:20.
echo      Run the cancel bat to cancel.

start "" chrome "https://www.youtube.com/?autoresume=1&shut=12:21"
rem 如果你有加「自動全螢幕」的 powershell 那一行，請貼在這裡（chrome 那行的下面）
rem 選用：全自動全螢幕（以系統層級送出 f 鍵，瀏覽器視為真實按鍵）
start "" /b powershell -nop -c "$s=New-Object -ComObject WScript.Shell; Start-Sleep 10; if($s.AppActivate('YouTube')){ Start-Sleep 1; $s.SendKeys('f') }"

start "YTAutoShutdown" /min cmd /c ""%~f0" min %waitSec%"
timeout /t 5 >nul
exit /b

rem ===== 階段二：背景等待 12:20 後關閉 Chrome =====
:worker
title YTAutoShutdown
timeout /t %2 /nobreak >nul
taskkill /im chrome.exe >nul 2>&1
exit
