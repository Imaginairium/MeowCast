// A stand-in window for the update tests: water, and a fishing meter while the file meter.on exists beside it.
using System; using System.Drawing; using System.Drawing.Drawing2D; using System.IO; using System.Windows.Forms;
public class FakeGame : Form
{
	string flag = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "meter.on");
	bool on;
	// Only the window in front may hand the front to another one, so the test asks the game to do it.
	[System.Runtime.InteropServices.DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
	public static bool shapes;
	// With move.on the bobber answers the mouse button and the green zone wanders, as in the real minigame.
	static bool moving, held; static double bob = 0.46, vel, zone = 0.41, zv, turn; static readonly Random dice = new Random(4);
	static readonly System.Diagnostics.Stopwatch clock = System.Diagnostics.Stopwatch.StartNew(); static double last;
	static void Step()
	{
		double t = clock.Elapsed.TotalSeconds, dt = Math.Min(0.05, t - last); last = t;
		vel += ((held ? -0.2 : 0.2) - vel) * Math.Min(1, dt / 0.12); bob += vel * dt;
		if (bob < 0.333) { bob = 0.333; vel = 0; } if (bob > 0.518) { bob = 0.518; vel = 0; }
		if (t > turn) { zv = (dice.NextDouble() - 0.5) * 0.16; turn = t + 0.6 + dice.NextDouble() * 1.2; }
		zone += zv * dt; if (zone < 0.36) { zone = 0.36; zv = -zv; } if (zone > 0.49) { zone = 0.49; zv = -zv; }
	}
	// Every key that goes down or up, with the time, for the walking test
	static bool Flag(string name) { return File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, name)); }
	void Wrote(string what) { try { File.AppendAllText(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "keys.txt"), clock.ElapsedMilliseconds + " " + what + "\r\n"); } catch (Exception) { } }
	protected override void OnKeyDown(KeyEventArgs e) { Wrote("+" + e.KeyValue); if (shop && e.KeyValue == 69 && !shopOpen) { shopOpen = true; Wrote("open"); Invalidate(); } }
	protected override void OnKeyUp(KeyEventArgs e) { Wrote("-" + e.KeyValue); }
	protected override void OnMouseDown(MouseEventArgs e) { held = true; Wrote("click " + e.X + "," + e.Y); if (shopOpen && At(ClientSize.Width, ClientSize.Height, 710, -345, 786, -269).Contains(e.Location)) { shopOpen = false; Wrote("shut"); Invalidate(); } }
	protected override void OnMouseUp(MouseEventArgs e) { held = false; }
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
			g.FillRectangle(p, l, t, u - edge + u / 9, tall); if (rare) using (var o = new SolidBrush(Color.FromArgb(205, 154, 48))) g.FillRectangle(o, l, t, u - edge + u / 9, tall);
			g.FillRectangle(p, x, t, u, tall);
			int zy = moving ? (int)(zone * h) - u * 3 / 4 : t + tall / 3, by = moving ? (int)(bob * h) - u / 2 : t + tall / 3 + u / 4;
			g.FillRectangle(z, x, zy, u, u * 3 / 2);
			g.FillEllipse(d, x, by, u, u); g.FillEllipse(red, x + 2, by + 2, u - 4, u - 4);
			g.FillRectangle(Brushes.WhiteSmoke, x + u / 4, by + u / 2, u / 2, Math.Max(2, u / 4));
		}
	}
	// A stand-in for the stall, drawn from the few places MeowCast looks at: the "Shop / Sell" button, or the open shop with its X.
	// Used while the file shop.on exists. E opens it, a click on the X closes it.
	static bool rare, card;      // rare.on: the meter of a Rare fish. card.on: the paper of a catch card, without words
	static bool shop, shopOpen, other;      // other.on: a different place, the picture upside down
	static Bitmap words;
	static Rectangle At(int w, int h, double l, double t, double r, double b) { double s = h / 1369.0; return Rectangle.FromLTRB((int)(w / 2 + l * s), (int)(h / 2 + t * s), (int)(w / 2 + r * s), (int)(h / 2 + b * s)); }
	public static void Stall(Graphics g, int w, int h, bool open)
	{
		g.SmoothingMode = SmoothingMode.AntiAlias;
		using (var paper = new SolidBrush(Color.FromArgb(243, 229, 201))) using (var light = new SolidBrush(Color.FromArgb(251, 244, 226))) using (var ink = new SolidBrush(Color.FromArgb(43, 33, 48)))
		{
			if (open)
			{
				g.FillRectangle(paper, At(w, h, -820, -370, 820, 440));
				g.FillEllipse(ink, At(w, h, 703, -352, 793, -262)); g.FillEllipse(light, At(w, h, 710, -345, 786, -269));
				Rectangle x = At(w, h, 734, -321, 762, -293);
				using (var pen = new Pen(Color.FromArgb(43, 33, 48), h / 170f)) { g.DrawLine(pen, x.Left, x.Top, x.Right, x.Bottom); g.DrawLine(pen, x.Right, x.Top, x.Left, x.Bottom); }
				return;
			}
			g.FillRectangle(light, At(w, h, -375, 265, 400, 440)); g.FillRectangle(ink, At(w, h, 262, 300, 340, 400));
			if (words == null) words = new Bitmap(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "shop.png"));
			double k = 2.6; g.InterpolationMode = InterpolationMode.HighQualityBilinear; g.PixelOffsetMode = PixelOffsetMode.HighQuality;
			g.DrawImage(words, At(w, h, -200, 355 - words.Height * k / 2, -200 + words.Width * k, 355 + words.Height * k / 2));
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
			bool away = File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "other.on")); if (away != other) { other = away; Invalidate(); } bool gold = Flag("rare.on"), paper = Flag("card.on"); if (gold != rare || paper != card) { rare = gold; card = paper; Invalidate(); } bool sells = File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "shop.on")); if (sells != shop) { shop = sells; shopOpen = false; Invalidate(); } bool now = File.Exists(flag); if (now != on) { on = now; Invalidate(); } }; t.Start();
		moving = File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "move.on"));
		if (moving) { var f = new Timer { Interval = 15 }; f.Tick += delegate { Step(); if (on) Invalidate(new Rectangle(ClientSize.Width / 2, ClientSize.Height / 4, ClientSize.Height / 4, ClientSize.Height / 3)); }; f.Start(); }
	}
	protected override void OnPaint(PaintEventArgs e) { if (other) { e.Graphics.TranslateTransform(ClientSize.Width, ClientSize.Height); e.Graphics.RotateTransform(180); } Paint(e.Graphics, ClientSize.Width, ClientSize.Height, on); e.Graphics.ResetTransform(); if (card) using (var p = new SolidBrush(Color.FromArgb(243, 229, 201))) { int w = ClientSize.Width, h = ClientSize.Height; e.Graphics.FillRectangle(p, w / 2 - h * 3 / 10, h * 84 / 100, h * 6 / 10, h * 12 / 100); } if (shop) Stall(e.Graphics, ClientSize.Width, ClientSize.Height, shopOpen); }
	[STAThread] static void Main(string[] a) { Application.Run(new FakeGame(a)); }
}
