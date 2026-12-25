$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern IntPtr FindWindow(string c,string t);[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);}'
$bad = 0
function Is($what, $ok) { if ($ok) { Write-Host "PASS  $what" } else { Write-Host "FAIL  $what"; $script:bad++ } }
$new = (Get-Item publish\*.msi).FullName; $app = "$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe"; $data = "$env:LOCALAPPDATA\MeowCast"
$desk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'MeowCast.lnk'; $menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'MeowCast.lnk'
function Entries { @(Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -EA 0 | ? DisplayName -like 'MeowCast*') }
function Quiet($a) { (Start-Process msiexec "$a /qn /norestart" -Wait -PassThru).ExitCode }
function Window($secs) { for ($i = 0; $i -lt $secs * 4; $i++) { $h = [W]::FindWindow('MsiDialogCloseClass', 'MeowCast Setup'); if ($h -ne [IntPtr]::Zero) { return $h }; Start-Sleep -Milliseconds 250 }; [IntPtr]::Zero }
function Snap($n, $h) { [W]::SetWindowPos($h, [IntPtr](-1), 0, 0, 0, 0, 3) | Out-Null; Start-Sleep -Milliseconds 500; $r = New-Object 'int[]' 4; [W]::GetWindowRect($h, $r) | Out-Null; $b = New-Object Drawing.Bitmap ($r[2]-$r[0]), ($r[3]-$r[1]); ([Drawing.Graphics]::FromImage($b)).CopyFromScreen($r[0], $r[1], 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
function Key($h, $k) { [W]::SetForegroundWindow($h) | Out-Null; Start-Sleep -Milliseconds 400; [Windows.Forms.SendKeys]::SendWait($k) }
# Goes through the setup windows like a person: Enter on the first page, Enter on the last.
function Walk($msi, $n) {
    $log = "$env:TEMP\walk_$n.log"; $p = Start-Process msiexec "/i `"$msi`" /l*v `"$log`"" -PassThru
    $h = Window 20; if ($h -eq [IntPtr]::Zero) { Is "$n window opens" $false; return }
    if ($n) { Snap $n $h }
    Key $h '{ENTER}'
    for ($i = 0; $i -lt 80 -and -not $p.HasExited; $i++) { Start-Sleep -Milliseconds 500; if ($i -gt 5) { $f = Window 0.25; if ($f -ne [IntPtr]::Zero -and $f -ne $h) { Snap "$n-end" $f; Key $f '{ENTER}' } elseif ($f -ne [IntPtr]::Zero -and $i -gt 14 -and $i % 6 -eq 0) { Key $f '{ENTER}' } } }
    if (-not $p.HasExited) { Is "$n setup finishes" $false; Get-Content $log -Tail 30; $p.Kill() }
}
New-Item -ItemType Directory -Force $data | Out-Null
foreach ($old in '9_1', '11_3', '12_0', '12_0_1', 'same') {
    Is "$old installs" ((Quiet "/i `"$pwd\trial\old_$old.msi`" DESKTOPLINK=1") -eq 0)
    $p = Start-Process $app -PassThru; Start-Sleep 5; $open = -not $p.HasExited; Write-Host "      $old open before setup: $open"
    if ($open) { $p.Kill(); $p.WaitForExit() }
    Set-Content "$data\catches.csv" "keep $old"; Set-Content "$data\filters.ini" '127|112|True|0'; $rods = Get-FileHash "$data\rods.ini" -EA 0
    if ($open) { $p = Start-Process $app -PassThru; Start-Sleep 4 }
    Walk $new "over-$old"
    if ($open) { Is "$old was closed by setup" ($p.HasExited) }
    $e = @(Entries)
    Is "$old replaced, one entry: $($e.DisplayVersion)" ($e.Count -eq 1 -and $e[0].DisplayVersion -eq '12.5.1')
    Is "$old exe is new" ([Reflection.AssemblyName]::GetAssemblyName($app).Version -eq [version]'12.5.1.0')
    Is "$old no leftover files" (@(Get-ChildItem (Split-Path $app) -Recurse).Count -eq 1)
    Is "$old shortcuts kept" ((Test-Path $desk) -and (Test-Path $menu))
    Is "$old catches kept" ((Get-Content "$data\catches.csv" -Raw) -match "keep $old")
    Is "$old settings kept" ((Get-FileHash "$data\rods.ini" -EA 0).Hash -eq $rods.Hash)
    Is "$old removes cleanly" ((Quiet "/x $($e[0].PSChildName)") -eq 0 -and @(Entries).Count -eq 0 -and -not (Test-Path $app) -and -not (Test-Path $desk) -and -not (Test-Path $menu))
}
Walk $new 'fresh'
Is 'fresh install, no desktop icon unless ticked' (@(Entries).Count -eq 1 -and -not (Test-Path $desk))
Is 'newer installs' ((Quiet "/i `"$pwd\trial\newer.msi`"") -eq 0 -and @(Entries)[0].DisplayVersion -eq '12.9.0')
$p = Start-Process msiexec "/i `"$new`"" -PassThru; $h = Window 20; Snap 'older' $h; Key $h '{ESC}'; $p.WaitForExit(15000) | Out-Null; if (-not $p.HasExited) { $p.Kill() }
Is 'older one refuses' ((Quiet "/i `"$new`"") -ne 0 -and @(Entries).Count -eq 1 -and @(Entries)[0].DisplayVersion -eq '12.9.0')
Quiet "/x $(@(Entries)[0].PSChildName)" | Out-Null
Remove-Item $data -Recurse -Force -EA 0
if ($bad) { exit 1 }
