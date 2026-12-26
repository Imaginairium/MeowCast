# Auto-sell practice: teaches a walk by holding real keys in the stand-in game, then lets MeowCast repeat it.
$ErrorActionPreference = 'Stop'; $Case = 'walk'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }
function Shot($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG g-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
Copy-Item $(if (Test-Path trial\walk.exe) { 'trial\walk.exe' } else { (Get-Item publish\MeowCast_v*.exe).FullName }) $d\MeowCast.exe
function Log { [string](Get-Content "$m\meowcast.log" -Raw -EA 0) }
function Until($pattern, $secs, $what) { for ($i = 0; $i -lt $secs * 10; $i++) { if ((Log) -match $pattern) { Check $true "$what (after $([int]($i / 10)) s)"; return }; Start-Sleep -Milliseconds 100 }; Check $false "$what, waited $secs s" }
function Down($k) { [W]::keybd_event($k,0,0,[UIntPtr]::Zero) }
function Up($k) { [W]::keybd_event($k,0,2,[UIntPtr]::Zero) }
function Press($x, $y) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point $x, $y; Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 1200 }
function Keys { @(Get-Content $d\keys.txt -EA 0 | ? { $_ -match ' [+-]\d+$' -and $_ -notmatch ' [+-]117$' }) }
function Clicks { @(Get-Content $d\keys.txt -EA 0 | ? { $_ -match ' click ' }) }
function Held { $h = @{}; foreach ($l in Keys) { $c = $l.Split(' ')[1]; if ($c[0] -eq '+') { $h[$c.Substring(1)] = 1 } else { $h.Remove($c.Substring(1)) } }; $h.Count }
function Tap($k) { Down $k; Start-Sleep -Milliseconds 80; Up $k }
function Count($pattern) { [regex]::Matches((Log), $pattern).Count }
Copy-Item trial\shop.png $d; Set-Content $d\shop.on 1
function Open { $script:p = Start-Process $d\MeowCast.exe -PassThru; for ($i = 0; $i -lt 60 -and ($script:h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 5
  [W]::SetWindowPos($h, [IntPtr](-1), 580, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; Press (580 + 349) 546; Start-Sleep 2; $script:b = [W]::Find('MeowCast  /  Catch book'); Check ($b -ne [IntPtr]::Zero) 'the Catch book opens'; [W]::SetWindowPos($h, [IntPtr](-1), 1000, 0, 0, 0, 1) | Out-Null; Book 0; Press 347 83; Press 333 130 }
# The windows of MeowCast wait at the right edge, so the game is free. The book comes back to be clicked.
function Book($x) { [W]::SetWindowPos($b, [IntPtr](-1), $x, 0, 0, 0, 1) | Out-Null; Start-Sleep -Milliseconds 500 }
$away = 1000; $only = { param($l) ($l | % { $_.Split(' ')[1] }) -join ' ' }
Start-Process $d\RobloxPlayerBeta.exe '1000 640'; Start-Sleep 3
Open; Shot 'page'; Press 487 130; Shot 'travel'; Press 552 130; Shot 'keep'; Press 421 130
# Set a spot: walk, open the stall with E, click around, close it, walk back
Press 122 537; Book $away; Start-Sleep 5; Say "front: $([W]::Front())"
Down 87; Start-Sleep -Milliseconds 2000; Down 68; Start-Sleep -Milliseconds 300; Up 87; Start-Sleep -Milliseconds 300; Up 68; Start-Sleep 2; Tap 69; Start-Sleep 3; Shot 'stall'
Press 200 300; Press 250 400; Press 849 177; Start-Sleep 2; Down 65; Start-Sleep -Milliseconds 400; Up 65; Down 83; Start-Sleep -Milliseconds 1500; Up 83
Until 'walk: Spot saved' 15 'a spot was set from the keys held in the game'; Book 0; Start-Sleep 1; Shot 'taught'; $taught = Keys; Get-Content $d\keys.txt | % { Say "taught $_" }
Check ((& $only $taught) -eq '+87 +68 -87 -68 +69 -69 +65 -65 +83 -83') 'MeowCast pressed no key of its own while recording'
Check ((Clicks).Count -eq 3) 'and clicked nothing'
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Zips { @(Get-ChildItem ([Environment]::GetFolderPath('Desktop')) -Filter 'MeowCast selling*.zip' | sort LastWriteTime) }
for ($i = 0; $i -lt 30 -and (Zips).Count -eq 0; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 1; $z = Zips; Check ($z.Count -eq 1) "the recording is on the desktop ($($z.Name))"
if ($z.Count) { [IO.Compression.ZipFile]::ExtractToDirectory($z[0].FullName, 'C:\sold'); $sold = Get-Content C:\sold\selling.txt; $sold | % { Say "sold $_" }; foreach ($w in 'size 1000x640', ' E down', 'left down at 200,300$', 'left down at 250,400$') { Check ([bool]($sold -match $w)) "written down: $w" } }
Check ((Log) -notmatch 'recording: sent') 'nothing was sent'
# Practice: the same keys, E once, one click on the X, cursor back
function Practiced($what) { $did = Keys; Get-Content $d\keys.txt | % { Say "did $_" }
  Check ((& $only $did) -eq (& $only $taught)) "${what}: the same keys in the same order, E once ($(& $only $did))"
  $c = @(Clicks); $ok = $false; if ($c.Count -eq 1) { $xy = $c[0].Split(' ')[2].Split(','); $ok = [Math]::Abs($xy[0] - 849) -lt 12 -and [Math]::Abs($xy[1] - 177) -lt 12 }; Check $ok "${what}: one click, on the X of the stall ($c)"
  Check ([bool](Select-String -Path $d\keys.txt -Pattern ' shut$')) "${what}: the stall is closed"; Check ((Held) -eq 0) "${what}: every key is up"
  $worst = 0; if ($did.Count -eq $taught.Count) { for ($i = 1; $i -lt 4; $i++) { $worst = [Math]::Max($worst, [Math]::Abs((($did[$i].Split(' ')[0]) - ($did[0].Split(' ')[0])) - (($taught[$i].Split(' ')[0]) - ($taught[0].Split(' ')[0])))) }; Check ($worst -lt 60) "${what}: timing on the way there is within $worst ms" } }
Remove-Item $d\keys.txt; Press 279 537; Book $away; $at = [Windows.Forms.Cursor]::Position; Until 'walk: There and back' 40 'practice ends on the same spot'; Practiced 'practice'
$to = [Windows.Forms.Cursor]::Position; Check ($at -eq $to) "the cursor is back ($at, $to)"; [regex]::Matches((Log), 'walk: .*') | % { Say $_.Value.Trim() }; Book 0; Shot 'practiced'
# F6 during a practice
Remove-Item $d\keys.txt; Press 279 537; Book $away; for ($i = 0; $i -lt 300 -and (Held) -eq 0; $i++) { Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 400; Check ((Held) -eq 1) 'W is held, midway'
Tap 117; Start-Sleep 2; Check ((Held) -eq 0) 'F6 lets go of every key'; Check ((Log).TrimEnd() -match 'walk: Stopped$') 'it says it was stopped'; $n = @(Get-Content $d\keys.txt).Count; Start-Sleep 6; Check (@(Get-Content $d\keys.txt).Count -eq $n) 'and nothing is pressed or clicked after that'; Check ((Count 'F6 on') -eq 0) 'fishing stays off'
# A person's mouse stops it too
Remove-Item $d\keys.txt; Book 0; Press 279 537; Book $away; for ($i = 0; $i -lt 300 -and (Held) -eq 0; $i++) { Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 300; [W]::mouse_event(1,5,5,0,[UIntPtr]::Zero); Start-Sleep 2; Check ((Held) -eq 0 -and (Log) -match 'You used the mouse') 'a moved mouse stops it'
# F6 with training off, at a saved spot: fishing, no walk
function Fishes($secs) { for ($i = 0; $i -lt $secs * 10; $i++) { if (@(Keys | ? { $_ -match '\+49$' }).Count) { return $i / 10 }; Start-Sleep -Milliseconds 100 }; return -1 }
function Front { Press 300 300; Remove-Item $d\keys.txt -EA 0 }
Front; Tap 117; $t = Fishes 10; Check ($t -ge 0) "training off: F6 starts fishing, the rod is taken out after $t s"; $w = Count 'walk: '; Start-Sleep 3; Tap 117; Until 'F6 off' 5 'and F6 stops it'; Start-Sleep 2; $n = @(Get-Content $d\keys.txt).Count; Start-Sleep 4; Check (@(Get-Content $d\keys.txt).Count -eq $n -and (Count 'walk: ') -eq $w) 'nothing more is pressed, and no walk'
Check (@(Keys | ? { $_ -match '[+-](87|65|83|68|69)$' }).Count -eq 0) 'no walking key was pressed'
# As beta 2 left it: a walk without spot.txt. And training switched on
$p.CloseMainWindow() | Out-Null; if (-not $p.WaitForExit(8000)) { $p.Kill(); $p.WaitForExit() }; Get-ChildItem "$m\walk" | % { Say "walk $($_.Name)" }; Remove-Item "$m\walk\spot.txt"
Open; Press 466 182; Shot 'from-beta2'; Check ((Get-Content "$m\training.txt" -EA 0) -eq '1') 'training is on'
# Training on, at another place: fishing right away
Set-Content $d\other.on 1; Book $away; Start-Sleep 1; Front; $w = Count 'walk: There'; Tap 117; $t = Fishes 15; Check ($t -ge 0 -and $t -lt 5) "training on, no saved spot here: fishing after $t s"; Shot 'elsewhere'; Start-Sleep 2; Tap 117; Start-Sleep 2; Check ((Count 'F6 off') -eq 2) 'F6 stops it'; Check (@(Keys | ? { $_ -match '[+-](87|65|83|68|69)$' }).Count -eq 0) 'no walking key was pressed there'
# Training on, at the spot from beta 2: one practice, then fishing
Remove-Item $d\other.on; Start-Sleep 1; Front; Tap 117; Until 'practice by itself' 10 'training on: a practice begins by itself at the spot from beta 2'; $w0 = $w + 1
for ($i = 0; $i -lt 400 -and (Count 'walk: There') -lt $w0; $i++) { Start-Sleep -Milliseconds 100 }; Check ((Count 'walk: There') -eq $w0) 'and comes back'; Start-Sleep -Milliseconds 100; Say "clicks $(Clicks)"
$t = Fishes 10; Check ($t -ge 0) "then fishing starts, after $t s"; Check (@(Keys | ? { $_ -match '\+69$' }).Count -eq 1) 'E was pressed once'; Tap 117; Start-Sleep 2; Check ((Count 'F6 off') -eq 3) 'F6 stops it'
# F6 during that practice: no fishing
Front; Tap 117; for ($i = 0; $i -lt 300 -and (Held) -eq 0; $i++) { Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 400; Check ((Held) -eq 1) 'a practice by itself is walking'; Tap 117; Start-Sleep 2; Check ((Held) -eq 0) 'F6 lets go of every key'; $n = @(Get-Content $d\keys.txt).Count; Check ((Log).TrimEnd() -match 'walk: Stopped$') 'it was stopped by F6'; Start-Sleep 8; Check (@(Get-Content $d\keys.txt).Count -eq $n -and (Clicks).Count -eq 0) 'and fishing stays off'
Tap 117; Start-Sleep 1; Tap 117; Start-Sleep 5; Check ((Held) -eq 0 -and (Clicks).Count -eq 0) 'F6 twice in a row: nothing goes on'
Book 0; Shot 'end'; $p.Refresh(); Check (-not $p.HasExited) 'still open'; (Log) -split "`n" | % { Write-Host "LOG $_" }
if ($bad) { exit 1 }
