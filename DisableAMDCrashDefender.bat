rem # Disable AMD Crash Defender Service

net stop "AMD Crash Defender Service"

reg add "HKLM\SYSTEM\CurrentControlSet\Services\AMD Crash Defender Service" /v "Start" /t REG_DWORD /d "4" /f

ren "C:\Windows\System32\DriverStore\FileRepository\amdfendr.inf_amd64_7da15bd9af6a450f\amdfendr.sys" "amdfendr.sysorg"

ren "C:\Windows\System32\DriverStore\FileRepository\amdfendr.inf_amd64_fbce97352464e3d7\amdfendr.sys" "amdfendr.sysorg"

PAUSE