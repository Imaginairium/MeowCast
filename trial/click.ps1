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
function Time($n, $x, $y) { Go $x $y; $c = [Diagnostics.Stopwatch]::StartNew(); while ($c.ElapsedMilliseconds -lt 5000 -and -not (Up)) { Start-Sleep -Milliseconds 20 }; Write-Host "INFO time $n $(if (Up) { $c.ElapsedMilliseconds } else { 'never' })"; Go 600 400; Start-Sleep 1 }

function On { $b = New-Object Drawing.Bitmap 1, 1; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen($r[0] + 118, $r[1] + 190, 0, 0, $b.Size); $c = $b.GetPixel(0, 0); $c.R -lt 90 }
foreach ($v in 'trial\real_12_14.exe', (Get-Item publish\MeowCast_v*.exe).FullName) { foreach ($k in 1..4) {
  $p.Kill(); $p.WaitForExit(); Copy-Item $v "$d\MeowCast.exe" -Force; $p = Start-Process "$d\MeowCast.exe" -PassThru; Start-Sleep 9; $p.Refresh(); $h = $p.MainWindowHandle; [T]::SetWindowPos($h, [IntPtr](-1), 60, 0, 0, 0, 1) | Out-Null; Start-Sleep 1
  $f = [T]::GetForegroundWindow(); Go 150 200; Press; $a = On; $c = "$([Windows.Forms.Cursor]::Position)"; Go 150 200; Press; Write-Host "INFO click $(Split-Path $v -Leaf) start $k, in front before: $($f -eq $h), now: $([T]::GetForegroundWindow() -eq $h), first click worked: $a, second: $(On), mouse $c" } }
$p.Kill()
