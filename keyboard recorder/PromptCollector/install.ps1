$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

New-Item -ItemType Directory -Force -Path `
    (Join-Path $root "logs"), `
    (Join-Path $root "prompts"), `
    (Join-Path $root "archive"), `
    (Join-Path $root "responses") | Out-Null

$python = (Get-Command python.exe -ErrorAction SilentlyContinue).Source
if (-not $python) { throw "Python was not found. Install Python 3 and enable it on PATH." }
$ahk = "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"
if (-not (Test-Path $ahk)) { throw "AutoHotkey v2 was not found at $ahk." }

$wifiSetup = Join-Path $root "setup_wifi_tasks.ps1"
if (Test-Path $wifiSetup) {
    Start-Process -FilePath "powershell.exe" `
        -ArgumentList "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "`"$wifiSetup`"" `
        -Verb RunAs `
        -Wait
}

$opencode = (Get-Command opencode -ErrorAction SilentlyContinue).Source
if (-not $opencode) {
    Write-Warning "OpenCode was not found on PATH. Local capture can still be used."
} else {
    Write-Host "OpenCode found: $opencode"
    & opencode --version
}

Write-Host "PromptCollector installed in $root"
Write-Host "Run start_hidden.vbs or start_hidden.ps1."
