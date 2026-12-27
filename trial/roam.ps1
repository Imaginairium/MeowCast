param([string]$Part = 'keep')
# Auto-sell in a little stand-in world: the coin sign, the travel menu, what may be sold, and everything that must stop a trip.
$ErrorActionPreference = 'Stop'; $Case = "roam-$Part"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
New-Item -ItemType Directory "$env:LOCALAPPDATA\MeowCast" -Force | Out-Null; [IO.File]::WriteAllText("$env:LOCALAPPDATA\MeowCast\book.ini", "True|0|0|600|720")
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }
function Shot($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG g-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
Copy-Item trial\world.exe $d\RobloxPlayerBeta.exe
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
Copy-Item trial\shop.png $d; 
function Open { $script:p = Start-Process $d\MeowCast.exe -PassThru; for ($i = 0; $i -lt 60 -and ($script:h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 5
  [W]::SetWindowPos($h, [IntPtr](-1), 580, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; Press (580 + 349) 546; Start-Sleep 2; $script:b = [W]::Find('MeowCast  /  Catch book'); Check ($b -ne [IntPtr]::Zero) 'the Catch book opens'; [W]::SetWindowPos($h, [IntPtr](-1), 1000, 0, 0, 0, 1) | Out-Null; Book 0; Press 347 83; Press 333 130 }
# The windows of MeowCast wait at the right edge, so the game is free. The book comes back to be clicked.
function Book($x) { [W]::SetWindowPos($b, [IntPtr](-1), $x, 0, 0, 0, 1) | Out-Null; Start-Sleep -Milliseconds 500 }
$away = 1000
Add-Type 'using System.Runtime.InteropServices;public class K{[DllImport("user32.dll")]public static extern short GetAsyncKeyState(int k);public static string Down(){string s="";foreach(int k in new[]{1,2,32,37,39,65,68,69,83,84,87,160})if(GetAsyncKeyState(k)<0)s+=k+" ";return s;}}'
function Set-World($t) { Set-Content $d\set.txt $t; for ($i = 0; $i -lt 40 -and (Test-Path $d\set.txt); $i++) { Start-Sleep -Milliseconds 100 }; Start-Sleep -Milliseconds 400 }
function Pos { for ($i = 0; $i -lt 20; $i++) { $q = "$(Get-Content $d\pos.txt -EA 0)".Split(' '); if ($q.Count -eq 6) { return $q }; Start-Sleep -Milliseconds 30 } }
function Off($x, $y) { $q = Pos; [Math]::Round([Math]::Sqrt([Math]::Pow([double]$q[0] - $x, 2) + [Math]::Pow([double]$q[1] - $y, 2)), 2) }
function Fishes($secs) { for ($i = 0; $i -lt $secs * 10; $i++) { if (@(Keys | ? { $_ -match '\+49$' }).Count) { return $i / 10 }; Start-Sleep -Milliseconds 100 }; return -1 }
function Ends($n, $secs) { for ($i = 0; $i -lt $secs * 10 -and (Count $ends) -le $n; $i++) { Start-Sleep -Milliseconds 100 }; Start-Sleep -Milliseconds 300; "$(([regex]::Matches((Log), $ends) | select -Last 1).Value)".Trim() }
$ends = 'walk: (There|Stopped|You used|Roblox|Couldn|Didn|No stall|Lost|Something is|This isn|Travel|Arrived|Way|On your)[^\r\n]*'
function Trace { Get-Content $d\keys.txt -EA 0 | % { Say "key $_" } }
function Fresh { Remove-Item $d\keys.txt -EA 0 }
function Kept { "$(Get-Content "$m\keep.ini" -Raw -EA 0)".Trim() }
# The numbers of one row of the Keep page, as a picture
function Row($i) { Start-Sleep -Milliseconds 500; $b0 = New-Object Drawing.Bitmap 180, 22; ([Drawing.Graphics]::FromImage($b0)).CopyFromScreen(260, (205 + 30 * $i), 0, 0, $b0.Size); $q0 = New-Object IO.MemoryStream; $b0.Save($q0, [Drawing.Imaging.ImageFormat]::Bmp); [Convert]::ToBase64String($q0.ToArray()) }
function Shut { $p.CloseMainWindow() | Out-Null; if (-not $p.WaitForExit(8000)) { $p.Kill(); $p.WaitForExit() } }
# Ten of each rarity, all of kinds caught often
$t = "time,result,tier,name,size,cm,personal_best,big_bite,wait_ms,reel_ms,rod,kind,tag`n"; $n = 0
foreach ($r in 'Common', 'Uncommon', 'Rare', 'Epic', 'Legend', 'Mythic', 'Wonder', 'Event') { for ($i = 0; $i -lt 10; $i++) { $n++; $t += "$((Get-Date).AddMinutes($n - 90).ToString('yyyy-MM-dd HH:mm:ss')),landed,$r,Test $r,Big,$(20 + $i).0,0,0,900,4000,Auto,fish,`n" } }
[IO.File]::WriteAllText("$m\catches.csv", $t)
Start-Process $d\RobloxPlayerBeta.exe '1000 640'; Start-Sleep 3
Open; Press 552 130; Shot 'keep'
if ($Part -eq 'sale') {
function Main($x, $y = 0) { $script:mx = $x; $script:my = $y; [W]::SetWindowPos($h, [IntPtr](-1), $x, $y, 0, 0, 1) | Out-Null; Start-Sleep -Milliseconds 500 }
function Button { $b0 = New-Object Drawing.Bitmap 1, 1; ([Drawing.Graphics]::FromImage($b0)).CopyFromScreen(($mx + 300), ($my + 106), 0, 0, $b0.Size); $b0.GetPixel(0, 0).GetBrightness() -gt 0.93 }
function Seen($want, $secs) { for ($i = 0; $i -lt $secs * 10; $i++) { if ((Button) -eq $want) { return [int]($i / 10) }; Start-Sleep -Milliseconds 100 }; -1 }
function Sales { "$(Get-Content "$m\sales.txt" -Raw -EA 0)".Trim() }
Shot 'off'; Check ((Sales) -ne '1') 'selling is off on fresh settings'; Press 497 482; Check ((Sales) -ne '1') "one click leaves it off"; Press 497 482; Check ((Sales) -eq '1') 'the second click turns it on'; Shot 'on'; Press 497 482; Check ((Sales) -ne '1') 'one click turns it off'
Set-World '30 4 0 1 31 2'; Press 358 130; Shot 'here'; Fresh; Press 497 482; Shot 'sure'; Check (@(Clicks).Count -eq 0 -and (Log) -notmatch 'sell: plan') 'one press only asks'; Press 497 482; Start-Sleep 5; Shot 'closed'; Trace; Check (@(Clicks).Count -eq 0) 'with the stall closed it clicks nothing'
Main 580; Press (580 + 258) 39; Shot 'pinned'; Book $away; Main 0 530; Press 420 300; Check (-not (Button)) 'no button with the stall closed'; Tap 69; $t = Seen $true 6; Check ($t -ge 0) "Sell here shows in the main window after $t s"; Shot 'button'
Press 849 177; $t = Seen $false 6; Check ($t -ge 0) "and goes after the stall closes ($t s)"; Press 420 300; Tap 69; $null = Seen $true 6
$n0 = (Log).Length; Fresh; Tap 117; Start-Sleep 2; Check (-not (Button)) 'not while fishing'; Tap 117; Start-Sleep 1; Check ((Log).Substring($n0) -match 'F6 on' -and (Log).Substring($n0) -match 'F6 off') 'F6 fishes and stops as usual'
Press 420 300; $null = Seen $true 6; Press 342 647; Main 1000; Book 0; Shot 'page'
foreach ($how in 'runs', 'F6', 'mouse') { Fresh; $n0 = (Log).Length; Book 0; Press 497 482; Press 497 482; if ($how -eq 'F6') { Tap 117 } elseif ($how -eq 'mouse') { Start-Sleep -Milliseconds 1500; for ($i = 0; $i -lt 12; $i++) { [W]::mouse_event(1, 9, 5, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 40 } }; Start-Sleep 1; Shot "mid-$how"; Start-Sleep 12; Shot "run-$how"; $l = (Log).Substring($n0); $l -split "`n" | select -First 20 | % { Say "$how $($_.TrimEnd())" }; Say "$how clicks $(@(Clicks) -join ', ')"; Check ($l -match 'to sell here|F6' -or $how -eq 'mouse') "$how`: it began"; Check ($l -notmatch 'Open the stall first') "$how`: the stall is seen behind the Catch book"; Check ($l -notmatch 'F6 on') "$how`: fishing stays off"; Check ($l -notmatch 'pressed Sell|sell: sold') "$how`: nothing sold"; Check ([K]::Down() -eq '') "$how`: every key and button is up" }
Book 0; Shot 'end'; $p.Refresh(); Check (-not $p.HasExited) 'still open'; Check (-not ((Log) -match 'unhandled|tick:|Exception')) 'no errors'; $p.Kill(); if ($bad) { exit 1 }; exit 0
}
if ($Part -eq 'keep') {
# Sell or Keep
$letters = '1', '7', '2', '3', '4', '5', '8', '6'; $names = 'Common', 'Uncommon', 'Rare', 'Epic', 'Legend', 'Mythic', 'Wonder', 'Event'
foreach ($i in 0, 1, 2, 3, 4, 7) { $was = Row $i; Press 507 (216 + 30 * $i); $k = Kept; Check ($k.Split('|')[1].Contains($letters[$i])) "$($names[$i]) to Keep is saved ($k)"; Check ((Row $i) -ne $was) "$($names[$i]): the count changes" }
Shot 'keepall'; $k = Kept; Check ($k -eq '1|12345678|200|1|1') "all eight are kept ($k)"
foreach ($i in 5, 6) { $was = Row $i; $k = Kept; Press 507 (216 + 30 * $i); Check ((Kept) -eq $k) "$($names[$i]): one click changes nothing"; Press 507 (216 + 30 * $i); Check (-not (Kept).Split('|')[1].Contains($letters[$i])) "$($names[$i]): the second click does ($(Kept))"; Check ((Row $i) -ne $was) "$($names[$i]): the count changes" }
Press 540 558; Press 540 588; Press 363 620; Shot 'keepset'; $k = Kept; Check ($k -eq '1|123467|150|0|0') "the other rules are saved ($k)"; $r5 = Row 5; $r0 = Row 0
Shut; Open; Press 552 130; Shot 'keepagain'; Check ((Kept) -eq $k -and (Row 5) -eq $r5 -and (Row 0) -eq $r0) 'all of it is the same after a restart'
foreach ($i in 0, 1, 2, 3, 4, 7) { $was = Row $i; Press 507 (216 + 30 * $i); Check ((Row $i) -ne $was -and -not (Kept).Split('|')[1].Contains($letters[$i])) "$($names[$i]) back to Sell" }
Press 507 366; Press 507 396; Press 540 558; Press 540 588; Press 443 620; Check ((Kept) -eq '1|58|200|1|1') "as it began ($(Kept))"
# Training off, nothing set up: F6 fishes as before
Press 421 130; Book $away; Set-World '11 8 0 1 31 2'; Press 300 300; Fresh; Tap 117; $t = Fishes 10; Check ($t -ge 0 -and $t -lt 5) "training off, nothing set up: F6 fishes after $t s"; Start-Sleep 3; Tap 117; Until 'F6 off' 5 'and F6 stops it'; Start-Sleep 1; Check (@(Keys | ? { $_ -match '[+-](87|65|83|68|69|84|37|39)$' }).Count -eq 0 -and (Count 'walk: ') -eq 0) 'no walking, no turning'
}
if ($Part -match '^trip') { Press 421 130; Book $away; $good = 0
 foreach ($n in 1..4) { $sx = 11 + 3 * $n; $w = "$sx 8 $(25 * $n) 1 31 2"; Set-World $w; $o = Count $ends; Fresh; Book 0; Press 279 593; Book $away; [Windows.Forms.Cursor]::Position = New-Object Drawing.Point 420, 300; $e = Ends $o 100; $f = Off $sx 8; $q = Pos
  $safe = $e -match 'There and back' -or $e -match 'recognize'; if ($e -match 'There and back') { $good++ }; Check ($safe -and ($e -notmatch 'There and back' -or $f -lt 2.4) -and [K]::Down() -eq '') "from $w : $e, off by $f, camera off by $([Math]::Round([double]$q[2] - 25 * $n, 1))"; if ($e -notmatch 'There and back') { Trace } }
 Say "$good of 4 came back right" }
if ($Part -eq 'train') {
Press 421 130; Book $away
# From any place to the stall by its coin sign
Set-World '11 8 0 1 31 2'; $o = Count $ends; Fresh; Book 0; Press 279 593; Book $away; [Windows.Forms.Cursor]::Position = New-Object Drawing.Point 420, 300; Start-Sleep -Milliseconds 100; $at = [Windows.Forms.Cursor]::Position
Start-Sleep 6; Shot 'looking'; $e = Ends $o 170; Say "ended: $e, now $(Pos)"; Trace; Shot 'back'
Check ($e -match 'There and back' -and $e -notmatch 'But') 'no spot set: to the stall by the coin sign and back'; $f = Off 11 8; Check ($f -lt 1.5) "back at the same place, off by $f (the cat is about 1.6 wide)"
Check (@(Keys | ? { $_ -match '\+39$' }).Count -gt 0) 'the arrow keys reach the game'; $rd = @(Get-Content $d\keys.txt | ? { $_ -match 'right down' }).Count; $ru = @(Get-Content $d\keys.txt | ? { $_ -match 'right up' }).Count; Check ($rd -gt 0 -and $rd -eq $ru) "the right button reaches it, $rd down and $ru up"
$q = Pos; Check ([Math]::Abs([double]$q[4] - 0.95) -lt 0.06) "the camera looks as far down as before ($($q[4]))"
$to = [Windows.Forms.Cursor]::Position; Check ($at -eq $to) "the cursor is back ($at, $to)"; Check ([K]::Down() -eq '' -and $q[5] -eq '0') 'every key and button is up'; Check (@(Keys | ? { $_ -match '\+69$' }).Count -eq 1 -and @(Clicks).Count -eq 1) "E once, one click ($(Clicks))"
[regex]::Matches((Log), 'walk: .*') | % { Say $_.Value.Trim() }; Book 0; Shot 'counted'; Book $away
# Training on, three places: F6 only fishes, at once, also with a hand on the mouse
Set-World '11 8 0 1 31 2'; Book 0; Press 466 182; Shot 'training'; Check ((Get-Content "$m\training.txt" -EA 0) -eq '1') 'training is on'; Book $away; $w = Count 'walk: '
function Nudged($secs) { for ($i = 0; $i -lt $secs * 10; $i++) { [W]::mouse_event(1, $(if ($i % 2) { 3 } else { [uint32]4294967293 }), 0, 0, [UIntPtr]::Zero); if (@(Keys | ? { $_ -match '\+49$' }).Count) { return $i / 10 }; Start-Sleep -Milliseconds 100 }; return -1 }
foreach ($c in @('a stall in sight', '11 8 0 1 31 2'), @('no stall anywhere', '11 8 0 1 9999 0')) { foreach ($hand in $false, $true) { $h0 = if ($hand) { 'hand on the mouse' } else { 'hands off' }; Set-World $c[1]; Press 300 300; Fresh; $o = Count 'F6 off'; Tap 117; $t = if ($hand) { Nudged 10 } else { Fishes 10 }; Check ($t -ge 0 -and $t -lt 5) "training on, $($c[0]), ${h0}: F6 fishes after $t s"; Start-Sleep 3; Tap 117; Start-Sleep 2; Check ((Count 'F6 off') -eq ($o + 1)) "$($c[0]), ${h0}: F6 stops it"; Check (@(Keys | ? { $_ -match '[+-](87|65|83|68|69|84|37|39)$' }).Count -eq 0 -and (Count 'walk: ') -eq $w) "$($c[0]), ${h0}: no walking, no turning" } }
Book 0; Press 466 182; Shot 'nostall'
}
if ($Part -match 'stop') {
Press 421 130; Book $away
# What must stop it, first while the camera turns, then while the cat walks
function Begin($key) { Set-World '11 8 0 1 31 2'; $script:o = Count $ends; Fresh; Book 0; Press 279 593; Book $away; for ($i = 0; $i -lt 2400 -and -not (@(Keys | select -Last 1) -match "\+$key$"); $i++) { Start-Sleep -Milliseconds 25 }; Check ($i -lt 2400) "key $key is held" }
function Stopped($what) { Start-Sleep 2; $e = Ends $o 10; $dn = [K]::Down(); Check ($dn -eq '') "${what}: every key and button is up ($dn)"; $n = @(Get-Content $d\keys.txt).Count; $a = "$(Pos)"; Start-Sleep 5; Check (@(Get-Content $d\keys.txt).Count -eq $n -and "$(Pos)" -eq $a) "${what}: nothing goes on ($e)"; Check ((Fishes 0.2) -lt 0) "${what}: no fishing" }
foreach ($key in $(if ($Part -eq 'stop1') { 39 } else { 87 })) {
  Begin $key; Tap 117; Stopped "F6 at key $key"
  Begin $key; Start-Sleep -Milliseconds $(if ($key -eq 39) { 110 } else { 300 }); [W]::mouse_event(1,6,6,0,[UIntPtr]::Zero); Stopped "a hand on the mouse at key $key"; Check ((Ends 0 0) -match 'You used') 'and it says why'
  Begin $key; Set-Content $d\front.on ([string][long]$b); Start-Sleep 1; Say "front: $([W]::Front())"; Check ([W]::Front() -notmatch 'Fake') 'another window is in front'; Stopped "another window at key $key" }
}
if ($Part -eq 'travel') {
# A spot, and the way there from the travel menu
Press 421 130; Book $away; Set-World '11 8 0 1 11 21'; Book 0; Press 122 593; Book $away; Start-Sleep 5; Down 87; Start-Sleep -Milliseconds 700; Up 87; Start-Sleep 2; Tap 69; Start-Sleep 3; Press 849 177; Start-Sleep 2; Down 83; Start-Sleep -Milliseconds 700; Up 83; Until 'walk: Spot saved' 15 'a spot is set'; Start-Sleep 2; $q = Pos; $hx = [double]$q[0]; $hy = [double]$q[1]; Say "home $q"
Book 0; Press 102 356; Press 102 356; Shot 'spot'; Press 487 130; Shot 'travel'; Set-World '40 30 0 3 11 21'; Press 122 537; Book $away; Start-Sleep 4; Tap 84; Start-Sleep 2; Shot 'menu'; Press 650 281; Start-Sleep 9; Down 87; Start-Sleep -Milliseconds 750; Up 87; Start-Sleep 3; $f = Off $hx $hy; Say "shown to $(Pos), off by $f"; if ((Log) -notmatch 'Way saved') { Tap 117 }; Until 'walk: Way saved' 40 'the way there is saved'; Start-Sleep 3; Book 0; Shot 'shown'; Say "spot: $(Get-ChildItem "$m\walk" -Recurse | % { $_.Name })"
[regex]::Matches((Log), 'walk: .*') | select -Last 8 | % { Say $_.Value.Trim() }
Set-World '40 30 0 3 11 21'; Fresh; $o = Count $ends; Press 507 252; Book $away; $e = Ends $o 120; Trace; Shot 'arrived'; $q = Pos; $f = Off $hx $hy; Say "ended: $e, now $q"; [regex]::Matches((Log), '(walk|travel): .*') | select -Last 12 | % { Say $_.Value.Trim() }; Check (@(Keys | ? { $_ -match '\+84$' }).Count -ge 1 -and [bool](Select-String -Path $d\keys.txt -Pattern ' go 1$')) 'T opens the travel menu and the click on Go arrives'; Check ($f -lt 1.5 -and $q[3] -eq '1') "it walked to the spot, off by $f"; Check ([K]::Down() -eq '') 'every key and button is up'
}
if ($Part -eq 'learn') {
Press 421 130; Shot 'page'; Book $away
function Learned { "$(Get-Content "$m\learned.txt" -Raw -EA 0)".Trim() }
function Run { Press 300 300; Fresh; Tap 117; $t = Fishes 10; Start-Sleep 3; Tap 117; Start-Sleep 1; $t }
function Go-Stall { Start-Sleep 5; Fresh; Down 87; Start-Sleep -Milliseconds 700; Up 87; Start-Sleep 2; Tap 69; Start-Sleep 3; Press 849 177; Start-Sleep 2; Down 83; Start-Sleep -Milliseconds 700; Up 83; Start-Sleep 8 }
function Cpu { $p.Refresh(); $a = $p.TotalProcessorTime.TotalMilliseconds; Start-Sleep 15; $p.Refresh(); [Math]::Round(($p.TotalProcessorTime.TotalMilliseconds - $a) / 150, 1) }
$mine = '+87 -87 +69 -69 +83 -83'
function Did { (Keys | % { $_.Split(' ')[1] }) -join ' ' }
# Off
Set-World '11 8 0 1 11 21'; $t = Run; Check ($t -ge 0 -and $t -lt 5) "off: F6 fishes after $t s"; Go-Stall; Check (-not (Test-Path "$m\learned.txt") -and (Count 'learning: ') -eq 0) 'off: it learns nothing from a walk'; Check ((Did) -eq $mine) "off: no key of its own ($(Did))"; Say "off: processor $(Cpu)% of one core"
# On: F6 while it watches
Book 0; Press 470 186; Check ((Get-Content "$m\training.txt" -EA 0) -eq '1') 'training is on'; Shot 'on'; Book $away
Set-World '11 8 0 1 11 21'; $t = Run; Start-Sleep 4; $t = Run; Check ($t -ge 0 -and $t -lt 5) "on: F6 while it watches fishes after $t s"; Check ((Count 'F6 on') -eq (Count 'F6 off')) 'and F6 stops it'
Start-Sleep 3; Fresh; Say "on, watching: processor $(Cpu)% of one core"; Check (@(Keys).Count -eq 0) 'watching presses nothing'
# A walk to the stall and back
Go-Stall; Until 'learning: a walk to' 25 'on: it learns the walk'; Check ((Did) -eq $mine) "on: no key of its own ($(Did))"; Check ((Learned) -eq '1|0|0') "counted ($(Learned))"; $q = Pos; $hx = [double]$q[0]; $hy = [double]$q[1]; Check ([K]::Down() -eq '') 'every key and button is up'
Book 0; Start-Sleep 1; Shot 'learned'; Press 102 356; Press 102 356; Shot 'area'; Book $away
# T in a chat
Set-Content $d\chat.on 1; Press 420 300; Fresh; $n0 = (Log).Length; Tap 84; Start-Sleep 7; Check ((Did) -eq '+84 -84') "T in a chat: nothing pressed ($(Did))"; Check ((Learned) -eq '1|0|0') 'T in a chat: nothing learned'; $t = Run; Check ($t -ge 0 -and $t -lt 5) "after T in a chat F6 fishes after $t s"; Remove-Item $d\chat.on
# The way after the travel menu
Set-World '40 30 0 3 11 21'; Press 420 300; Start-Sleep 2; Fresh; Tap 84; Start-Sleep 3; Shot 'menu'; Press 650 281; Start-Sleep 9; Down 87; Start-Sleep -Milliseconds 750; Up 87; Start-Sleep 3; Say "walked to $(Pos), home $hx $hy"; Tap 117; Start-Sleep 6; Tap 117; Start-Sleep 2; Check ((Learned) -eq '1|1|0') "it learns the way after the travel menu ($(Learned))"; Check (@(Keys | ? { $_ -match '\+(65|68|37|39|83)$' }).Count -eq 0) 'no steps of its own'
Shut; Open; Shot 'again'; Check ((Learned) -match '^1\|') 'it is remembered after a restart'; Press 470 186; Check ((Get-Content "$m\training.txt" -EA 0) -ne '1') 'and training turns off'; Book $away
Say "off again: processor $(Cpu)% of one core"; Check (-not ((Log) -match 'unhandled|tick:|Exception')) 'no errors'
}
Book 0; Shot 'end'; $p.Refresh(); Check (-not $p.HasExited) 'still open'; (Log) -split "`n" | % { Write-Host "LOG $_" }
if ($bad) { exit 1 }
