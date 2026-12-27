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
$button = 218, 475
Copy-Item trial\live909.exe $d\MeowCast.exe
AsUser 'begin' '$m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory $m -Force | Out-Null; [IO.File]::WriteAllText("$m\filters.ini", "433|288|True|0|3|huge|304"); [IO.File]::WriteAllText("$m\update.ini", "False|||beta"); Start-Process C:\probe\MeowCast.exe'
Page; Click 350 300 1200; Snap '1'; Row 0; Snap '2'; Click @button 12000; Wait '12.25.911'; Start-Sleep 3
Check ((Text 'filters.ini') -eq '433|288|True|0|3|huge|304') 'settings stay'; Page; Snap '3'
Click 350 300 1200; Row 1; Snap '4'; Click @button 12000; Wait '12.25.909'
foreach ($f in 'meowcast.log', 'updates\updater.log') { Get-Content "$m\$f" -EA 0 | % { Write-Host "LOG $_" } }
if ($bad) { exit 1 }
