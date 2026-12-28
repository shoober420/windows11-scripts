# Ensure running in the context of the current user hive
$RegistryPath = "HKCU:\AppEvents\Schemes"

# 1. Set the active sound scheme name to .None (No Sounds)
if (-not (Test-Path $RegistryPath)) {
    New-Item -Path $RegistryPath -Force | Out-Null
}
Set-Item -Path $RegistryPath -Value ".None" -Force

# 2. Clear out all individual active app event sounds (.Current subkeys)
Get-ChildItem -Path "$RegistryPath\Apps" -Recurse | Where-Object { $_.PSChildName -eq '.Current' } | ForEach-Object {
    Set-ItemProperty -Path $_.PSPath -Name "(Default)" -Value "" -Force
}

Write-Host "Successfully applied the 'No Sounds' scheme!" -ForegroundColor Green