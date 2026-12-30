@echo off
chcp 65001 >nul

REM 1. 保留原本 .bat 啟動應用程式的方式
start "" "C:\Users\User\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\BenQ\InstaShare 2\InstaShare 2.lnk"

REM 2. 取得 .bat 所在目錄，讀取同資料夾的 .ps1 內容並直接執行（繞過 ExecutionPolicy）
set "PS_FILE=%~dp0daily_task.ps1"

if not exist "%PS_FILE%" (
    echo 找不到腳本檔案：%PS_FILE%
    pause
    exit /b 1
)

powershell.exe -NoProfile -WindowStyle Hidden -Command "Get-Content -Raw -Encoding UTF8 -LiteralPath '%PS_FILE%' | Invoke-Expression"
