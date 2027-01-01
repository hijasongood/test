@echo off
if "%~1"=="min" goto :worker

rem ===== Settings =====
rem DEBUG=1: skip the 12:20 check, run everything 2 minutes from now, do NOT shut down
rem DEBUG=0: normal mode (12:20, real shutdown)
set DEBUG=0
set FS_DELAY=30
set "LOG=%temp%\yt_debug.log"

rem ===== Stage 1: compute target time and launch =====
set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)

if "%DEBUG%"=="1" (set /a closeAt=now+120) else (set /a closeAt=12*3600+20*60)
if not "%DEBUG%"=="1" if %now% GEQ %closeAt% goto :past

rem Format the target time as HH:MM:SS for the userscript
set /a sh=closeAt/3600
set /a sm=(closeAt%%3600)/60
set /a ss=closeAt%%60
if %sh% LSS 10 set sh=0%sh%
if %sm% LSS 10 set sm=0%sm%
if %ss% LSS 10 set ss=0%ss%
set "SHUT=%sh%:%sm%:%ss%"

echo [%date% %time%] stage1 DEBUG=%DEBUG% time=%time% now=%now% closeAt=%closeAt% shut=%SHUT% >> "%LOG%"
echo DEBUG=%DEBUG%  now=%now%  closeAt=%closeAt%  target=%SHUT%
echo Log file: %LOG%

rem Clear old cancel flag and any leftover shutdown schedule
del "%temp%\yt_cancel.flag" >nul 2>&1
shutdown /a >nul 2>&1

rem Start the background worker (visible in DEBUG mode, minimized otherwise)
if "%DEBUG%"=="1" start "YTAutoShutdown" "%~f0" min %closeAt% %DEBUG%
if not "%DEBUG%"=="1" start "YTAutoShutdown" /min "%~f0" min %closeAt% %DEBUG%
echo [%time%] worker start errorlevel=%errorlevel% >> "%LOG%"
echo Worker start errorlevel=%errorlevel%

rem Open YouTube
start "" chrome "https://www.youtube.com/?autoresume=1&shut=%SHUT%"
echo [%time%] chrome start errorlevel=%errorlevel% >> "%LOG%"

rem Auto fullscreen: wait, activate the YouTube window, send F
set "PSCMD=Start-Sleep %FS_DELAY%; $s=New-Object -ComObject WScript.Shell; for($i=0;$i -lt 10;$i++){ $p=Get-Process chrome -ErrorAction SilentlyContinue | Where-Object {$_.MainWindowTitle -like '*YouTube*'} | Select-Object -First 1; if($p){ break }; Start-Sleep 2 }; if($p -and $s.AppActivate($p.Id)){ Start-Sleep -Milliseconds 800; $s.SendKeys('f'); Write-Host 'Sent F to:' $p.MainWindowTitle } else { Write-Host 'YouTube window not found or could not be activated' }"
if "%DEBUG%"=="1" start "" powershell -nop -NoExit -c "%PSCMD%"
if not "%DEBUG%"=="1" start "" /min powershell -nop -WindowStyle Hidden -c "%PSCMD%"
echo [%time%] powershell start errorlevel=%errorlevel% >> "%LOG%"

echo.
echo At the target time: pause video -^> wait 5s -^> close Chrome -^> shutdown.
if "%DEBUG%"=="1" echo DEBUG MODE: shutdown will be skipped.
echo Run the cancel bat to cancel.
if "%DEBUG%"=="1" pause
if not "%DEBUG%"=="1" timeout /t 5 >nul
exit /b

:past
echo It is already past 12:20. Nothing started.
pause
exit /b

rem ===== Stage 2: background worker =====
:worker
title YTAutoShutdown
set "closeAt=%~2"
set "DEBUG=%~3"
set "LOG=%temp%\yt_debug.log"
set /a lateLimit=closeAt+300
echo [%time%] worker started closeAt=%closeAt% DEBUG=%DEBUG% >> "%LOG%"
echo Worker started. Target = %closeAt% seconds of the day.

:wait
if exist "%temp%\yt_cancel.flag" goto :cancelled
set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)
if %now% GTR %lateLimit% goto :toolate
if %now% GEQ %closeAt% goto :fire
set /a remain=closeAt-now
title YTAutoShutdown - %remain%s left
if "%DEBUG%"=="1" echo %time%  %remain%s left
timeout /t 5 /nobreak >nul
goto :wait

:fire
echo [%time%] fire >> "%LOG%"
echo Target time reached. Waiting 5 seconds for the video to pause...
timeout /t 5 /nobreak >nul
if exist "%temp%\yt_cancel.flag" goto :cancelled

echo [%time%] closing chrome >> "%LOG%"
taskkill /im chrome.exe >nul 2>&1
echo [%time%] taskkill errorlevel=%errorlevel% >> "%LOG%"

if "%DEBUG%"=="1" goto :debugend
shutdown /s /t 5 /c "Scheduled shutdown"
exit

:debugend
echo.
echo DEBUG MODE: Chrome closed, shutdown skipped.
echo [%time%] debug end, shutdown skipped >> "%LOG%"
pause
exit

:toolate
echo [%time%] too late, giving up >> "%LOG%"
echo Too late (more than 5 minutes past the target). Giving up.
if "%DEBUG%"=="1" pause
exit

:cancelled
echo [%time%] cancelled >> "%LOG%"
echo Cancelled.
if "%DEBUG%"=="1" pause
exit