# 1. Ensure script runs with Administrator privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# 2. Set paths & auto-download SoundVolumeView if missing
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$ExePath   = Join-Path $ScriptDir "SoundVolumeView.exe"
$ZipUrl    = "https://www.nirsoft.net/utils/soundvolumeview-x64.zip"
$ZipPath   = Join-Path $ScriptDir "soundvolumeview-x64.zip"

if (-not (Test-Path $ExePath)) {
    Write-Host "SoundVolumeView.exe not found. Downloading from NirSoft..." -ForegroundColor Yellow
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri $ZipUrl -OutFile $ZipPath
        Expand-Archive -Path $ZipPath -DestinationPath $ScriptDir -Force
        Remove-Item -Path $ZipPath -Force
        Write-Host "Downloaded and extracted successfully." -ForegroundColor Green
    }
    catch {
        Write-Error "Failed to download: $_"
        Read-Host "Press Enter to exit"
        exit 1
    }
}

# 3. CRITICAL WARNING for the user
Write-Host "IMPORTANT: Ensure no music, videos, games, or browser tabs" -ForegroundColor Yellow
Write-Host "are playing audio right now, or Windows will block the change." -ForegroundColor Yellow
Write-Host ""

# 4. Apply the format change using DefaultRenderDevice
Write-Host "Applying 16-bit, 44100 Hz format to default playback device..." -ForegroundColor Cyan

# Syntax: /SetDefaultFormat [Device] [Bits] [SampleRate]
$Arguments = @("/SetDefaultFormat", "DefaultRenderDevice", "16", "44100")
Start-Process -FilePath $ExePath -ArgumentList $Arguments -Wait -NoNewWindow

Write-Host "Execution finished. Check your Windows Sound Control Panel to verify." -ForegroundColor Green
Read-Host "Press Enter to exit"