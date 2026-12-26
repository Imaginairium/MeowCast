# Runs MeowCast under an ordinary Windows account and presses the update button.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString()==t){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[W]::SetProcessDPIAware() | Out-Null
$k = Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System
Write-Host "PROBE UAC=$($k.EnableLUA) installer detection=$($k.EnableInstallerDetection)"
# Windows Server blocks installs by ordinary accounts; home Windows allows them.
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer'; New-Item $pol -Force | Out-Null; Set-ItemProperty $pol DisableMSI 0 -Type DWord
$pw = ConvertTo-SecureString ('Meow-' + [guid]::NewGuid().ToString('N') + 'A1!') -AsPlainText -Force
New-LocalUser meowtest -Password $pw | Out-Null; Add-LocalGroupMember Users meowtest -EA 0
$cred = New-Object Management.Automation.PSCredential 'meowtest', $pw
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; icacls $d /grant 'meowtest:(OI)(CI)F' | Out-Null
$e = (Get-Item publish\MeowCast_v*.exe).FullName; Copy-Item $e $d\MeowCastUpdater.exe; Copy-Item $e $d\MeowCastHelper.exe; Copy-Item trial\p_old.msi $d; Copy-Item trial\p_old.exe $d\MeowCast.exe
function AsUser($n, $code, [switch]$NoWait) { Set-Content "$d\$n.ps1" $code; $p = Start-Process powershell "-NoProfile -ExecutionPolicy Bypass -Command `"C:\probe\$n.ps1 *> C:\probe\$n.txt`"" -Credential $cred -WorkingDirectory $d -LoadUserProfile -PassThru; if (-not $NoWait) { $null = $p.WaitForExit(90000); Get-Content "$d\$n.txt" -EA 0 | % { Write-Host "PROBE $_" } } }
AsUser 'names' @'
foreach ($n in 'MeowCastUpdater','MeowCastHelper') { $s = New-Object Diagnostics.ProcessStartInfo "C:\probe\$n.exe"; $s.UseShellExecute = $false; $s.Arguments = '--apply-update'
 try { $p = [Diagnostics.Process]::Start($s); $p.WaitForExit(); "$n started, code $($p.ExitCode)" } catch { "$n refused: $($_.Exception.InnerException.Message) $($_.Exception.InnerException.NativeErrorCode)" } }
'@
New-Item -ItemType Directory "$d\feed\latest\download", "$d\feed\download\v12.21" -Force | Out-Null; $lines = @('version=12.21')
foreach ($q in 'msi', 'exe') { $n = "MeowCast_test.$q"; Copy-Item trial\old.$q "$d\feed\download\v12.21\$n"; $lines += "$q=$n", "$q-size=$((Get-Item trial\old.$q).Length)", "$q-sha256=$((Get-FileHash trial\old.$q).Hash.ToLower())" }
[IO.File]::WriteAllText("$d\feed\latest\download\update.txt", ($lines -join "`n"))
Start-Process python '-m http.server 8099 --bind 127.0.0.1 -d C:\probe\feed' -WindowStyle Hidden

function Press($clicks, $shot) {
    for ($i = 0; $i -lt 60 -and ($h = [W]::Find('MeowCast')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 500 }
    Start-Sleep 4; [W]::SetWindowPos($h, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1
    $r = New-Object 'int[]' 4; [W]::GetWindowRect($h, $r) | Out-Null; $z = ($r[2] - $r[0]) / 436.0; $n = 0
    foreach ($c in $clicks) { $n++; [Windows.Forms.Cursor]::Position = New-Object Drawing.Point ([int]($r[0] + $c[0] * $z)), ([int]($r[1] + $c[1] * $z)); Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds $c[2]
        if ($shot -and $n -eq 2) { $b = New-Object Drawing.Bitmap ($r[2]-$r[0]), ($r[3]-$r[1]); ([Drawing.Graphics]::FromImage($b)).CopyFromScreen($r[0], $r[1], 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $shot " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } } }
    Start-Sleep 14
}
$update = (372,200,1200), (342,521,1500), (218,364,4000), (218,364,1000); $back = (372,200,1200), (342,521,1500), (342,249,900), (342,249,900)
$bad = 0
function Look($n, $exe, $want) {
    AsUser $n ('$exe = "' + $exe + '"; $v = [Reflection.AssemblyName]::GetAssemblyName($exe).Version; "now $v, running: $([bool](Get-Process MeowCast -EA 0)), settings: $(Get-Content "$env:LOCALAPPDATA\MeowCast\update.ini" -EA 0), catches: $(Get-Content "$env:LOCALAPPDATA\MeowCast\filters.ini" -EA 0)"; Get-Content "$env:LOCALAPPDATA\MeowCast\meowcast.log" -Tail 2 -EA 0')
    if (Select-String -Path "$d\$n.txt" -Pattern "now $want, running: True.*127\|112" -Quiet) { Write-Host "PASS  $n" } else { Write-Host "FAIL  $n"; $script:bad++ }
}
$feed = '$env:MEOWCAST_FEED = "http://127.0.0.1:8099/"; '
$run = '$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe'
AsUser 'install' ($feed + '$p = Start-Process msiexec "/i C:\probe\p_old.msi /qn" -Wait -PassThru; "install code $($p.ExitCode)"; New-Item -ItemType Directory "$env:LOCALAPPDATA\MeowCast" -Force | Out-Null; Set-Content "$env:LOCALAPPDATA\MeowCast\filters.ini" "127|112|True|0"; Set-Content "$env:LOCALAPPDATA\MeowCast\update.ini" "False|"; Start-Process "' + $run + '"')
foreach ($k in @('installed', $run), @('portable', 'C:\probe\MeowCast.exe')) {
    if ($k[0] -eq 'portable') { Get-Process MeowCast -EA 0 | Stop-Process -Force; Start-Sleep 1; AsUser 'start' ($feed + 'Start-Process C:\probe\MeowCast.exe') }
    Press $update; Look "$($k[0])-updates" $k[1] '12.21.0.0'
    Press $back "$($k[0])-back"; Look "$($k[0])-goes-back" $k[1] '12.20.0.0'
    Press $update; Look "$($k[0])-updates-again" $k[1] '12.21.0.0'
}
if ($bad) { exit 1 }
