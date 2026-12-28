rem # Disable UnionFS

net stop UnionFS

reg add "HKLM\System\CurrentControlSet\Services\UnionFS" /v "Start" /t REG_DWORD /d "4" /f

PAUSE