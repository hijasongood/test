@echo off
rem ===== 階段一：計算秒數並檢查（可見視窗）=====
if "%~1"=="min" goto :worker

set "t=%time: =0%"
set /a now=(1%t:~0,2%-100)*3600+(1%t:~3,2%-100)*60+(1%t:~6,2%-100)
set /a closeAt=12*3600+20*60
set /a waitSec=closeAt-now

if %waitSec% LEQ 0 (
    echo It is already past 12:20. Nothing scheduled.
    pause
    exit /b
)

rem 以最小化視窗重新執行自己，並把等待秒數傳進去
start "YTAutoShutdown" /min cmd /c ""%~f0" min %waitSec%"
exit /b

rem ===== 階段二：背景工作（最小化視窗）=====
:worker
title YTAutoShutdown
set /a shutWait=%2+60

rem 先清掉任何已排定的關機，再排定 12:21 關機
shutdown /a >nul 2>&1
shutdown /s /t %shutWait% /c "Scheduled shutdown at 12:21"

rem 開啟 YouTube（腳本看到 autoresume=1 才會跳轉）
rem 多個 Chrome 設定檔：如果 Violentmonkey 裝在非預設的設定檔，把 bat 裡那行改成 start "" chrome --profile-directory="Profile 1" "https://www.youtube.com/?autoresume=1"，名稱可在 chrome://version 的「個人資料路徑」看到。
start "" chrome "https://www.youtube.com/?autoresume=1"

rem 等到 12:20，優雅關閉 Chrome
timeout /t %2 /nobreak >nul
taskkill /im chrome.exe >nul 2>&1
exit
