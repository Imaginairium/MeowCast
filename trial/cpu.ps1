# Processor use and memory of two versions, side by side on the same PC, against the stand-in game.
param($Round)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern bool ShowWindow(IntPtr h,int c);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[W]::SetProcessDPIAware() | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch { Write-Host "resolution: $_" }; Start-Sleep 3
$s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $gw = $s.Width - 460; $gh = $s.Height - 60
Write-Host "CPUINFO screen $($s.Width)x$($s.Height), game ${gw}x$gh, cores $env:NUMBER_OF_PROCESSORS, $((Get-CimInstance Win32_Processor | select -First 1).Name)"
$d = "$env:TEMP\cpu"; New-Item -ItemType Directory $d -Force | Out-Null
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
$game = Start-Process $d\RobloxPlayerBeta.exe "$gw $gh" -PassThru; Start-Sleep 2
function Click($x, $y) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point $x, $y; Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 900 }
function F6 { [W]::keybd_event(0x75,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(0x75,0,2,[UIntPtr]::Zero) }
function Measure-It($p, $v, $what, $secs) { $p.Refresh(); $a = $p.TotalProcessorTime.TotalMilliseconds; $w = [Diagnostics.Stopwatch]::StartNew(); Start-Sleep $secs; $p.Refresh(); $c = ($p.TotalProcessorTime.TotalMilliseconds - $a) / $w.Elapsed.TotalMilliseconds * 100; Write-Host ("CPU $Round $v $what {0:0.0} {1:0} {2:0}" -f $c, ($p.WorkingSet64 / 1MB), ($p.PrivateMemorySize64 / 1MB)) }
function Snap($n) { $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
$x = $gw + 10; $first = $true
$order = if ($Round % 2) { '12_18', '12_19' } else { '12_19', '12_18' }
foreach ($v in $order) {
    Copy-Item trial\real_$v.exe $d\MeowCast.exe -Force; $p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 6; $p.Refresh(); $h = $p.MainWindowHandle
    [W]::SetWindowPos($h, [IntPtr]::Zero, $x, 0, 0, 0, 1) | Out-Null
    if ($first) { Click ($x + 372) 200; Click ($x + 357) 403; Click ($x + 165) 200; Snap "set-$Round"; Click ($x + 320) 552; Click ($x + 65) 200; $first = $false; Get-Content "$env:LOCALAPPDATA\MeowCast\rods.ini" -EA 0 | % { Write-Host "INI $_" } }
    [Windows.Forms.Cursor]::Position = New-Object Drawing.Point 300, 900; Start-Sleep 14
    Measure-It $p $v 'idle' 20
    [W]::ShowWindow($h, 6) | Out-Null; Start-Sleep 3; Measure-It $p $v 'minimized' 20
    [W]::ShowWindow($h, 9) | Out-Null; Start-Sleep 1; Click 300 700; F6; Start-Sleep 7
    Measure-It $p $v 'waiting' 25; Snap "wait-$v-$Round"
    [W]::ShowWindow($h, 6) | Out-Null; Click 300 700; Start-Sleep 9; Measure-It $p $v 'waiting-minimized' 20
    Get-Content "$env:LOCALAPPDATA\MeowCast\meowcast.log" -Tail 6 -EA 0 | % { Write-Host "LOG $v $_" }
    $p.Kill(); $p.WaitForExit(); Start-Sleep 1
}
$game.Kill()
