rem # Enable Capture Service

rem # REQUIRED BY SHADERGLASS

reg add "HKLM\SYSTEM\CurrentControlSet\Services\CaptureService" /v "Start" /t REG_DWORD /d "3" /f
net start CaptureService

PAUSE