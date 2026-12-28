# https://github.com/0x3125

Get-AppxPackage -AllUsers -Name "*XGpuEjectDialog*" | Remove-AppxPackage -AllUsers

Write-Host ""
Read-Host "Press Enter to exit"
