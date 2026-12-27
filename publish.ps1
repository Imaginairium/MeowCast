# Tests an update on real Windows, then writes update.txt. Release.yml publishes only if this passes.
param([string]$Old, [switch]$Trial)
$ErrorActionPreference = 'Stop'
$publish = Join-Path $PSScriptRoot 'publish'
$msi = Get-Item "$publish/MeowCast_Setup_v*.msi"
$exe = Get-Item "$publish/MeowCast_v*.exe"
if (@($msi).Count -ne 1 -or @($exe).Count -ne 1) { throw 'publish/ must hold exactly one installer and one MeowCast_v*.exe' }
$version = [Reflection.AssemblyName]::GetAssemblyName($exe.FullName).Version
if ($version.Build -ge 900) { throw "$version is a beta. Betas go in publish-beta/, so that only people who asked for them get them" }
$label = "$($version.Major).$($version.Minor)" + $(if ($version.Build -gt 0) { ".$($version.Build)" })
$installer = New-Object -ComObject WindowsInstaller.Installer
$db = $installer.OpenDatabase($msi.FullName, 0)
$view = $db.OpenView("SELECT ``Value`` FROM ``Property`` WHERE ``Property``='ProductVersion'"); $view.Execute()
$inside = [version]$view.Fetch().StringData(1)
$view.Close(); $view = $null; $db = $null; $installer = $null; [GC]::Collect(); [GC]::WaitForPendingFinalizers()
if ($inside -ne [version]"$($version.Major).$($version.Minor).$($version.Build)") { throw "The installer says $inside but the program says $version" }
$msiHash = (Get-FileHash $msi).Hash.ToLower(); $exeHash = (Get-FileHash $exe).Hash.ToLower()

$app = "$env:LOCALAPPDATA\Programs\MeowCast\MeowCast.exe"
$data = "$env:LOCALAPPDATA\MeowCast"; $work = "$data\updates"
$icon = Join-Path ([Environment]::GetFolderPath('Desktop')) 'MeowCast.lnk'
function Is($what, $ok) { if ($ok) { Write-Host "PASS  $what" } else { Write-Host "FAIL  $what"; Get-Content "$work/updater.log", "$data/meowcast.log" -EA 0; Get-Content "$work/install.log" -Tail 40 -EA 0; throw $what } }
function AppVersion($p) { [Reflection.AssemblyName]::GetAssemblyName($p).Version }
function Install($p) { $r = Start-Process msiexec "/i `"$p`" /qn /norestart DESKTOPLINK=1" -Wait -PassThru; Is "installs $(Split-Path $p -Leaf)" ($r.ExitCode -eq 0) }
function StopApp { Get-Process MeowCast -EA 0 | Stop-Process -Force; Start-Sleep 1 }
# Runs the updater the way the app does: helper copy, wait for the app to close, install, reopen.
function Update($target, $package, $hash, $kind) {
    New-Item -ItemType Directory -Force $work | Out-Null
    Copy-Item $package "$work\$(Split-Path $package -Leaf)" -Force; $package = "$work\$(Split-Path $package -Leaf)"
    Copy-Item $exe "$work\MeowCastUpdater.exe" -Force
    Remove-Item "$data\meowcast.log" -EA 0
    $running = Start-Process $target -PassThru; Start-Sleep 5
    Is 'old version is open' (-not $running.HasExited)
    $h = Start-Process "$work\MeowCastUpdater.exe" "--apply-update `"$package`" $hash $kind $label $($running.Id) `"$target`" 1" -PassThru
    for ($i = 0; $i -lt 30 -and -not $running.HasExited; $i++) { Start-Sleep 1; try { $running.Refresh(); $running.CloseMainWindow() | Out-Null } catch [InvalidOperationException] { } }  # it may close in between
    Is "old version closes when asked (after $i s)" $running.HasExited
    Is 'updater finishes' ($h.WaitForExit(120000))
}
# What the reopened app wrote down about the update.
function Reported($pattern) {
    for ($i = 0; $i -lt 40; $i++) {
        if ((Test-Path "$data\meowcast.log") -and (Select-String -Path "$data\meowcast.log" -Pattern "update to .*: $pattern" -Quiet)) { return $true }
        Start-Sleep -Milliseconds 500
    }
    $false
}

if ($Old) {
    $Old = (Resolve-Path $Old).Path
    Install $Old
    $before = AppVersion $app
    Update $app $msi.FullName ('0' * 64) 'msi'
    Is 'damaged installer is refused' ((AppVersion $app) -eq $before -and (Reported 'failed'))
    StopApp
    Update $app $msi.FullName $msiHash 'msi'
    Is "installed copy goes from $before to $version" ((AppVersion $app) -eq $version)
    Is 'new version reopened' ([bool](Get-Process MeowCast -EA 0))
    Is 'result is reported' (Reported 'ok')
    Is 'desktop icon is kept' (Test-Path $icon)
    $listed = @(Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*, HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* -EA 0 | Where-Object DisplayName -eq 'MeowCast')
    Is "Windows lists one MeowCast ($($listed.DisplayVersion))" ($listed.Count -eq 1)
    # Portable copy: start from the old program file in a folder with a space
    StopApp
    $folder = "$env:TEMP\Meow Portable"; New-Item -ItemType Directory -Force $folder | Out-Null
    Start-Process msiexec "/a `"$Old`" /qn TARGETDIR=`"$env:TEMP\oldmsi`"" -Wait
    $oldExe = Get-ChildItem "$env:TEMP\oldmsi" -Recurse -Filter MeowCast.exe | Select-Object -First 1
    Copy-Item $oldExe.FullName "$folder\MeowCast.exe" -Force
    Update "$folder\MeowCast.exe" $exe.FullName $exeHash 'exe'
    Is 'portable copy is updated' ((AppVersion "$folder\MeowCast.exe") -eq $version)
    Is 'portable result is reported' (Reported 'ok')
} else {
    Install $msi.FullName
    $p = Start-Process $app -PassThru; Start-Sleep 6
    Is 'opens on Windows' (-not $p.HasExited)
}
# The setup window that people download, with the same installer inside
$setup = Get-Item "$publish/MeowCast_Setup_v*.exe" -EA 0
if ($setup) {
    StopApp
    Is 'the setup window holds this version' ($setup.VersionInfo.FileVersion -like "$($version.Major).$($version.Minor).$($version.Build)*")
    if ($Old) { $r = Start-Process msiexec "/x `"$($msi.FullName)`" /qn /norestart" -Wait -PassThru; Is 'removed first' (-not (Test-Path $app)) }
    $r = Start-Process $setup.FullName '/quiet' -PassThru; Is 'the setup finishes' ($r.WaitForExit(120000))
    Is "it installs $version (code $($r.ExitCode))" ($r.ExitCode -eq 0 -and (AppVersion $app) -eq $version)
    StopApp; $p = Start-Process $app -PassThru; Start-Sleep 6; Is 'and MeowCast opens' (-not $p.HasExited); StopApp
    $w = Start-Process $setup.FullName -PassThru; Start-Sleep 6; Is 'its window opens' (-not $w.HasExited); $w.Kill()
}
if ($Trial) {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $b = New-Object Drawing.Bitmap 1024, 768; ([Drawing.Graphics]::FromImage($b)).CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save("$PSScriptRoot\screen.png")
}
StopApp

$notes = @(Get-Content "$publish/notes.txt" | Where-Object { $_.Trim() })
$lines = @("version=$label", "msi=$($msi.Name)", "msi-size=$($msi.Length)", "msi-sha256=$msiHash", "exe=$($exe.Name)", "exe-size=$($exe.Length)", "exe-sha256=$exeHash") + ($notes | ForEach-Object { "note=$_" })
[IO.File]::WriteAllText("$publish\update.txt", ($lines -join "`n") + "`n")
[IO.File]::WriteAllText("$PSScriptRoot\notes.md", (($notes | ForEach-Object { "- $_" }) -join "`n") + "`n")
"label=$label" | Out-File $env:GITHUB_OUTPUT -Append -Encoding utf8
