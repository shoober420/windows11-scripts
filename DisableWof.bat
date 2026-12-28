rem # Disable Windows Overlay Filter (WOF)

net stop Wof

reg add "HKLM\System\CurrentControlSet\Services\Wof" /v "Start" /t REG_DWORD /d "4" /f

PAUSE