Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,int[] r);[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[W]::SetProcessDPIAware() | Out-Null; $data = "$env:LOCALAPPDATA\MeowCast"
New-Item -ItemType Directory "$env:LOCALAPPDATA\MeowCast" -Force | Out-Null; [IO.File]::WriteAllText("$env:LOCALAPPDATA\MeowCast\book.ini", "True|212|0|600|612")
$d = "$env:TEMP\ui"; New-Item -ItemType Directory -Force $d | Out-Null; Copy-Item publish\*.exe "$d\MeowCast.exe"
New-Item -ItemType Directory -Force $data | Out-Null; [IO.File]::WriteAllText("$data\filters.ini", "433|288|True|0|3|all|304")   # as 12.23 saved it
$p = Start-Process "$d\MeowCast.exe" -PassThru; for ($i = 0; $i -lt 60; $i++) { Start-Sleep -Milliseconds 500; $p.Refresh(); if ($p.HasExited -or $p.MainWindowHandle -ne [IntPtr]::Zero) { break } }; Write-Host "      0 window after $($i / 2 + 0.5) s, exited: $($p.HasExited)"; Start-Sleep 5; $p.Refresh(); $h = $p.MainWindowHandle
$r = New-Object 'int[]' 4; [W]::GetWindowRect($h, $r) | Out-Null; Write-Host "      0 opened at $r on $([Windows.Forms.Screen]::PrimaryScreen.WorkingArea)"
[W]::SetWindowPos($h, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; [W]::GetWindowRect($h, $r) | Out-Null; $k = ($r[2] - $r[0]) / 436.0
function Click($x, $y, $wait = 1200) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point ([int]($r[0] + $x * $k)), ([int]($r[1] + $y * $k)); Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds $wait; if ($p.HasExited) { Write-Host "FAIL  closed after click $x,$y code $($p.ExitCode)"; exit 1 } }
function Snap($n) { $b = New-Object Drawing.Bitmap ($r[2]-$r[0]), ($r[3]-$r[1]); ([Drawing.Graphics]::FromImage($b)).CopyFromScreen($r[0], $r[1], 0, 0, $b.Size); $m = New-Object IO.MemoryStream; $b.Save($m, [Drawing.Imaging.ImageFormat]::Png); $t = [Convert]::ToBase64String($m.ToArray()); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG $n " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
Snap 'a-main'; Click 372 200; Snap 'b-options'
Click 100 397 120; Snap 'b1-fading'; Start-Sleep 1; Snap 'b2-live'; Click 347 297; Snap 'b3-exact'; Click 251 297; Click 70 249
Click 100 365; Snap 'c-alerts'; Click 70 249
Click 100 461; Click 218 459 3000; Snap 'd-screen'; Click 70 249
Click 100 493; Snap 'e-improve'; Click 70 249
Click 342 521; Click 218 364 5000; Snap 'f-updates'; Click 70 249
Click 268 200; Snap 'g-coats'
Click 143 276; Snap 'h-coat2'; Click 217 319; Snap 'h-coat8'; Click 69 319; Snap 'h-coat6'
Click 65 200; Snap 'j-session'; Click 372 200 100; Click 65 200 100; Click 268 200 100; Click 65 200 1200; Snap 'j2-tabs'; Click 349 546 2500
$r[0] = 0; $r[1] = 0; $r[2] = 1024; $r[3] = 768; Snap 'k-book'
function Saved($want, $what) { $got = [IO.File]::ReadAllText("$data\filters.ini"); if ($got -eq $want) { Write-Host "PASS  $what ($got)" } else { Write-Host "FAIL  $what ($got)" } }
[W]::SetWindowPos($h, [IntPtr](-1), 800, 0, 0, 0, 1) | Out-Null; $k = 1
Click 559 83; Snap 'k-bag'; Click 620 83; Snap 'k-runs'; Click 753 83; Snap 'k-tools'; Click 685 83; Snap 'l-filter'; Click 546 442; Snap 'l-huge'; Saved '433|288|True|0|3|huge|304' 'filters from 12.23 are kept, huge only is saved'
Click 539 360; Snap 'l-wonder'; Saved '433|288|True|0|3|huge|48' 'Wonder can be switched in huge only'
Click 343 442; Saved '433|288|True|0|3|all|48' 'back to the list'
Write-Host "PASS  every page opens, still running: $(-not $p.HasExited)"
Get-Content "$data\meowcast.log" -EA 0 | % { "LOG $_" }
Get-WinEvent -LogName Application -MaxEvents 30 | ? { $_.ProviderName -match 'NET Runtime' } | % { "EVT " + $_.Message }
$p.Kill()
$p.WaitForExit()
# Going back: the version before has to read what this one saved.
[IO.File]::WriteAllText("$data\catches.csv", "time,result,tier,name,size,cm,personal_best,big_bite,wait_ms,reel_ms,rod,kind,tag`n2026-12-25 12:00:00,landed,Wonder,Test Fish,Big,12.0,0,0,900,4000,Auto,fish,`n")
Remove-Item "$data\meowcast.log" -EA 0; Copy-Item trial\before.exe "$d\MeowCast.exe" -Force; $p = Start-Process "$d\MeowCast.exe" -PassThru; Start-Sleep 7; $p.Refresh(); $h = $p.MainWindowHandle
[W]::SetWindowPos($h, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1; [W]::GetWindowRect($h, $r) | Out-Null; $k = ($r[2] - $r[0]) / 436.0; Click 349 546 2500
$r[0] = 0; $r[1] = 0; $r[2] = 1024; $r[3] = 768; $k = 1; [W]::SetWindowPos($h, [IntPtr](-1), 800, 0, 0, 0, 1) | Out-Null
Click 669 83; Click 546 442; Snap 'm-back'; Saved '433|288|True|0|3|huge|48' 'the version before reads these filters'
Write-Host "PASS  the version before opens, still running: $(-not $p.HasExited)"; Get-Content "$data\meowcast.log" -EA 0 | % { "LOG back $_" }; $p.Kill()
