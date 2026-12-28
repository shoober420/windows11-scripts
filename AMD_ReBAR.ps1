# REQUIRES NVIDIA RTX 3000 SERIES+ / RADEON RX 6 SERIES+ - INTEL 10th GEN+ /  AMD Ryzen 5000 Series (Zen 3)+

Write-Host ""
Write-Host "ReBAR (Resizable BAR)" -ForegroundColor Cyan
Write-Host ""
Write-Host "REQUIRES NVIDIA RTX 3000 SERIES+ / RADEON RX 6 SERIES+ - INTEL 10th GEN+ /  AMD Ryzen 5000 Series (Zen 3)+" -ForegroundColor Red
Write-Host ""
Write-Host "1. ReBAR ON"
Write-Host "2. ReBAR OFF"
Write-Host "3. SKIP"
Write-Host "C. Cancel"
Write-Host ""

$choice = Read-Host "Choose an option"

switch ($choice.ToUpper()) {
    "1" {
        Write-Host "User chose ReBAR ON"
        foreach ($guid in $driverGuids) {
            $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
            $umdPath = "$classPath\UMD"
            foreach ($p in @($classPath, $umdPath)) {
                Set-RegVal $p "KMD_EnableReBarForLegacyASIC" "DWORD" 1
                Set-RegVal $p "KMD_RebarControlMode" "DWORD" 1
                Set-RegVal $p "KMD_RebarControlSupport" "DWORD" 1
            }
        }
    }
    "2" {
        Write-Host "User chose ReBAR OFF"
        foreach ($guid in $driverGuids) {
            $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
            $umdPath = "$classPath\UMD"
            foreach ($p in @($classPath, $umdPath)) {
                Remove-RegVal $p "KMD_EnableReBarForLegacyASIC"
                Remove-RegVal $p "KMD_RebarControlMode"
                Remove-RegVal $p "KMD_RebarControlSupport"
            }
        }
    }
    "3" {
        Write-Host "User chose SKIP"
    }
    "C" {
        Write-Host "User chose to cancel."
    }
    default {
        Write-Host "Invalid choice or user bailed out."
    }
}