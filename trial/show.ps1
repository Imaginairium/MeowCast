# Records the MeowCast window moving, in dark mode, against the stand-in game: pictures for the download page.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Text;using System.Runtime.InteropServices;public class W{public delegate bool E(IntPtr h,IntPtr l);[DllImport("user32.dll")]public static extern bool EnumWindows(E e,IntPtr l);[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);public static IntPtr Find(string t){IntPtr f=IntPtr.Zero;EnumWindows((h,l)=>{var s=new StringBuilder(99);GetWindowText(h,s,99);if(IsWindowVisible(h)&&s.ToString().Contains(t)){f=h;return false;}return true;},IntPtr.Zero);return f;}[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();[DllImport("user32.dll")]public static extern bool SetForegroundWindow(IntPtr h);[DllImport("user32.dll")]static extern int GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("user32.dll")]static extern bool AttachThreadInput(int a,int b,bool on);[DllImport("kernel32.dll")]static extern int GetCurrentThreadId();public static void Force(IntPtr h){int f=GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero),m=GetCurrentThreadId();AttachThreadInput(m,f,true);SetForegroundWindow(h);AttachThreadInput(m,f,false);}[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]public static extern void keybd_event(byte k,byte s,uint f,UIntPtr e);[DllImport("user32.dll")]public static extern int GetGuiResources(IntPtr p,int k);[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();public static string Front(){var s=new StringBuilder(99);GetWindowText(GetForegroundWindow(),s,99);return s.ToString();}}'
Add-Type -ReferencedAssemblies System.Drawing 'using System;using System.Collections.Generic;using System.Drawing;using System.Drawing.Imaging;using System.IO;using System.Threading;public class Rec{static List<Bitmap> f=new List<Bitmap>();static List<long> t=new List<long>();static bool go;static Thread th;public static void Start(int x,int y,int w,int h,int ms){f.Clear();t.Clear();go=true;th=new Thread(()=>{var c=System.Diagnostics.Stopwatch.StartNew();long n=0;while(go){var b=new Bitmap(w,h,PixelFormat.Format24bppRgb);using(var g=Graphics.FromImage(b))g.CopyFromScreen(x,y,0,0,b.Size);f.Add(b);t.Add(c.ElapsedMilliseconds);n+=ms;int s=(int)(n-c.ElapsedMilliseconds);if(s>0)Thread.Sleep(s);}});th.Start();}public static void Stop(string name){go=false;th.Join();string last="";for(int i=0;i<f.Count;i++){var m=new MemoryStream();f[i].Save(m,ImageFormat.Png);string s=Convert.ToBase64String(m.ToArray());if(s==last)continue;last=s;string id=name+"-"+t[i].ToString("00000");for(int q=0;q<s.Length;q+=4000)Console.WriteLine("IMG "+id+" "+s.Substring(q,Math.Min(4000,s.Length-q)));}Console.WriteLine("INFO "+name+" frames "+f.Count);}}'
[W]::SetProcessDPIAware() | Out-Null
try { Set-DisplayResolution -Width 1920 -Height 1080 -Force } catch {}; Start-Sleep 3
$d = 'C:\probe'; New-Item -ItemType Directory $d -Force | Out-Null; $m = "$env:LOCALAPPDATA\MeowCast"; New-Item -ItemType Directory "$m\updates" -Force | Out-Null
Set-Content $d\move.on 1
& C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe -nologo -target:winexe -platform:x86 -out:$d\RobloxPlayerBeta.exe trial\FakeGame.cs
(New-Object -ComObject Shell.Application).MinimizeAll(); Start-Sleep 1
Start-Process $d\RobloxPlayerBeta.exe '1460 1020'
for ($i = 0; $i -lt 40 -and ($g = [W]::Find('Fake game')) -eq [IntPtr]::Zero; $i++) { Start-Sleep -Milliseconds 250 }
Copy-Item (Get-Item publish\MeowCast_v*.exe).FullName $d\MeowCast.exe
$X = 1470; function Run { [IO.File]::WriteAllText("$m\updates\run.txt", ('used=600000','minutes=0','elapsed=1984000','casts=74','bites=70','caught=66','failed=4','reels=70','rows=0',"game=$($g.ToInt64())",'x=200','y=420',"left=$X",'top=0','back=1' -join "`n") + "`n") }
function Point($x, $y) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point $x, $y }
function Click($x, $y, $wait = 1200) { Point ($X + $x) $y; Start-Sleep -Milliseconds 150; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 70; [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds $wait }
function Still($n) { [Rec]::Start($X, 0, 436, 642, 500); Start-Sleep -Milliseconds 200; [Rec]::Stop($n) }
function Game { Point 200 420; Start-Sleep -Milliseconds 200; [W]::mouse_event(2,0,0,0,[UIntPtr]::Zero); [W]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep 1 }
Game; Run; $p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 9
# F6 off, so the window can be clicked in peace
[W]::keybd_event(0x75,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 80; [W]::keybd_event(0x75,0,2,[UIntPtr]::Zero); Start-Sleep 1
Click 268 200; Click 294 377 2000; Still 's-coats'
[Rec]::Start($X, 0, 436, 642, 80); Start-Sleep -Milliseconds 500
foreach ($c in @(143,276), @(217,276), @(291,276), @(365,276), @(69,319), @(143,319), @(217,319), @(69,276)) { Click $c[0] $c[1] 950 }
[Rec]::Stop('coats')
Click 143 276; Still 's-mint'; Click 217 319; Still 's-calico'; Click 217 276; Still 's-lilac'; Click 69 276
Click 65 200; Still 's-session'; Click 160 200; Still 's-fishing'; Click 372 200; Click 347 302; Still 's-live'; Click 70 249; Click 65 200
Click 349 546 2500; $b = [Windows.Forms.Screen]::PrimaryScreen.Bounds; [Rec]::Start(0, 0, $b.Width, $b.Height, 500); Start-Sleep -Milliseconds 200; [Rec]::Stop('s-book')
$p.CloseMainWindow() | Out-Null; Start-Sleep 3; Get-Process MeowCast -EA 0 | Stop-Process -Force; Start-Sleep 1
Game; Run; $p = Start-Process $d\MeowCast.exe -PassThru; Start-Sleep 14; Set-Content $d\meter.on 1; Start-Sleep 1
[Rec]::Start(0, 0, 1920, 1030, 1000); Start-Sleep -Milliseconds 1500; [Rec]::Stop('s-whole')
[Rec]::Start($X, 0, 436, 642, 80); Start-Sleep 8; [Rec]::Stop('reel')
Get-Content "$m\meowcast.log" | select -Last 25 | % { "LOG $_" }
