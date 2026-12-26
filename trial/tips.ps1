# 12.15: explanations on hover. Needs publish\*.exe. Leaves pictures as IMG lines, like ui.ps1.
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
$front = [T]::GetForegroundWindow()
Go 268 200; Press; Go 90 280; Start-Sleep 1.6; Ok (-not (Up)) 'nothing over a coat'; Snap 't1-coats'; Go 150 200; Start-Sleep 1.6; Ok (-not (Up)) 'nothing over a tab'; Press
Go 330 305; Start-Sleep 1.6; Ok (-not (Up)) 'nothing over a button'; $front = [T]::GetForegroundWindow()
Go 90 352; Start-Sleep -Milliseconds 500; Ok (-not (Up)) 'nothing right away'; Start-Sleep 1; Ok (Up) 'opens on Reel prediction'
Ok ($front -eq [T]::GetForegroundWindow()) 'the window in front did not change'
Press; Ok (-not (Up)) 'closes on a click'; Go 90 305; Start-Sleep 1.6; Ok (Up) 'opens on Release lead'; Snap 't2-lead'
Go 90 352; Start-Sleep 1.2; Ok (Up) 'follows to Reel prediction'; Snap 't3-reel'
Go 600 400; Start-Sleep 1; Ok (-not (Up)) 'closes on leaving'
Go 372 200; Press; Go 90 425; Start-Sleep 1.6; Ok (Up) 'opens on Precision cast'; Snap 't4-precision'; Go 357 487; Start-Sleep 1
Press; Ok ((Get-Content "$data\tips.ini") -eq 'off') 'switched off and saved'; Go 90 425; Start-Sleep 1.6; Ok (-not (Up)) 'stays closed when off'
Go 357 487; Press; Go 90 425; Start-Sleep 1.6; Ok (Up) 'on again'
$p.Refresh(); $g0 = $p.HandleCount; for ($i = 0; $i -lt 40; $i++) { Go 90 (393 + 32 * ($i % 2)); Start-Sleep -Milliseconds 800 }; $p.Refresh(); Write-Host "      0 handles $g0 then $($p.HandleCount), memory $([int]($p.PrivateMemorySize64 / 1MB)) MB"
Ok (-not $p.HasExited) 'still running'; $l = @(Get-Content "$data\meowcast.log" -EA 0 | ? { $_ -match 'tip|tick:|unhandled' }); Ok ($l.Count -eq 0) "no errors in the log $l"
$p.Kill()
