# Unattended runs: another window in front, crashes, quiet spells and slow leaks, against the stand-in game.
param($Case = 'notify')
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
function Pic($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG n-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Open($file) { $script:p = Start-Process $file -PassThru; Start-Sleep 8; $script:p.Refresh(); $script:h = $script:p.MainWindowHandle }
function Near($a, $b, $by = 12) { [Math]::Abs($a - $b) -le $by }
$work = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea; Say "desktop $work"
$t = "$env:TEMP\rz"; New-Item -ItemType Directory $t -Force | Out-Null; $m0 = "$env:LOCALAPPDATA\MeowCast"
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class N{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll")]static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,out int p);[DllImport("user32.dll")]static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]static extern bool GetWindowDisplayAffinity(IntPtr h,out int a);public static int Hidden;public static int[] Toast(int pid){int[] f=null;EnumWindows((h,l)=>{int p;GetWindowThreadProcessId(h,out p);if(p!=pid||!IsWindowVisible(h))return true;var r=new int[4];GetWindowRect(h,r);var s=new StringBuilder(99);GetWindowText(h,s,99);if(r[2]-r[0]==316&&r[3]-r[1]==54&&s.Length==0){f=r;GetWindowDisplayAffinity(h,out Hidden);return false;}return true;},IntPtr.Zero);return f;}}'
Copy-Item (Get-Item publish\MeowCast_v*.exe).FullName $t\MeowCast.exe; Open $t\MeowCast.exe
function Place { [Z]::SetWindowPos($h, [IntPtr]::Zero, 20, 10, 0, 0, 5) | Out-Null; Start-Sleep 1; $script:a = Sz }
function At($x, $y) { Press ($a[0] + $x) ($a[1] + $y) }
function Note { To ($a[0] + 345) ($a[1] + 346); Start-Sleep -Milliseconds 300; Dn; Up; $script:shot = $null; $q = $null; for ($i = 0; $i -lt 40; $i++) { $n = [N]::Toast($p.Id); if ($n) { $q = $n; if ($i -gt 6 -and -not $shot) { $script:shot = 1; $b = New-Object Drawing.Bitmap 316, 54; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen($n[0], $n[1], 0, 0, $b.Size); $script:light = $b.GetPixel(14, 27).GetBrightness() } }; Start-Sleep -Milliseconds 40 }; $q }
function Sample { [W]::Find('MeowCast sample notification') }
function Spot { $q = New-Object 'int[]' 4; [Z]::GetWindowRect((Sample), $q) | Out-Null; $q }
function Notes { At 381 200; At 100 359 }
Place; Notes; $n1 = Note; Say "first notification at $n1"; Check ($n1 -ne $null) 'Preview shows a notification'; Check ([N]::Hidden -eq 0x11) "it asks to be left out of screenshots ($([N]::Hidden))"
At 345 305; Check ((Sample) -ne [IntPtr]::Zero) 'Move shows the sample'; $s = Spot; Drag ($s[0] + 100) ($s[1] + 27) (560 - $s[0]) (330 - $s[1]); $s2 = Spot; Pic 'moved'; Check ((Near $s2[0] 560) -and (Near $s2[1] 330)) "dragged with the mouse ($s to $s2)"
Press ($s2[0] + 275) ($s2[1] + 27); Check ((Sample) -eq [IntPtr]::Zero) 'Done closes it'; $n = Note; Check ($n -and (Near $n[0] $s2[0] 2) -and (Near $n[1] $s2[1] 14)) "a notification shows there ($n)"; Pic 'page'
foreach ($c in @('{ESC}', 'Esc'), @('%{F4}', 'Alt+F4')) { At 345 305; $up = (Sample) -ne [IntPtr]::Zero; [Windows.Forms.SendKeys]::SendWait($c[0]); Start-Sleep 1; $p.Refresh(); Check ($up -and (Sample) -eq [IntPtr]::Zero -and -not $p.HasExited) "$($c[1]) closes only the sample" }
At 345 305; [Windows.Forms.SendKeys]::SendWait('{RIGHT}'); Start-Sleep -Milliseconds 400; $s3 = Spot; Check ($s3[0] -eq $s2[0] + 8) 'arrow keys move it'; [W]::keybd_event(117,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(117,0,2,[UIntPtr]::Zero); Start-Sleep 2; Check ((Sample) -eq [IntPtr]::Zero) 'F6 closes it'; [W]::keybd_event(117,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(117,0,2,[UIntPtr]::Zero); Start-Sleep 2
$p.CloseMainWindow() | Out-Null; Start-Sleep 3; if (-not $p.HasExited) { $p.Kill() }; $p.WaitForExit(); Get-Content "$m0\notify.ini" | % { Say "saved $_" }
Open $t\MeowCast.exe; Place; Notes; $n = Note; Check ($n -and (Near $n[0] $s3[0] 2) -and (Near $n[1] $s3[1] 14)) "same spot after a restart ($n)"
try { Set-DisplayResolution -Width 1280 -Height 1024 -Force } catch { Say 'no other resolution' }; Start-Sleep 4; $b0 = @{Width=1280;Height=1024}; Say "screen now $b0"; Place; $n = Note; Pic 'resolution'; Check ($n -and $n[0] -ge 0 -and $n[2] -le $b0.Width -and $n[3] -le $b0.Height -and $n[0] -gt 560) "after the screen changed it keeps its share of the room ($n)"; try { Set-DisplayResolution -Width 1024 -Height 768 -Force } catch {}; Start-Sleep 3; Place
At 345 386; $n = Note; Check ($n -and (Near $n[0] $n1[0] 2)) "Reset puts it back ($n)"
Check (-not ((Get-Content "$m0\meowcast.log" -Raw -EA 0) -match 'unhandled|tick:|notification spots:|Exception')) 'no errors in the log'; Get-Content "$m0\meowcast.log" -EA 0 | select -Last 6 | % { Say $_ }; $p.Kill(); $p.WaitForExit()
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
$seen = 0; $lost = 0; $given = 0; for ($i = 0; $i -lt 500; $i++) { if ([N]::Toast($p.Id)) { $seen++; if ([W]::Front() -eq 'Fake game') { $given = 1 } elseif ($given) { $lost++ } }; Start-Sleep -Milliseconds 40 }; Until 'fishing on after' 10 'the run is going'; Say "notification seen $seen times"; Check ($seen -gt 0 -and $lost -eq 0) "the game keeps the keyboard during a notification ($lost of $seen)"
$p.Refresh(); $h = $p.MainWindowHandle; $a = Sz; Start-Sleep 12
function Casts { $x = [regex]::Match([string](Get-Content "$m\running.txt" -Raw -EA 0) + [string](Get-Content "$m\updates\run.txt" -Raw -EA 0), 'casts=(\d+)'); if ($x.Success) { [int]$x.Groups[1].Value } else { -1 } }
Pic 'run'; $p.Kill(); if ($bad) { exit 1 }
