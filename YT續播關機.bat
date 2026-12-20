@echo off
if "%~1"=="min" goto :worker

rem ===== 設定：開啟 YouTube 後幾秒再送出 f 鍵進入全螢幕 =====
set FS_DELAY=15

rem ===== 階段一：檢查時間並啟動（可見視窗）=====
set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)
set /a closeAt=12*3600+20*60

if %now% GEQ %closeAt% (
    echo It is already past 12:20. Nothing started.
    pause
    exit /b
)

rem 清掉舊的取消旗標與殘留的關機排程
del "%temp%\yt_cancel.flag" >nul 2>&1
shutdown /a >nul 2>&1

rem 先啟動背景等待視窗，再開啟 YouTube
start "YTAutoShutdown" /min cmd /c ""%~f0" min
start "" chrome "https://www.youtube.com/?autoresume=1&shut=12:20"

rem 自動全螢幕：隱藏的 PowerShell 等待後，切到 YouTube 視窗再送出 f 鍵
start "" /min powershell -nop -WindowStyle Hidden -c "Start-Sleep %FS_DELAY%; $s=New-Object -ComObject WScript.Shell; if($s.AppActivate('YouTube')){ Start-Sleep -Milliseconds 800; $s.SendKeys('f') }"

echo.
echo [OK] At 12:20: pause video -^> wait 5s -^> close Chrome -^> shutdown.
echo      Run the cancel bat to cancel.
timeout /t 5 >nul
exit /b

rem ===== 階段二：背景等待 12:20，然後執行收尾流程 =====
:worker
title YTAutoShutdown
set /a closeAt=12*3600+20*60
set /a lateLimit=closeAt+300

:wait
if exist "%temp%\yt_cancel.flag" exit
set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)
rem 超過 12:25（例如電腦睡眠後才醒來）就放棄，避免隔天誤關機
if %now% GTR %lateLimit% exit
if %now% GEQ %closeAt% goto :fire
timeout /t 5 /nobreak >nul
goto :wait

:fire
rem 1. 切到 YouTube 視窗，送出 k 暫停影片
powershell -nop -c "$s=New-Object -ComObject WScript.Shell; if($s.AppActivate('YouTube')){ Start-Sleep -Milliseconds 800; $s.SendKeys('k') }"

rem 2. 等 5 秒
timeout /t 5 /nobreak >nul
if exist "%temp%\yt_cancel.flag" exit

rem 3. 關閉 Chrome
taskkill /im chrome.exe >nul 2>&1

rem 4. 5 秒後關機
shutdown /s /t 5 /c "Scheduled shutdown"
exit
