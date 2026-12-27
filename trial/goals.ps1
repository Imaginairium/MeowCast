# Fishing goals: the page, saving, and a run that ends when the goal is met.
$ErrorActionPreference = 'Stop'; $Case = 'goals'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
New-Item -ItemType Directory "$env:LOCALAPPDATA\MeowCast" -Force | Out-Null; [IO.File]::WriteAllText("$env:LOCALAPPDATA\MeowCast\book.ini", "True|0|0|600|612")
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }
function Shot($n) { $s = [Windows.Forms.Screen]::PrimaryScreen.Bounds; $b = New-Object Drawing.Bitmap $s.Width, $s.Height; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $q0 = New-Object IO.MemoryStream; $b.Save($q0, [Drawing.Imaging.ImageFormat]::Jpeg); $t = [Convert]::ToBase64String($q0.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG g-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
Copy-Item (Get-Item publish\MeowCast_v*.exe).FullName $d\MeowCast.exe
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

function Close { if (-not $p.HasExited) { $p.CloseMainWindow() | Out-Null; if (-not $p.WaitForExit(8000)) { $p.Kill(); $p.WaitForExit() } } }
function Open($x) { $script:p = Start-Process $d\MeowCast.exe -PassThru; for ($i = 0; $i -lt 60 -and ($script:h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }; Start-Sleep 5
  [W]::SetWindowPos($h, [IntPtr](-1), 580, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; Press (580 + 349) 546; Start-Sleep 2; $script:b = [W]::Find('MeowCast  /  Catch book'); Check ($b -ne [IntPtr]::Zero) 'the Catch book opens'; [W]::SetWindowPos($h, [IntPtr](-1), 1000, 0, 0, 0, 1) | Out-Null; [W]::SetWindowPos($b, [IntPtr](-1), 0, 0, 0, 0, 1) | Out-Null; Start-Sleep 1 }
function Goals { @(Get-Content "$m\goals.txt" -EA 0) }
Start-Process $d\RobloxPlayerBeta.exe '570 700'; for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
# The page: add "Any Rare", 5 of them, with real clicks
Open; $x = 0; foreach ($t in 64, 140, 209, 283, 347, 408, 473, 541) { Press $t 83; $x++; if ($x -in 1, 4, 8) { Shot "tab$x" } }; Press 283 83; Press 520 130; Shot 'add'; Press 330 130; Press 430 130; Press 530 130; Press 200 245; Press 130 514; Shot 'picked'; Press 500 567; Shot 'added'
Goals | % { Say $_ }; Check ((Goals).Count -eq 2 -and (Goals)[1] -match '^rarity\|Rare\|2\|5\|0\|') 'a goal is added and saved'
Press 502 266; Press 538 311; Shot 'switches'; Check ((Goals)[0] -eq '1|go on|only') "both choices are saved ($((Goals)[0]))"; $was = Goals
Close; Open; Press 283 83; Shot 'reopened'; Check (((Goals) -join '/') -eq ($was -join '/')) 'after a restart the goal is the same'
Press 551 183; Start-Sleep 1; Shot 'sure'; Press 551 183; Check ((Goals).Count -eq 1) 'two clicks on the x take it away'; Close
# Fishing: one Rare catch, seen as a gold meter and then a card
function Run($line, $goal) { Remove-Item "$m\meowcast.log", $d\rare.on, $d\card.on, $d\meter.on -EA 0
  [IO.File]::WriteAllText("$m\goals.txt", "$line`r`n$goal|$((Get-Date).Ticks)|0`r`n")
  [IO.File]::WriteAllText("$m\updates\run.txt", ('used=600000','minutes=0','elapsed=590000','casts=9','bites=5','caught=4','failed=1','reels=5','rows=0',"game=$($g.ToInt64())",'x=200','y=420','left=580','top=0','back=1' -join "`n") + "`n")
  Press 200 420; $script:p = Start-Process $d\MeowCast.exe -PassThru; Until 'fishing on after' 30 'the run is going'
  Set-Content $d\rare.on 1; Set-Content $d\meter.on 1; Start-Sleep 6; Set-Content $d\card.on 1; Remove-Item $d\meter.on; Start-Sleep 4; Remove-Item $d\card.on }
Run '1|go on|all' 'rarity|Rare|2|1|0'; Start-Sleep 12; Goals | % { Say $_ }; Check ((Goals)[1] -match '^rarity\|Rare\|2\|1\|1\|\d+\|[1-9]') 'a Rare catch counts'; Check ((Log) -notmatch 'Goals met') 'with "Keep fishing" the run goes on'; Shot 'goon'; (Log) -split "`n" | % { Write-Host "LOG go on: $_" }; Close
Run '1|stop|all' 'rarity|Rare|2|2|1'; Until 'stopped: Goals met' 20 'with "Stop fishing" the run ends'; Goals | % { Say $_ }; Check ((Goals)[1] -match '^rarity\|Rare\|2\|2\|2\|\d+\|[1-9]') '2 of 2'; Start-Sleep 20
Check ((Log).TrimEnd() -notmatch '(?s)Goals met.*(resuming|F6 on)') 'and it stays off'; Shot 'met'; Get-Content "$m\runs.txt" | % { Say "run $_" }; Check ([bool](Select-String -Path "$m\runs.txt" -Pattern 'Every goal was met' -Quiet)) 'Runs says why'; (Log) -split "`n" | % { Write-Host "LOG stop: $_" }; Close
Open; Press 283 83; Shot 'after'; Press 408 83; Shot 'runs'; Close; $was = Goals
# The normal version with those files
Copy-Item trial\pull.exe $d\MeowCast.exe -Force; Open; Press 379 83; Shot 'normal'; Close; Check (((Goals) -join '/') -eq ($was -join '/')) 'the normal version leaves the goals alone'; Check ((Log) -notmatch 'crash|Exception') 'and reads the runs'
if ($bad) { exit 1 }
