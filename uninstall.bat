@echo off
net session >nul 2>&1 || (pwsh -NoProfile -Command "Start-Process '%~f0' -Verb RunAs" & exit /b)
schtasks /delete /tn Watts /f
del "%USERPROFILE%\Desktop\Watts.lnk"
echo Done. You can now delete this folder.
pause