@echo off
net session >nul 2>&1 || (pwsh -NoProfile -Command "Start-Process '%~f0' -Verb RunAs" & exit /b)
cd /d "%~dp0"
schtasks /create /tn Watts /rl highest /f /sc once /st 00:00 /tr "pwsh -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"%~dp0watts.ps1\""
pwsh -NoProfile -ExecutionPolicy Bypass -Command "$dir='%~dp0'; iex ((Get-Content '%~f0' -Raw) -split ('#'+'PS#'))[1]"
pause
exit /b
#PS#
Add-Type -AssemblyName System.Drawing
$bmp = New-Object System.Drawing.Bitmap 256,256
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::FromArgb(24,24,28))
$c = @(@(148,24),@(64,140),@(120,140),@(100,232),@(192,104),@(136,104))
$pts = [System.Drawing.Point[]]($c | % { [System.Drawing.Point]::new($_[0],$_[1]) })
$g.FillPolygon((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255,215,0))), $pts)
$ms = New-Object IO.MemoryStream
$bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
$png = $ms.ToArray()
$ico = Join-Path $dir 'watts_icon.ico'
$w = New-Object IO.BinaryWriter([IO.File]::Create($ico))
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]1)
$w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0)
$w.Write([uint16]1); $w.Write([uint16]32)
$w.Write([uint32]$png.Length); $w.Write([uint32]22)
$w.Write($png); $w.Close()

$desk = [Environment]::GetFolderPath('Desktop')
Remove-Item (Join-Path $desk 'Watts.lnk') -ErrorAction SilentlyContinue
$ws = New-Object -ComObject WScript.Shell
$lnk = $ws.CreateShortcut((Join-Path $desk 'Watts.lnk'))
$lnk.TargetPath = Join-Path $env:windir 'System32\schtasks.exe'
$lnk.Arguments = '/run /tn Watts'
$lnk.WorkingDirectory = $dir
$lnk.IconLocation = "$ico,0"
$lnk.WindowStyle = 7
$lnk.Save()
ie4uinit.exe -show