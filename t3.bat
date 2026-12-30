@echo off
chcp 65001 >nul
set "SELF=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -Command "iex ((Get-Content -LiteralPath $env:SELF -Raw -Encoding UTF8) -split '#PS#')[-1]"
if errorlevel 1 (
    echo 執行失敗，請查看同資料夾的 t2.log
    pause
)
exit /b

#PS#
$log = [IO.Path]::ChangeExtension($env:SELF, '.log')
function Log($m) { $line = "{0:HH:mm:ss} {1}" -f (Get-Date), $m; Write-Host $line; Add-Content -LiteralPath $log -Value $line -Encoding UTF8 }
function Fail($m) { Log "錯誤：$m"; exit 1 }

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
}
'@

$name = 'InstaShare 2'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Log "開始，系統管理員權限：$admin"

# 1. 關閉並重新啟動
Get-Process -Name $name -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 10
if (Get-Process -Name $name -ErrorAction SilentlyContinue) { Log "警告：舊程序關不掉，程式可能以系統管理員身分執行" }
Start-Process "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\BenQ\InstaShare 2\InstaShare 2.lnk"
Start-Sleep -Seconds 15

# 2. 找視窗
$p = $null
for ($i = 0; $i -lt 30 -and -not $p; $i++) {
    $p = Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if (-not $p) { Start-Sleep -Seconds 1 }
}
if (-not $p) {
    $found = (Get-Process | Where-Object { $_.ProcessName -like '*Insta*' } | ForEach-Object { "$($_.ProcessName)(PID $($_.Id), 視窗 $($_.MainWindowHandle))" }) -join ', '
    Fail "找不到視窗。相關程序：$found"
}
Log "找到視窗：$($p.MainWindowTitle) (PID $($p.Id))"

function Test-Front {
    [uint32]$fg = 0
    [Win32]::GetWindowThreadProcessId([Win32]::GetForegroundWindow(), [ref]$fg) | Out-Null
    return $fg -eq $p.Id
}

# 3. 置前（先點一下 Alt，解除 Windows 的前景鎖定）
for ($i = 0; $i -lt 5 -and -not (Test-Front); $i++) {
    [Win32]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero)
    [Win32]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero)
    [Win32]::ShowWindow($p.MainWindowHandle, 9) | Out-Null
    [Win32]::SetForegroundWindow($p.MainWindowHandle) | Out-Null
    Start-Sleep -Milliseconds 500
}
if (-not (Test-Front)) { Fail "無法將視窗置前" }
Log "視窗已置前"
Start-Sleep -Milliseconds 1000

# 4. 送出按鍵
$w = New-Object -ComObject WScript.Shell
$script:step = 0
function Send($key, $times = 1) {
    for ($n = 0; $n -lt $times; $n++) {
        $script:step++
        if (-not (Test-Front)) { Fail "第 $($script:step) 個按鍵 $key 之前，視窗失去焦點" }
        $w.SendKeys($key)
        Start-Sleep -Milliseconds 150
    }
}

Set-Clipboard -Value 'L7489321C'
Send '{TAB}'
Send '{DEL}'
Send '^v'
Send '{ENTER}'
Send '{TAB}' 8
Send '{ENTER}'
Send '{TAB}' 9
Send '{ENTER}'
Log "按鍵全部送出"
exit 0