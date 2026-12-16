#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$wifiScript = Join-Path $root "wifi_toggle.ps1"

if (-not (Test-Path $wifiScript)) {
    throw "Wi-Fi helper was not found: $wifiScript"
}

$powerShell = (Get-Command powershell.exe -ErrorAction Stop).Source
$userId = "$env:USERDOMAIN\$env:USERNAME"
$principal = New-ScheduledTaskPrincipal `
    -UserId $userId `
    -LogonType Interactive `
    -RunLevel Highest

$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 2)

foreach ($action in "Off", "On") {
    $taskName = "PromptCollectorWiFi$action"
    $arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "{0}" -Action {1}' -f $wifiScript, $action
    $taskAction = New-ScheduledTaskAction -Execute $powerShell -Argument $arguments

    Register-ScheduledTask `
        -TaskName $taskName `
        -Action $taskAction `
        -Principal $principal `
        -Settings $settings `
        -Description "PromptCollector Wi-Fi $action action" `
        -Force | Out-Null
}

Write-Output "PromptCollector Wi-Fi scheduled tasks registered."
