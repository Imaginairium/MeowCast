// A stand-in window for the update tests: water, and a fishing meter while the file meter.on exists beside it.
using System; using System.Drawing; using System.Drawing.Drawing2D; using System.IO; using System.Windows.Forms;
public class FakeGame : Form
{
	string flag = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "meter.on");
	bool on;
	// Only the window in front may hand the front to another one, so the test asks the game to do it.
	[System.Runtime.InteropServices.DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
	public static bool shapes;
	public static void Paint(Graphics g, int w, int h, bool meter)
	{
		g.Clear(Color.FromArgb(52, 96, 140));
		if (shapes) Rough(g, w, h);
		if (!meter) return;
		g.SmoothingMode = SmoothingMode.None;
		int u = (int)(h * 0.0263), x = w / 2 + (int)(h * 0.107), t = (int)(h * 0.32), tall = u * 8, edge = Math.Max(2, u / 7);
		var ink = Color.FromArgb(40, 34, 40); var pale = Color.FromArgb(244, 236, 213);
		using (var d = new SolidBrush(ink)) using (var p = new SolidBrush(pale)) using (var z = new SolidBrush(Color.FromArgb(170, 218, 132))) using (var red = new SolidBrush(Color.FromArgb(205, 50, 48)))
		{
			int l = x - u - u / 9;
			g.FillRectangle(d, l - edge, t - edge, u * 2 + u / 9 + edge * 2, tall + edge * 2);
			g.FillRectangle(p, l, t, u - edge + u / 9, tall);
			g.FillRectangle(p, x, t, u, tall);
			g.FillRectangle(z, x, t + tall / 3, u, u * 3 / 2);
			g.FillEllipse(d, x, t + tall / 3 + u / 4, u, u); g.FillEllipse(red, x + 2, t + tall / 3 + u / 4 + 2, u - 4, u - 4);
			g.FillRectangle(Brushes.WhiteSmoke, x + u / 4, t + tall / 3 + u / 4 + u / 2, u / 2, Math.Max(2, u / 4));
		}
	}
	// Soft shapes, so the picture is as much work to read as a real one.
	static void Rough(Graphics g, int w, int h)
	{
		var r = new Random(7);
		for (int i = 0; i < 260; i++) using (var b = new SolidBrush(Color.FromArgb(60 + r.Next(60), 40 + r.Next(50), 80 + r.Next(60), 110 + r.Next(80)))) g.FillEllipse(b, r.Next(w), r.Next(h), 40 + r.Next(260), 20 + r.Next(90));
	}
	FakeGame(string[] a)
	{
		Text = "Fake game"; FormBorderStyle = FormBorderStyle.None; StartPosition = FormStartPosition.Manual; Bounds = a.Length > 1 ? new Rectangle(0, 0, int.Parse(a[0]), int.Parse(a[1])) : new Rectangle(0, 0, 570, 700); shapes = a.Length > 1; DoubleBuffered = true; ShowInTaskbar = true;
		var t = new Timer { Interval = 100 }; t.Tick += delegate { string give = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "front.on"); if (File.Exists(give)) { try { SetForegroundWindow(new IntPtr(long.Parse(File.ReadAllText(give).Trim()))); File.Delete(give); } catch (Exception) { } }
			bool now = File.Exists(flag); if (now != on) { on = now; Invalidate(); } }; t.Start();
	}
	protected override void OnPaint(PaintEventArgs e) { Paint(e.Graphics, ClientSize.Width, ClientSize.Height, on); }
	[STAThread] static void Main(string[] a) { Application.Run(new FakeGame(a)); }
}
