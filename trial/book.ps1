# Unattended runs: another window in front, crashes, quiet spells and slow leaks, against the stand-in game.
param($Case = 'book')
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
function Pic($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG b-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Open($file) { $script:p = Start-Process $file -PassThru; Start-Sleep 8; $script:p.Refresh(); $script:h = $script:p.MainWindowHandle }
function Near($a, $b, $by = 12) { [Math]::Abs($a - $b) -le $by }
$work = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; Say "desktop $work"
$t = "$env:TEMP\rz"; New-Item -ItemType Directory $t -Force | Out-Null; $m0 = "$env:LOCALAPPDATA\MeowCast"
New-Item -ItemType Directory $m0 -Force | Out-Null
$rows = 'time,result,tier,name,size,cm,personal_best,big_bite,wait_ms,reel_ms,rod,kind,tag'; $tier = 'Common','Rare','Epic','Mythic'; foreach ($q in 1..60) { $rows += "`n2026-12-25 12:$('{0:00}' -f ($q % 60)):00,landed,$($tier[$q % 4]),Test Fish $($q % 9),Big,$($q).5,0,0,900,4000,Auto,fish," }
[IO.File]::WriteAllText("$m0\catches.csv", "$rows`n")
Copy-Item (Get-Item publish\MeowCast_v*.exe).FullName $t\MeowCast.exe; Open $t\MeowCast.exe
[Z]::SetWindowPos($h, [IntPtr]::Zero, 20, 10, 0, 0, 5) | Out-Null; Start-Sleep 1; $a = Sz
function Ini { [string](Get-Content "$m0\book.ini" -Raw -EA 0) }
function Out { $script:b = [W]::Find('MeowCast  /  Catch book'); $b -ne [IntPtr]::Zero }
function At($w, $x, $y) { $q = New-Object 'int[]' 4; [Z]::GetWindowRect($w, $q) | Out-Null; Press ($q[0] + $x) ($q[1] + $y) }
At $h 134 200; Check (-not (Out)) 'the tab opens in the main window'
foreach ($x in 104, 147, 196, 234, 271, 308, 350, 54) { At $h $x 247; Pic "tab$x" }
At $h 104 247; To ($a[0] + 200) ($a[1] + 450); [Z]::mouse_event(0x800, 0, 0, [uint32]4294966936, [UIntPtr]::Zero); Start-Sleep 1; Pic 'wheel'
At $h 398 247; Check (Out) 'popped out'; Check ((Ini) -match '^True') "remembered ($(Ini))"; Start-Sleep 1; Pic 'popped'
$main = $h; $h = $b; $c = Sz; Drag ($c[2] - 5) ($c[3] - 5) (-120) (-150); $e = Sz; Check ((Near ($c[2] - $e[2]) 120) -and (Near ($c[3] - $e[3]) 150)) "its corner resizes it ($c to $e)"; Pic 'popsize'
$saved = Sz; $h = $main; $p.CloseMainWindow() | Out-Null; Start-Sleep 3; if (-not $p.HasExited) { $p.Kill() }; $p.WaitForExit()
Open $t\MeowCast.exe; $main = [W]::Find('MeowCast'); $p.Refresh(); $h = $p.MainWindowHandle; [Z]::SetWindowPos($h, [IntPtr]::Zero, 20, 10, 0, 0, 5) | Out-Null; Start-Sleep 1
At $h 134 200; Check (Out) 'after a restart it still opens in its own window'; $main = $h; $h = $b; $e = Sz; Check (-not (Compare-Object $e $saved)) "same place and size ($e)"
At $b ($e[2] - $e[0] - 95) 34; Check (-not (Out)) 'Put back puts it in the tab'; Check ((Ini) -match '^False') "remembered ($(Ini))"; $h = $main; Pic 'back'
At $h 398 247; Check (Out) 'popped out again'; $h = $b; $e = Sz; At $b ($e[2] - $e[0] - 36) 34; Check (-not (Out)) 'closing it puts it back too'; $h = $main; $p.Refresh(); Check (-not $p.HasExited) 'MeowCast stays open'
Drag 454 645 450 100; Pic 'large'; $p.Refresh(); Check ($p.Responding) 'large window answers'
Check (-not ((Get-Content "$m0\meowcast.log" -Raw -EA 0) -match 'unhandled|tick:|catch book: (?!own|closed)|fade:|Exception')) 'no errors in the log'; Get-Content "$m0\meowcast.log" -EA 0 | select -Last 8 | % { Say $_ }
$p.Kill(); $p.WaitForExit(); Remove-Item "$m0\window.ini", "$m0\book.ini" -EA 0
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
$n0 = (Log).Length; Press ($a[0] + 134) ($a[1] + 200); Pic 'run-tab'; Press ($a[0] + 147) ($a[1] + 247); Press 200 420; Start-Sleep 45; Pic 'run-book'
(Log).Substring($n0) -split "`n" | select -First 40 | % { Say $_.TrimEnd() }
Check (-not ((Log).Substring($n0) -match 'fishing off|unhandled|tick:|catch book: (?!own|closed)')) 'the run goes on with the Catch book open'
$p.Refresh(); Check ($p.Responding) 'still answering'; [W]::keybd_event(117,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(117,0,2,[UIntPtr]::Zero); Until 'F6 off' 5 'F6 stops it'
Write-Host "      0 memory $([int]($p.PrivateMemorySize64 / 1MB)) MB, handles $($p.HandleCount)"; $p.Kill(); if ($bad) { exit 1 }
