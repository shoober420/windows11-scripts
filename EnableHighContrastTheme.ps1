# FIXES W95 THEME REVERTING WHEN USING CTRL+ALT+DEL
# Accessibility > Contrast themes: On
# Options: "Aquatic.theme", "Desert.theme", "Dusk.theme", "Nightsky.theme"
#$themeName = "Aquatic.theme"
$themePath = Join-Path -Path $env:SystemRoot -ChildPath "Resources\Ease of Access Themes"

if (Test-Path $themePath) {
    Write-Host "Applying High-Contrast Theme" -ForegroundColor Green
    
    # Trigger the Windows Theme Manager to apply the contrast theme
    Start-Process -FilePath "ms-settings:easeofaccess-highcontrast"
    
    # Apply the specific contrast theme file directly
#    Start-Process -FilePath $themePath
#} else {
#    Write-Warning "Theme file not found at: $themePath"
}