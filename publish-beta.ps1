# Tests a beta on real Windows over the newest normal version, then writes its update.txt. Beta.yml publishes only if this passes.
$ErrorActionPreference = 'Stop'
$publish = Join-Path $PSScriptRoot 'publish-beta'
$exe = Get-Item "$publish/MeowCast_v*.exe"
if (@($exe).Count -ne 1) { throw 'publish-beta/ must hold exactly one MeowCast_v*.exe' }
function VersionOf($p) { [Reflection.AssemblyName]::GetAssemblyName($p).Version }
function Is($what, $ok) { if ($ok) { Write-Host "PASS  $what" } else { Write-Host "FAIL  $what"; Get-Content "$work\updater.log", "$data\meowcast.log" -EA 0; throw $what } }
$version = VersionOf $exe.FullName
if ($version.Build -lt 901) { throw "$version is not a beta number. The betas of 12.25 are 12.24.901, 12.24.902 and so on" }
$label = $version.ToString(3); $name = "$($version.Major).$($version.Minor + 1) beta $($version.Build - 900)"
$hash = (Get-FileHash $exe).Hash.ToLower()

$app = "$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe"; $data = "$env:LOCALAPPDATA\MeowCast"; $work = "$data\updates"
New-Item -ItemType Directory previous, $work -Force | Out-Null
gh release download --pattern MeowCast_Setup*.msi --dir previous
$r = Start-Process msiexec "/i `"$((Get-Item previous\*.msi).FullName)`" /qn /norestart" -Wait -PassThru; Is 'normal version installs' ($r.ExitCode -eq 0)
$normal = VersionOf $app; Is "$version is newer than the normal version $normal" ($version -gt $normal)
[IO.File]::WriteAllText("$data\filters.ini", '433|288|True|0|3|all|48')
$running = Start-Process $app -PassThru; Start-Sleep 5
Copy-Item $exe "$work\beta.exe"; Copy-Item $app "$work\MeowCastHelper.exe"
$h = Start-Process "$work\MeowCastHelper.exe" "--apply-update `"$work\beta.exe`" $hash exe $label $($running.Id) `"$app`" 1" -PassThru
for ($i = 0; $i -lt 30 -and -not $running.HasExited; $i++) { Start-Sleep 1; try { $running.Refresh(); $running.CloseMainWindow() | Out-Null } catch [InvalidOperationException] { } }
Is 'updater finishes' ($h.WaitForExit(120000)); Start-Sleep 3
Is "goes from $normal to $version and opens" ((VersionOf $app) -eq $version -and @(Get-Process MeowCast -EA 0).Count -eq 1)
Is 'settings were saved first' ((Get-Content "$data\beta-backup\filters.ini" -EA 0) -eq '433|288|True|0|3|all|48' -and (Get-Content "$data\beta-backup\beta.txt" -EA 0) -eq $label)
Get-Process MeowCast | Stop-Process -Force

$notes = @(Get-Content "$publish/notes.txt" | Where-Object { $_.Trim() })
[IO.File]::WriteAllText("$publish\update.txt", ((@("version=$label", "exe=$($exe.Name)", "exe-size=$($exe.Length)", "exe-sha256=$hash") + ($notes | ForEach-Object { "note=$_" })) -join "`n") + "`n")
$words = @('This is an early test version and can have bugs. To get it, turn on **Beta updates** under **Options > Updates** in MeowCast. Most people should use the [normal version](https://github.com/Imaginairium/MeowCast/releases/latest).', '') + ($notes | ForEach-Object { "- $_" })
[IO.File]::WriteAllText("$PSScriptRoot\notes.md", ($words -join "`n") + "`n")
"name=$name" | Out-File $env:GITHUB_OUTPUT -Append -Encoding utf8
