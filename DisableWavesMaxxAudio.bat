rem # Disable Waves Maxx Audio

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\MaxxAudioControl64.exe" "MaxxAudioControl64.exe.bak"

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\WavesSvc64.exe" "WavesSvc64.exe.bak"

takeown /s %computername% /u %username% /f "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe"
icacls "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe" /grant:r %username%:F
ren "C:\Program Files\Waves\MaxxAudio\WavesSysSvc64.exe" "WavesSysSvc64.exe.bak"

PAUSE