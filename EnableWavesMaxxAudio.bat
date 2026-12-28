rem # Enable Waves Maxx Audio

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe.bak" "MaxxAudioControl64.exe"

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe.bak" "WavesSvc64.exe"

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe.bak" "WavesSysSvc64.exe"

PAUSE