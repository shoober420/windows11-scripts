rem # Enable Windows Overlay Filter (WOF)

reg add "HKLM\System\CurrentControlSet\Services\Wof" /v "Start" /t REG_DWORD /d "0" /f

net start Wof

PAUSE