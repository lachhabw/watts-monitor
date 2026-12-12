# Watts

Small always-on-top window showing live PC power draw in watts: CPU + each NVIDIA GPU + a fixed estimate for everything else.

<img src="assets/image.png" alt="Watts window showing total, CPU and GPU watts" width="320">

## Requirements
- Windows 10 or 11, with admin rights
- PowerShell 7.6 or newer (`pwsh`)
- NVIDIA GPU with its driver installed

## Files
- `watts.ps1`: the app
- `LibreHardwareMonitorLib.dll`: reads the CPU power (from [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor))
- `setup.bat`: does the setup and creates desktop shortcut
- `uninstall.bat`: uninstalls the app.

## Setup
1. Keep all files together in one folder.
2. Double-click `setup.bat` once and accept the admin prompt.
3. Use the `Watts` shortcut on the desktop.

If you move the folder, run `setup.bat` again. To remove everything, run `uninstall.bat`, then delete the folder.

## Notes
- CPU and GPUs are real readings. The fixed part (`$fixed = 45` at the top of `watts.ps1`) is an estimate for RAM, disk, network, motherboard, fans and pump. Edit it to match the PC.
- The total does not include PSU loss, so the wall power reads about 5-10% higher.