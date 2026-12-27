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
$m = 'C:\Users\meowtest\AppData\Local\MeowCast'; if ($Case -eq 'space') { $m = "$env:LOCALAPPDATA\MeowCast"; function AsUser($n, $code, [switch]$NoWait) { Invoke-Expression $code } }; $feed = "$d\feed"; $portable = $Case -ne 'installed'
$exe = if ($portable) { 'C:\probe\MeowCast.exe' } else { 'C:\Users\meowtest\AppData\Local\Programs\MeowCast\MeowCast.exe' }
$bad = 0; function Check($ok, $what) { if ($ok) { Write-Host "PASS  menu-$Case  $what" } else { Write-Host "FAIL  menu-$Case  $what"; $script:bad++ } }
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
function Snap($n) { $b = New-Object Drawing.Bitmap 700, 768; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $s = New-Object IO.MemoryStream; $b.Save($s, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($s.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG menu-$Case-$n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Page { Start-Sleep 5; Click 372 200 1000; Click 342 521 1500 }
function Version { [Reflection.AssemblyName]::GetAssemblyName($exe).Version.ToString(3) }
function Wait($v) { for ($i = 0; $i -lt 80; $i++) { Start-Sleep -Milliseconds 500; try { if ((Version) -eq $v -and (Get-Process MeowCast -EA 0) -and -not (Get-Process MeowCastHelper -EA 0)) { break } } catch { } }; Start-Sleep 1; Check ((Version) -eq $v -and @(Get-Process MeowCast -EA 0).Count -eq 1) "now $(Version), open" }
function Text($f) { if (Test-Path "$m\$f") { [IO.File]::ReadAllText("$m\$f").Trim() } else { '-' } }

function Row($n) { Click 300 341 1200; Click 150 (396 + 36 * $n) 1200 }
function Listed { AsUser 'list' '@(Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -EA 0 | ? DisplayName -eq "MeowCast") | % { "listed $($_.DisplayVersion)" }'; @(Get-Content $d\list.txt | ? { $_ -match 'listed' }) }
$button = 218, 475; $list = ''
function Add($where, $files, $v) { Offer $where $files $v; $f = if ($where -eq 'beta') { "$feed\download\beta\update.txt" } else { "$feed\latest\download\update.txt" }; $script:list += [IO.File]::ReadAllText($f) + "`n`n" }
Add 'v12.24' @{ msi = 'old.msi'; exe = 'old.exe' } '12.24'; Add 'v12.24.5' @{ msi = 'mid.msi'; exe = 'mid.exe' } '12.24.5'; Add 'v12.25' @{ msi = 'new.msi'; exe = 'new.exe' } '12.25'
Add 'beta' @{ exe = 'beta1.exe' } '12.24.901'; Add 'beta' @{ exe = 'beta2.exe' } '12.24.902'
[IO.File]::WriteAllText("$feed\download\beta\versions.txt", $list)
Start-Process python "-m http.server 8099 --bind 127.0.0.1 -d $feed" -WindowStyle Hidden -RedirectStandardError "$d\asked.txt"
Copy-Item trial\mid.msi $d; Copy-Item trial\mid.exe $d\MeowCast.exe
$old = "time,result,tier,name,size,cm,personal_best,big_bite,wait_ms,reel_ms,rod,kind,tag`n2026-12-25 12:00:00,landed,Rare,Test Fish,Big,12.0,0,0,900,4000,Auto,fish,`n"
$mine = "433|288|True|0|3|huge|304"
[IO.File]::WriteAllText("$d\catches.csv", $old); [IO.File]::WriteAllText("$d\filters.ini", $mine); [IO.File]::WriteAllText("$d\update.ini", 'True|')
AsUser 'begin' ('$env:MEOWCAST_FEED = "http://127.0.0.1:8099/"; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory $m -Force | Out-Null; Copy-Item C:\probe\catches.csv, C:\probe\filters.ini, C:\probe\update.ini $m; ' + $(if (-not $portable) { '$p = Start-Process msiexec "/i C:\probe\mid.msi /qn" -Wait -PassThru; "install code $($p.ExitCode)"; ' }) + "Start-Process '$exe'")
if ($Case -eq 'space') {
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class V{delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumChildWindows(IntPtr p,E e,IntPtr l);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll")]static extern bool PostMessage(IntPtr h,int m,IntPtr a,IntPtr b);[DllImport("wtsapi32.dll")]public static extern bool WTSEnableChildSessions(bool b);[DllImport("wtsapi32.dll")]static extern bool WTSIsChildSessionsEnabled(out bool b);public static bool On(){bool b;WTSIsChildSessionsEnabled(out b);return b;}public static bool Press(IntPtr w,string t){IntPtr f=IntPtr.Zero;EnumChildWindows(w,(h,l)=>{var s=new StringBuilder(200);GetWindowText(h,s,200);if(IsWindowVisible(h)&&s.ToString()==t){f=h;return false;}return true;},IntPtr.Zero);return f!=IntPtr.Zero&&PostMessage(f,0xF5,IntPtr.Zero,IntPtr.Zero);}}'
function Once { "$((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce -EA 0).MeowCastSpace)" }
function Say2 { Write-Host "INFO  menu-space  $((Get-Process *Removal*, dism* -EA 0 | % Name) -join ', ')" }
$bg = 'MeowCast in the background'; $mark = "$m\space-allowed.txt"
Page; Snap 'before'; Check (-not [V]::On() -and -not (Test-Path $mark) -and (Once) -eq '') 'with the option unused nothing in Windows is changed'
Click 372 200 1000; Click 70 249 800; Snap 'options'; Click 100 387 6000; Snap 'first'; Check ([W]::Find($bg) -ne [IntPtr]::Zero -and -not [V]::On()) 'the first page opens and changes nothing'
Check ([V]::Press([W]::Find($bg), 'Back')) 'Back'; Start-Sleep 6; Check (@(Get-Process MeowCast -EA 0).Count -eq 1 -and -not [V]::On()) 'Back opens MeowCast again, nothing changed'
Click 372 200 1000; Click 100 387 6000; Check ([V]::Press([W]::Find($bg), 'Open')) 'Allow'; Start-Sleep 8; Snap 'signin'; Check ([V]::On() -and (Test-Path $mark)) 'allowed after the click, and remembered'
$null = [V]::Press([W]::Find($bg), 'End'); Start-Sleep 14; Snap 'end'; Check (@(Get-Process MeowCast -EA 0).Count -eq 1 -and (Once) -eq '') "End brings MeowCast back and leaves no start entry ($(Once))"
Set-Content "$m\vm-added.txt" 1; New-Item -ItemType Directory C:\ProgramData\MeowCast -Force | Out-Null; Set-Content C:\ProgramData\MeowCast\controllers.txt "HID\VID_0000&PID_0000\0"; $ap = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"; New-Item $ap -Force | Out-Null; Set-ItemProperty $ap MeowTest ([byte[]](3,0,0,0,77,101,111,119,67,97,115,116)); [IO.File]::WriteAllText("$m\startup-paused.txt", "Run`tMeowTest`tAgAAAAAAAAAAAAAA"); Page; Row 2; Snap 'older'; Click @button 2500; Say2; Start-Sleep 6; Wait '12.24.0'; Check (-not (Test-Path C:\ProgramData\MeowCast\controllers.txt)) 'the controller permission is taken back'; Check ((Get-ItemProperty $ap).MeowTest[0] -eq 2 -and -not (Test-Path "$m\startup-paused.txt")) 'startup programs are as before'; Check (-not (Test-Path "$m\vm-added.txt")) 'and starts removing the virtual PC'; Check (-not [V]::On() -and -not (Test-Path $mark)) 'going back to an older version undoes the Windows setting'
$null = [V]::WTSEnableChildSessions($true); Page; Row 1; Click @button 9000; Wait '12.24.5'; Check ([V]::On()) 'a setting that another program made stays'; $null = [V]::WTSEnableChildSessions($false)
Get-Content "$m\meowcast.log" -EA 0 | ? { $_ -match 'background|Version menu|rror|xception' } | % { Write-Host "LOG $_" }
if ($bad) { exit 1 }; exit 0
}
Page; Snap '1-page'; Click 300 341 1200; Snap '2-list'; Click 300 341 1200
Row 2; Snap '3-older'; Click @button 9000; Wait '12.24.0'
Check ((Text 'update.ini') -match '^False\|12.25\|') "automatic updates are off ($(Text 'update.ini'))"; Check ((Text 'filters.ini') -eq $mine -and (Text 'catches.csv') -eq $old.Trim()) 'settings and catches stay'
Start-Sleep 25; Check ((Version) -eq '12.24.0') 'it stays on the picked version'
if (-not $portable) { $l = Listed; Check ($l.Count -eq 1) "Windows lists one MeowCast ($l)" }
Page; Click 350 300 1200; Row 1; Snap '4-beta'; Click @button 9000; Wait '12.24.901'
Check ((Text 'beta-backup\filters.ini') -eq $mine -and (Text 'update.ini') -match 'beta$') "settings are saved first ($(Text 'update.ini'))"
[IO.File]::WriteAllText("$m\filters.ini", '433|288|True|0|3|all|48'); [IO.File]::AppendAllText("$m\catches.csv", "2026-12-26 12:00:00,landed,Wonder,Beta Fish,Big,15.0,0,0,900,4000,Auto,fish,`n")
Page; Click 250 300 1200; Row 1; Snap '5-back'; Click @button 9000; Wait '12.24.5'; Start-Sleep 3
Check ((Text 'filters.ini') -eq $mine -and (Text 'catches.csv') -match 'Beta Fish') "settings from before the beta are back, catches stay ($(Text 'filters.ini'))"; Check ((Text 'update.ini') -match '^False\|[\d.]+\|\d+\|$') "betas are off again ($(Text 'update.ini'))"
Page; Row 0; Snap '6-newest'; Click @button 9000; Wait '12.25.0'; Check ((Text 'filters.ini') -eq $mine) 'settings stay'
if (-not $portable) { $l = Listed; Check ($l.Count -eq 1 -and "$l" -match '12\.25') "Windows lists one MeowCast ($l)" }
foreach ($f in 'meowcast.log', 'updates\updater.log') { Get-Content "$m\$f" -EA 0 | % { Write-Host "LOG $_" } }
if ($bad) { exit 1 }
