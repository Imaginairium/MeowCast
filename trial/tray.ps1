# Unattended runs: another window in front, crashes, quiet spells and slow leaks, against the stand-in game.
param($Case = 'tray')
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
function Pic($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG t-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Open($file) { $script:p = Start-Process $file -PassThru; Start-Sleep 8; $script:p.Refresh(); $script:h = $script:p.MainWindowHandle }
function Near($a, $b, $by = 12) { [Math]::Abs($a - $b) -le $by }
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class T{delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,out int p);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetClassName(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]static extern bool PostMessage(IntPtr h,int m,IntPtr a,IntPtr b);[DllImport("user32.dll")]static extern bool AllowSetForegroundWindow(int p);[DllImport("user32.dll")]public static extern bool ShowWindow(IntPtr h,int c);
public static int Poke(int pid,int what){AllowSetForegroundWindow(-1);int n=0;EnumWindows((h,l)=>{int p;GetWindowThreadProcessId(h,out p);var c=new StringBuilder(200);GetClassName(h,c,200);var t=new StringBuilder(99);GetWindowText(h,t,99);if(p==pid&&!IsWindowVisible(h)&&t.Length==0&&c.ToString().StartsWith("WindowsForms10.Window.0")){for(int id=0;id<4;id++)PostMessage(h,0x800,(IntPtr)id,(IntPtr)what);n++;}return true;},IntPtr.Zero);return n;}
public static int[] Of(int pid,int w0,int w1,int h0,int h1){int[] f=null;EnumWindows((h,l)=>{int p;GetWindowThreadProcessId(h,out p);var r=new int[4];GetWindowRect(h,r);int w=r[2]-r[0],q=r[3]-r[1];if(p==pid&&IsWindowVisible(h)&&w>=w0&&w<=w1&&q>=h0&&q<=h1){f=r;return false;}return true;},IntPtr.Zero);return f;}}'
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
$size = ''; if ($Case -eq 'leak') { try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch {}; Start-Sleep 3; $size = '1460 1020' }
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
if ($size) { Start-Process $d\RobloxPlayerBeta.exe $size } else { Start-Process $d\RobloxPlayerBeta.exe }
for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
$spot = New-Object Drawing.Point 200, 420; [Windows.Forms.Cursor]::Position = $spot; Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep 1
$left = if ($size) { 1470 } else { 580 }
Copy-Item $(if ($Case -eq 'reopen') { 'trial\cr.exe' } elseif ($Case -in 'front', 'user') { (Get-Item publish\MeowCast_v*.exe).FullName } else { (Get-Item publish\MeowCast_v*.exe).FullName }) $d\MeowCast.exe
$p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 6; $p.CloseMainWindow() | Out-Null; Start-Sleep 3; if (-not $p.HasExited) { $p.Kill() }; $p.WaitForExit()
$cf = @(Get-ChildItem $m -File | ? { (Get-Content $_.FullName -Raw) -match '(?m)^\d+\|(True|False)\|(True|False)\|(True|False)\|(True|False)\r?$' })[0].FullName
[IO.File]::WriteAllText($cf, ([IO.File]::ReadAllText($cf) -replace '(?m)^(\d+)\|(True|False)\|((True|False)\|(True|False)\|(True|False))', '$1|True|$3')); Say "settings in $(Split-Path $cf -Leaf)"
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
$p.Refresh(); $h = $p.MainWindowHandle; Start-Sleep 14
function Menu { $script:q = [T]::Of($p.Id, 350, 358, 418, 426); $null -ne $script:q }
function Right { To 640 400; Start-Sleep -Milliseconds 200; $n = [T]::Poke($p.Id, 0x205); Start-Sleep -Milliseconds 1200; Menu }
function Tap($x, $y) { Press ($q[0] + 1 + $x) ($q[1] + 1 + $y) }
function Prefs { [string](Get-Content "$m\tray-alerts-v1.ini" -Raw -EA 0) }
function Count2($a) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $c = @{}; for ($x = $a[0] + 14; $x -lt $a[2] - 14; $x += 9) { for ($y = $a[1] + 14; $y -lt $a[3] - 14; $y += 9) { $c[$b.GetPixel($x, $y).ToArgb()] = 1 } }; $c.Count }
$a0 = Sz; $full = Count2 $a0; Say "colors in the open window: $full"
$n0 = (Log).Length; [T]::ShowWindow($h, 6) | Out-Null; Start-Sleep 2
Check (-not [T]::IsWindowVisible($h)) 'minimized, the window is hidden'; Give $g; Start-Sleep 25; Pic 'hidden'
Check (-not ((Log).Substring($n0) -match 'fishing off|unhandled|tick:|stopped:')) 'the run goes on while hidden'
Check (Right) 'a right click on the cat opens the menu'; Pic 'menu'
[W]::keybd_event(27, 0, 0, [UIntPtr]::Zero); [W]::keybd_event(27, 0, 2, [UIntPtr]::Zero); Start-Sleep 1; Check (-not (Menu)) 'Esc closes it'
Check (Right) 'and it opens again'; Press 1000 650; Check (-not (Menu)) 'a click elsewhere closes it'
Check (-not ((Log).Substring($n0) -match 'stopped:')) 'looking at the menu never stops the run'
$null = Right; Tap 283 29; Pic 'customize'; Tap 200 160; Check ((Prefs) -match '^1\|1\|0\|') "a switch is saved ($(Prefs))"; Tap 200 160; Check ((Prefs) -match '^1\|1\|1\|') "and back ($(Prefs))"
Tap 176 380; $alert = [T]::Of($p.Id, 300, 320, 85, 100); Pic 'alert'; Check ($null -ne $alert) 'the preview alert shows'
$null = [T]::Of($p.Id, 1, 2, 1, 2); if (-not (Menu)) { $null = Right } else { Tap 53 30 }; $k = (Log).Length; Tap 258 367; Start-Sleep 2; Check ((Log).Substring($k) -match 'stopped: Stopped') 'Stop fishing in the menu stops the run'
Start-Sleep 3; Give $g; $front = [W]::Front(); Start-Sleep 4; Check ([W]::Front() -eq $front) "nothing takes the keyboard ($([W]::Front()))"; Pic 'stopped'
Check (Right) 'the menu opens after the stop'; Pic 'menu-stopped'; Tap 92 367; Start-Sleep 1; $p.Refresh(); Check ([T]::IsWindowVisible($h)) 'Show app brings the window back'; $now = Count2 (Sz); Pic 'back'; Check ($now -gt $full * 0.6) "fully drawn ($now colors, $full before)"
for ($i = 0; $i -lt 4; $i++) { [T]::ShowWindow($h, 6) | Out-Null; Start-Sleep 2; $null = [T]::Poke($p.Id, 0x203); Start-Sleep 2; if (-not [T]::IsWindowVisible($h)) { $null = Right; Tap 92 367 }; $c = Count2 (Sz); if ($c -lt $full * 0.6) { Check $false "round ${i}: only $c colors" } }; Check $true 'four more rounds of hiding and showing'
[T]::ShowWindow($h, 6) | Out-Null; Start-Sleep 2; $null = Right; Tap 275 402; Check (-not $p.HasExited) 'Exit asks first'; Pic 'exit'; Tap 92 402; Start-Sleep 5; Check ($p.HasExited) 'Confirm ends MeowCast'
(Log).Substring($n0) -split "`n" | select -First 60 | % { Say $_.TrimEnd() }
Check (-not ((Log) -match 'unhandled|tick:|tray menu:')) 'no errors in the log'
if ($bad) { exit 1 }; exit 0
