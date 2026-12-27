# Unattended runs: another window in front, crashes, quiet spells and slow leaks, against the stand-in game.
param($Case = 'resize')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }

Add-Type 'using System;using System.Runtime.InteropServices;public class Z{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);}'
function Sz { $q = New-Object 'int[]' 4; [Z]::GetWindowRect($script:h, $q) | Out-Null; $q }
function To($x, $y) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point ([int]$x), ([int]$y); [Z]::mouse_event(1, 0, 0, 0, [UIntPtr]::Zero) }
function Dn { [Z]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero) }
function Up { [Z]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero) }
function Press($x, $y) { To $x $y; Start-Sleep -Milliseconds 150; Dn; Start-Sleep -Milliseconds 60; Up; Start-Sleep -Milliseconds 900 }
function Drag($x, $y, $dx, $dy, $steps = 20) { To $x $y; Start-Sleep -Milliseconds 250; Dn; Start-Sleep -Milliseconds 100; for ($i = 1; $i -le $steps; $i++) { To ($x + $dx * $i / $steps) ($y + $dy * $i / $steps); Start-Sleep -Milliseconds 25 }; Up; Start-Sleep -Milliseconds 900 }
function Pic($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG z-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Open($file) { $script:p = Start-Process $file -PassThru; Start-Sleep 8; $script:p.Refresh(); $script:h = $script:p.MainWindowHandle }
function Near($a, $b, $by = 12) { [Math]::Abs($a - $b) -le $by }
$work = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; Say "desktop $work"
$t = "$env:TEMP\rz"; New-Item -ItemType Directory $t -Force | Out-Null; $m0 = "$env:LOCALAPPDATA\MeowCast"
Copy-Item (Get-Item publish\MeowCast_v*.exe).FullName $t\MeowCast.exe; Open $t\MeowCast.exe
[Z]::SetWindowPos($h, [IntPtr]::Zero, 20, 10, 0, 0, 5) | Out-Null; Start-Sleep 1
$a = Sz; $w0 = $a[2] - $a[0]; $h0 = $a[3] - $a[1]; Say "first size $w0 x $h0"
Drag ($a[2] - 2) 300 440 0; $b = Sz; Check (Near ($b[2] - $b[0]) ($w0 + 440)) "right edge: $w0 to $($b[2] - $b[0]) wide"; Check ($b[3] - $b[1] -eq $h0) 'height stays'; Pic 'wide'
foreach ($tab in @(243, 'fishing'), @(342, 'looks'), @(440, 'options')) { Press ($b[0] + $tab[0]) ($b[1] + 35); Pic $tab[1] }; Press ($b[0] + 9 + 198) ($b[1] + 35)
Drag ($b[2] - 5) ($b[3] - 5) (-700) (-500); $c = Sz; Check (($c[2] - $c[0]) -ge 310 -and ($c[2] - $c[0]) -le 345 -and ($c[3] - $c[1]) -ge 205 -and ($c[3] - $c[1]) -le 240) "corner stops at the smallest size: $($c[2] - $c[0]) x $($c[3] - $c[1])"; Pic 'small'
Drag ($c[2] - 5) ($c[3] - 5) 480 400; $e = Sz; Say "corner out: $($e[2] - $e[0]) x $($e[3] - $e[1])"; Pic 'out'
[Z]::SetWindowPos($h, [IntPtr]::Zero, 150, 10, 0, 0, 5) | Out-Null; Start-Sleep 1; $e = Sz
Drag ($e[0] + 2) 300 (-100) 0; $f = Sz; Check ((Near ($e[0] - $f[0]) 100) -and $f[2] -eq $e[2]) "left edge moves, right edge stays ($($e[0]) to $($f[0]), $($e[2]) to $($f[2]))"
Drag ($f[0] + 300) ($f[1] + 8) 40 20; $g1 = Sz; Check (($g1[2] - $g1[0]) -eq ($f[2] - $f[0]) -and (Near ($g1[0] - $f[0]) 40)) "the title still moves the window ($($f[0]) to $($g1[0]))"
function Twice($x, $y) { To $x $y; Start-Sleep -Milliseconds 200; Dn; Up; Start-Sleep -Milliseconds 90; Dn; Up; Start-Sleep -Milliseconds 1100 }
Twice ($g1[0] + 170) ($g1[1] + 10); $j = Sz; Check ((Near $j[0] $work.Left 2) -and (Near $j[2] $work.Right 2) -and (Near $j[1] $work.Top 2) -and (Near $j[3] $work.Bottom 2)) "two clicks on the title: full size ($j)"; Pic 'full'
Twice ($j[0] + 170) ($j[1] + 10); $l = Sz; Check (-not (Compare-Object $l $g1)) "two clicks again: back to where it was ($l)"
$n = Sz; Press ($n[2] - 20 - 50) ($n[1] + 35); $o = Sz; Check (Near ($o[2] - $o[0]) $work.Width 2) 'the full size button works'; Press ($o[2] - 20 - 50) ($o[1] + 35); $q = Sz; Check (-not (Compare-Object $q $n)) 'and goes back'
$v = [string](Get-Content "$m0\window.ini" -EA 0); Say "window.ini $v"; $p.CloseMainWindow() | Out-Null; Start-Sleep 3; if (-not $p.HasExited) { $p.Kill() }; $p.WaitForExit()
Open $t\MeowCast.exe; $s = Sz; Check (($s[2] - $s[0]) -eq ($q[2] - $q[0]) -and ($s[3] - $s[1]) -eq ($q[3] - $q[1])) "same size after a restart ($($s[2] - $s[0]) x $($s[3] - $s[1]))"; $p.Kill(); $p.WaitForExit()
Copy-Item trial\before.exe $t\MeowCast.exe -Force; Open $t\MeowCast.exe; $u = Sz; Check (-not $p.HasExited -and ($u[2] - $u[0]) -eq $w0) "the normal version opens at its own size ($($u[2] - $u[0]))"; $p.Kill(); $p.WaitForExit()
Check (-not ((Get-Content "$m0\meowcast.log" -Raw -EA 0) -match 'unhandled|tick:|window size:')) 'no errors in the log'; Get-Content "$m0\meowcast.log" -EA 0 | select -Last 8 | % { Say $_ }
Set-Content "$m0\window.ini" "436|642|False" -NoNewline
# ---- the same while it fishes
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
$size = ''; if ($Case -eq 'leak') { try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch {}; Start-Sleep 3; $size = '1460 1020' }
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
if ($size) { Start-Process $d\RobloxPlayerBeta.exe $size } else { Start-Process $d\RobloxPlayerBeta.exe }
for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
$spot = New-Object Drawing.Point 200, 420; [Windows.Forms.Cursor]::Position = $spot; Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep 1
$left = if ($size) { 1470 } else { 580 }
Copy-Item $(if ($Case -eq 'reopen') { 'trial\cr.exe' } elseif ($Case -in 'front', 'user') { (Get-Item publish\MeowCast_v*.exe).FullName } else { (Get-Item publish\MeowCast_v*.exe).FullName }) $d\MeowCast.exe
[IO.File]::WriteAllText("$m\updates\run.txt", ('used=600000','minutes=0','elapsed=590000','casts=9','bites=5','caught=4','failed=1','reels=5','rows=0',"game=$($g.ToInt64())",'x=200','y=420',"left=$left",'top=0','back=1' -join "`n") + "`n")
if ($Case -eq 'reopen') { Set-Content $d\cr.on 1 }
$p = Start-Process $d\MeowCast.exe -PassThru
function Log { [string](Get-Content "$m\meowcast.log" -Raw -EA 0) }
function Until($pattern, $secs, $what) { for ($i = 0; $i -lt $secs * 5; $i++) { if ((Log) -match $pattern) { if ($what) { Check $true "$what (after $([int]($i / 5)) s)" }; return $true | Out-Null }; Start-Sleep -Milliseconds 200 }; Check $false "$what, waited $secs s" }
function Give($h) { [IO.File]::WriteAllText("$d\front.tmp", "$($h.ToInt64())"); Move-Item $d\front.tmp $d\front.on -Force; Start-Sleep -Milliseconds 900 }
Set-Content $d\Popup.cs 'using System.Windows.Forms;using System.Drawing;class P{static void Main(string[] a){Application.Run(new Form{Text=a[0],StartPosition=FormStartPosition.Manual,Location=new Point(100,300),Size=new Size(400,300)});}}'
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -out:$d\Popup.exe $d\Popup.cs
function Popup($title) { $f = Start-Process $d\Popup.exe "`"$title`"" -PassThru; for ($i = 0; $i -lt 80 -and ($h = [W]::Find($title)) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }; if ([W]::Front() -ne $title) { Give $h }; Check ([W]::Front() -eq $title) "the popup is in front ($([W]::Front()))"; $f }
function Shot($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG g-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
Until 'fishing on after' 30 'the run is going'
$p.Refresh(); $h = $p.MainWindowHandle; $a = Sz; Start-Sleep 12
function Casts { $x = [regex]::Match([string](Get-Content "$m\running.txt" -Raw -EA 0) + [string](Get-Content "$m\updates\run.txt" -Raw -EA 0), 'casts=(\d+)'); if ($x.Success) { [int]$x.Groups[1].Value } else { -1 } }
$n0 = (Log).Length; $k0 = Casts; Say "casts $k0"; $start = Get-Date
To ($a[2] - 2) 300; Start-Sleep -Milliseconds 250; Dn; $far = $false
while (((Get-Date) - $start).TotalSeconds -lt 20) { for ($i = 0; $i -lt 40; $i++) { To ($a[2] - 2 - 110 * [Math]::Sin([Math]::PI * $i / 40)) 300; Start-Sleep -Milliseconds 25 } }
Up; Start-Sleep 1; Pic 'run-drag'; $z = Sz; Say "size after dragging for 20 s: $($z[2] - $z[0]) x $($z[3] - $z[1])"; $p.Refresh(); Check ($p.Responding) 'still answering'
$to = $spot; To $to.X $to.Y; Start-Sleep -Milliseconds 200; Dn; Up; Start-Sleep 40; Pic 'run-after'; Say "casts $(Casts)"
(Log).Substring($n0) -split "`n" | select -First 40 | % { Say $_.TrimEnd() }
Check (-not ((Log).Substring($n0) -match 'fishing off|unhandled|tick:|No progress')) 'the run goes on after it'
Write-Host "      0 memory $([int]($p.PrivateMemorySize64 / 1MB)) MB, handles $($p.HandleCount)"; $p.Kill(); if ($bad) { exit 1 }
