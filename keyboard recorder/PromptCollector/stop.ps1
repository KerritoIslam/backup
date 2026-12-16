$ErrorActionPreference = "SilentlyContinue"
try {
    Invoke-RestMethod -Uri "http://127.0.0.1:47691/shutdown" -Method Get -TimeoutSec 2 | Out-Null
} catch {}
Get-CimInstance Win32_Process -Filter "Name='AutoHotkey64.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like "*PromptCollector*hotkeys.ahk*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }
Get-CimInstance Win32_Process -Filter "Name='pythonw.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like "*PromptCollector*main.py*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -ErrorAction SilentlyContinue }
