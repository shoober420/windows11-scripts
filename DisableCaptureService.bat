rem # Disable Capture Service

net stop CaptureService
reg add "HKLM\SYSTEM\CurrentControlSet\Services\CaptureService" /v "Start" /t REG_DWORD /d "4" /f

PAUSE