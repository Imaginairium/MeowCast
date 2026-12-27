# Switches to beta versions and back under an ordinary Windows account, against a stand-in for GitHub.
param($Case)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString()==t){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[W]::SetProcessDPIAware() | Out-Null
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer'; New-Item $pol -Force | Out-Null; Set-ItemProperty $pol DisableMSI 0 -Type DWord
$pw = ConvertTo-SecureString ('Meow-' + [guid]::NewGuid().ToString('N') + 'A1!') -AsPlainText -Force
New-LocalUser meowtest -Password $pw | Out-Null; Add-LocalGroupMember Users meowtest -EA 0
$cred = New-Object Management.Automation.PSCredential 'meowtest', $pw
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; icacls $d /grant 'meowtest:(OI)(CI)F' | Out-Null
function AsUser($n, $code, [switch]$NoWait) { Set-Content "$d\$n.ps1" $code; $p = Start-Process powershell "-NoProfile -ExecutionPolicy Bypass -Command `"C:\probe\$n.ps1 *> C:\probe\$n.txt`"" -Credential $cred -WorkingDirectory $d -LoadUserProfile -PassThru; if (-not $NoWait) { $null = $p.WaitForExit(90000); Get-Content "$d\$n.txt" -EA 0 | % { Write-Host "PROBE $_" } } }
$m = 'C:\Users\meowtest\AppData\Local\MeowCast'; $feed = "$d\feed"; $portable = $Case -eq 'portable'
$exe = if ($portable) { 'C:\probe\MeowCast.exe' } else { 'C:\Users\meowtest\AppData\Local\Programs\MeowCast\MeowCast.exe' }
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  beta-$Case  $what" } else { Write-Host "FAIL  beta-$Case  $what"; $script:bad++ } }
function Offer($where, $files, $v) {
  New-Item -ItemType Directory "$feed\latest\download", "$feed\download\$where" -Force | Out-Null; $lines = @("version=$v")
  foreach ($q in $files.Keys) { $n = "MeowCast_$v.$q"; Copy-Item "trial\$($files[$q])" "$feed\download\$where\$n"; $lines += "$q=$n", "$q-size=$((Get-Item "trial\$($files[$q])").Length)", "$q-sha256=$((Get-FileHash "trial\$($files[$q])").Hash.ToLower())" }
  [IO.File]::WriteAllText($(if ($where -eq 'beta') { "$feed\download\beta\update.txt" } else { "$feed\latest\download\update.txt" }), (($lines + "note=Test notes of $v") -join "`n"))
}
function Click($x, $y, $wait) {
  for ($i = 0; $i -lt 60 -and ($h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }
  [W]::SetWindowPos($h, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; $r = New-Object 'int[]' 4; [W]::GetWindowRect($h, $r) | Out-Null; $z = ($r[2] - $r[0]) / 436.0
  [Windows.Forms.Cursor]::Position = New-Object Drawing.Point ([int]($r[0] + $x * $z)), ([int]($r[1] + $y * $z)); Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds $wait
}
function Snap($n) { $b = New-Object Drawing.Bitmap 700, 768; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $s = New-Object IO.MemoryStream; $b.Save($s, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($s.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG beta-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Page { Start-Sleep 5; Click 372 200 1000; Click 342 521 1500 }
function Version { [Reflection.AssemblyName]::GetAssemblyName($exe).Version.ToString(3) }
function Wait($v) { for ($i = 0; $i -lt 80; $i++) { Start-Sleep -Milliseconds 500; try { if ((Version) -eq $v -and (Get-Process MeowCast -EA 0) -and -not (Get-Process MeowCastHelper -EA 0)) { break } } catch { } }; Start-Sleep 1; Check ((Version) -eq $v -and @(Get-Process MeowCast -EA 0).Count -eq 1) "now $(Version), open" }
function Text($f) { if (Test-Path "$m\$f") { [IO.File]::ReadAllText("$m\$f").Trim() } else { '-' } }
$button = 218, 475; $switch = 357, 578
Offer 'v12.24' @{ msi = 'old.msi'; exe = 'old.exe' } '12.24'
Offer 'beta' @{ exe = 'beta1.exe' } '12.24.901'
Start-Process python "-m http.server 8099 --bind 127.0.0.1 -d $feed" -WindowStyle Hidden -RedirectStandardError "$d\asked.txt"
Copy-Item trial\old.msi, trial\new.msi $d; Copy-Item trial\old.exe $d\MeowCast.exe
$old = "time,result,tier,name,size,cm,personal_best,big_bite,wait_ms,reel_ms,rod,kind,tag`n2026-12-25 12:00:00,landed,Rare,Test Fish,Big,12.0,0,0,900,4000,Auto,fish,`n"
$mine = "433|288|True|0|3|huge|304"
[IO.File]::WriteAllText("$d\catches.csv", $old); [IO.File]::WriteAllText("$d\filters.ini", $mine); [IO.File]::WriteAllText("$d\runs.txt", "2026-12-25 11:00:00|2026-12-25 13:00:00|9|1|0|0|0||ok|The timer finished||0|0`n")
AsUser 'begin' ('$env:MEOWCAST_FEED = "http://127.0.0.1:8099/"; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory $m -Force | Out-Null; Copy-Item C:\probe\catches.csv, C:\probe\filters.ini, C:\probe\runs.txt $m; ' + $(if (-not $portable) { '$p = Start-Process msiexec "/i C:\probe\old.msi /qn" -Wait -PassThru; "install code $($p.ExitCode)"; ' }) + "Start-Process '$exe'")
Page; Click @button 4000; Snap 'normal'
$asked = Get-Content $d\asked.txt -Raw; Write-Host "INFO  beta-$Case  asked so far: [$($asked -replace '\s+', ' ')]"; Check ($asked -match 'latest/download/update.txt' -and $asked -notmatch 'beta/update|beta/MeowCast') 'with the switch off, it never even asks for a beta'
Check ((Version) -eq '12.24.0' -and -not (Test-Path "$m\beta-backup")) 'the normal version stays'

if ($Case -eq 'broken') { Set-Content $d\nostart.on 1 }
Click @switch 4000; Snap 'offered'; Click @button 9000
if ($Case -eq 'broken') {
  Start-Sleep 5; Remove-Item $d\nostart.on; Wait '12.24.0'; Check ((Text 'update.ini') -match '\|12.24.901\|') "a beta that doesn't open is skipped ($(Text 'update.ini'))"; Check ((Text 'filters.ini') -eq $mine -and (Text 'catches.csv') -eq $old.Trim()) 'settings and catches are untouched'
} else {
  Wait '12.24.901'; Check ((Text 'beta-backup\filters.ini') -eq $mine -and (Text 'beta-backup\catches.csv') -eq $old.Trim() -and (Text 'beta-backup\beta.txt') -eq '12.24.901') 'settings and catches are saved first'
  # What a beta may leave behind: other settings, a new file, more catches and runs
  $more = "2026-12-26 12:00:00,landed,Wonder,Beta Fish,Big,15.0,0,0,900,4000,Auto,fish,`n"
  [IO.File]::WriteAllText("$m\filters.ini", '1|2|False|0|9|strange'); [IO.File]::WriteAllText("$m\new.ini", '1'); [IO.File]::AppendAllText("$m\catches.csv", $more); [IO.File]::AppendAllText("$m\runs.txt", "2026-12-26 11:00:00|2026-12-26 13:00:00|5|1|0|0|0||ok|The timer finished||0|0`n"); [IO.File]::WriteAllText("$m\bag.ini", '5|6|77|0')
  Offer 'beta' @{ exe = 'beta2.exe' } '12.24.902'
  Page; Click @button 4000; Click @button 9000; Wait '12.24.902'
  Check ((Text 'beta-backup\filters.ini') -eq $mine -and (Text 'beta-backup\beta.txt') -eq '12.24.902') 'the next beta keeps the first backup'
  if ($Case -eq 'rescue') {
    Get-Process MeowCast | Stop-Process -Force; Start-Sleep 1
    AsUser 'rescue' ('$env:MEOWCAST_FEED = "http://127.0.0.1:8099/"; $p = Start-Process msiexec "/i C:\probe\old.msi /qn REINSTALL=ALL REINSTALLMODE=amus" -Wait -PassThru; "code $($p.ExitCode)"; Start-Process "' + $exe + '"'); Wait '12.24.0'
  } else { Page; Snap 'beta'; Click @switch 4000; Snap 'leaving'; Click @button 9000; Wait '12.24.0' }
  Start-Sleep 4
  Check ((Text 'filters.ini') -eq $mine -and -not (Test-Path "$m\new.ini")) "settings are back ($(Text 'filters.ini'))"
  Check ((Text 'catches.csv') -match 'Beta Fish' -and (Text 'catches.csv') -match 'Test Fish' -and @(Get-Content "$m\runs.txt").Count -eq 2 -and (Text 'bag.ini') -match '\|77\|') 'catches, runs and the bag number from the beta are kept'
  Check ((Text 'beta-settings\filters.ini') -match 'strange' -and -not (Test-Path "$m\beta-backup\beta.txt")) "the beta's settings are put aside"
  Page; Snap 'back'
  if ($Case -eq 'installed') {
    Click @switch 4000; Click @button 9000; Wait '12.24.902'; [IO.File]::WriteAllText("$m\filters.ini", '433|288|True|0|3|all|48')
    Offer 'v12.25' @{ msi = 'new.msi'; exe = 'new.exe' } '12.25'; Page; Click @button 4000; Snap 'final'; Click @button 9000; Wait '12.25.0'
    Check ((Text 'filters.ini') -eq '433|288|True|0|3|all|48' -and -not (Test-Path "$m\beta-backup\beta.txt")) 'the finished version keeps the settings from the beta'
    AsUser 'list' '@(Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -EA 0 | ? DisplayName -eq "MeowCast") | % { "listed $($_.DisplayVersion)" }'; $l = @(Get-Content $d\list.txt | ? { $_ -match 'listed' }); Check ($l.Count -eq 1 -and "$l" -match '12\.25') "Windows lists one MeowCast ($l)"
  }
}
foreach ($f in 'meowcast.log', 'updates\updater.log') { Get-Content "$m\$f" -EA 0 | % { Write-Host "LOG $_" } }
if ($bad) { exit 1 }
