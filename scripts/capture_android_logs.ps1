[CmdletBinding()]
param(
  [string]$DeviceSerial,
  [string]$PackageName = 'com.actechs.pk',
  [string]$OutputDirectory,
  [ValidateRange(1, 1024)]
  [int]$MaxCaptureMegabytes = 250
)

$ErrorActionPreference = 'Stop'

function Stop-Capture {
  param(
    [Parameter(Mandatory)][string]$Message,
    [Parameter(Mandatory)][int]$ExitCode
  )

  [Console]::Error.WriteLine($Message)
  exit $ExitCode
}

if ($PackageName -notmatch '^[A-Za-z0-9._]+$') {
  Stop-Capture `
    -Message 'PackageName must contain only letters, digits, periods, and underscores.' `
    -ExitCode 1
}

$adbCandidates = @()
if ($env:LOCALAPPDATA) {
  $adbCandidates += Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe'
}
foreach ($sdkRoot in @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT)) {
  if ($sdkRoot) {
    $adbCandidates += Join-Path $sdkRoot 'platform-tools\adb.exe'
  }
}
$adbCandidates = $adbCandidates | Where-Object { Test-Path -LiteralPath $_ }

$adbCommand = Get-Command adb.exe -ErrorAction SilentlyContinue
$adbPath = if ($adbCommand) {
  $adbCommand.Source
} elseif ($adbCandidates.Count -gt 0) {
  $adbCandidates[0]
} else {
  Stop-Capture `
    -Message 'Android Debug Bridge was not found. Install Android platform-tools or set ANDROID_HOME.' `
    -ExitCode 1
}

$deviceOutput = & $adbPath devices -l
if ($LASTEXITCODE -ne 0) {
  Stop-Capture -Message 'Could not query Android devices through adb.' -ExitCode 1
}

$devices = @(
  $deviceOutput | Select-Object -Skip 1 | ForEach-Object {
    if ($_ -match '^(\S+)\s+device(?:\s|$)') { $Matches[1] }
  }
)

if ($DeviceSerial) {
  if ($DeviceSerial -notmatch '^[A-Za-z0-9._:-]+$' -or
      $DeviceSerial -notin $devices) {
    Stop-Capture `
      -Message 'The requested device is not connected and authorized for adb.' `
      -ExitCode 2
  }
} elseif ($devices.Count -eq 1) {
  $DeviceSerial = $devices[0]
} elseif ($devices.Count -eq 0) {
  Stop-Capture `
    -Message 'No authorized Android phone is connected. Connect it with USB debugging enabled, then run this script again.' `
    -ExitCode 2
} else {
  Stop-Capture `
    -Message "More than one Android device is connected. Rerun with -DeviceSerial and one of: $($devices -join ', ')" `
    -ExitCode 2
}

$installedPackage = & $adbPath -s $DeviceSerial shell pm path $PackageName 2>$null
if ($LASTEXITCODE -ne 0 -or
    -not ($installedPackage -match '^package:')) {
  Stop-Capture `
    -Message "Package $PackageName is not installed on the selected device." `
    -ExitCode 3
}

if (-not $OutputDirectory) {
  $OutputDirectory = Join-Path $PSScriptRoot '..\logs\android'
}
$OutputDirectory = [System.IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

$sessionCode = [Guid]::NewGuid().ToString('N').Substring(0, 8).ToUpperInvariant()
$pollInterval = 1000
$activeLogcat = $null
$waitingForApp = $false
$captureLimitReached = $false
$segment = 0

Write-Host "Local Android log capture started. Reference code: $sessionCode"
Write-Host "Logs are saved under: $OutputDirectory"
Write-Host 'Only the AC Techs app process is captured. Nothing is uploaded to Firebase.'
Write-Host 'Press Ctrl+C to stop the capture.'

try {
  while ($true) {
    $deviceState = & $adbPath -s $DeviceSerial get-state 2>$null
    if ($LASTEXITCODE -ne 0 -or ($deviceState -join '').Trim() -ne 'device') {
      Write-Error 'The Android device disconnected. The local capture has stopped.'
      break
    }

    $pidOutput = & $adbPath -s $DeviceSerial shell pidof -s $PackageName 2>$null
    $appPid = if ($LASTEXITCODE -eq 0) {
      ($pidOutput -join ' ').Trim()
    } else {
      ''
    }

    if ($appPid -notmatch '^\d+$') {
      if (-not $waitingForApp) {
        Write-Host 'Waiting for AC Techs to start on the connected phone...'
        $waitingForApp = $true
      }
      Start-Sleep -Milliseconds $pollInterval
      continue
    }

    $waitingForApp = $false
    $segment++
    $timestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
    $logPath = Join-Path $OutputDirectory (
      "ac-techs-$sessionCode-$timestamp-pid$appPid-segment$segment.log"
    )
    $errorPath = "$logPath.stderr"
    $activeLogcat = Start-Process `
      -FilePath $adbPath `
      -ArgumentList @(
        '-s',
        $DeviceSerial,
        'logcat',
        "--pid=$appPid",
        '-v',
        'threadtime'
      ) `
      -NoNewWindow `
      -RedirectStandardOutput $logPath `
      -RedirectStandardError $errorPath `
      -PassThru

    Write-Host "Capturing app process $appPid to $logPath"

    while (-not $activeLogcat.HasExited) {
      Start-Sleep -Milliseconds $pollInterval
      $sessionBytes = (
        Get-ChildItem -LiteralPath $OutputDirectory -Filter "ac-techs-$sessionCode-*.log" `
          -File -ErrorAction SilentlyContinue |
          Measure-Object -Property Length -Sum
      ).Sum
      if ($sessionBytes -ge ($MaxCaptureMegabytes * 1MB)) {
        Write-Warning "Capture reached the $MaxCaptureMegabytes MB session limit."
        $captureLimitReached = $true
        Stop-Process -Id $activeLogcat.Id -Force -ErrorAction SilentlyContinue
        break
      }

      $currentPidOutput = & $adbPath -s $DeviceSerial shell pidof -s $PackageName 2>$null
      $currentPid = if ($LASTEXITCODE -eq 0) {
        ($currentPidOutput -join ' ').Trim()
      } else {
        ''
      }

      if ($currentPid -ne $appPid) {
        Stop-Process -Id $activeLogcat.Id -Force -ErrorAction SilentlyContinue
        break
      }
    }

    $activeLogcat.WaitForExit()
    $activeLogcat = $null

    if (Test-Path -LiteralPath $errorPath) {
      $captureError = Get-Content -LiteralPath $errorPath -Raw `
        -ErrorAction SilentlyContinue
      if ($null -ne $captureError -and $captureError.Trim()) {
        Write-Warning "adb logcat reported an error. See $errorPath"
      } else {
        Remove-Item -LiteralPath $errorPath -Force
      }
    }

    if (-not $currentPid) {
      Write-Host 'The app process stopped. Waiting for the next launch...'
    }
    if ($captureLimitReached) {
      break
    }
  }
} finally {
  if ($activeLogcat -and -not $activeLogcat.HasExited) {
    Stop-Process -Id $activeLogcat.Id -Force -ErrorAction SilentlyContinue
  }
}
