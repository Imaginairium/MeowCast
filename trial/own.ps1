# The second desktop from 12.25.907 on, with a startup program that must not stay open.
$ErrorActionPreference='Continue'
$d="$env:PUBLIC\t"; mkdir $d,result -Force|Out-Null; copy (Get-Item publish\MeowCast_v*.exe).FullName $d\MeowCast.exe
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
'1'|sc "$d\meter.on"; '1'|sc "$d\move.on"
reg add "HKCU\Software\Classes\roblox" /v "URL Protocol" /d "" /f|Out-Null; reg add "HKCU\Software\Classes\roblox\shell\open\command" /ve /d "$d\RobloxPlayerBeta.exe 1920 1080" /f|Out-Null
$w='Aa1x'+[guid]::NewGuid().ToString('N'); net user $env:USERNAME $w|Out-Null
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
Add-Type @'
using System;using System.Text;using System.Collections.Generic;using System.Runtime.InteropServices;
public class U{public delegate bool E(IntPtr h,IntPtr l);
[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumChildWindows(IntPtr p,E e,IntPtr l);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern bool PostMessage(IntPtr h,int m,IntPtr a,IntPtr b);[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r);public struct R{public int L,T,Rt,B;}
[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("wtsapi32.dll")]public static extern bool WTSIsChildSessionsEnabled(out bool b);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
static string T(IntPtr h){var s=new StringBuilder(200);GetWindowText(h,s,200);return s.ToString();}
public static IntPtr Top(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{if(IsWindowVisible(h)&&T(h)==t){f=h;return false;}return true;},IntPtr.Zero);return f;}
public static bool Press(string w,string b){IntPtr f=IntPtr.Zero;EnumChildWindows(Top(w),(h,l)=>{if(IsWindowVisible(h)&&T(h)==b){f=h;return false;}return true;},IntPtr.Zero);if(f==IntPtr.Zero)return false;PostMessage(f,0xF5,IntPtr.Zero,IntPtr.Zero);return true;}
public static bool On(){bool b;WTSIsChildSessionsEnabled(out b);return b;}}
'@
[U]::SetProcessDPIAware()|Out-Null
function Shot($n){try{$s=[Windows.Forms.Screen]::PrimaryScreen.Bounds;$b=New-Object Drawing.Bitmap $s.Width,$s.Height;$g=[Drawing.Graphics]::FromImage($b);$g.CopyFromScreen(0,0,0,0,$b.Size);$b.Save("$PWD\result\$n.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)}catch{"$_"}}
function Clicks{(Get-Content "$d\keys.txt" -EA 0|sls click).Count}
function Tap($h,$x,$y){$r=New-Object U+R;[U]::GetWindowRect($h,[ref]$r)|Out-Null;$k=($r.Rt-$r.L)/436;[Windows.Forms.Cursor]::Position=New-Object Drawing.Point ([int]($r.L+$x*$k)),([int]($r.T+$y*$k));Start-Sleep -m 300;[U]::mouse_event(2,0,0,0,[UIntPtr]::Zero);Start-Sleep -m 80;[U]::mouse_event(4,0,0,0,[UIntPtr]::Zero);Start-Sleep 2}
Set-Content "$d\x.cs" 'using System.Windows.Forms;class X{static void Main(){System.IO.File.AppendAllText(@"C:\Users\Public\t\extra.txt","started ");Application.Run(new Form{Text="Extra startup program"});}}'
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -out:$d\Extra.exe "$d\x.cs"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v Extra /d "$d\Extra.exe" /f|Out-Null

Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes
Add-Type @'
using System;using System.Collections.Generic;using System.Runtime.InteropServices;
public class V{delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]static extern bool GetWindowRect(IntPtr h,out R r);[DllImport("user32.dll")]static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);[DllImport("user32.dll")]public static extern bool GetWindowDisplayAffinity(IntPtr h,out uint a);
[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);
public struct R{public int L,T,Rt,B;}
public static string Find(int w,int h){string s="";EnumWindows((q,l)=>{R r;GetWindowRect(q,out r);if(IsWindowVisible(q)&&Math.Abs(r.Rt-r.L-w)<4&&Math.Abs(r.B-r.T-h)<4){uint a;GetWindowDisplayAffinity(q,out a);s=r.L+","+r.T+","+a;return false;}return true;},IntPtr.Zero);return s;}}
'@
function Hit($x,$y,$right){[Windows.Forms.Cursor]::Position=New-Object Drawing.Point $x,$y;Start-Sleep -m 300;$a=2;$b=4;if($right){$a=8;$b=16};[V]::mouse_event($a,0,0,0,[UIntPtr]::Zero);Start-Sleep -m 80;[V]::mouse_event($b,0,0,0,[UIntPtr]::Zero);Start-Sleep -m 900}
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class T{delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,out int p);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetClassName(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern int GetWindowText(IntPtr h,StringBuilder s,int n);[DllImport("user32.dll")]static extern bool PostMessage(IntPtr h,int m,IntPtr a,IntPtr b);[DllImport("user32.dll")]static extern bool AllowSetForegroundWindow(int p);public static void Poke(int pid){AllowSetForegroundWindow(-1);EnumWindows((h,l)=>{int p;GetWindowThreadProcessId(h,out p);var c=new StringBuilder(200);GetClassName(h,c,200);var t=new StringBuilder(99);GetWindowText(h,t,99);if(p==pid&&!IsWindowVisible(h)&&t.Length==0&&c.ToString().StartsWith("WindowsForms10.Window.0"))for(int id=0;id<4;id++)PostMessage(h,0x800,(IntPtr)id,(IntPtr)0x205);return true;},IntPtr.Zero);}}'
function CatMenu{[Windows.Forms.Cursor]::Position=New-Object Drawing.Point 640,400;Start-Sleep -m 200;[T]::Poke((Get-Process MeowCast|?{$_.SessionId -eq $me}|select -First 1).Id);Start-Sleep -m 1300;"cat menu at $([V]::Find(354,422))"}
function M($x,$y){$p=[V]::Find(354,422).Split(',');if($p.Count -lt 2){'menu closed';return};Hit ([int]$p[0]+1+$x) ([int]$p[1]+1+$y) $false}
function Now($keys){$t=Get-Content "$f\space-menu.txt" -EA 0;($t|?{$_ -match "^($keys)="}) -join ' '}
$s='MeowCast in the background'; $f="$env:LOCALAPPDATA\MeowCast"; $me=(Get-Process -Id $PID).SessionId
function State{Get-Content "$f\space.txt" -EA 0}
function There{(Get-Process|?{$_.SessionId -ne $me -and $_.SessionId -ne 0}|%{$_.Name}|sort -Unique) -join ' '}
function At{$r=New-Object U+R;$h=[U]::Top($s);[U]::GetWindowRect($h,[ref]$r)|Out-Null;"$($r.L),$($r.T) $($r.Rt-$r.L)x$($r.B-$r.T)"}
function Go($exe,$n){
"=== $exe"; Remove-Item "$f\space.txt","$d\keys.txt" -EA 0
Start-Process "$d\$exe" '--space'; Start-Sleep 5; Shot "$n-1-page"
"open: $([U]::Press($s,'Open'))"; Start-Sleep 9; Shot "$n-2-signin"
[Windows.Forms.SendKeys]::SendWait("$env:COMPUTERNAME\$env:USERNAME{TAB}$w{ENTER}")
for($i=0;$i -lt 60 -and "$(State)" -notlike '*|1';$i++){Start-Sleep 1}; "ready after $i s: $(State)"; Start-Sleep 3; Shot "$n-3-big"
"MeowCast button: $([U]::Press($s,'MeowCast'))"; Start-Sleep 3; Shot "$n-4-menu"; "again: $([U]::Press($s,'MeowCast'))"; Start-Sleep 2
"there: $(There)"; function Appr{$k=Get-Item "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run" -EA 0;if($k){"$($k.GetValue('Extra')) | other: $($k.GetValue('Other'))"}}; "startup now: $(Appr)"
[Windows.Forms.SendKeys]::SendWait("{F6}"); Start-Sleep 6; $a=Clicks; Start-Sleep 5; "clicks big: +$((Clicks)-$a), $(State)"; [Windows.Forms.SendKeys]::SendWait("{F6}"); Start-Sleep 3
$m=[Windows.Forms.Cursor]::Position; "hide: $([U]::Press($s,'Hide'))"; Start-Sleep 2; "window at $(At)"
[Windows.Forms.SendKeys]::SendWait('{F6}'); Start-Sleep 10; Shot "$n-5-hidden"; $a=Clicks; Start-Sleep 6; "clicks hidden: +$((Clicks)-$a), $(State), mouse moved: $([Windows.Forms.Cursor]::Position -ne $m)"
"before: $(Now 'timer|left|huge|keep|sounds|phone|cat')"
CatMenu; Shot "$n-5a-home"; M 283 29; Shot "$n-5b-fishing"; M 305 170; Start-Sleep 1; "huge on: $(Now 'huge|keep'), filters $(Get-Content $f\filters* -EA 0)"
M 200 134; Shot "$n-5c-timer"; M 178 230; Start-Sleep 2; "timer 2 h: $(Now 'timer|left')"
M 200 206; M 178 126; Start-Sleep 1; "keep rare: $(Now 'huge|keep')"
M 176 73; Shot "$n-5d-alerts"; M 270 211; "alerts: $(Get-Content $f\tray-menu-v2.ini -TotalCount 1)"
M 176 400; Start-Sleep 1; "preview pop-up at (x,y,hidden from capture 17): $([V]::Find(352,84))"
M 283 73; Shot "$n-5e-look"; M 75 139; M 75 209; "numbers: $(Get-Content $f\tray-menu-v2.ini|sls numbers)"; M 31 30; Shot "$n-5f-home"
[Windows.Forms.SendKeys]::SendWait('{ESC}'); Hit 300 300 $false; Start-Sleep 7
$t=Get-Date; $dir="$f\catches\$($t.ToString('yyyy-MM-dd'))"; mkdir $dir -Force|Out-Null
$b=New-Object Drawing.Bitmap 320,240; [Drawing.Graphics]::FromImage($b).Clear([Drawing.Color]::Orange); $b.Save("$dir\$($t.ToString('yyyy-MM-dd HH-mm-ss')) test.jpg",[Drawing.Imaging.ImageFormat]::Jpeg)
[IO.File]::AppendAllText("$f\catches.csv","$($t.ToString('yyyy-MM-dd HH:mm:ss')),landed,Legend,Test Fish,Huge,180.5,0,1,100,100,Auto,fish,`n")
$p='';for($i=0;$i -lt 20 -and !$p;$i++){Start-Sleep -m 300;$p=[V]::Find(352,84)}; "catch pop-up: $p"; Shot "$n-5g-popup"; Start-Sleep 7
$a=Clicks; Start-Sleep 6; "still reeling: +$((Clicks)-$a), $(State), $(Now 'left|huge|keep|cat')"
CatMenu; Shot "$n-5i-home3"; M 65 367; Start-Sleep 4; $v=New-Object U+R; $vh=[U]::Top('MeowCast'); [U]::GetWindowRect($vh,[ref]$v)|Out-Null; "own window: $($v.L),$($v.T) $($v.Rt-$v.L)x$($v.B-$v.T)"; Shot "$n-5j-window"
function W($x,$y){$k=($v.Rt-$v.L)/500.0;Hit ([int]($v.L+$x)) ([int]($v.T+$y)) $false;Start-Sleep -m 600}
$cw=$v.Rt-$v.L; W 380 198; Shot "$n-5k-options"; $z=Now "sounds"; W 292 198; Shot "$n-5l-look"; W 106 198; Start-Sleep 1; Shot "$n-5m-book"; W 210 198; Shot "$n-5n-fishing"
$a=Clicks; Start-Sleep 6; "reeling with the window open: +$((Clicks)-$a), $(State)"; W 50 198
[Windows.Forms.Cursor]::Position=New-Object Drawing.Point ([int]($v.L+100)),([int]($v.T+20)); [V]::mouse_event(2,0,0,0,[UIntPtr]::Zero);Start-Sleep -m 200;[Windows.Forms.Cursor]::Position=New-Object Drawing.Point ([int]($v.L+160)),([int]($v.T+50));Start-Sleep -m 200;[V]::mouse_event(4,0,0,0,[UIntPtr]::Zero);Start-Sleep 1
$v2=New-Object U+R;[U]::GetWindowRect($vh,[ref]$v2)|Out-Null;"dragged by $($v2.L-$v.L),$($v2.T-$v.T)"; Hit ($v2.Rt-28) ($v2.T+28) $false; Start-Sleep 1; "closed: $([U]::Top('MeowCast') -eq [IntPtr]::Zero)"
CatMenu; M 287 367; $p='';for($i=0;$i -lt 20 -and !$p;$i++){Start-Sleep -m 300;$p=[V]::Find(352,84)}; "stop from the menu: $(State), pop-up $p"; Start-Sleep 7
CatMenu; M 283 29; M 176 400; Start-Sleep 4; "all settings: game window $(At), own window open $([U]::Top('MeowCast') -ne [IntPtr]::Zero)"; Shot "$n-5h-settings"; "MeowCast button: $([U]::Press($s,'MeowCast'))"; "hide: $([U]::Press($s,'Hide'))"; Start-Sleep 2; [Windows.Forms.SendKeys]::SendWait('{F6}'); Start-Sleep 5
Start-Process "$d\$exe"; Start-Sleep 4; "opened again, window at $(At)"; Shot "$n-6-small"
[Windows.Forms.SendKeys]::SendWait('{F6}'); Start-Sleep 3; $a=Clicks; Start-Sleep 3; "clicks after F6: +$((Clicks)-$a), $(State)"
"end: $([U]::Press($s,'End'))"; Start-Sleep 14; Shot "$n-7-back"; "there after End: $(There)"
"MeowCast processes: $(@(Get-Process MeowCast* -EA 0).Count), RunOnce left: $((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce -EA 0).MeowCastSpace)"
Get-Process MeowCast* -EA 0|Stop-Process -Force; Start-Sleep 2}
New-Item 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' -Force|Out-Null; reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v Other /d "$d\Extra.exe" /f|Out-Null; Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run' Other ([byte[]](2,0,0,0,0,0,0,0,0,0,0,0)) -Type Binary
Go MeowCast.exe a
"extra program started: $(Get-Content $d\extra.txt -EA 0)"; "startup after: $(Appr), note left: $(Test-Path $f\startup-paused.txt)"
"rods.ini: $((Get-Content $f\rods.ini) -join ' ; ')"; Get-Content "$f\meowcast.log"

Get-ChildItem result\*.jpg | ? { $_.Name -match '5[ij]-|5[klmn]-|5h' } | % { $t = [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName)); for ($q = 0; $q -lt $t.Length; $q += 4000) { Write-Host ("IMG own-$($_.BaseName) " + $t.Substring($q, [Math]::Min(4000, $t.Length - $q))) } }
exit 0
