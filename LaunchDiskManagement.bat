rem # Launch Disk Management

reg add "HKLM\SYSTEM\CurrentControlSet\Services\vds" /v "Start" /t REG_DWORD /d "3" /f

rem # Requires Virtual Disk service
net start vds

diskmgmt.msc