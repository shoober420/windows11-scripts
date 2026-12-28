rem # Enable AMD Crash Defenser Service

reg add "HKLM\SYSTEM\CurrentControlSet\Services\AMD Crash Defender Service" /v "Start" /t REG_DWORD /d "2" /f

net start "AMD Crash Defender Service"

ren "C:\Windows\System32\DriverStore\FileRepository\amdfendr.inf_amd64_7da15bd9af6a450f\amdfendr.sysorg" "amdfendr.sys"

ren "C:\Windows\System32\DriverStore\FileRepository\amdfendr.inf_amd64_fbce97352464e3d7\amdfendr.sysorg" "amdfendr.sys"

PAUSE