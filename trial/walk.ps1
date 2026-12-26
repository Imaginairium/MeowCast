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
function Keys { @(Get-Content $d\keys.txt -EA 0) }
function Held { $h = @{}; foreach ($l in Keys) { $c = $l.Split(' ')[1]; if ($c[0] -eq '+') { $h[$c.Substring(1)] = 1 } else { $h.Remove($c.Substring(1)) } }; $h.Remove('117'); $h.Count }
$p = Start-Process $d\MeowCast.exe -PassThru; for ($i = 0; $i -lt 60 -and ($h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 5
Start-Process $d\RobloxPlayerBeta.exe '570 700'; Start-Sleep 3
$r = New-Object 'int[]' 4
[W]::SetWindowPos($h, [IntPtr](-1), 580, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; Press (580 + 349) 546; Start-Sleep 2
$b = [W]::Find('MeowCast  /  Catch book'); Check ($b -ne [IntPtr]::Zero) 'the Catch book opens'
# The book stands to the right, half off the screen, so the game stays free. It comes back to be clicked.
function Book($x) { [W]::SetWindowPos($b, [IntPtr](-1), $x, 0, 0, 0, 1) | Out-Null; Start-Sleep -Milliseconds 500 }
Book 0; Press 297 83; Press 333 130; Shot 'page'
Press 122 515; Book 590; Start-Sleep 5; Say "front: $([W]::Front())"
Down 87; Start-Sleep -Milliseconds 2000; Down 68; Start-Sleep -Milliseconds 300; Up 87; Start-Sleep -Milliseconds 300; Up 68; Start-Sleep 4; Shot 'watching'
Down 69; Start-Sleep -Milliseconds 100; Up 69; Start-Sleep 1; Press 200 300; Press 250 400; Down 27; Start-Sleep -Milliseconds 100; Up 27; Start-Sleep 2
Down 65; Start-Sleep -Milliseconds 400; Up 65; Down 83; Start-Sleep -Milliseconds 1500; Up 83
Until 'walk: Walk saved' 15 'teaching saw the keys held in the game'; Book 0; Shot 'taught'; $all = Keys; $all | % { Say "taught $_" }; $taught = @($all | ? { $_ -notmatch '[+-](69|27)$' })
Check ((($all | % { $_.Split(' ')[1] }) -join ' ') -eq '+87 +68 -87 -68 +69 -69 +27 -27 +65 -65 +83 -83') 'MeowCast pressed no key of its own while recording'
Add-Type -AssemblyName System.IO.Compression.FileSystem
function Zips { @(Get-ChildItem ([Environment]::GetFolderPath('Desktop')) -Filter 'MeowCast selling*.zip' | sort LastWriteTime) }
for ($i = 0; $i -lt 30 -and (Zips).Count -eq 0; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 1; $z = Zips; Check ($z.Count -eq 1) "the recording is on the desktop ($($z.Name), $([int]($z[0].Length / 1024)) KB)"
Remove-Item C:\sold -Recurse -EA 0; [IO.Compression.ZipFile]::ExtractToDirectory($z[0].FullName, 'C:\sold'); $sold = Get-Content C:\sold\selling.txt; $sold | % { Say "sold $_" }; Get-ChildItem C:\sold | % { Say "file $($_.Name) $($_.Length)" }
foreach ($w in 'size 570x700', ' E down', 'left down at 200,300$', 'left down at 250,400$', 'Esc down') { Check ([bool]($sold -match $w)) "written down: $w" }
$n = 0; Get-ChildItem C:\sold\sell-*.jpg | select -First 3 | % { $n++; $t = [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName)); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG sold-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
Check (-not (Test-Path "$m\selling\selling.txt")) 'nothing is left waiting'; Check ((Log) -notmatch 'recording: sent') 'nothing was sent'
Remove-Item $d\keys.txt; Press 300 515; Book 590; Until 'walk: (?!start|stall|back|practice|teaching|Walk saved).+' 40 'practice ends'; [regex]::Matches((Log), 'walk: .*') | % { Say $_.Value.Trim() }
Check ((Log) -match 'walk: There and back') 'it says it is back on the same spot'
$did = Keys; $did | % { Say "did $_" }
$only = { param($l) ($l | % { $_.Split(' ')[1] }) -join ' ' }; Check ((& $only $did) -eq (& $only $taught)) "the same keys in the same order ($(& $only $did))"
if ($did.Count -eq $taught.Count) { $worst = 0; for ($i = 1; $i -lt 4; $i++) { $worst = [Math]::Max($worst, [Math]::Abs((($did[$i].Split(' ')[0]) - ($did[0].Split(' ')[0])) - (($taught[$i].Split(' ')[0]) - ($taught[0].Split(' ')[0])))) }; Check ($worst -lt 60) "timing on the way there is within $worst ms" }
Check ((Held) -eq 0) 'every key is up'; Book 0; Shot 'practiced'
# F6 while W is held
Remove-Item $d\keys.txt; Press 300 515; Book 590; for ($i = 0; $i -lt 300 -and (Held) -eq 0; $i++) { Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 400; Check ((Held) -eq 1) 'W is held, midway'
Down 117; Start-Sleep -Milliseconds 80; Up 117; Start-Sleep 2; Check ((Held) -eq 0) 'F6 lets go of every key'; $n = (Keys).Count; Start-Sleep 5; Check ((Keys).Count -eq $n) 'and nothing is pressed after that'; Check (-not ((Log) -match 'F6 on')) 'F6 did not start fishing then'
[regex]::Matches((Log), 'walk: .*') | select -Last 2 | % { Say $_.Value.Trim() }
# A person's key stops it too
Remove-Item $d\keys.txt; Book 0; Press 300 515; Book 590; for ($i = 0; $i -lt 300 -and (Held) -eq 0; $i++) { Start-Sleep -Milliseconds 50 }; Start-Sleep -Milliseconds 300; [W]::mouse_event(1,5,5,0,[UIntPtr]::Zero); Start-Sleep 2; Check ((Held) -eq 0 -and (Log) -match 'You used the mouse') 'a moved mouse stops it'
# F6 in the middle of a recording, after one click
Book 0; Press 122 515; Book 590; Start-Sleep 5; Down 87; Start-Sleep -Milliseconds 800; Up 87; Start-Sleep 4; Press 220 320; Start-Sleep 1; Down 117; Start-Sleep -Milliseconds 80; Up 117; Start-Sleep 4
Check ([regex]::Matches((Log), 'recording: \d+ pictures, 1 clicks').Count -eq 1) 'F6 ends the recording and keeps it'; Check (-not ((Log) -match 'F6 on')) 'and fishing stays off'; Check ((Zips).Count -ge 1 -and (Log) -match '(?s)saved on the desktop.*saved on the desktop') 'the second recording is saved too'
Down 117; Start-Sleep -Milliseconds 80; Up 117; Until 'F6 on' 5 'F6 starts fishing as usual'; Start-Sleep 1; Down 117; Start-Sleep -Milliseconds 80; Up 117; Until 'F6 off' 5 'and stops it'
Shot 'end'; $p.Refresh(); Check (-not $p.HasExited) 'still open'; (Log) -split "`n" | % { Write-Host "LOG $_" }
if ($bad) { exit 1 }
