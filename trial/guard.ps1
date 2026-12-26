# Unattended runs: another window in front, crashes, quiet spells and slow leaks, against the stand-in game.
param($Case)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
function Say($t) { Write-Host "INFO  $Case  $t" }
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
switch ($Case) {
  'report' {
    Start-Sleep 11; Shot 'next'; $w = Popup 'Some popup'; Start-Sleep 7; Shot 'click'; $w.Kill(); Start-Sleep 1
    function Click($x, $y) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point (580 + $x), $y; Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 1300 }
    Click 372 200; Click 237 521; Shot 'improve'; Click 160 360; Start-Sleep 4
    $z = Get-ChildItem ([Environment]::GetFolderPath('Desktop')) -Filter 'MeowCast report*' | select -First 1; Check ($null -ne $z) "report saved ($($z.Name))"
    Add-Type -AssemblyName System.IO.Compression.FileSystem; $a = [IO.Compression.ZipFile]::OpenRead($z.FullName); $r = New-Object IO.StreamReader ($a.Entries | ? Name -eq 'report.txt').Open(); $t = $r.ReadToEnd(); $a.Dispose()
    $i = $t.IndexOf('PC started'); Check ($i -ge 0) 'has a PC started line'; if ($i -ge 0) { $t.Substring($i, [Math]::Min(1500, $t.Length - $i)) -split "`n" | select -First 14 | % { Say $_.TrimEnd() } }; Check (-not ($t -match 'not readable')) 'Windows log was readable' 
    $e = @(Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,42,107,1001,1074,4101,6005,6006,6008; StartTime=(Get-Date).AddHours(-24)} -EA 0); Say "Windows itself has $($e.Count) such entries"; $e | select -First 12 | % { Say "  $($_.TimeCreated.ToString('yyyy-MM-dd HH:mm:ss')) $($_.Id) $($_.ProviderName)" } }
  'front' {
    Start-Sleep 15; $w = Popup 'Some popup'; [Windows.Forms.Cursor]::Position = New-Object Drawing.Point 150, 650
    Until 'waiting: .* is in front of Roblox, nobody at the PC' 20 'notices the window in front'
    for ($i = 0; $i -lt 420; $i++) { if ([W]::Front() -eq 'Fake game') { break }; Start-Sleep 1 }
    Check ([W]::Front() -eq 'Fake game') "the game came back to the front after $i s"; Start-Sleep 5
    [regex]::Matches((Log), '.*bringing Roblox back.*') | % { Say $_.Value.Trim() }
    Check ((Log) -match '(?s)bringing Roblox back.*resuming') 'fishing goes on'
    # Once more, in case only the first time is easy.
    Start-Sleep 5; Give ([W]::Find('Some popup')); Check ([W]::Front() -eq 'Some popup') 'the popup is in front again'
    for ($i = 0; $i -lt 200; $i++) { if ([W]::Front() -eq 'Fake game') { break }; Start-Sleep 1 }; Check ([W]::Front() -eq 'Fake game') "second time, after $i s" }
  'user' {
    Start-Sleep 15; $w = Popup 'Some popup'; Start-Sleep 7
    [W]::keybd_event(0x10,0,0,[UIntPtr]::Zero); [W]::keybd_event(0x10,0,2,[UIntPtr]::Zero); Say 'shift pressed'
    $n = 0; for ($i = 0; $i -lt 240; $i++) { if ([W]::Front() -eq 'Fake game') { $n++ }; Start-Sleep 1 }
    Check ($n -eq 0) "never pulled away in 240 s after a key press"; Check (-not ((Log) -match 'bringing Roblox back')) 'no try in the log'
    # The mouse moved by a person just before the window came up counts too.
    $w.Kill(); Start-Sleep 1; [Windows.Forms.Cursor]::Position = $spot; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep 12
    $w = Popup 'Another popup'; [W]::mouse_event(1,5,5,0,[UIntPtr]::Zero); Start-Sleep 100
    Check (([W]::Front() -eq 'Another popup') -and -not ((Log) -match 'bringing Roblox back')) "mouse moved: window stays ($([W]::Front()))" }
  'reopen' {
    Start-Sleep 125
    $on = [regex]::Matches((Log), 'fishing on after a crash').Count; $cr = [regex]::Matches((Log), 'crash: ').Count
    Say "$cr crashes, $on times fishing on, open now: $(@(Get-Process MeowCast -EA 0).Count)"; Get-Content "$m\restarts.txt" -EA 0 | % { Say "restart $_" }
    Check ($on -eq 3) "fishes on after the first three crashes ($on)"
    Start-Sleep 45; $cr2 = [regex]::Matches((Log), 'crash: ').Count; $on2 = [regex]::Matches((Log), 'fishing on after a crash').Count
    Check ($on2 -eq 3 -and $cr2 -le 5) "no loop ($cr2 crashes, $on2 resumed)"
    Remove-Item $d\cr.on; Get-Process MeowCast, WerFault -EA 0 | Stop-Process -Force; Start-Sleep 1; Remove-Item "$m\restarts.txt", "$m\meowcast.log", "$m\running.txt" -EA 0
    $p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 6; [W]::keybd_event(0x75,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(0x75,0,2,[UIntPtr]::Zero); Start-Sleep 35
    Check (Test-Path "$m\running.txt") 'a run is being noted'; $p.Kill(); $p.WaitForExit(); $p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 10
    Check ((Log) -match 'ended without a goodbye') 'a killed run is noticed'; Check (-not ((Log) -match 'fishing on after')) 'and fishing stays off' }
  'quiet' {
    Until 'no bite or catch for 15 minutes' 1000 'notices 15 quiet minutes'; $t = Get-Date
    Until '(?s)no bite or catch for 15 minutes.*resuming' 400 'tries again'; Say "waited $([int]((Get-Date) - $t).TotalSeconds) s"; Start-Sleep 30; Check (-not ((Log) -match 'No progress')) 'did not switch off' }
  'leak' {
    $start = Get-Date; $next = 0
    while (((Get-Date) - $start).TotalMinutes -lt 26) {
      Set-Content $d\meter.on 1; Start-Sleep 5; Remove-Item $d\meter.on; Start-Sleep 5
      $min = ((Get-Date) - $start).TotalMinutes
      if ($min -ge $next) { $next += 2.5; $p.Refresh(); Say ("{0:0.0} min: drawing {1}, window {2}, handles {3}, private {4:0.0} MB, working {5:0.0} MB" -f $min, [W]::GetGuiResources($p.Handle, 0), [W]::GetGuiResources($p.Handle, 1), $p.HandleCount, ($p.PrivateMemorySize64 / 1MB), ($p.WorkingSet64 / 1MB)) }
    }
    [regex]::Matches((Log), '.*health:.*') | % { Say $_.Value.Trim() }; Check (-not $p.HasExited) 'still running' }
}
Shot 'end'
(Log) -split "`n" | select -First 40 | % { Write-Host "LOG $Case $_" }; (Log) -split "`n" | select -Last 25 | % { Write-Host "LOG $Case .. $_" }
if ($bad) { exit 1 }
