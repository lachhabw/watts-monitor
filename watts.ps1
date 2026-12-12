$fixed = 45   # fixed watts for RAM, disk, network, motherboard, fans, pump

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -Namespace W -Name Dwm -MemberDefinition '[DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int s);'
try {
  Add-Type -Path (Join-Path $PSScriptRoot 'LibreHardwareMonitorLib.dll')
  $pc = New-Object LibreHardwareMonitor.Hardware.Computer
  $pc.IsCpuEnabled = $true
  $pc.Open()
} catch {
  [System.Windows.Forms.MessageBox]::Show("Error: $($_.Exception.Message)", "Watts") | Out-Null
  exit
}

# nvidia-smi runs once in the background and keeps the latest watts per GPU
$sync = [hashtable]::Synchronized(@{})
$rs = [runspacefactory]::CreateRunspace(); $rs.Open()
$rs.SessionStateProxy.SetVariable('sync', $sync)
$ps = [powershell]::Create(); $ps.Runspace = $rs
[void]$ps.AddScript({
  nvidia-smi --query-gpu=index,power.draw --format=csv,noheader,nounits -l 1 | % {
    $p = $_ -split ',\s*'
    if($p.Count -ge 2){ $sync[[int]$p[0]] = [double]$p[1] }
  }
})
[void]$ps.BeginInvoke()

$form = New-Object System.Windows.Forms.Form
$form.Text = 'Watts'
$form.Size = New-Object System.Drawing.Size(330, 260)
$form.TopMost = $true
$form.BackColor = [System.Drawing.Color]::FromArgb(24,24,28)
$form.StartPosition = 'CenterScreen'
$form.MaximizeBox = $false
$form.FormBorderStyle = 'FixedSingle'
$form.Add_Shown({ $d = 1; [void][W.Dwm]::DwmSetWindowAttribute($form.Handle, 20, [ref]$d, 4) })

$big = New-Object System.Windows.Forms.Label
$big.Font = New-Object System.Drawing.Font('Segoe UI', 36, [System.Drawing.FontStyle]::Bold)
$big.ForeColor = [System.Drawing.Color]::White
$big.Location = New-Object System.Drawing.Point(10, 10)
$big.Size = New-Object System.Drawing.Size(300, 70)
$big.TextAlign = 'MiddleCenter'
$form.Controls.Add($big)

$det = New-Object System.Windows.Forms.Label
$det.Font = New-Object System.Drawing.Font('Consolas', 13)
$det.ForeColor = [System.Drawing.Color]::LightGray
$det.Location = New-Object System.Drawing.Point(20, 90)
$det.Size = New-Object System.Drawing.Size(290, 130)
$form.Controls.Add($det)

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 1000
$timer.Add_Tick({
  $cpu = 0
  foreach($h in $pc.Hardware){
    $h.Update()
    foreach($s in $h.Sensors){
      if($s.SensorType -eq 'Power' -and $s.Name -match 'Package'){ $cpu = $s.Value }
    }
  }
  $g = @(@($sync.Keys) | sort | % { $sync[$_] })
  $total = $cpu + ($g | measure -Sum).Sum + $fixed
  $lines = @("CPU    {0,6:N1} W" -f $cpu)
  for($i=0; $i -lt $g.Count; $i++){ $lines += "GPU-$i  {0,6:N1} W" -f $g[$i] }
  $lines += "Fixed  {0,6:N1} W" -f $fixed
  $big.Text = "{0:N0} W" -f $total
  $det.Text = $lines -join "`n"
})
$timer.Start()
$form.Add_FormClosed({ $pc.Close(); $ps.Stop(); Stop-Process -Name nvidia-smi -ErrorAction SilentlyContinue })
[void]$form.ShowDialog()