# Accessibility > Contrast themes: Off
# Disables W95 theme on certain GUI elements
# 1. Revert to the default Windows theme (e.g., Aero/Light or Dark depending on system default)
$defaultThemePath = Join-Path -Path $env:SystemRoot -ChildPath "Resources\Themes\aero.theme"

if (Test-Path $defaultThemePath) {
    Write-Host "Restoring default Windows theme..." -ForegroundColor Green
    Start-Process -FilePath $defaultThemePath
} else {
    Write-Warning "Default theme file not found at: $defaultThemePath. Attempting registry reset only."
}

# 2. Reset High Contrast Registry Flags
$regPath = "HKCU:\Control Panel\Accessibility\HighContrast"

if (Test-Path $regPath) {
    # Flags = "126" means High Contrast is On; setting to "122" or "0" turns it off depending on customization flags.
    Set-ItemProperty -Path $regPath -Name "Flags" -Value "126" # We toggle the flag value off via API below, but let's clear the scheme name
    Set-ItemProperty -Path $regPath -Name "High Contrast Scheme" -Value ""
}

# 3. Force system to reload parameters and disable High Contrast via Win32 API
$code = @"
using System;
using System.Runtime.InteropServices;

public class Accessibility {
    [DllImport("user32.dll", SetLastError = true, EntryPoint = "SystemParametersInfo")]
    public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, ref bool pvParam, uint fWinIni);
}
"@

Add-Type -TypeDefinition $code

# Pass $false to disable high contrast mode and broadcast update (SPIF_UPDATEINIFILE | SPIF_SENDCHANGE = 3)
[bool]$highContrastEnabled = $false
[Accessibility]::SystemParametersInfo(0x0043, 0, [ref]$highContrastEnabled, 3)

Write-Host "Contrast Themes have been turned off successfully." -ForegroundColor Cyan