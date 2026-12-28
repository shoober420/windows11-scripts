rem # Disable Windows Firewall
rem # Windows Firewall is bloat, use router firewall

rem # Expert_Install.bat (PsExec) WHEN SAFE MODE IS BORKED

rem # LAUNCH DisableWindowsFirewall.bat AFTER Advanced_Install.bat WHEN SAFE MODE IS BORKED (Expert_Install.bat PSExec)

PAUSE

net stop mpssvc
net stop BFE
net stop wtd

reg add "HKLM\SYSTEM\CurrentControlSet\Services\mpssvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\BFE" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\wtd" /v "Start" /t REG_DWORD /d "4" /f

PAUSE
