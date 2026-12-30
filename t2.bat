@echo off
chcp 65001 >nul

REM 1. 啟動應用程式
start "" "C:\Users\User\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\BenQ\InstaShare 2\InstaShare 2.lnk"
timeout /t 15 /nobreak >nul

REM 2. 透過單行 PowerShell 置前視窗並送出按鍵序列
powershell.exe -NoProfile -WindowStyle Hidden -Command ^
"Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class Win32 { [DllImport(\"user32.dll\")] public static extern bool SetForegroundWindow(IntPtr hWnd); [DllImport(\"user32.dll\")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow); }'; " ^
"$p = Get-Process -Name 'InstaShare 2' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1; " ^
"if (-not $p) { exit 1 }; " ^
"[Win32]::ShowWindow($p.MainWindowHandle, 9) | Out-Null; " ^
"[Win32]::SetForegroundWindow($p.MainWindowHandle) | Out-Null; " ^
"Start-Sleep -Milliseconds 1000; " ^
"$w = New-Object -ComObject WScript.Shell; " ^
"$w.SendKeys('{TAB}'); Start-Sleep -Milliseconds 150; " ^
"$w.SendKeys('{DEL}'); Start-Sleep -Milliseconds 150; " ^
"Set-Clipboard -Value 'L7274061C'; $w.SendKeys('^v'); Start-Sleep -Milliseconds 150; " ^
"$w.SendKeys('{ENTER}'); Start-Sleep -Milliseconds 150; " ^
"1..8 | ForEach-Object { $w.SendKeys('{TAB}'); Start-Sleep -Milliseconds 150 }; " ^
"$w.SendKeys('{ENTER}'); Start-Sleep -Milliseconds 150; " ^
"1..9 | ForEach-Object { $w.SendKeys('{TAB}'); Start-Sleep -Milliseconds 150 }; " ^
"$w.SendKeys('{ENTER}')"
