# The phone view: pairing with typed text, a restart, a run, a server that stops, going back. The pairing key is never shown.
$ErrorActionPreference = 'Stop'; $Case = 'phone'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }
function Shot($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG g-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
Copy-Item $(if (Test-Path trial\phone.exe) { 'trial\phone.exe' } else { (Get-Item publish\MeowCast_v*.exe).FullName }) $d\MeowCast.exe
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

$env:MEOWCAST_DATA = 'C:\srv'; New-Item -ItemType Directory C:\srv -Force | Out-Null; tar -xzf trial\server.tar.gz -C C:\srv
function Server { $script:srv = Start-Process C:\srv\phone-windows.exe -PassThru -WindowStyle Hidden -RedirectStandardOutput C:\srv\out.txt -RedirectStandardError C:\srv\err.txt; for ($i = 0; $i -lt 40; $i++) { Start-Sleep -Milliseconds 250; try { Invoke-RestMethod http://localhost:8420/api/health -TimeoutSec 2 | Out-Null; return } catch { } } }
Server; $key = [regex]::Match((Get-Content C:\srv\out.txt, C:\srv\err.txt -Raw) -join ' ', '[Kk]ey:\s+(\S+)').Groups[1].Value; Write-Host "::add-mask::$key"; Check ($key.Length -eq 14) 'the server gives a key'
function Shut { if (-not $p.HasExited) { $p.CloseMainWindow() | Out-Null; if (-not $p.WaitForExit(9000)) { $p.Kill(); $p.WaitForExit() } } }
function Win($x) { for ($i = 0; $i -lt 60 -and ($script:h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 4; [W]::SetWindowPos($h, [IntPtr](-1), $x, 0, 0, 0, 1) | Out-Null; Start-Sleep 1 }
function Open { Remove-Item "$m\meowcast.log" -EA 0; $script:p = Start-Process $d\MeowCast.exe -PassThru; Win 580 }
function At($x, $y) { Press (580 + $x) $y }
function Page { At 372 200; Shot "options$($script:k0++)"; At 128 521 }
function Typed($k) { At 155 431; Start-Sleep 1; $script:w0 = [W]::Find('Pair with your phone server'); if ($w0 -eq [IntPtr]::Zero) { Check $false 'the box opens'; return }; $r = New-Object 'int[]' 4; [G]::GetWindowRect($w0, $r) | Out-Null
  Press ($r[0] + 120) ($r[1] + 31 + 50); [Windows.Forms.SendKeys]::SendWait('^a{DEL}localhost:8420'); Start-Sleep -Milliseconds 300; if (-not $script:seen) { Shot 'box'; $script:seen = 1 }; [Windows.Forms.SendKeys]::SendWait('{TAB}'); [Windows.Forms.SendKeys]::SendWait($k); [Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 4 }
Add-Type 'using System;using System.Runtime.InteropServices;public class G{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool ShowWindow(IntPtr h,int n);}'
$k0 = 0; $seen = 0; Open; Page; Shot 'page'; Typed 'aaaa-aaaa-aaaa'; Shot 'wrong'; Check ((Log) -match "phone: That key doesn't match" -and -not (Test-Path "$m\phone.key")) 'a wrong key is refused, and says so'
Typed $key.ToLower(); Shot 'paired'; Check ((Log) -match 'phone: paired') 'the typed address and key pair it'; Until 'phone: connected' 10 'connected'
$raw = [IO.File]::ReadAllBytes("$m\phone.key"); $as = [Text.Encoding]::ASCII.GetString($raw); Check ($raw.Length -gt 100 -and $as -notmatch '[A-Z0-9]{16}') "phone.key is encrypted ($($raw.Length) bytes)"; Say "phone.ini $((Get-Content "$m\phone.ini" -Raw) -replace '[0-9a-f]{16}', '<id>')"
# The code, looked at without showing it
At 218 520; Start-Sleep 2; $b0 = New-Object Drawing.Bitmap 171, 171; ([Drawing.Graphics]::FromImage($b0)).CopyFromScreen(620, 361, 0, 0, $b0.Size); $dark = 0; for ($y = 0; $y -lt 171; $y += 3) { for ($x = 0; $x -lt 171; $x += 3) { if ($b0.GetPixel($x, $y).GetBrightness() -lt 0.3) { $dark++ } } }; Check ($dark -gt 1000 -and $dark -lt 2300) "a code shows ($dark of 3249 dark)"; At 316 520; Shot 'hidden'
# A restart
Shut; Open; Until 'phone: connected' 15 'after a restart it is still paired'; Page; Shot 'again'
At 208 580; Start-Sleep 1; Check ((Get-Content "$m\phone.ini" -Raw) -match '^False') 'Send to phones off is saved'; Shot 'off'; At 208 580; Start-Sleep 3; Check ((Get-Content "$m\phone.ini" -Raw) -match '^True') 'and on again'; Shut
# A phone watches a run
$body = '{"key":"' + $key + '","name":"test","kind":"phone"}'; $c = New-Object Microsoft.PowerShell.Commands.WebRequestSession; Invoke-RestMethod http://localhost:8420/api/pair -Method Post -ContentType 'application/json' -Body $body -WebSession $c | Out-Null
$tok = $c.Cookies.GetCookies('http://localhost:8420')[0]; Write-Host "::add-mask::$($tok.Value)"
function Watch { $script:n0++; $script:file = "C:\srv\stream$n0.txt"; $script:cu = Start-Process curl.exe "-sN -b $($tok.Name)=$($tok.Value) http://localhost:8420/api/stream -o $file" -PassThru -WindowStyle Hidden }
function Stream { $f = [IO.File]::Open($file, 'Open', 'Read', 'ReadWrite'); $t = (New-Object IO.StreamReader $f).ReadToEnd(); $f.Close(); $t }
Start-Process $d\RobloxPlayerBeta.exe '570 700'; for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
$n0 = 0; Watch; Remove-Item "$m\meowcast.log"; [IO.File]::WriteAllText("$m\updates\run.txt", ('used=600000','minutes=0','elapsed=590000','casts=9','bites=5','caught=4','failed=1','reels=5','rows=0',"game=$($g.ToInt64())",'x=200','y=420','left=580','top=0','back=1' -join "`n") + "`n")
Press 200 420; $p = Start-Process $d\MeowCast.exe -PassThru; Until 'fishing on after' 30 'a run is going'; Start-Sleep 5; $t = Stream; Check ($t -match '"fishing":true' -and $t -match '"caught":4') 'the phone sees the run and its counters'
$h = [W]::Find('MeowCast'); [G]::ShowWindow($h, 6) | Out-Null; Start-Sleep 2; $a = (Stream).Length; Start-Sleep 6; $z = (Stream).Length; Check ($z -gt $a) "minimized, it still follows ($($z - $a) more bytes in 6 s)"
Start-Sleep 20; $n1 = Count 'resuming, attempt'; $srv.Kill(); Until 'phone: Unable' 15 'the server is gone'; for ($i = 0; $i -lt 700 -and (Count 'resuming, attempt') -lt ($n1 + 2); $i++) { Start-Sleep -Milliseconds 100 }; Check ((Count 'resuming, attempt') -ge ($n1 + 2)) "with the server gone it goes on casting ($n1, then $(Count 'resuming, attempt') tries)"
$odd = @((Log) -split "`n" | ? { $_ -match 'stopped:|tick:' -and $_ -notmatch 'Check rod in slot 1' }); Check ($odd.Count -eq 0) "no other stop ($odd)"
$was = Count 'phone: connected'; Server; for ($i = 0; $i -lt 700 -and (Count 'phone: connected') -le $was; $i++) { Start-Sleep -Milliseconds 100 }; Check ((Count 'phone: connected') -gt $was) "it connects again by itself, after $([int]($i / 10)) s"
(Log) -split "`n" | % { Write-Host "LOG $_" }; Press 200 420; [W]::keybd_event(117,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(117,0,2,[UIntPtr]::Zero); Until 'F6 off' 5 'F6 stops it'; Shut
# The normal version with these files, then back to the beta
Copy-Item $d\MeowCast.exe $d\beta.exe; Copy-Item trial\pull.exe $d\MeowCast.exe -Force; Open; At 372 200; Shot 'normal'; Check (-not $p.HasExited -and (Log) -notmatch 'crash|Exception') 'the normal version opens with these files'; Shut; Say "after going back: phone.ini $(Test-Path "$m\phone.ini"), set aside $(Test-Path "$m\beta-settings\phone.ini"), phone.key $(Test-Path "$m\phone.key")"
Copy-Item $d\beta.exe $d\MeowCast.exe -Force; Open; Page; Shot 'betaagain'; Say "in the beta again: phone.ini $(Test-Path "$m\phone.ini"), connected $((Log) -match 'phone: connected')"
if ((Log) -notmatch 'phone: connected') { Typed $key.ToLower(); Until 'phone: connected' 10 'back in the beta it can be paired again' }
At 340 580; Shot 'sure'; Check (Test-Path "$m\phone.key") 'Disconnect asks first'; At 340 580; Start-Sleep 3; Check (-not (Test-Path "$m\phone.key")) 'then forgets the server'; Shot 'gone'; Shut
$srv.Kill(); if ($bad) { exit 1 }
