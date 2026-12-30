# 載入 Win32 API，比單純 AppActivate 更可靠地把視窗叫到最前面
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@

# 改成你的程式「處理程序名稱」（不含 .exe，可用工作管理員看）
$processName = "InstaShare 2"
$textToType  = "L7274061C"

# Start-Process "C:\Users\User\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\BenQ\InstaShare 2\InstaShare 2.lnk"
Start-Sleep -Milliseconds 15000

# 1. 尋找目標程式與主視窗
$proc = Get-Process -Name $processName -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } |
        Select-Object -First 1

if (-not $proc) {
    # 如果程式沒開，也可以在這裡補上 Start-Process "C:\路徑\YourApp.exe"
    Write-Output "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] 找不到視窗：$processName"
    exit 1
}

# 2. 還原視窗（9 = SW_RESTORE，防止視窗最小化時按鍵送不進去）並強制置前
[Win32]::ShowWindow($proc.MainWindowHandle, 9) | Out-Null
[Win32]::SetForegroundWindow($proc.MainWindowHandle) | Out-Null
Start-Sleep -Milliseconds 1000

# 3. 送出按鍵
$wshell = New-Object -ComObject WScript.Shell
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{DEL}")
Start-Sleep -Milliseconds 150
Set-Clipboard -Value $textToType
$wshell.SendKeys("^v")   # 取代原本的 $wshell.SendKeys($textToType
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{ENTER}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{ENTER}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{TAB}")
Start-Sleep -Milliseconds 150
$wshell.SendKeys("{ENTER}")
