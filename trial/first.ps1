# How long does the window stand still the first time each page opens?
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class F{[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int g,uint f);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,UIntPtr e);[DllImport("user32.dll")]static extern IntPtr SendMessageTimeout(IntPtr h,uint m,IntPtr w,IntPtr l,uint f,uint t,out IntPtr r);public static long Wait(IntPtr h){var c=System.Diagnostics.Stopwatch.StartNew();IntPtr r;long most=0;while(c.ElapsedMilliseconds<4500){long a=c.ElapsedMilliseconds;SendMessageTimeout(h,0,IntPtr.Zero,IntPtr.Zero,0,4000,out r);most=Math.Max(most,c.ElapsedMilliseconds-a);System.Threading.Thread.Sleep(5);}return most;}[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();}'
[F]::SetProcessDPIAware() | Out-Null; (New-Object -ComObject Shell.Application).MinimizeAll()
foreach ($v in '12_13', '12_14', '12_13', '12_14') {
  Remove-Item "$env:LOCALAPPDATA\MeowCast" -Recurse -Force -EA 0; New-Item -ItemType Directory -Force C:\t\$v | Out-Null; Copy-Item trial\real_$v.exe C:\t\$v\MeowCast.exe -Force
  $p = Start-Process C:\t\$v\MeowCast.exe -PassThru; Start-Sleep 9; $p.Refresh(); $h = $p.MainWindowHandle; [F]::SetWindowPos($h, [IntPtr](-1), 100, 0, 0, 0, 1) | Out-Null; Start-Sleep 1
  $out = "INFO first $v longest stop in ms:"
  foreach ($q in @('Options', 372), @('Fishing', 160), @('Appearance', 268), @('Options again', 372), @('Session', 65)) { [Windows.Forms.Cursor]::Position = New-Object Drawing.Point (100 + $q[1]), 200; Start-Sleep -Milliseconds 200; [F]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 60; [F]::mouse_event(4,0,0,0,[UIntPtr]::Zero); $out += " $($q[0]) $([F]::Wait($h))," }
  Write-Host $out; $p.Kill(); $p.WaitForExit()
}
