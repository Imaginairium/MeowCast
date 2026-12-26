# Updates MeowCast in the middle of a run, under an ordinary account, against a stand-in game window.
param($Case)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString()==t){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
[W]::SetProcessDPIAware() | Out-Null
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer'; New-Item $pol -Force | Out-Null; Set-ItemProperty $pol DisableMSI 0 -Type DWord
$pw = ConvertTo-SecureString ('Meow-' + [guid]::NewGuid().ToString('N') + 'A1!') -AsPlainText -Force
New-LocalUser meowtest -Password $pw | Out-Null; Add-LocalGroupMember Users meowtest -EA 0
$cred = New-Object Management.Automation.PSCredential 'meowtest', $pw
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; icacls $d /grant 'meowtest:(OI)(CI)F' | Out-Null
$x = if ($Case -eq 'throwfix') { 'fix' } else { '' }; Copy-Item trial\old$x.msi $d\old.msi; Copy-Item trial\old$x.exe $d\MeowCast.exe
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
$feed = "$d\feed"; New-Item -ItemType Directory "$feed\latest\download", "$feed\download\v12.25" -Force | Out-Null
$lines = @('version=12.25')
foreach ($k in 'msi', 'exe') { $n = "MeowCast_test.$k"; Copy-Item trial\new$x.$k "$feed\download\v12.25\$n"; $lines += "$k=$n", "$k-size=$((Get-Item trial\new$x.$k).Length)", "$k-sha256=$((Get-FileHash trial\new$x.$k).Hash.ToLower())" }
[IO.File]::WriteAllText("$feed\latest\download\update.txt", ($lines -join "`n"))
Start-Process python "-m http.server 8099 --bind 127.0.0.1 -d $feed" -WindowStyle Hidden
function AsUser($n, $code) { Set-Content "$d\$n.ps1" $code; $p = Start-Process powershell "-NoProfile -ExecutionPolicy Bypass -Command `"C:\probe\$n.ps1 *> C:\probe\$n.txt`"" -Credential $cred -WorkingDirectory $d -LoadUserProfile -PassThru; $null = $p.WaitForExit(90000); Get-Content "$d\$n.txt" -EA 0 }
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  $Case  $what" } else { Write-Host "FAIL  $Case  $what"; $script:bad++ } }
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1   # GitHub's console can come up over the game
AsUser 'game' 'Start-Process C:\probe\RobloxPlayerBeta.exe' | Out-Null
for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
$spot = New-Object Drawing.Point 200, 420
[Windows.Forms.Cursor]::Position = $spot; Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep 1
Write-Host "front before: $([W]::Front())"
$portable = $Case -eq 'portable'
$exe = if ($portable) { 'C:\probe\MeowCast.exe' } else { '$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe' }
if ($Case -eq 'crash') { Set-Content $d\crash.on 1 }; if ($Case -like 'throw*') { Set-Content $d\throw.on 1 }
# A run in progress: 10 minutes used of a 60 minute timer, 9 casts, 5 bites, 4 caught.
$seed = 'used=600000','minutes=60','elapsed=590000','casts=9','bites=5','caught=4','failed=1','reels=5','rows=0',"game=$($g.ToInt64())",'x=200','y=420','left=580','top=0','back=1' -join '`n'
# The run on the Runs page began 10 minutes ago, before the seed took over
$t0 = (Get-Date).AddMinutes(-10).ToString('yyyy-MM-dd HH:mm:ss'); $t1 = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss')
AsUser 'begin' ('$env:MEOWCAST_FEED = "http://127.0.0.1:8099/"; $env:MEOWCAST_TRIAL = "25000"; ' + $(if (-not $portable) { '$p = Start-Process msiexec "/i C:\probe\old.msi /qn" -Wait -PassThru; "install code $($p.ExitCode)"; ' }) + '$m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null; [IO.File]::WriteAllText("$m\update.ini", "True|"); [IO.File]::WriteAllText("$m\run-now.txt", "' + "$t0|$t1|9|4|1|0|0||ok|||0|0" + '"); [IO.File]::WriteAllText("$m\updates\run.txt", "' + $seed + '`n"); Start-Process "' + $exe + '"')
$m = "C:\Users\meowtest\AppData\Local\MeowCast"
function Log { (Get-Content "$m\meowcast.log" -Raw -EA 0) + "`n==`n" + (Get-Content "$m\updates\updater.log" -Raw -EA 0) }
function Until($pattern, $secs, $what) { for ($i = 0; $i -lt $secs * 5; $i++) { if ((Log) -match $pattern) { if ($what) { Check $true "$what (after $([int]($i / 5)) s)" }; return }; Start-Sleep -Milliseconds 200 }; Check $false "$what, waited $secs s" }
function F6 { [W]::keybd_event(0x75,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(0x75,0,2,[UIntPtr]::Zero) }
function Version { [Reflection.AssemblyName]::GetAssemblyName($(if ($portable) { 'C:\probe\MeowCast.exe' } else { 'C:\Users\meowtest\AppData\Local\Programs\MeowCast\MeowCast.exe' })).Version.ToString(2) }
function Fishing { for ($i = 0; $i -lt 50; $i++) { if ([W]::Front() -eq 'Fake game') { break }; Start-Sleep -Milliseconds 100 }; Check ([W]::Front() -eq 'Fake game') "game is in front ($([W]::Front()))"; $c = [Windows.Forms.Cursor]::Position; Check ($c -eq $spot) "cursor is where it was ($c)" }
Until 'fishing on after going back, casts 9' 40 'the run is going'
Until 'between casts, casts (\d+), caught 4' 120 'stops between casts'
$left = Get-Date
if ($Case -eq 'nostart') { Set-Content $d\nostart.on 1 }
if ($Case -eq 'f6') { Until 'installing 12.25' 20 'helper is at work'; F6 }
if ($Case -eq 'early') { F6 }
if ($Case -eq 'other') { Start-Process notepad; Start-Sleep 2; $np = [W]::Front(); Write-Host "other window: $np" }
switch -regex ($Case) {
  'installed|portable' {
    Until 'fishing on after the update, casts \d+, caught 4, used 6\d\d s' 60 'fishes on with the same counters and timer'; Write-Host "      0 away for $([int]((Get-Date) - $left).TotalSeconds) s"; Fishing; Check ((Version) -eq '12.25') "version $(Version)"
    Set-Content $d\meter.on 1; Until 'new version is fishing' 40 'the first fish ends the trial'; Remove-Item $d\meter.on; Start-Sleep 2; Check (-not (Get-Process MeowCastHelper -EA 0)) 'helper has left'
    F6; Until 'F6 off\r?\n' 5 'F6 stops it'; Start-Sleep 5; Check ((Get-Process MeowCast -EA 0).Count -eq 1) 'one MeowCast is open' }
  'nofish|crash|nostart|throw' {
    if ($Case -ne 'nostart') { Until 'fishing on after the update' 60 'new version takes over' }
    Until '(?s)fishing on after going back.*fishing on after going back, casts \d+, caught 4, used 6\d\d s' 100 'old version is back and fishes on'; Fishing; Check ((Version) -eq '12.24') "version $(Version)"
    Start-Sleep 25; Check (([regex]::Matches((Log), 'between casts, casts')).Count -eq 1) 'the bad version is not tried again'; Check ((Get-Content "$m\update.ini") -match '^True\|12.25\|') "settings $(Get-Content "$m\update.ini")" }
  'f6|early' {
    Until 'update to 12.25: ok' 60 'the update itself finishes'; Start-Sleep 8; Check ((Log) -match 'F6 off during an update') 'F6 was noticed'; Check (-not ((Log) -match 'fishing on after the update')) 'fishing stays off'; Check ((Version) -eq '12.25') "version $(Version)"
    F6; Until 'F6 on' 5 'F6 starts it again' }
  'other' {
    Until 'fishing on after the update' 60 'reopens'; Start-Sleep 8; Check ([W]::Front() -eq $np) "the other window keeps the keyboard ($([W]::Front()))"
    [Windows.Forms.Cursor]::Position = $spot; Get-Process notepad | Stop-Process -Force; Start-Sleep 1; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Until 'resuming, attempt' 20 'goes on when the game is back in front' }
}
$b = New-Object Drawing.Bitmap 1024, 768; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $s = New-Object IO.MemoryStream; $b.Save($s, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($s.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $Case " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) }
Start-Sleep 1; $runs = @(Get-Content "$m\runs.txt", "$m\run-now.txt" -EA 0 | ? { $_ -ne '' }); $runs | % { Write-Host "RUN $Case $_" }
if ($Case -match 'installed|portable') { Check ($runs.Count -eq 1 -and "$runs" -match 'Updated to a new version~2~') 'the Runs page has one run, with the update as a pause' }
if ($Case -match 'installed|portable|f6|early|other|nofish') { Check (-not ("$runs" -match 'unexpected')) 'no run closed unexpectedly' }
(Log) -split "`n" | % { Write-Host "LOG $_" }
if ($bad) { exit 1 }
