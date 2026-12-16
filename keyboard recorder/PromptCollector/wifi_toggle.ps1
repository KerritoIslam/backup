#Requires -RunAsAdministrator

param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("On", "Off")]
    [string]$Action
)

$ssid = "Access denied"
$fallbackPassword = "244466666"
$statusFile = Join-Path $PSScriptRoot "logs\wifi_toggle.status"

New-Item -ItemType Directory -Force -Path (Split-Path $statusFile) | Out-Null

function Write-Status([string]$message) {
    Set-Content -Path $statusFile -Value $message -Encoding UTF8
}

$adapter = Get-NetAdapter -Physical -ErrorAction SilentlyContinue |
    Where-Object { $_.NdisPhysicalMedium -eq 9 } |
    Sort-Object -Property Status, Name |
    Select-Object -First 1

if (-not $adapter) {
    Write-Status "No wireless adapter found"
    exit 2
}

if ($Action -eq "Off") {
    if ($adapter.Status -ne "Disabled") {
        Disable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
    }
    Write-Status ("Wi-Fi disabled: " + $adapter.Name)
    exit 0
}

if ($adapter.Status -ne "Disabled") {
    Write-Status ("Wi-Fi is already enabled: " + $adapter.Name)
    $adapterEnabled = $true
} else {
    Enable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
    $adapterEnabled = $false
}

if (-not $adapterEnabled) {
    $deadline = (Get-Date).AddSeconds(15)
    do {
        Start-Sleep -Milliseconds 500
        $adapter = Get-NetAdapter -Name $adapter.Name -ErrorAction SilentlyContinue
    } while ($adapter.Status -ne "Up" -and (Get-Date) -lt $deadline)

    if (-not $adapter -or $adapter.Status -ne "Up") {
        Write-Status ("Wi-Fi enabled, but " + $adapter.Name + " did not connect")
        exit 3
    }
}

$profile = & netsh.exe wlan show profile name="$ssid" 2>$null
$profileExists = ($LASTEXITCODE -eq 0 -and $profile -match [regex]::Escape($ssid))

if (-not $profileExists) {
    $hex = -join ([Text.Encoding]::UTF8.GetBytes($ssid) |
        ForEach-Object { $_.ToString("x2").ToUpperInvariant() })

    $profileXml = @"
<?xml version="1.0"?>
<WLANProfile xmlns="http://www.microsoft.com/networking/WLAN/profile/v1">
  <name>$ssid</name>
  <SSIDConfig>
    <SSID>
      <hex>$hex</hex>
      <name>$ssid</name>
    </SSID>
  </SSIDConfig>
  <connectionType>ESS</connectionType>
  <connectionMode>manual</connectionMode>
  <MSM>
    <security>
      <authEncryption>
        <authentication>WPA2PSK</authentication>
        <encryption>AES</encryption>
        <useOneX>false</useOneX>
      </authEncryption>
      <sharedKey>
        <keyType>passPhrase</keyType>
        <protected>false</protected>
        <keyMaterial>$fallbackPassword</keyMaterial>
      </sharedKey>
    </security>
  </MSM>
</WLANProfile>
"@

    $tempProfile = Join-Path $env:TEMP ("promptcollector-" + [guid]::NewGuid().ToString("N") + ".xml")
    Set-Content -Path $tempProfile -Value $profileXml -Encoding UTF8
    try {
        & netsh.exe wlan add profile filename="$tempProfile" interface="$($adapter.Name)" | Out-Null
    } finally {
        Remove-Item -Force $tempProfile -ErrorAction SilentlyContinue
    }
}

& netsh.exe wlan connect name="$ssid" interface="$($adapter.Name)" | Out-Null
Start-Sleep -Seconds 5

$interfaces = & netsh.exe wlan show interfaces
$connected = ($interfaces -match "SSID\s*:\s*$([regex]::Escape($ssid))")

if (-not $connected -and $profileExists) {
    $hex = -join ([Text.Encoding]::UTF8.GetBytes($ssid) |
        ForEach-Object { $_.ToString("x2").ToUpperInvariant() })
    $profileXml = @"
<?xml version="1.0"?>
<WLANProfile xmlns="http://www.microsoft.com/networking/WLAN/profile/v1">
  <name>$ssid</name>
  <SSIDConfig>
    <SSID><hex>$hex</hex><name>$ssid</name></SSID>
  </SSIDConfig>
  <connectionType>ESS</connectionType>
  <connectionMode>manual</connectionMode>
  <MSM>
    <security>
      <authEncryption>
        <authentication>WPA2PSK</authentication>
        <encryption>AES</encryption>
        <useOneX>false</useOneX>
      </authEncryption>
      <sharedKey>
        <keyType>passPhrase</keyType>
        <protected>false</protected>
        <keyMaterial>$fallbackPassword</keyMaterial>
      </sharedKey>
    </security>
  </MSM>
</WLANProfile>
"@
    $tempProfile = Join-Path $env:TEMP ("promptcollector-" + [guid]::NewGuid().ToString("N") + ".xml")
    Set-Content -Path $tempProfile -Value $profileXml -Encoding UTF8
    try {
        & netsh.exe wlan add profile filename="$tempProfile" interface="$($adapter.Name)" | Out-Null
        & netsh.exe wlan connect name="$ssid" interface="$($adapter.Name)" | Out-Null
        Start-Sleep -Seconds 5
        $interfaces = & netsh.exe wlan show interfaces
        $connected = ($interfaces -match "SSID\s*:\s*$([regex]::Escape($ssid))")
    } finally {
        Remove-Item -Force $tempProfile -ErrorAction SilentlyContinue
    }
}

if ($connected) {
    Write-Status ("Wi-Fi enabled and connected to " + $ssid)
} else {
    Write-Status ("Wi-Fi enabled, but could not connect to " + $ssid)
}
