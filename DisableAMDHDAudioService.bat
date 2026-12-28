rem # Disable AMD HD Audio Service

rem # !!! WARNING !!!

rem # Breaks sound coming from GPU HDMI to monitor when disabled

rem # !!! WARNING !!!

PAUSE

reg add "HKLM\SYSTEM\CurrentControlSet\Services\AtiHDAudioService" /v "Start" /t REG_DWORD /d "4" /f

rem # Disable AMD High Definition Audio Device
pnputil /disable-device  "HDAUDIO\FUNC_01&VEN_1002&DEV_AA01&SUBSYS_00AA0100&REV_1007\7&4ef670d&0&0001"

rem # Disable AMD Streaming Audio
pnputil /disable-device "ROOT\AMDSAFD&FUN_01&REV_01\0000"

PAUSE