# 12.17: explanations on hover. Needs publish\*.exe. Leaves pictures as IMG lines, like ui.ps1.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class T{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
public static IntPtr Tip(){IntPtr f=IntPtr.Zero;EnumWindows(delegate(IntPtr h,IntPtr l){var s=new StringBuilder(99);GetWindowText(h,s,99);if(s.ToString()=="MeowCast tip"&&IsWindowVisible(h))f=h;return true;},IntPtr.Zero);return f;}}'
[T]::SetProcessDPIAware() | Out-Null; $data = "$env:LOCALAPPDATA\MeowCast"; $d = "$env:TEMP\tips"; New-Item -ItemType Directory -Force $d | Out-Null
Copy-Item publish\*.exe "$d\MeowCast.exe"; Remove-Item "$data\meowcast.log", "$data\tips.ini" -EA 0
$p = Start-Process "$d\MeowCast.exe" -PassThru; Start-Sleep 9; $p.Refresh(); $h = $p.MainWindowHandle
$r = New-Object 'int[]' 4; [T]::SetWindowPos($h, [IntPtr](-1), 60, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; [T]::GetWindowRect($h, $r) | Out-Null; $k = ($r[2] - $r[0]) / 436.0
function Go($x, $y) { [T]::mouse_event(1, 1, 0, 0, [UIntPtr]::Zero); [Windows.Forms.Cursor]::Position = New-Object Drawing.Point ([int]($r[0] + $x * $k)), ([int]($r[1] + $y * $k)); [T]::mouse_event(1, 1, 0, 0, [UIntPtr]::Zero) }
function Press { [T]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [T]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 700 }
function Ok($b, $what) { Write-Host "$(if ($b) { 'PASS' } else { 'FAIL' })  $what" }
function Up { [T]::Tip() -ne [IntPtr]::Zero }
function Snap($n) { $b = New-Object Drawing.Bitmap 800, 740; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
# the names are as wide as this PC's font makes them, so look for each "i" along its line
function Find($y, $from, $to) { for ($x = $from; $x -le $to; $x += 5) { Go $x $y; Start-Sleep -Milliseconds 420; if (Up) { return $x } }; return -1 }
Go 268 200; Press; Go 90 280; Start-Sleep 1.5; Ok (-not (Up)) 'nothing over a coat'; Snap 't1-coats'
Go 150 200; Start-Sleep 1.5; Ok (-not (Up)) 'nothing over a tab'; Press; Start-Sleep 1
$front = [T]::GetForegroundWindow(); Go 60 305; Start-Sleep 1.5; Ok (-not (Up)) 'nothing over a name'; Go 330 305; Start-Sleep 1.5; Ok (-not (Up)) 'nothing over a button'
$x1 = Find 305 100 175; Ok ($x1 -gt 0) "opens on the i of Release lead, at $x1"; Start-Sleep -Milliseconds 400; Snap 't2-lead'; Ok ($front -eq [T]::GetForegroundWindow()) 'the window in front did not change'
Go 600 400; Start-Sleep 1; Ok (-not (Up)) 'closes on leaving'
$x2 = Find 351 110 185; Ok ($x2 -gt 0) "opens on the i of Reel prediction, at $x2"
$x3 = Find 507 100 165; Ok ($x3 -gt 0) "opens on the i of Adaptive cast, at $x3"; $before = Get-Content "$data\rods.ini" -EA 0; Press; Ok (Up) 'a press on the i keeps it open'; Ok ("$before" -eq "$(Get-Content "$data\rods.ini" -EA 0)") 'and leaves the switch alone'; Snap 't3-adaptive'
Go 372 200; Press; Start-Sleep 1; $x4 = Find 441 190 290; Ok ($x4 -gt 0) "opens on the i of Precision cast, at $x4"; Snap 't4-precision'
$p.Refresh(); $g0 = $p.HandleCount; for ($i = 0; $i -lt 40; $i++) { Go $x4 (441 - 39 * ($i % 2)); Start-Sleep -Milliseconds 400 }; $p.Refresh(); Write-Host "      0 handles $g0 then $($p.HandleCount), memory $([int]($p.PrivateMemorySize64 / 1MB)) MB"
Ok (-not $p.HasExited) 'still running'; $l = @(Get-Content "$data\meowcast.log" -EA 0 | ? { $_ -match 'tip|tick:|unhandled' }); Ok ($l.Count -eq 0) "no errors in the log $l"
$p.Kill()
