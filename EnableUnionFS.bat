rem # Enable UnionFS

reg add "HKLM\System\CurrentControlSet\Services\UnionFS" /v "Start" /t REG_DWORD /d "2" /f

net start UnionFS

PAUSE