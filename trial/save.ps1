# Do settings and the catch history reach the disk, from the installed and the portable copy?
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, System.IO.Compression.FileSystem
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[W]::SetProcessDPIAware() | Out-Null; $bad = 0; $data = "$env:LOCALAPPDATA\MeowCast"
function Check($ok, $what) { if ($ok) { Write-Host "PASS  save  $what" } else { Write-Host "FAIL  save  $what"; $script:bad++ } }
function Click($x, $y, $wait = 1200) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point $x, $y; Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds $wait }
function Snap($n) { $b = New-Object Drawing.Bitmap 700, 700; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
[IO.Compression.ZipFile]::ExtractToDirectory((Get-Item publish\MeowCast_Portable*.zip).FullName, 'C:\portable')
Start-Process msiexec -ArgumentList '/i', "`"$((Get-Item publish\MeowCast_Setup*.msi).FullName)`"", '/qn' -Wait
foreach ($c in @('installed', "$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe"), @('portable', 'C:\portable\MeowCast.exe')) {
  Get-Process MeowCast -EA 0 | Stop-Process -Force; Start-Sleep 1; Remove-Item $data -Recurse -Force -EA 0
  (New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
  $p = Start-Process $c[1] -PassThru; for ($i = 0; $i -lt 90 -and $p.MainWindowHandle -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500; $p.Refresh() }; Start-Sleep 5; $p.Refresh(); [W]::SetWindowPos($p.MainWindowHandle, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1
  $n = "sv$env:N-$($c[0])"; Snap "$n-0"; $before = Get-Date; Click 368 200; Snap "$n-1"; Click 394 377 2500; Snap "$n-2"; $p.Kill(); $p.WaitForExit()
  $new = @(Get-ChildItem $data -File | ? { $_.LastWriteTime -ge $before -and $_.Name -ne 'meowcast.log' }); $new | % { Write-Host "INFO  save  $($c[0]) wrote $($_.Name), $($_.Length) bytes" }
  $ok = $new.Count -gt 0; foreach ($f in $new) { $b = [IO.File]::ReadAllBytes($f.FullName); if ($b.Length -eq 0 -or $b -contains 0) { $ok = $false } }; Check $ok "$($c[0]): dark mode is on the disk right after the click"
  $keep = @{}; $new | % { $keep[$_.Name] = [IO.File]::ReadAllText($_.FullName) }
  $p = Start-Process $c[1] -PassThru; for ($i = 0; $i -lt 90 -and $p.MainWindowHandle -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500; $p.Refresh() }; Start-Sleep 5; $p.Refresh(); [W]::SetWindowPos($p.MainWindowHandle, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1
  $b = New-Object Drawing.Bitmap 1, 1; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(330, 630, 0, 0, $b.Size); $v = $b.GetPixel(0, 0); Check ($v.R -lt 90) "$($c[0]): still dark after a sudden stop ($v)"; $p.Kill(); $p.WaitForExit()
}
[IO.File]::WriteAllText('C:\a.ps1', '[Reflection.Assembly]::LoadFrom("C:\portable\MeowCast.exe") | Out-Null; [Disk]::Append("C:\t.csv", "a`n"); [Disk]::Append("C:\t.csv", "b`n"); [Disk]::Write("C:\u.txt", "long text"); [Disk]::Write("C:\u.txt", "x")')
& C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -ExecutionPolicy Bypass -File C:\a.ps1
Check ([IO.File]::ReadAllText('C:\t.csv') -eq "a`nb`n") 'adding a line keeps the ones before'; Check ([IO.File]::ReadAllText('C:\u.txt') -eq 'x') 'writing again replaces the old text'
if ($bad) { exit 1 }
