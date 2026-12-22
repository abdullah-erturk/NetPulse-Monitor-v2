using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Net.NetworkInformation;
using System.Net.Security;
using System.Net.Sockets;
using System.Runtime.InteropServices;
using System.Security.Authentication;
using System.Security.Cryptography.X509Certificates;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace PMUI
{
    // WinBoot Studio-inspired colours, fonts, and DPI-scaled design-unit helpers
    public static class Theme
    {
        public static Color Bg = Color.FromArgb(16, 18, 26);
        public static Color CardLine = Color.FromArgb(58, 255, 255, 255);
        public static Color Field = Color.FromArgb(18, 20, 29);
        public static Color FieldLine = Color.FromArgb(64, 70, 92);
        public static Color Text = Color.FromArgb(236, 239, 247);
        public static Color Dim = Color.FromArgb(146, 154, 174);
        public static Color Accent = Color.FromArgb(99, 102, 241);
        public static Color AccentHi = Color.FromArgb(129, 140, 248);
        public static Color Accent2 = Color.FromArgb(56, 189, 248);
        public static Color Danger = Color.FromArgb(248, 113, 113);
        public static Color Warn = Color.FromArgb(251, 191, 36);
        public static Color Ok = Color.FromArgb(74, 222, 128);
        public static Color MenuBack = Color.FromArgb(30, 33, 46);
        public static Color Disabled = Color.FromArgb(100, 106, 124);
        public static Color SubText, BtnFill, BtnHot, BtnDown, BtnOff, FieldOff, FieldHot,
            SegOff, SegOffText, ToggleOff,
            CardFill, CardSheenTop, CardSheenBottom, BackTop, BackBottom, GlowA, GlowB,
            MenuLine, MenuSel, PrimaryEnd, ListHeader, ListAlt;
        public static bool Light;

        static Theme() { SetPalette(false); }

        public static void SetPalette(bool light)
        {
            Light = light;
            if (!light)
            {
                Bg = Color.FromArgb(16, 18, 26); CardLine = Color.FromArgb(58, 255, 255, 255);
                Field = Color.FromArgb(18, 20, 29); FieldLine = Color.FromArgb(64, 70, 92);
                Text = Color.FromArgb(236, 239, 247); Dim = Color.FromArgb(146, 154, 174);
                Accent = Color.FromArgb(99, 102, 241); AccentHi = Color.FromArgb(129, 140, 248); Accent2 = Color.FromArgb(56, 189, 248);
                Danger = Color.FromArgb(248, 113, 113); Warn = Color.FromArgb(251, 191, 36); Ok = Color.FromArgb(74, 222, 128);
                MenuBack = Color.FromArgb(30, 33, 46); Disabled = Color.FromArgb(100, 106, 124);
                SubText = Color.FromArgb(200, 206, 222);
                BtnFill = Color.FromArgb(34, 38, 53); BtnHot = Color.FromArgb(44, 49, 67); BtnDown = Color.FromArgb(52, 57, 76); BtnOff = Color.FromArgb(40, 44, 58);
                FieldOff = Color.FromArgb(26, 29, 40); FieldHot = Color.FromArgb(24, 27, 38);
                SegOff = Color.FromArgb(52, 56, 74); SegOffText = Color.FromArgb(170, 176, 194); ToggleOff = Color.FromArgb(70, 74, 96);
                CardFill = Color.FromArgb(150, 14, 16, 26); CardSheenTop = Color.FromArgb(40, 255, 255, 255); CardSheenBottom = Color.FromArgb(6, 255, 255, 255);
                BackTop = Color.FromArgb(26, 28, 58); BackBottom = Color.FromArgb(11, 13, 22);
                GlowA = Color.FromArgb(80, 99, 102, 241); GlowB = Color.FromArgb(60, 56, 189, 248);
                MenuLine = Color.FromArgb(70, 76, 98); MenuSel = Color.FromArgb(62, 68, 104); PrimaryEnd = Color.FromArgb(79, 140, 245);
                ListHeader = Color.FromArgb(28, 32, 46); ListAlt = Color.FromArgb(22, 25, 36);
            }
            else
            {
                Bg = Color.FromArgb(241, 243, 248); CardLine = Color.FromArgb(214, 219, 232);
                Field = Color.FromArgb(255, 255, 255); FieldLine = Color.FromArgb(200, 206, 222);
                Text = Color.FromArgb(24, 27, 38); Dim = Color.FromArgb(98, 106, 126);
                Accent = Color.FromArgb(99, 102, 241); AccentHi = Color.FromArgb(79, 70, 229); Accent2 = Color.FromArgb(2, 132, 199);
                Danger = Color.FromArgb(220, 38, 38); Warn = Color.FromArgb(180, 83, 9); Ok = Color.FromArgb(21, 128, 61);
                MenuBack = Color.FromArgb(255, 255, 255); Disabled = Color.FromArgb(160, 166, 182);
                SubText = Color.FromArgb(78, 86, 108);
                BtnFill = Color.FromArgb(255, 255, 255); BtnHot = Color.FromArgb(238, 240, 251); BtnDown = Color.FromArgb(224, 228, 246); BtnOff = Color.FromArgb(232, 234, 240);
                FieldOff = Color.FromArgb(238, 240, 245); FieldHot = Color.FromArgb(246, 247, 253);
                SegOff = Color.FromArgb(214, 218, 230); SegOffText = Color.FromArgb(108, 114, 134); ToggleOff = Color.FromArgb(188, 193, 210);
                CardFill = Color.FromArgb(190, 255, 255, 255); CardSheenTop = Color.FromArgb(70, 255, 255, 255); CardSheenBottom = Color.FromArgb(0, 255, 255, 255);
                BackTop = Color.FromArgb(232, 234, 252); BackBottom = Color.FromArgb(246, 247, 251);
                GlowA = Color.FromArgb(55, 99, 102, 241); GlowB = Color.FromArgb(45, 56, 189, 248);
                MenuLine = Color.FromArgb(210, 214, 226); MenuSel = Color.FromArgb(228, 231, 251); PrimaryEnd = Color.FromArgb(79, 140, 245);
                ListHeader = Color.FromArgb(236, 239, 247); ListAlt = Color.FromArgb(247, 248, 252);
            }
        }

        private static Color[] Named()
        {
            return new Color[] { Bg, CardLine, Field, FieldLine, Text, Dim, Accent, AccentHi, Accent2, Danger, Warn, Ok, MenuBack, Disabled, FieldOff, ListHeader, ListAlt };
        }

        public static void Switch(bool light, Control[] roots)
        {
            Color[] before = Named();
            SetPalette(light);
            Color[] after = Named();
            Dictionary<int, Color> map = new Dictionary<int, Color>();
            for (int i = 0; i < before.Length; i++) if (!map.ContainsKey(before[i].ToArgb())) map[before[i].ToArgb()] = after[i];
            foreach (Control c in roots)
            {
                if (c == null) continue;
                Recolor(c, map);
                c.Invalidate(true);
                ToolStrip ts = c as ToolStrip;
                if (ts != null) foreach (ToolStripItem it in ts.Items) it.ForeColor = Swap(it.ForeColor, map);
                Form f = c as Form;
                if (f != null && f.IsHandleCreated) Glass.Refresh(f);
            }
        }

        private static Color Swap(Color c, Dictionary<int, Color> map)
        {
            if (c.A == 0) return c;
            Color n;
            return map.TryGetValue(c.ToArgb(), out n) ? n : c;
        }

        private static void Recolor(Control c, Dictionary<int, Color> map)
        {
            c.BackColor = Swap(c.BackColor, map);
            c.ForeColor = Swap(c.ForeColor, map);
            Field fld = c as Field;
            if (fld != null) { fld.RefreshColors(); return; }
            TargetEditorView tev = c as TargetEditorView;
            if (tev != null) { tev.RefreshColors(); return; }
            LinkLabel ll = c as LinkLabel;
            if (ll != null) { ll.LinkColor = Swap(ll.LinkColor, map); ll.ActiveLinkColor = Swap(ll.ActiveLinkColor, map); ll.VisitedLinkColor = Swap(ll.VisitedLinkColor, map); }
            if (c is RichTextBox || c is TextBox || c is ListView) Glass.Scroll(c);
            foreach (Control k in c.Controls) Recolor(k, map);
        }

        public const float K = 0.92f;
        public static float F = 1f;
        public static float KF = 1f;
        public static Font Body, Small, Bold, Head, Title, Sub, Icon, IconSmall, Mono;

        [DllImport("user32.dll")] private static extern bool SetProcessDPIAware();
        [DllImport("shell32.dll")] private static extern int SetCurrentProcessExplicitAppUserModelID([MarshalAs(UnmanagedType.LPWStr)] string id);

        public static void Init(int designW, int designH)
        {
            try { SetProcessDPIAware(); } catch { }
            try { SetCurrentProcessExplicitAppUserModelID("AbdullahErturk.NetPulseMonitor"); } catch { }
            float dpi = 1f;
            try { using (Graphics g = Graphics.FromHwnd(IntPtr.Zero)) dpi = g.DpiX / 96f; } catch { }
            F = dpi * K;
            try
            {
                Rectangle wa = Screen.PrimaryScreen.WorkingArea;
                int chrome = SystemInformation.CaptionHeight + SystemInformation.FrameBorderSize.Height * 2 + 24;
                float fitH = (wa.Height - chrome) / (float)designH;
                float fitW = (wa.Width - 24) / (float)designW;
                if (fitH < F) F = fitH;
                if (fitW < F) F = fitW;
            }
            catch { }
            if (F < 0.6f) F = 0.6f;
            KF = F / dpi;
            Body = Make("Segoe UI", 9.5f * KF, FontStyle.Regular);
            Small = Make("Segoe UI", 8.5f * KF, FontStyle.Regular);
            Bold = Make("Segoe UI Semibold", 9.5f * KF, FontStyle.Regular);
            Head = Make("Segoe UI Semibold", 10.5f * KF, FontStyle.Regular);
            Title = Make("Segoe UI Semibold", 16f * KF, FontStyle.Regular);
            Sub = Make("Segoe UI", 10f * KF, FontStyle.Regular);
            Icon = Make("Segoe MDL2 Assets", 11f * KF, FontStyle.Regular);
            IconSmall = Make("Segoe MDL2 Assets", 7.5f * KF, FontStyle.Regular);
            Mono = Make("Consolas", 9f * KF, FontStyle.Regular);
        }

        public static int Px(double v) { return (int)Math.Round(v * F); }
        public static void Place(Control c, int x, int y, int w, int h) { c.SetBounds(Px(x), Px(y), Px(w), Px(h)); }

        private static Font Make(string name, float size, FontStyle st)
        {
            try { return new Font(name, size, st); }
            catch { return new Font(SystemFonts.DefaultFont.FontFamily, size, st); }
        }

        public static GraphicsPath Round(Rectangle r, int radius)
        {
            GraphicsPath p = new GraphicsPath();
            int d = radius * 2;
            if (d > r.Height) d = r.Height;
            if (d > r.Width) d = r.Width;
            if (d < 2) { p.AddRectangle(r); return p; }
            p.AddArc(r.X, r.Y, d, d, 180, 90);
            p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
            p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
            p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
            p.CloseFigure();
            return p;
        }

        public const TextFormatFlags Center = TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
        public const TextFormatFlags LeftLine = TextFormatFlags.Left | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
        public const TextFormatFlags RightLine = TextFormatFlags.Right | TextFormatFlags.VerticalCenter | TextFormatFlags.SingleLine | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
    }

    public static class Backdrop
    {
        public static void Draw(Graphics g, Rectangle r)
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(r.X, r.Y, Math.Max(2, r.Width), Math.Max(2, r.Height)),
                Theme.BackTop, Theme.BackBottom, 65f))
                g.FillRectangle(b, r);
            Glow(g, new Point(r.Right - Theme.Px(40), r.Y + Theme.Px(30)), Theme.Px(330), Theme.GlowA);
            Glow(g, new Point(r.X + Theme.Px(30), r.Bottom - Theme.Px(20)), Theme.Px(300), Theme.GlowB);
        }

        private static void Glow(Graphics g, Point c, int radius, Color col)
        {
            using (GraphicsPath p = new GraphicsPath())
            {
                p.AddEllipse(c.X - radius, c.Y - radius, radius * 2, radius * 2);
                using (PathGradientBrush b = new PathGradientBrush(p))
                {
                    b.CenterColor = col;
                    b.SurroundColors = new Color[] { Color.FromArgb(0, col) };
                    g.FillPath(b, p);
                }
            }
        }
    }

    public static class Glass
    {
        [DllImport("dwmapi.dll")] private static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int v, int size);
        [DllImport("uxtheme.dll", CharSet = CharSet.Unicode)] private static extern int SetWindowTheme(IntPtr h, string app, string id);
        [DllImport("user32.dll")] private static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
        [DllImport("user32.dll")] private static extern IntPtr GetForegroundWindow();

        public static void DarkScroll(Control c)
        {
            c.HandleCreated += delegate { Scroll(c); };
            if (c.IsHandleCreated) Scroll(c);
        }

        public static void Scroll(Control c)
        {
            if (!c.IsHandleCreated) return;
            try { SetWindowTheme(c.Handle, Theme.Light ? "Explorer" : "DarkMode_Explorer", null); } catch { }
        }

        public static void Apply(IntPtr h)
        {
            try
            {
                Version v = Environment.OSVersion.Version;
                if (v.Major < 10) return;
                int dark = Theme.Light ? 0 : 1;
                if (DwmSetWindowAttribute(h, 20, ref dark, 4) != 0) DwmSetWindowAttribute(h, 19, ref dark, 4);
                if (v.Build >= 22621) { int t = 3; DwmSetWindowAttribute(h, 38, ref t, 4); }
            }
            catch { }
        }

        public static void Refresh(Form f)
        {
            Apply(f.Handle);
            try
            {
                bool active = GetForegroundWindow() == f.Handle;
                SendMessage(f.Handle, 0x0086, new IntPtr(active ? 0 : 1), IntPtr.Zero);
                SendMessage(f.Handle, 0x0086, new IntPtr(active ? 1 : 0), IntPtr.Zero);
            }
            catch { }
        }
    }

    // Window icon: gradient tile with a heartbeat / network pulse waveform
    public static class AppIcon
    {
        [DllImport("user32.dll")] private static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
        private static IntPtr small = IntPtr.Zero, big = IntPtr.Zero;

        public static void DrawTile(Graphics g, Rectangle r)
        {
            GraphicsState st = g.Save();
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.TranslateTransform(r.X, r.Y);
            g.ScaleTransform(r.Width / 28f, r.Height / 28f);
            Rectangle tile = new Rectangle(0, 0, 28, 28);
            using (GraphicsPath p = Theme.Round(tile, 8))
            using (LinearGradientBrush b = new LinearGradientBrush(tile, Theme.Accent, Theme.Accent2, 45f))
                g.FillPath(b, p);
            using (Pen pen = new Pen(Color.White, 2.0f))
            {
                pen.LineJoin = LineJoin.Round;
                pen.StartCap = LineCap.Round;
                pen.EndCap = LineCap.Round;
                PointF[] wave = new PointF[]
                {
                    new PointF(3.5f, 15.0f),
                    new PointF(8.2f, 15.0f),
                    new PointF(11.0f, 7.2f),
                    new PointF(14.5f, 20.8f),
                    new PointF(17.8f, 11.8f),
                    new PointF(20.0f, 15.0f),
                    new PointF(24.5f, 15.0f)
                };
                g.DrawLines(pen, wave);
            }
            using (SolidBrush w = new SolidBrush(Color.FromArgb(220, 255, 255, 255)))
                g.FillEllipse(w, 22.4f, 13.0f, 3.8f, 3.8f);
            g.Restore(st);
        }

        private static IntPtr Make(int px)
        {
            using (Bitmap bmp = new Bitmap(px, px, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(bmp)) { g.Clear(Color.Transparent); DrawTile(g, new Rectangle(0, 0, px, px)); }
                return bmp.GetHicon();
            }
        }

        public static void Apply(Form f)
        {
            try
            {
                if (small == IntPtr.Zero) small = Make(Math.Max(16, SystemInformation.SmallIconSize.Width));
                if (big == IntPtr.Zero) big = Make(Math.Max(32, SystemInformation.IconSize.Width));
                f.Icon = Icon.FromHandle(big);
                SendMessage(f.Handle, 0x80, IntPtr.Zero, small);
                SendMessage(f.Handle, 0x80, new IntPtr(1), big);
            }
            catch { }
        }
    }

    public class DarkColors : ProfessionalColorTable
    {
        public override Color ToolStripDropDownBackground { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientBegin { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientMiddle { get { return Theme.MenuBack; } }
        public override Color ImageMarginGradientEnd { get { return Theme.MenuBack; } }
        public override Color MenuBorder { get { return Theme.MenuLine; } }
        public override Color MenuItemBorder { get { return Theme.AccentHi; } }
        public override Color MenuItemSelected { get { return Theme.MenuSel; } }
        public override Color MenuItemSelectedGradientBegin { get { return Theme.MenuSel; } }
        public override Color MenuItemSelectedGradientEnd { get { return Theme.MenuSel; } }
        public override Color CheckBackground { get { return Theme.Accent; } }
        public override Color CheckSelectedBackground { get { return Theme.Accent; } }
        public override Color CheckPressedBackground { get { return Theme.Accent; } }
        public override Color SeparatorDark { get { return Theme.MenuLine; } }
        public override Color SeparatorLight { get { return Theme.MenuBack; } }

        public static ContextMenuStrip NewMenu()
        {
            ContextMenuStrip m = new ContextMenuStrip();
            m.Renderer = new ToolStripProfessionalRenderer(new DarkColors());
            m.BackColor = Theme.MenuBack;
            m.ForeColor = Theme.Text;
            m.Font = Theme.Body;
            m.ShowImageMargin = false;
            m.ShowCheckMargin = true;
            return m;
        }
    }

    public class AppForm : Form
    {
        private string title = "", subtitle = "";
        public bool Header = true;
        public int SubtitleRight = 0;

        public AppForm()
        {
            Font = Theme.Body;
            ForeColor = Theme.Text;
            BackColor = Theme.Bg;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            AutoScaleMode = AutoScaleMode.None;
            DoubleBuffered = true;
            KeyPreview = true;
            SetStyle(ControlStyles.ResizeRedraw, true);
        }

        public string Title { get { return title; } set { title = value ?? ""; Invalidate(); } }
        public string Subtitle { get { return subtitle; } set { subtitle = value ?? ""; Invalidate(); } }

        public void SetDesignSize(int w, int h) { ClientSize = new Size(Theme.Px(w), Theme.Px(h)); }

        protected override void OnHandleCreated(EventArgs e)
        {
            base.OnHandleCreated(e);
            Glass.Apply(Handle);
            AppIcon.Apply(this);
        }

        protected override void OnShown(EventArgs e)
        {
            base.OnShown(e);
            AppIcon.Apply(this);
            try { TopMost = true; TopMost = false; Activate(); } catch { }
        }

        protected override void OnPaintBackground(PaintEventArgs e) { Backdrop.Draw(e.Graphics, ClientRectangle); }

        protected override void OnPaint(PaintEventArgs e)
        {
            base.OnPaint(e);
            if (!Header) return;
            Graphics g = e.Graphics;
            AppIcon.DrawTile(g, new Rectangle(Theme.Px(22), Theme.Px(22), Theme.Px(32), Theme.Px(32)));
            int right = SubtitleRight > 0 ? Theme.Px(SubtitleRight) : ClientSize.Width - Theme.Px(20);
            int x = Theme.Px(66);
            TextRenderer.DrawText(g, title, Theme.Title, new Rectangle(x, Theme.Px(12), Math.Max(10, right - x), Theme.Px(32)), Theme.Text, Theme.LeftLine);
            TextRenderer.DrawText(g, subtitle, Theme.Sub, new Rectangle(x + Theme.Px(2), Theme.Px(42), Math.Max(10, right - x), Theme.Px(22)), Theme.SubText, Theme.LeftLine);
        }
    }

    public class Card : Panel
    {
        private string title = "";
        public Card()
        {
            SetStyle(ControlStyles.SupportsTransparentBackColor | ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw, true);
            BackColor = Color.Transparent;
            ForeColor = Theme.Text;
            Font = Theme.Body;
        }
        public string Title { get { return title; } set { title = value ?? ""; Invalidate(); } }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, Theme.Px(14)))
            {
                using (SolidBrush b = new SolidBrush(Theme.CardFill)) g.FillPath(b, p);
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)),
                    Theme.CardSheenTop, Theme.CardSheenBottom, 90f))
                    g.FillPath(b, p);
                using (Pen pen = new Pen(Theme.CardLine)) g.DrawPath(pen, p);
            }
            if (title.Length > 0)
            {
                Rectangle pill = new Rectangle(Theme.Px(18), Theme.Px(16), Math.Max(2, Theme.Px(4)), Theme.Px(16));
                using (GraphicsPath p = Theme.Round(pill, Math.Max(1, pill.Width / 2)))
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(pill.X, pill.Y, pill.Width, pill.Height + 1), Theme.Accent2, Theme.Accent, 90f))
                    g.FillPath(b, p);
                TextRenderer.DrawText(g, title, Theme.Head, new Rectangle(Theme.Px(30), Theme.Px(12), Width - Theme.Px(44), Theme.Px(24)), Theme.Text, Theme.LeftLine);
            }
        }
    }

    public class FlatButton : Control
    {
        private bool hot, down, primary, danger;
        public FlatButton()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.Selectable | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            Font = Theme.Bold;
            Cursor = Cursors.Hand;
            TabStop = true;
        }
        public bool Primary { get { return primary; } set { primary = value; Invalidate(); } }
        public bool Danger { get { return danger; } set { danger = value; Invalidate(); } }

        protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; down = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnMouseDown(MouseEventArgs e) { if (e.Button == MouseButtons.Left) { down = true; Focus(); Invalidate(); } base.OnMouseDown(e); }
        protected override void OnMouseUp(MouseEventArgs e) { down = false; Invalidate(); base.OnMouseUp(e); }
        protected override void OnKeyDown(KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Space || e.KeyCode == Keys.Enter) { OnClick(EventArgs.Empty); e.Handled = true; }
            base.OnKeyDown(e);
        }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            Color fill, line, fore;
            if (!Enabled) { fill = Theme.BtnOff; line = fill; fore = Theme.Disabled; }
            else if (primary) { fill = down ? Theme.Accent : (hot ? Theme.AccentHi : Theme.Accent); line = Theme.AccentHi; fore = Color.White; }
            else if (danger)
            {
                fill = down ? Color.FromArgb(65, Theme.Danger) : (hot ? Color.FromArgb(40, Theme.Danger) : Theme.BtnFill);
                line = hot ? Theme.Danger : Color.FromArgb(120, Theme.Danger);
                fore = Theme.Danger;
            }
            else
            {
                fill = down ? Theme.BtnDown : (hot ? Theme.BtnHot : Theme.BtnFill);
                line = Theme.CardLine; fore = Theme.Text;
            }
            using (GraphicsPath p = Theme.Round(r, Theme.Px(9)))
            {
                if (primary && Enabled)
                {
                    using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)),
                        down ? Theme.Accent : (hot ? Theme.AccentHi : Theme.Accent), Theme.PrimaryEnd, 0f))
                        g.FillPath(b, p);
                }
                else using (SolidBrush b = new SolidBrush(fill)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : line)) g.DrawPath(pen, p);
            }
            TextRenderer.DrawText(g, Text, Font, new Rectangle(0, 0, Width, Height), fore, Theme.Center);
        }
    }

    public class Field : Control
    {
        public TextBox Box;
        private bool focus;
        public Field()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            Box = new TextBox();
            Box.BorderStyle = BorderStyle.None;
            Box.BackColor = Theme.Field;
            Box.ForeColor = Theme.Text;
            Box.Font = Theme.Body;
            Box.GotFocus += delegate { focus = true; Invalidate(); };
            Box.LostFocus += delegate { focus = false; Invalidate(); };
            Controls.Add(Box);
        }

        public override string Text { get { return Box.Text; } set { Box.Text = value; } }
        public char PasswordChar { get { return Box.PasswordChar; } set { Box.PasswordChar = value; } }
        public int MaxLength { get { return Box.MaxLength; } set { Box.MaxLength = value; } }

        public bool ReadOnly
        {
            get { return Box.ReadOnly; }
            set { Box.ReadOnly = value; RefreshColors(); Invalidate(); }
        }

        public bool Multiline
        {
            get { return Box.Multiline; }
            set
            {
                Box.Multiline = value;
                Box.AcceptsReturn = value;
                Box.WordWrap = false;
                Box.ScrollBars = value ? ScrollBars.Vertical : ScrollBars.None;
                if (value) Glass.DarkScroll(Box);
                PerformLayout();
            }
        }

        public void RefreshColors()
        {
            bool dimBg = !Enabled || Box.ReadOnly;
            Box.BackColor = dimBg ? Theme.FieldOff : Theme.Field;
            Box.ForeColor = Enabled ? Theme.Text : Theme.Disabled;
            Glass.Scroll(Box);
        }

        protected override void OnLayout(LayoutEventArgs e)
        {
            if (Box.Multiline) Box.SetBounds(Theme.Px(10), Theme.Px(7), Math.Max(10, Width - Theme.Px(16)), Math.Max(10, Height - Theme.Px(14)));
            else
            {
                int h = Box.PreferredHeight;
                Box.SetBounds(Theme.Px(12), (Height - h) / 2, Math.Max(10, Width - Theme.Px(24)), h);
            }
            base.OnLayout(e);
        }

        protected override void OnEnabledChanged(EventArgs e)
        {
            Box.Enabled = Enabled;
            RefreshColors();
            Invalidate();
            base.OnEnabledChanged(e);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            bool dimBg = !Enabled || Box.ReadOnly;
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                using (SolidBrush b = new SolidBrush(dimBg ? Theme.FieldOff : Theme.Field)) e.Graphics.FillPath(b, p);
                using (Pen pen = new Pen(focus && !Box.ReadOnly ? Theme.AccentHi : Theme.FieldLine, focus && !Box.ReadOnly ? 1.6f : 1f)) e.Graphics.DrawPath(pen, p);
            }
        }
    }

    public class StatusDot : Control
    {
        private int state; // 0 = neutral/dim, 1 = ok (green), 2 = error (red), 3 = warn (amber)
        public StatusDot()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
        }
        public int State { get { return state; } set { if (state == value) return; state = value; Invalidate(); } }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Color c = state == 1 ? Theme.Ok : (state == 2 ? Theme.Danger : (state == 3 ? Theme.Warn : Theme.Dim));
            int s = Math.Min(Width, Height) - 2;
            if (s < 4) s = 4;
            int x = (Width - s) / 2, y = (Height - s) / 2;
            using (SolidBrush halo = new SolidBrush(Color.FromArgb(60, c))) g.FillEllipse(halo, x - 1, y - 1, s + 2, s + 2);
            int inner = Math.Max(4, s - 4);
            using (SolidBrush core = new SolidBrush(c)) g.FillEllipse(core, (Width - inner) / 2, (Height - inner) / 2, inner, inner);
        }
    }

    public class GlowBar : Control
    {
        private double val;
        private bool marquee, error, okMode, splitMode;
        private int offset;
        private System.Windows.Forms.Timer timer;

        public GlowBar()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            timer = new System.Windows.Forms.Timer();
            timer.Interval = 30;
            timer.Tick += delegate { offset += Math.Max(2, Width / 90); Invalidate(); };
        }

        public double Value { get { return val; } set { val = Math.Max(0, Math.Min(100, value)); Invalidate(); } }
        public bool Error { get { return error; } set { error = value; Invalidate(); } }
        public bool OkMode { get { return okMode; } set { okMode = value; Invalidate(); } }
        public bool SplitMode { get { return splitMode; } set { splitMode = value; Invalidate(); } }
        public bool Marquee
        {
            get { return marquee; }
            set { if (marquee == value) return; marquee = value; if (value) timer.Start(); else timer.Stop(); Invalidate(); }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing && timer != null) { timer.Stop(); timer.Dispose(); timer = null; }
            base.Dispose(disposing);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath track = Theme.Round(r, r.Height / 2))
            {
                using (SolidBrush b = new SolidBrush(Theme.Field)) g.FillPath(b, track);

                if (!marquee && splitMode)
                {
                    g.SetClip(track);
                    int okW = (int)Math.Round(Width * val / 100.0);
                    int gap = (okW > 0 && okW < Width) ? Math.Max(2, Theme.Px(2)) : 0;
                    if (okW > 0)
                    {
                        Rectangle okR = new Rectangle(0, 0, Math.Max(1, okW - gap / 2), Height);
                        using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), Theme.Ok, Theme.Accent2, 0f))
                            g.FillRectangle(b, okR);
                    }
                    int errX = okW + (gap - gap / 2);
                    if (errX < Width)
                    {
                        Rectangle errR = new Rectangle(errX, 0, Math.Max(1, Width - errX), Height);
                        using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), Theme.Danger, Color.FromArgb(251, 146, 60), 0f))
                            g.FillRectangle(b, errR);
                    }
                    g.ResetClip();
                    return;
                }

                Color c1 = error ? Theme.Danger : (okMode ? Theme.Ok : Theme.Accent);
                Color c2 = error ? Color.FromArgb(251, 146, 60) : (okMode ? Theme.Accent2 : Theme.Accent2);
                Rectangle f;
                if (marquee)
                {
                    int w = Math.Max(r.Height, Width / 4);
                    int x = (offset % (Width + w)) - w;
                    f = new Rectangle(x, 0, w, r.Height);
                }
                else
                {
                    int w = (int)((Width - 1) * val / 100.0);
                    if (w > 0 && w < r.Height) w = r.Height;
                    if (w <= 0) return;
                    f = new Rectangle(0, 0, w, r.Height);
                }
                g.SetClip(track);
                using (GraphicsPath p = Theme.Round(f, f.Height / 2))
                using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(0, 0, Math.Max(2, Width), Math.Max(2, Height)), c1, c2, 0f))
                    g.FillPath(b, p);
                g.ResetClip();
            }
        }
    }

    public class Badge : Control
    {
        public int Kind; // 0 = info, 1 = warn, 2 = error, 3 = question, 4 = success
        public Badge()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
        }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Color c = Kind == 2 ? Theme.Danger : (Kind == 1 ? Theme.Warn : (Kind == 4 ? Theme.Ok : (Kind == 3 ? Theme.AccentHi : Theme.Accent2)));
            string glyph = Kind == 2 ? "\uE711" : (Kind == 1 ? "\uE7BA" : (Kind == 4 ? "\uE73E" : (Kind == 3 ? "\uE9CE" : "\uE946")));
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (SolidBrush b = new SolidBrush(Color.FromArgb(48, c))) g.FillEllipse(b, r);
            using (Pen p = new Pen(c, 1.5f)) g.DrawEllipse(p, r);
            TextRenderer.DrawText(g, glyph, Theme.Icon, r, c, Theme.Center);
        }
    }

    public static class Dialogs
    {
        public static int Msg(IWin32Window owner, string title, string text, string[] buttons, int primary, int kind, int cancelIndex)
        {
            AppForm d = new AppForm();
            d.Header = false;
            d.Text = title;
            d.ShowInTaskbar = owner == null;
            d.MinimizeBox = false;
            d.StartPosition = owner == null ? FormStartPosition.CenterScreen : FormStartPosition.CenterParent;
            int W = 490;
            Size sz = TextRenderer.MeasureText(text, Theme.Body, new Size(Theme.Px(W - 104), 4000), TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix);
            int th = Math.Max(Theme.Px(44), sz.Height + Theme.Px(8));
            Badge bd = new Badge(); bd.Kind = kind;
            bd.SetBounds(Theme.Px(24), Theme.Px(24), Theme.Px(40), Theme.Px(40));
            d.Controls.Add(bd);
            Label l = new Label();
            l.UseMnemonic = false;
            l.BackColor = Color.Transparent; l.ForeColor = Theme.Text; l.Font = Theme.Body;
            l.Text = text;
            l.SetBounds(Theme.Px(80), Theme.Px(24), Theme.Px(W - 104), th);
            d.Controls.Add(l);
            int by = Theme.Px(24) + Math.Max(th, Theme.Px(40)) + Theme.Px(24);
            int result = cancelIndex;
            int bw = Theme.Px(120), gap = Theme.Px(8);
            int x = Theme.Px(W - 24);
            FlatButton first = null;
            for (int i = buttons.Length - 1; i >= 0; i--)
            {
                FlatButton b = new FlatButton();
                b.Text = buttons[i];
                b.Primary = i == primary;
                x -= bw;
                b.SetBounds(x, by, bw, Theme.Px(36));
                x -= gap;
                int idx = i;
                b.Click += delegate { result = idx; d.Close(); };
                d.Controls.Add(b);
                if (i == primary) first = b;
            }
            d.ClientSize = new Size(Theme.Px(W), by + Theme.Px(36) + Theme.Px(20));
            d.KeyDown += delegate(object s, KeyEventArgs e)
            {
                if (e.KeyCode == Keys.Escape) { result = cancelIndex; d.Close(); }
            };
            d.Shown += delegate { if (first != null) first.Focus(); };
            d.ShowDialog(owner);
            d.Dispose();
            return result;
        }
    }

    // Pill-shaped multi-option selector (WinBoot Studio style)
    public class Segmented : Control
    {
        private string[] opts = new string[0];
        private int sel;
        public event EventHandler Changed;

        public Segmented()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Body;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public void SetOptions(string[] options) { opts = options ?? new string[0]; if (sel >= opts.Length) sel = 0; Invalidate(); }
        public int SelectedIndex { get { return sel; } set { sel = Math.Max(0, Math.Min(value, Math.Max(0, opts.Length - 1))); Invalidate(); } }

        private void Pick(int i)
        {
            if (i == sel) return;
            sel = i; Invalidate();
            if (Changed != null) Changed(this, EventArgs.Empty);
        }
        protected override void OnMouseDown(MouseEventArgs e)
        {
            if (!Enabled || opts.Length == 0) return;
            int i = e.X * opts.Length / Math.Max(1, Width);
            Focus();
            if (i >= 0 && i < opts.Length) Pick(i);
            base.OnMouseDown(e);
        }
        protected override void OnKeyDown(KeyEventArgs e)
        {
            if (e.KeyCode == Keys.Right && sel < opts.Length - 1) { Pick(sel + 1); e.Handled = true; }
            if (e.KeyCode == Keys.Left && sel > 0) { Pick(sel - 1); e.Handled = true; }
            base.OnKeyDown(e);
        }
        protected override bool IsInputKey(Keys k) { return k == Keys.Left || k == Keys.Right || base.IsInputKey(k); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, r.Height / 2))
            {
                using (SolidBrush b = new SolidBrush(Theme.Field)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : Theme.FieldLine)) g.DrawPath(pen, p);
            }
            if (opts.Length == 0) return;
            int w = Width / opts.Length;
            for (int i = 0; i < opts.Length; i++)
            {
                Rectangle cell = new Rectangle(i * w + Theme.Px(3), Theme.Px(3), w - Theme.Px(6), Height - Theme.Px(7));
                if (i == sel)
                {
                    using (GraphicsPath p = Theme.Round(cell, cell.Height / 2))
                    {
                        if (Enabled)
                        {
                            using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(cell.X, cell.Y, Math.Max(2, cell.Width), Math.Max(2, cell.Height)), Theme.Accent, Theme.AccentHi, 0f))
                                g.FillPath(b, p);
                        }
                        else using (SolidBrush b = new SolidBrush(Theme.SegOff)) g.FillPath(b, p);
                    }
                }
                Color fore = !Enabled ? (i == sel ? Theme.SegOffText : Theme.Disabled) : (i == sel ? Color.White : Theme.Dim);
                TextRenderer.DrawText(g, opts[i], Font, cell, fore, Theme.Center);
            }
        }
    }

    // Themed drop-down field (WinBoot Studio style)
    public class DropField : Control
    {
        private List<string> items = new List<string>();
        private int sel = -1;
        private bool hot, focus;
        public string Placeholder = "";
        public event EventHandler Changed;

        public DropField()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Body;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public int SelectedIndex { get { return sel; } set { sel = (value >= 0 && value < items.Count) ? value : -1; Invalidate(); } }
        public string SelectedText { get { return (sel >= 0 && sel < items.Count) ? items[sel] : ""; } }

        public void SetItems(string[] arr, int select)
        {
            items = new List<string>(arr ?? new string[0]);
            sel = items.Count == 0 ? -1 : Math.Max(0, Math.Min(select, items.Count - 1));
            Invalidate();
        }

        private void Pick(int i)
        {
            if (i == sel) return;
            sel = i; Invalidate();
            if (Changed != null) Changed(this, EventArgs.Empty);
        }

        public void OpenMenu() { if (Enabled && items.Count > 0) ShowMenu(); }

        private void ShowMenu()
        {
            if (items.Count == 0) return;
            ContextMenuStrip m = DarkColors.NewMenu();
            m.Font = Font;
            for (int i = 0; i < items.Count; i++)
            {
                ToolStripMenuItem it = new ToolStripMenuItem(items[i]);
                if (items[i].StartsWith("\u2713 ")) it.ForeColor = Theme.Ok;
                else if (items[i].StartsWith("\u2605 ")) it.ForeColor = Theme.AccentHi;
                else it.ForeColor = Theme.Text;
                it.Checked = i == sel;
                int idx = i;
                it.Click += delegate { Pick(idx); };
                m.Items.Add(it);
            }
            m.MinimumSize = new Size(Width, 0);
            m.Closed += delegate { try { BeginInvoke(new MethodInvoker(m.Dispose)); } catch { } };
            m.Show(this, new Point(0, Height + Theme.Px(2)));
        }

        protected override void OnMouseDown(MouseEventArgs e) { if (Enabled && e.Button == MouseButtons.Left) { Focus(); ShowMenu(); } base.OnMouseDown(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnGotFocus(EventArgs e) { focus = true; Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { focus = false; Invalidate(); base.OnLostFocus(e); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                Color fill = !Enabled ? Theme.FieldOff : (hot ? Theme.FieldHot : Theme.Field);
                using (SolidBrush b = new SolidBrush(fill)) g.FillPath(b, p);
                using (Pen pen = new Pen(focus ? Theme.AccentHi : Theme.FieldLine, focus ? 1.6f : 1f)) g.DrawPath(pen, p);
            }
            string txt = sel >= 0 ? items[sel] : Placeholder;
            Color fore = !Enabled ? Theme.Disabled : (sel >= 0 ? Theme.Text : Theme.Dim);
            TextRenderer.DrawText(g, txt, Font, new Rectangle(Theme.Px(12), 0, Width - Theme.Px(40), Height), fore, Theme.LeftLine);
            TextRenderer.DrawText(g, "\uE70D", Theme.IconSmall, new Rectangle(Width - Theme.Px(30), 0, Theme.Px(22), Height), Enabled ? Theme.Dim : Theme.Disabled, Theme.Center);
        }
    }

    // On/off toggle switch with caption (WinBoot Studio style)
    public class Toggle : Control
    {
        private bool on, hot;
        public event EventHandler CheckedChanged;

        public Toggle()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor | ControlStyles.Selectable, true);
            BackColor = Color.Transparent;
            Font = Theme.Small;
            Cursor = Cursors.Hand;
            TabStop = true;
        }

        public bool Checked
        {
            get { return on; }
            set { if (on == value) return; on = value; Invalidate(); if (CheckedChanged != null) CheckedChanged(this, EventArgs.Empty); }
        }

        protected override void OnClick(EventArgs e) { if (Enabled) { Focus(); Checked = !Checked; } base.OnClick(e); }
        protected override void OnKeyDown(KeyEventArgs e) { if (e.KeyCode == Keys.Space && Enabled) { Checked = !Checked; e.Handled = true; } base.OnKeyDown(e); }
        protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
        protected override void OnMouseEnter(EventArgs e) { hot = true; Invalidate(); base.OnMouseEnter(e); }
        protected override void OnMouseLeave(EventArgs e) { hot = false; Invalidate(); base.OnMouseLeave(e); }
        protected override void OnEnabledChanged(EventArgs e) { Invalidate(); base.OnEnabledChanged(e); }
        protected override void OnGotFocus(EventArgs e) { Invalidate(); base.OnGotFocus(e); }
        protected override void OnLostFocus(EventArgs e) { Invalidate(); base.OnLostFocus(e); }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.SmoothingMode = SmoothingMode.AntiAlias;
            int tw = Theme.Px(34), th = Theme.Px(18);
            Rectangle track = new Rectangle(0, (Height - th) / 2, tw, th);
            using (GraphicsPath p = Theme.Round(track, th / 2))
            {
                if (on && Enabled)
                {
                    using (LinearGradientBrush b = new LinearGradientBrush(new Rectangle(track.X, track.Y, Math.Max(2, track.Width), Math.Max(2, track.Height)), Theme.Accent, Theme.AccentHi, 0f))
                        g.FillPath(b, p);
                }
                else using (SolidBrush b = new SolidBrush(on ? Theme.ToggleOff : Theme.Field)) g.FillPath(b, p);
                using (Pen pen = new Pen(Focused ? Theme.Accent2 : (on ? Theme.AccentHi : (hot ? Theme.AccentHi : Theme.FieldLine)))) g.DrawPath(pen, p);
            }
            int k = th - Theme.Px(6);
            int kx = on ? track.Right - k - Theme.Px(3) : track.X + Theme.Px(3);
            using (SolidBrush b = new SolidBrush(!Enabled ? Theme.Disabled : (on ? Color.White : Theme.Dim)))
                g.FillEllipse(b, kx, track.Y + Theme.Px(3), k, k);
            TextRenderer.DrawText(g, Text, Font, new Rectangle(tw + Theme.Px(10), 0, Width - tw - Theme.Px(10), Height),
                Enabled ? Theme.Text : Theme.Disabled, Theme.LeftLine);
        }
    }

    // Owner-drawn dark/light themed ListView for live target reachability monitoring
    public class TargetListView : ListView
    {
        public TargetListView()
        {
            View = View.Details;
            FullRowSelect = true;
            GridLines = false;
            BorderStyle = BorderStyle.None;
            HeaderStyle = ColumnHeaderStyle.Nonclickable;
            OwnerDraw = true;
            DoubleBuffered = true;
            BackColor = Theme.Field;
            ForeColor = Theme.Text;
            Font = Theme.Body;
            Glass.DarkScroll(this);
        }

        public void StretchLastColumn()
        {
            if (Columns.Count == 0) return;
            int used = 0;
            for (int i = 0; i < Columns.Count - 1; i++) used += Columns[i].Width;
            int rem = ClientSize.Width - used;
            if (rem > Theme.Px(60)) Columns[Columns.Count - 1].Width = rem;
        }

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); StretchLastColumn(); }
        protected override void OnSizeChanged(EventArgs e) { base.OnSizeChanged(e); StretchLastColumn(); }

        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            using (SolidBrush b = new SolidBrush(Theme.ListHeader)) e.Graphics.FillRectangle(b, e.Bounds);
            using (Pen p = new Pen(Theme.FieldLine)) e.Graphics.DrawLine(p, e.Bounds.Left, e.Bounds.Bottom - 1, e.Bounds.Right, e.Bounds.Bottom - 1);
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(8), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(12)), e.Bounds.Height);
            TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Bold, tr, Theme.Dim, Theme.LeftLine);
        }

        protected override void OnDrawItem(DrawListViewItemEventArgs e)
        {
            // Drawn per sub-item
        }

        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            Color bg = e.Item.Selected ? Theme.MenuSel : ((e.ItemIndex % 2 == 1) ? Theme.ListAlt : Theme.Field);
            using (SolidBrush b = new SolidBrush(bg)) e.Graphics.FillRectangle(b, e.Bounds);
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(8), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(12)), e.Bounds.Height);
            if (e.ColumnIndex == 1)
            {
                string kind = (e.SubItem.Text ?? "").ToUpperInvariant();
                Color kc = kind == "AUTO" ? Theme.Accent : (kind == "TCP" ? Theme.Accent2 : (kind == "HTTPS" || kind == "HTTP" ? Theme.AccentHi : (kind == "DNS" ? Theme.Warn : Theme.Dim)));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, kc, Theme.LeftLine);
            }
            else if (e.ColumnIndex == 3)
            {
                string tag = e.Item.Tag as string;
                Color c = tag == "UP" ? Theme.Ok : (tag == "DOWN" ? Theme.Danger : (tag == "PAUSED" ? Theme.Dim : Theme.Warn));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, c, Theme.LeftLine);
            }
            else
            {
                Font f = (e.ColumnIndex == 2 || e.ColumnIndex == 4) ? Theme.Mono : Theme.Body;
                Color fg = e.ColumnIndex == 5 ? Theme.Dim : Theme.Text;
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, f, tr, fg, Theme.LeftLine);
            }
        }
    }

    // Selectable, multi-select target list inside a rounded frame (for editing check methods & parameters)
    public class TargetEditorList : ListView
    {
        public bool Locked;
        public TargetEditorList()
        {
            View = View.Details;
            FullRowSelect = true;
            MultiSelect = true;
            HideSelection = false;
            GridLines = false;
            BorderStyle = BorderStyle.None;
            HeaderStyle = ColumnHeaderStyle.Nonclickable;
            OwnerDraw = true;
            DoubleBuffered = true;
            BackColor = Theme.Field;
            ForeColor = Theme.Text;
            Font = Theme.Small;
            Glass.DarkScroll(this);
        }

        public void StretchLastColumn()
        {
            if (Columns.Count == 0) return;
            if (Columns.Count == 4)
            {
                // Keep Method (0), Target (1), and Status dot (3) fixed; stretch Alias (2)
                int used = Columns[0].Width + Columns[1].Width + Columns[3].Width;
                int rem = ClientSize.Width - used;
                if (rem > Theme.Px(44)) Columns[2].Width = rem;
                return;
            }
            int sum = 0;
            for (int i = 0; i < Columns.Count - 1; i++) sum += Columns[i].Width;
            int left = ClientSize.Width - sum;
            if (left > Theme.Px(44)) Columns[Columns.Count - 1].Width = left;
        }

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); StretchLastColumn(); }
        protected override void OnSizeChanged(EventArgs e) { base.OnSizeChanged(e); StretchLastColumn(); }

        protected override void OnDrawColumnHeader(DrawListViewColumnHeaderEventArgs e)
        {
            using (SolidBrush b = new SolidBrush(Theme.ListHeader)) e.Graphics.FillRectangle(b, e.Bounds);
            using (Pen p = new Pen(Theme.FieldLine)) e.Graphics.DrawLine(p, e.Bounds.Left, e.Bounds.Bottom - 1, e.Bounds.Right, e.Bounds.Bottom - 1);
            if (e.ColumnIndex == 3)
            {
                TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Small, e.Bounds, Theme.Dim, Theme.Center);
                return;
            }
            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(6), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(8)), e.Bounds.Height);
            TextRenderer.DrawText(e.Graphics, e.Header.Text, Theme.Small, tr, Theme.Dim, Theme.LeftLine);
        }

        protected override void OnDrawItem(DrawListViewItemEventArgs e) { }

        protected override void OnDrawSubItem(DrawListViewSubItemEventArgs e)
        {
            TargetEntry te = e.Item.Tag as TargetEntry;
            bool paused = (te != null && te.Paused);
            Color baseBg = Locked ? Theme.FieldOff : Theme.Field;
            Color altBg = Locked ? Theme.FieldOff : Theme.ListAlt;
            Color bg = e.Item.Selected ? Theme.MenuSel : ((e.ItemIndex % 2 == 1) ? altBg : baseBg);
            using (SolidBrush b = new SolidBrush(bg)) e.Graphics.FillRectangle(b, e.Bounds);

            if (e.ColumnIndex == 3)
            {
                string st = paused ? "PAUSED" : (e.SubItem.Text ?? "").ToUpperInvariant();
                e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
                int s = Theme.Px(8);
                int cx = e.Bounds.X + (e.Bounds.Width - s) / 2;
                int cy = e.Bounds.Y + (e.Bounds.Height - s) / 2;
                if (st == "UP" || st == "DOWN" || st == "WAIT")
                {
                    Color c = st == "UP" ? Theme.Ok : (st == "DOWN" ? Theme.Danger : Theme.Warn);
                    using (SolidBrush halo = new SolidBrush(Color.FromArgb(60, c)))
                        e.Graphics.FillEllipse(halo, cx - 2, cy - 2, s + 4, s + 4);
                    using (SolidBrush core = new SolidBrush(c))
                        e.Graphics.FillEllipse(core, cx, cy, s, s);
                }
                else if (st == "PAUSED")
                {
                    int bw = Math.Max(2, Theme.Px(2));
                    int bh = Theme.Px(8);
                    int gap = Math.Max(2, Theme.Px(2));
                    int totalW = bw * 2 + gap;
                    int px = e.Bounds.X + (e.Bounds.Width - totalW) / 2;
                    int py = e.Bounds.Y + (e.Bounds.Height - bh) / 2;
                    using (SolidBrush pb = new SolidBrush(Theme.Disabled))
                    {
                        e.Graphics.FillRectangle(pb, px, py, bw, bh);
                        e.Graphics.FillRectangle(pb, px + bw + gap, py, bw, bh);
                    }
                }
                else
                {
                    using (SolidBrush dim = new SolidBrush(Color.FromArgb(95, Theme.Dim)))
                        e.Graphics.FillEllipse(dim, cx + 1, cy + 1, Math.Max(4, s - 2), Math.Max(4, s - 2));
                }
                return;
            }

            Rectangle tr = new Rectangle(e.Bounds.X + Theme.Px(6), e.Bounds.Y, Math.Max(4, e.Bounds.Width - Theme.Px(8)), e.Bounds.Height);
            if (e.ColumnIndex == 0)
            {
                string kind = (e.SubItem.Text ?? "").ToUpperInvariant();
                Color kc = paused ? Theme.Disabled : (kind == "AUTO" ? Theme.Accent : (kind == "TCP" ? Theme.Accent2 : (kind == "HTTPS" || kind == "HTTP" ? Theme.AccentHi : (kind == "DNS" ? Theme.Warn : Theme.Dim))));
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Bold, tr, kc, Theme.LeftLine);
            }
            else if (e.ColumnIndex == 1)
            {
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Mono, tr, paused ? Theme.Disabled : Theme.Text, Theme.LeftLine);
            }
            else
            {
                TextRenderer.DrawText(e.Graphics, e.SubItem.Text, Theme.Small, tr, paused ? Theme.Disabled : Theme.SubText, Theme.LeftLine);
            }
        }
    }

    public class TargetEditorView : Control
    {
        public TargetEditorList List;
        private bool focus, readOnly;

        public TargetEditorView()
        {
            SetStyle(ControlStyles.UserPaint | ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.ResizeRedraw | ControlStyles.SupportsTransparentBackColor, true);
            BackColor = Color.Transparent;
            List = new TargetEditorList();
            List.GotFocus += delegate { focus = true; Invalidate(); };
            List.LostFocus += delegate { focus = false; Invalidate(); };
            Controls.Add(List);
        }

        public bool ReadOnly
        {
            get { return readOnly; }
            set { readOnly = value; List.Locked = value; RefreshColors(); Invalidate(); }
        }

        public void RefreshColors()
        {
            bool dimBg = !Enabled || readOnly;
            List.BackColor = dimBg ? Theme.FieldOff : Theme.Field;
            List.ForeColor = Enabled ? Theme.Text : Theme.Disabled;
            Glass.Scroll(List);
            List.Invalidate();
        }

        protected override void OnLayout(LayoutEventArgs e)
        {
            List.SetBounds(Theme.Px(6), Theme.Px(5), Math.Max(10, Width - Theme.Px(12)), Math.Max(10, Height - Theme.Px(10)));
            List.StretchLastColumn();
            base.OnLayout(e);
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            e.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
            Rectangle r = new Rectangle(0, 0, Width - 1, Height - 1);
            bool dimBg = !Enabled || readOnly;
            using (GraphicsPath p = Theme.Round(r, Theme.Px(8)))
            {
                using (SolidBrush b = new SolidBrush(dimBg ? Theme.FieldOff : Theme.Field)) e.Graphics.FillPath(b, p);
                using (Pen pen = new Pen(focus && !readOnly ? Theme.AccentHi : Theme.FieldLine, focus && !readOnly ? 1.6f : 1f)) e.Graphics.DrawPath(pen, p);
            }
        }
    }

    // Target entry with auto-detected check method (AUTO, PING, TCP, HTTP, HTTPS, DNS), optional pause, and alias
    public class TargetEntry
    {
        public string Kind;      // "AUTO", "PING", "TCP", "HTTP", "HTTPS", "DNS"
        public string Host;      // Full spec before alias (without pause: prefix)
        public string ProbeHost; // Host/IP extracted for Ping/TCP/DNS
        public int Port;         // TCP port when Kind == "TCP"
        public string Alias;
        public bool Paused;

        public string Display
        {
            get { return string.IsNullOrEmpty(Alias) ? Host : (Alias + " (" + Host + ")"); }
        }
        public string RawConfig
        {
            get
            {
                string pfx = Paused ? "pause:" : "";
                string cleanAlias = string.IsNullOrEmpty(Alias) ? "" : Alias.Replace(";", ",").Trim();
                return string.IsNullOrEmpty(cleanAlias) ? (pfx + Host) : (pfx + Host + " - " + cleanAlias);
            }
        }

        private static bool IsIpOrIpPort(string s)
        {
            if (string.IsNullOrEmpty(s)) return false;
            IPAddress ip;
            if (IPAddress.TryParse(s, out ip)) return true;
            int col = s.LastIndexOf(':');
            if (col > 0 && col < s.Length - 1)
            {
                int p;
                if (int.TryParse(s.Substring(col + 1), out p) && p >= 1 && p <= 65535)
                {
                    string left = s.Substring(0, col).Trim('[', ']');
                    if (IPAddress.TryParse(left, out ip)) return true;
                }
            }
            return false;
        }

        private static readonly char[] _aliasLeadChars = new char[] { ' ', '\t', '-', '\u2013', '\u2014', '|', '#', '=', ':', '/', ',' };

        public static TargetEntry Parse(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return null;
            string s = raw.Trim();
            int sep = s.IndexOf('|');
            int sepLen = 1;
            if (sep < 0) sep = s.IndexOf('#');
            if (sep < 0)
            {
                int ws = s.IndexOfAny(new char[] { ' ', '\t' });
                if (ws > 0) { sep = ws; sepLen = 1; }
            }
            if (sep < 0)
            {
                int dash = s.IndexOfAny(new char[] { '-', '\u2013', '\u2014', '=' });
                if (dash > 0 && IsIpOrIpPort(s.Substring(0, dash).Trim()))
                {
                    sep = dash; sepLen = 1;
                }
            }
            string spec, alias;
            if (sep >= 0)
            {
                spec = s.Substring(0, sep).Trim();
                alias = s.Substring(sep + sepLen).TrimStart(_aliasLeadChars).Trim();
            }
            else
            {
                spec = s;
                alias = "";
            }
            if (string.IsNullOrEmpty(spec)) return null;

            bool isPaused = false;
            if (spec.StartsWith("pause:", StringComparison.OrdinalIgnoreCase))
            {
                isPaused = true;
                spec = spec.Substring(6).Trim();
                if (string.IsNullOrEmpty(spec)) return null;
            }

            TargetEntry e = new TargetEntry();
            e.Host = spec;
            e.Alias = alias;
            e.Paused = isPaused;
            e.Kind = "PING";
            e.ProbeHost = spec;
            e.Port = 0;

            if (spec.StartsWith("auto://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "AUTO";
                e.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "HTTPS";
                e.ProbeHost = spec;
            }
            else if (spec.StartsWith("http://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "HTTP";
                e.ProbeHost = spec;
            }
            else if (spec.StartsWith("dns://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "DNS";
                e.ProbeHost = spec.Substring(6).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("ping://", StringComparison.OrdinalIgnoreCase))
            {
                e.Kind = "PING";
                e.ProbeHost = spec.Substring(7).Trim().TrimEnd('/');
            }
            else if (spec.StartsWith("tcp://", StringComparison.OrdinalIgnoreCase))
            {
                string body = spec.Substring(6).Trim().TrimEnd('/');
                e.Kind = "TCP";
                int col = body.LastIndexOf(':');
                int port;
                if (col > 0 && int.TryParse(body.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                {
                    e.ProbeHost = body.Substring(0, col).Trim('[', ']');
                    e.Port = port;
                }
                else
                {
                    e.ProbeHost = body;
                    e.Port = 80;
                }
            }
            else
            {
                // Auto-detect host:port (excluding bare IPv6 without brackets)
                int col = spec.LastIndexOf(':');
                int firstCol = spec.IndexOf(':');
                if (col > 0 && (firstCol == col || (spec.StartsWith("[") && spec.IndexOf("]:") > 0)))
                {
                    int port;
                    if (int.TryParse(spec.Substring(col + 1), out port) && port >= 1 && port <= 65535)
                    {
                        e.Kind = "TCP";
                        e.ProbeHost = spec.Substring(0, col).Trim('[', ']');
                        e.Port = port;
                    }
                }
            }

            if (string.IsNullOrEmpty(e.ProbeHost)) return null;
            return e;
        }

        public static TargetEntry[] ParseLines(string text)
        {
            List<TargetEntry> list = new List<TargetEntry>();
            if (string.IsNullOrEmpty(text)) return list.ToArray();
            string[] parts = text.Split(new char[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < parts.Length; i++)
            {
                TargetEntry e = Parse(parts[i]);
                if (e != null) list.Add(e);
            }
            return list.ToArray();
        }
    }

    public class PingCheckResult
    {
        public string Kind;
        public string Host;
        public string Alias;
        public string Display;
        public bool Paused;
        public bool Success;
        public long RoundtripMs;
        public string StatusText;
        public int SslDaysLeft; // -999 when not HTTPS / unavailable
        public DateTime CheckedAt;
    }

    public class ScanHostResult
    {
        public string Ip;
        public string Hostname;
        public bool PingOk;
        public long PingMs;
        public int[] OpenPorts;
        public string RecommendedSpec;
        public string RecommendedKind;
    }

    public class PortProbeResult
    {
        public int Port;
        public bool Open;
        public long Ms;
    }

    public class PortProbeSession
    {
        private volatile bool _finished;
        private PortProbeResult[] _results = new PortProbeResult[0];
        private string _error = "";

        public bool IsFinished { get { return _finished; } }
        public PortProbeResult[] Results { get { return _results; } }
        public string Error { get { return _error; } }

        private static void Observe(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static async Task<PortProbeResult> ProbeOneAsync(IPAddress addr, int port, int timeoutMs)
        {
            PortProbeResult r = new PortProbeResult();
            r.Port = port; r.Open = false; r.Ms = -1;
            Stopwatch sw = Stopwatch.StartNew();
            TcpClient tcp = new TcpClient();
            try
            {
                Task ct = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(ct, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == ct && ct.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    bool verified = true;
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        verified = await NetHelper.VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Max(timeoutMs, 600), CancellationToken.None).ConfigureAwait(false);
                    }
                    if (verified)
                    {
                        sw.Stop();
                        r.Open = true;
                        r.Ms = sw.ElapsedMilliseconds;
                    }
                }
                else if (!ct.IsCompleted)
                {
                    Observe(ct);
                }
            }
            catch { }
            finally { try { tcp.Close(); } catch { } }
            return r;
        }

        internal void Start(string host, int[] ports, int timeoutMs)
        {
            Task.Run(async delegate
            {
                try
                {
                    IPAddress addr = null;
                    if (!IPAddress.TryParse(host, out addr))
                    {
                        Task<IPAddress[]> dt = Dns.GetHostAddressesAsync(host);
                        Task w = await Task.WhenAny(dt, Task.Delay(600)).ConfigureAwait(false);
                        if (w == dt && dt.Status == TaskStatus.RanToCompletion && dt.Result != null && dt.Result.Length > 0)
                            addr = dt.Result[0];
                        else if (!dt.IsCompleted) Observe(dt);
                    }
                    if (addr == null)
                    {
                        _error = "DNS";
                        _results = new PortProbeResult[0];
                        return;
                    }
                    Task<PortProbeResult>[] tasks = new Task<PortProbeResult>[ports.Length];
                    for (int i = 0; i < ports.Length; i++) tasks[i] = ProbeOneAsync(addr, ports[i], timeoutMs);
                    _results = await Task.WhenAll(tasks).ConfigureAwait(false);
                }
                catch { _results = new PortProbeResult[0]; }
                finally { _finished = true; }
            });
        }
    }

    public class ScanSession
    {
        private readonly CancellationTokenSource _cts = new CancellationTokenSource();
        private readonly ConcurrentBag<ScanHostResult> _found = new ConcurrentBag<ScanHostResult>();
        private int _total;
        private int _done;
        private int _foundCount;
        private volatile bool _finished;
        private volatile bool _disposed;

        public int Total { get { return _total; } }
        public int Done { get { return Volatile.Read(ref _done); } }
        public int FoundCount { get { return Volatile.Read(ref _foundCount); } }
        public bool IsFinished { get { return _finished; } }
        public int Percent
        {
            get
            {
                if (_finished) return 100;
                int t = _total;
                if (t <= 0) return 100;
                int d = Volatile.Read(ref _done);
                int p = (int)Math.Round(d * 100.0 / t);
                return p < 0 ? 0 : (p > 99 ? 99 : p);
            }
        }

        public void Cancel()
        {
            try { if (!_disposed) _cts.Cancel(); } catch { }
        }

        public void Dispose()
        {
            if (_disposed) return;
            _disposed = true;
            try { _cts.Cancel(); } catch { }
            try { _cts.Dispose(); } catch { }
        }

        public ScanHostResult[] GetResultsSorted()
        {
            List<ScanHostResult> list = new List<ScanHostResult>(_found);
            list.Sort(delegate(ScanHostResult a, ScanHostResult b)
            {
                int oa = 0, ob = 0;
                int ia = a.Ip.LastIndexOf('.'); if (ia >= 0) int.TryParse(a.Ip.Substring(ia + 1), out oa);
                int ib = b.Ip.LastIndexOf('.'); if (ib >= 0) int.TryParse(b.Ip.Substring(ib + 1), out ob);
                return oa.CompareTo(ob);
            });
            return list.ToArray();
        }

        internal void Start(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            int count = Math.Max(0, endHost - startHost + 1);
            // Weight: Ping phase = count steps, optional Port phase = count steps
            _total = scanPorts ? (count * 2) : count;
            if (count == 0) { _finished = true; return; }
            Task.Run(delegate { return RunAsync(prefix, startHost, endHost, scanPorts, resolveDns); });
        }

        private static void Observe(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static async Task<long> PingOneAsync(string ip, int timeoutMs)
        {
            Ping p = new Ping();
            try
            {
                Task<PingReply> pt = p.SendPingAsync(ip, timeoutMs);
                Task winner = await Task.WhenAny(pt, Task.Delay(timeoutMs + 120)).ConfigureAwait(false);
                if (winner == pt && pt.Status == TaskStatus.RanToCompletion && pt.Result != null && pt.Result.Status == IPStatus.Success)
                {
                    return pt.Result.RoundtripTime;
                }
                if (!pt.IsCompleted)
                {
                    Ping pRef = p;
                    p = null;
                    Observe(pt.ContinueWith(delegate(Task<PingReply> t) { var _ = t.Exception; try { pRef.Dispose(); } catch { } }, TaskContinuationOptions.ExecuteSynchronously));
                }
            }
            catch { }
            finally
            {
                if (p != null) { try { p.Dispose(); } catch { } }
            }
            return -1;
        }

        private static async Task<bool> TcpPortOpenAsync(IPAddress addr, int port, int timeoutMs, SemaphoreSlim sem, CancellationToken ct)
        {
            if (ct.IsCancellationRequested) return false;
            try { await sem.WaitAsync(ct).ConfigureAwait(false); }
            catch { return false; }

            TcpClient tcp = new TcpClient();
            try
            {
                Task connectTask = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(connectTask, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (winner == connectTask && connectTask.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        return await NetHelper.VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Max(timeoutMs, 500), ct).ConfigureAwait(false);
                    }
                    return true;
                }
                if (!connectTask.IsCompleted) Observe(connectTask);
            }
            catch { }
            finally
            {
                try { tcp.Close(); } catch { }
                try { sem.Release(); } catch { }
            }
            return false;
        }

        private static async Task<string> QueryNetBiosNameAsync(string ip, int timeoutMs)
        {
            // Native UDP port 137 NetBIOS Node Status query (no nbtstat.exe process spawn)
            UdpClient udp = new UdpClient();
            try
            {
                byte[] query = new byte[] {
                    0xAB, 0xCD, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                    0x20, 0x43, 0x4B, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                    0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41,
                    0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x41, 0x00, 0x00, 0x21, 0x00, 0x01
                };
                IPEndPoint ep = new IPEndPoint(IPAddress.Parse(ip), 137);
                await udp.SendAsync(query, query.Length, ep).ConfigureAwait(false);
                Task<UdpReceiveResult> rt = udp.ReceiveAsync();
                Task winner = await Task.WhenAny(rt, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == rt && rt.Status == TaskStatus.RanToCompletion)
                {
                    byte[] buf = rt.Result.Buffer;
                    if (buf != null && buf.Length > 57)
                    {
                        int names = buf[56];
                        int pos = 57;
                        for (int i = 0; i < names && pos + 18 <= buf.Length; i++, pos += 18)
                        {
                            byte suffix = buf[pos + 15];
                            ushort flags = (ushort)((buf[pos + 16] << 8) | buf[pos + 17]);
                            bool isGroup = (flags & 0x8000) != 0;
                            if (suffix == 0x00 && !isGroup)
                            {
                                string name = Encoding.ASCII.GetString(buf, pos, 15).Trim();
                                if (!string.IsNullOrEmpty(name)) return name;
                            }
                        }
                    }
                }
                else if (!rt.IsCompleted)
                {
                    Observe(rt);
                }
            }
            catch { }
            finally
            {
                try { udp.Close(); } catch { }
            }
            return "";
        }

        private static async Task<string> ResolveHostnameAsync(string ip, CancellationToken ct)
        {
            if (ct.IsCancellationRequested) return "";
            try
            {
                Task<IPHostEntry> dt = Dns.GetHostEntryAsync(ip);
                Task winner = await Task.WhenAny(dt, Task.Delay(350, ct)).ConfigureAwait(false);
                if (winner == dt && dt.Status == TaskStatus.RanToCompletion && dt.Result != null)
                {
                    string hn = dt.Result.HostName;
                    if (!string.IsNullOrEmpty(hn) && !string.Equals(hn, ip, StringComparison.OrdinalIgnoreCase))
                        return hn;
                }
                else if (!dt.IsCompleted)
                {
                    Observe(dt);
                }
            }
            catch { }

            if (ct.IsCancellationRequested) return "";
            return await QueryNetBiosNameAsync(ip, 150).ConfigureAwait(false);
        }

        private async Task RunAsync(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            CancellationToken ct = _cts.Token;
            int count = endHost - startHost + 1;
            string[] ips = new string[count];
            IPAddress[] addrs = new IPAddress[count];
            for (int i = 0; i < count; i++) { ips[i] = prefix + "." + (startHost + i); IPAddress.TryParse(ips[i], out addrs[i]); }

            int[] portsToTry = new int[] { 3389, 445, 22, 443, 80 };
            long[] pingMs = new long[count];
            for (int i = 0; i < count; i++) pingMs[i] = -1;

            try
            {
                // Phase 1: Fire ALL pings concurrently via native overlapped async I/O (~300ms for full /24!)
                Task[] pingTasks = new Task[count];
                for (int i = 0; i < count; i++)
                {
                    int idx = i;
                    pingTasks[i] = Task.Run(async delegate
                    {
                        if (ct.IsCancellationRequested) return;
                        pingMs[idx] = await PingOneAsync(ips[idx], 250).ConfigureAwait(false);
                        Interlocked.Increment(ref _done);
                    });
                }
                await Task.WhenAll(pingTasks).ConfigureAwait(false);
                if (ct.IsCancellationRequested) { _finished = true; return; }

                // Phase 2: Async non-blocking port probes (200 concurrent sockets, 180ms timeout -> ~1s total)
                // Runs on alive hosts to detect services AND on non-ping hosts to catch ICMP-blocked devices
                List<int>[] openPorts = new List<int>[count];
                if (scanPorts)
                {
                    using (SemaphoreSlim sem = new SemaphoreSlim(200, 200))
                    {
                        Task[] portHostTasks = new Task[count];
                        for (int i = 0; i < count; i++)
                        {
                            int idx = i;
                            portHostTasks[i] = Task.Run(async delegate
                            {
                                if (ct.IsCancellationRequested) return;
                                int timeout = pingMs[idx] >= 0 ? 180 : 160;
                                Task<bool>[] pt = new Task<bool>[portsToTry.Length];
                                List<int> list = new List<int>();
                                if (addrs[idx] != null)
                                {
                                    for (int p = 0; p < portsToTry.Length; p++)
                                    {
                                        pt[p] = TcpPortOpenAsync(addrs[idx], portsToTry[p], timeout, sem, ct);
                                    }
                                    bool[] res = await Task.WhenAll(pt).ConfigureAwait(false);
                                    for (int p = 0; p < portsToTry.Length; p++)
                                    {
                                        if (res[p]) list.Add(portsToTry[p]);
                                    }
                                }
                                openPorts[idx] = list;
                                Interlocked.Increment(ref _done);
                            });
                        }
                        await Task.WhenAll(portHostTasks).ConfigureAwait(false);
                    }
                }
                if (ct.IsCancellationRequested) { _finished = true; return; }

                // Phase 3: Collect active hosts & resolve hostnames in parallel (only for discovered devices!)
                List<Task> enrichTasks = new List<Task>();
                for (int i = 0; i < count; i++)
                {
                    bool pOk = pingMs[i] >= 0;
                    List<int> op = openPorts[i];
                    bool hasPorts = (op != null && op.Count > 0);
                    if (!pOk && !hasPorts) continue;

                    int idx = i;
                    ScanHostResult item = new ScanHostResult();
                    item.Ip = ips[idx];
                    item.PingOk = pOk;
                    item.PingMs = pOk ? pingMs[idx] : -1;
                    item.OpenPorts = hasPorts ? op.ToArray() : new int[0];
                    item.Hostname = "";
                    if (pOk)
                    {
                        item.RecommendedSpec = item.Ip;
                        item.RecommendedKind = "PING";
                    }
                    else
                    {
                        item.RecommendedSpec = item.Ip + ":" + item.OpenPorts[0];
                        item.RecommendedKind = "TCP:" + item.OpenPorts[0];
                    }

                    if (resolveDns)
                    {
                        enrichTasks.Add(Task.Run(async delegate
                        {
                            item.Hostname = await ResolveHostnameAsync(item.Ip, ct).ConfigureAwait(false);
                            _found.Add(item);
                            Interlocked.Increment(ref _foundCount);
                        }));
                    }
                    else
                    {
                        _found.Add(item);
                        Interlocked.Increment(ref _foundCount);
                    }
                }

                if (enrichTasks.Count > 0)
                {
                    await Task.WhenAll(enrichTasks.ToArray()).ConfigureAwait(false);
                }
            }
            catch { }
            finally
            {
                _finished = true;
            }
        }
    }

    // Native RFC 5321/5322 SMTP sender over TcpClient + SslStream.
    // Avoids Windows 11 / .NET 4.8 SmtpClient net_io_connectionclosed bug and supports both 587 (STARTTLS) and 465 (Implicit SSL).
    public static class SmtpSender
    {
        private static string ReadResponse(StreamReader sr, out int code)
        {
            StringBuilder sb = new StringBuilder();
            code = 0;
            while (true)
            {
                string line = sr.ReadLine();
                if (line == null) throw new IOException("SMTP server closed the connection unexpectedly.");
                if (sb.Length > 0) sb.Append(" ");
                sb.Append(line.Trim());
                if (line.Length >= 3)
                {
                    int c;
                    if (int.TryParse(line.Substring(0, 3), out c)) code = c;
                }
                if (line.Length < 4 || line[3] == ' ') break;
            }
            return sb.ToString();
        }

        private static string SendCmd(StreamWriter sw, StreamReader sr, string cmd, int[] expectedCodes)
        {
            if (cmd != null) sw.WriteLine(cmd);
            int code;
            string resp = ReadResponse(sr, out code);
            if (expectedCodes != null)
            {
                bool ok = false;
                for (int i = 0; i < expectedCodes.Length; i++) if (code == expectedCodes[i]) { ok = true; break; }
                if (!ok) throw new InvalidOperationException("SMTP error (" + code + "): " + resp);
            }
            return resp;
        }

        private static string SafeEhloHost()
        {
            try
            {
                string n = Environment.MachineName;
                if (!string.IsNullOrEmpty(n))
                {
                    StringBuilder sb = new StringBuilder();
                    foreach (char ch in n)
                        if ((ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '-' || ch == '.') sb.Append(ch);
                    if (sb.Length > 0) return sb.ToString();
                }
            }
            catch { }
            return "localhost";
        }

        private static string EncodeHeader(string text)
        {
            return "=?UTF-8?B?" + Convert.ToBase64String(Encoding.UTF8.GetBytes(text ?? "")) + "?=";
        }

        public static void Send(string server, int port, string user, string pass,
            string senderAddr, string senderName, string[] recipients, string subject, string htmlBody, int timeoutMs)
        {
            if (string.IsNullOrWhiteSpace(server)) throw new ArgumentException("SMTP server is required.");
            if (port < 1 || port > 65535) throw new ArgumentException("SMTP port must be between 1 and 65535.");
            List<string> rcptList = new List<string>();
            if (recipients != null)
            {
                foreach (string r in recipients)
                {
                    string t = (r ?? "").Trim();
                    if (t.Length > 0) rcptList.Add(t);
                }
            }
            if (rcptList.Count == 0) throw new InvalidOperationException("No recipient addresses.");

            string ehloHost = SafeEhloHost();
            using (TcpClient tcp = new TcpClient())
            {
                IAsyncResult ar = tcp.BeginConnect(server, port, null, null);
                if (!ar.AsyncWaitHandle.WaitOne(timeoutMs))
                    throw new TimeoutException("Connection to " + server + ":" + port + " timed out.");
                tcp.EndConnect(ar);

                using (NetworkStream ns = tcp.GetStream())
                {
                    ns.ReadTimeout = timeoutMs;
                    ns.WriteTimeout = timeoutMs;

                    Stream active = ns;
                    SslStream ssl = null;
                    try
                    {
                        bool implicitSsl = (port == 465);
                        if (implicitSsl)
                        {
                            ssl = new SslStream(ns, false);
                            ssl.ReadTimeout = timeoutMs;
                            ssl.WriteTimeout = timeoutMs;
                            ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                            active = ssl;
                        }

                        StreamReader sr = new StreamReader(active, Encoding.ASCII);
                        StreamWriter sw = new StreamWriter(active, Encoding.ASCII);
                        sw.NewLine = "\r\n";
                        sw.AutoFlush = true;

                        SendCmd(sw, sr, null, new int[] { 220 });
                        string ehloResp = SendCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });

                        if (!implicitSsl && (ehloResp.IndexOf("STARTTLS", StringComparison.OrdinalIgnoreCase) >= 0 || port == 587))
                        {
                            SendCmd(sw, sr, "STARTTLS", new int[] { 220 });
                            ssl = new SslStream(ns, false);
                            ssl.ReadTimeout = timeoutMs;
                            ssl.WriteTimeout = timeoutMs;
                            ssl.AuthenticateAsClient(server, null, SslProtocols.Tls12, false);
                            active = ssl;
                            sr = new StreamReader(active, Encoding.ASCII);
                            sw = new StreamWriter(active, Encoding.ASCII);
                            sw.NewLine = "\r\n";
                            sw.AutoFlush = true;
                            ehloResp = SendCmd(sw, sr, "EHLO " + ehloHost, new int[] { 250 });
                        }

                        if (ssl == null && !string.IsNullOrEmpty(user))
                            throw new InvalidOperationException("TLS is not active; SMTP authentication aborted to prevent sending credentials in plaintext.");

                        if (!string.IsNullOrEmpty(user))
                        {
                            bool usePlain = (ehloResp.IndexOf("AUTH", StringComparison.OrdinalIgnoreCase) >= 0 &&
                                ehloResp.IndexOf("LOGIN", StringComparison.OrdinalIgnoreCase) < 0 &&
                                ehloResp.IndexOf("PLAIN", StringComparison.OrdinalIgnoreCase) >= 0);

                            if (usePlain)
                            {
                                string token = Convert.ToBase64String(Encoding.UTF8.GetBytes("\0" + user + "\0" + (pass ?? "")));
                                SendCmd(sw, sr, "AUTH PLAIN " + token, new int[] { 235 });
                            }
                            else
                            {
                                SendCmd(sw, sr, "AUTH LOGIN", new int[] { 334 });
                                SendCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(user)), new int[] { 334 });
                                SendCmd(sw, sr, Convert.ToBase64String(Encoding.UTF8.GetBytes(pass ?? "")), new int[] { 235 });
                            }
                        }

                        string cleanSender = (senderAddr ?? "").Trim();
                        SendCmd(sw, sr, "MAIL FROM:<" + cleanSender + ">", new int[] { 250 });
                        foreach (string r in rcptList)
                            SendCmd(sw, sr, "RCPT TO:<" + r + ">", new int[] { 250, 251 });

                        SendCmd(sw, sr, "DATA", new int[] { 354 });

                        string domain = "localhost";
                        int at = cleanSender.IndexOf('@');
                        if (at > 0 && at < cleanSender.Length - 1) domain = cleanSender.Substring(at + 1);

                        StringBuilder msg = new StringBuilder();
                        DateTimeOffset now = DateTimeOffset.Now;
                        string tz = (now.Offset < TimeSpan.Zero ? "-" : "+") + Math.Abs(now.Offset.Hours).ToString("00") + Math.Abs(now.Offset.Minutes).ToString("00");
                        msg.Append("From: ").Append(EncodeHeader(senderName)).Append(" <").Append(cleanSender).Append(">\r\n");
                        msg.Append("To: ").Append(string.Join(", ", rcptList.ToArray())).Append("\r\n");
                        msg.Append("Subject: ").Append(EncodeHeader(subject)).Append("\r\n");
                        msg.Append("Date: ").Append(now.ToString("ddd, dd MMM yyyy HH:mm:ss ", System.Globalization.CultureInfo.InvariantCulture)).Append(tz).Append("\r\n");
                        msg.Append("Message-ID: <").Append(Guid.NewGuid().ToString("N")).Append("@").Append(domain).Append(">\r\n");
                        msg.Append("MIME-Version: 1.0\r\n");
                        msg.Append("Content-Type: text/html; charset=UTF-8\r\n");
                        msg.Append("Content-Transfer-Encoding: base64\r\n");
                        msg.Append("\r\n");
                        msg.Append(Convert.ToBase64String(Encoding.UTF8.GetBytes(htmlBody ?? ""), Base64FormattingOptions.InsertLineBreaks));
                        msg.Append("\r\n.");

                        SendCmd(sw, sr, msg.ToString(), new int[] { 250 });
                        try { sw.WriteLine("QUIT"); } catch { }
                    }
                    finally
                    {
                        if (ssl != null) { try { ssl.Dispose(); } catch { } }
                    }
                }
            }
        }
    }

    // Non-blocking network helpers (keep WinForms UI thread completely responsive)
    public static class NetHelper
    {
        public static void EnsureTls12()
        {
            try { ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072; } catch { }
        }

        private static readonly ConcurrentDictionary<string, string> _autoSticky =
            new ConcurrentDictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        private static readonly int[] _autoPorts = new int[] { 3389, 445, 22, 443, 80, 8080, 1433, 3306, 5432, 554, 587, 9100 };

        private static void ObserveTask(Task t)
        {
            if (t == null) return;
            t.ContinueWith(delegate(Task x) { var _ = x.Exception; }, TaskContinuationOptions.OnlyOnFaulted);
        }

        private static readonly byte[] _tlsClientHello = new byte[] {
            0x16, 0x03, 0x01, 0x00, 0x31,
            0x01, 0x00, 0x00, 0x2d, 0x03, 0x03,
            0x5a,0x1b,0x2c,0x3d,0x4e,0x5f,0x60,0x71,0x82,0x93,0xa4,0xb5,0xc6,0xd7,0xe8,0xf9,
            0x11,0x22,0x33,0x44,0x55,0x66,0x77,0x88,0x99,0xaa,0xbb,0xcc,0xdd,0xee,0xff,0x01,
            0x00,
            0x00, 0x06, 0xc0, 0x2f, 0x00, 0x2f, 0x00, 0x35,
            0x01, 0x00,
            0x00, 0x00
        };

        // Defeats corporate/campus transparent firewall proxies (FortiGate, Palo Alto, etc.) that spoof TCP SYN-ACK on 80/443 for dead hosts
        internal static async Task<bool> VerifyHttpOrTlsAsync(TcpClient tcp, string host, int port, int timeoutMs, CancellationToken ct)
        {
            try
            {
                NetworkStream ns = tcp.GetStream();
                byte[] sendBuf = (port == 443)
                    ? _tlsClientHello
                    : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
                Task wt = ns.WriteAsync(sendBuf, 0, sendBuf.Length);
                Task wWin = await Task.WhenAny(wt, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (wWin != wt || wt.Status != TaskStatus.RanToCompletion) { if (!wt.IsCompleted) ObserveTask(wt); return false; }

                byte[] buf = new byte[24];
                Task<int> rt = ns.ReadAsync(buf, 0, buf.Length);
                Task rWin = await Task.WhenAny(rt, Task.Delay(timeoutMs, ct)).ConfigureAwait(false);
                if (rWin != rt || rt.Status != TaskStatus.RanToCompletion) { if (!rt.IsCompleted) ObserveTask(rt); return false; }

                int n = rt.Result;
                if (port == 443)
                {
                    return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
                }
                if (n >= 5)
                {
                    string head = Encoding.ASCII.GetString(buf, 0, n);
                    if (head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504"))
                        return true;
                }
            }
            catch { }
            return false;
        }

        private static bool VerifyHttpOrTlsSync(TcpClient tcp, string host, int port, int timeoutMs)
        {
            try
            {
                NetworkStream ns = tcp.GetStream();
                ns.ReadTimeout = timeoutMs;
                ns.WriteTimeout = timeoutMs;
                byte[] sendBuf = (port == 443)
                    ? _tlsClientHello
                    : Encoding.ASCII.GetBytes("HEAD / HTTP/1.0\r\nHost: " + host + "\r\n\r\n");
                ns.Write(sendBuf, 0, sendBuf.Length);
                byte[] buf = new byte[24];
                int n = ns.Read(buf, 0, buf.Length);
                if (port == 443)
                {
                    return (n >= 2 && (buf[0] == 0x16 || buf[0] == 0x15) && buf[1] == 0x03);
                }
                if (n >= 5)
                {
                    string head = Encoding.ASCII.GetString(buf, 0, n);
                    return head.StartsWith("HTTP/", StringComparison.OrdinalIgnoreCase) && !head.Contains(" 502") && !head.Contains(" 504");
                }
            }
            catch { }
            return false;
        }

        private static async Task<long> TryTcpAsyncMs(IPAddress addr, int port, int timeoutMs)
        {
            Stopwatch sw = Stopwatch.StartNew();
            TcpClient tcp = new TcpClient();
            try
            {
                Task ct = tcp.ConnectAsync(addr, port);
                Task winner = await Task.WhenAny(ct, Task.Delay(timeoutMs)).ConfigureAwait(false);
                if (winner == ct && ct.Status == TaskStatus.RanToCompletion && tcp.Connected)
                {
                    if (port == 443 || port == 80 || port == 8080)
                    {
                        bool ok = await VerifyHttpOrTlsAsync(tcp, addr.ToString(), port, Math.Min(timeoutMs, 750), CancellationToken.None).ConfigureAwait(false);
                        if (!ok) return -1;
                    }
                    sw.Stop();
                    return sw.ElapsedMilliseconds;
                }
                if (!ct.IsCompleted) ObserveTask(ct);
            }
            catch { }
            finally { try { tcp.Close(); } catch { } }
            return -1;
        }

        private static bool TryTcpQuick(string host, int port, int timeoutMs, out long ms)
        {
            ms = -1;
            Stopwatch sw = Stopwatch.StartNew();
            try
            {
                using (TcpClient tcp = new TcpClient())
                {
                    IAsyncResult ar = tcp.BeginConnect(host, port, null, null);
                    if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                    {
                        tcp.EndConnect(ar);
                        if (port == 443 || port == 80 || port == 8080)
                        {
                            if (!VerifyHttpOrTlsSync(tcp, host, port, Math.Min(timeoutMs, 750))) return false;
                        }
                        sw.Stop();
                        ms = sw.ElapsedMilliseconds;
                        return true;
                    }
                }
            }
            catch { }
            return false;
        }

        private static bool TryPingQuick(string host, int timeoutMs, out long ms)
        {
            ms = -1;
            try
            {
                using (Ping p = new Ping())
                {
                    PingReply rep = p.Send(host, timeoutMs);
                    if (rep != null && rep.Status == IPStatus.Success)
                    {
                        ms = rep.RoundtripTime;
                        return true;
                    }
                }
            }
            catch { }
            return false;
        }

        private static void ProbeAuto(TargetEntry t, int timeoutMs, PingCheckResult r)
        {
            string cached;
            long ms;
            // 1. Sticky fast-path: test only the last known working method first (no port scanning)
            if (_autoSticky.TryGetValue(t.ProbeHost, out cached) && !string.IsNullOrEmpty(cached))
            {
                if (cached == "PING")
                {
                    if (TryPingQuick(t.ProbeHost, timeoutMs, out ms))
                    {
                        r.Success = true; r.RoundtripMs = ms; r.StatusText = "PING";
                        return;
                    }
                }
                else if (cached.StartsWith("TCP:"))
                {
                    int cp;
                    if (int.TryParse(cached.Substring(4), out cp) && TryTcpQuick(t.ProbeHost, cp, timeoutMs, out ms))
                    {
                        r.Success = true; r.RoundtripMs = ms; r.StatusText = cached;
                        return;
                    }
                }
            }

            // 2. Discovery / fallback: try ICMP Ping first (if not just tried as cached)
            if (cached != "PING" && TryPingQuick(t.ProbeHost, Math.Min(timeoutMs, 1000), out ms))
            {
                _autoSticky[t.ProbeHost] = "PING";
                r.Success = true; r.RoundtripMs = ms; r.StatusText = "PING";
                return;
            }

            // 3. Probe all common management & service ports concurrently (sticky fallback)
            IPAddress addr = null;
            if (!IPAddress.TryParse(t.ProbeHost, out addr))
            {
                try
                {
                    IPAddress[] list = Dns.GetHostAddresses(t.ProbeHost);
                    if (list != null && list.Length > 0) addr = list[0];
                }
                catch { }
            }
            if (addr != null)
            {
                int portTimeout = Math.Min(timeoutMs, 1000);
                Task<long>[] tasks = new Task<long>[_autoPorts.Length];
                for (int i = 0; i < _autoPorts.Length; i++) tasks[i] = TryTcpAsyncMs(addr, _autoPorts[i], portTimeout);
                try { Task.WaitAll(tasks); } catch { }

                for (int i = 0; i < _autoPorts.Length; i++)
                {
                    if (tasks[i].Status == TaskStatus.RanToCompletion && tasks[i].Result >= 0)
                    {
                        string method = "TCP:" + _autoPorts[i];
                        _autoSticky[t.ProbeHost] = method;
                        r.Success = true; r.RoundtripMs = tasks[i].Result; r.StatusText = method;
                        return;
                    }
                }
            }

            r.Success = false;
            r.RoundtripMs = -1;
            r.StatusText = "NoReply";
        }

        public static PingCheckResult ProbeTarget(TargetEntry t, int timeoutMs)
        {
            PingCheckResult r = new PingCheckResult();
            r.Kind = t.Kind;
            r.Host = t.Host;
            r.Alias = t.Alias;
            r.Display = t.Display;
            r.Paused = t.Paused;
            r.RoundtripMs = -1;
            r.SslDaysLeft = -999;
            if (t.Paused)
            {
                r.Success = true;
                r.StatusText = "Paused";
                r.CheckedAt = DateTime.Now;
                return r;
            }

            Stopwatch sw = Stopwatch.StartNew();
            try
            {
                if (t.Kind == "AUTO")
                {
                    ProbeAuto(t, timeoutMs, r);
                }
                else if (t.Kind == "TCP")
                {
                    using (TcpClient tcp = new TcpClient())
                    {
                        IAsyncResult ar = tcp.BeginConnect(t.ProbeHost, t.Port, null, null);
                        if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                        {
                            tcp.EndConnect(ar);
                            bool verified = true;
                            if (t.Port == 443 || t.Port == 80 || t.Port == 8080)
                            {
                                verified = VerifyHttpOrTlsSync(tcp, t.ProbeHost, t.Port, Math.Min(timeoutMs, 900));
                            }
                            if (verified)
                            {
                                sw.Stop();
                                r.Success = true;
                                r.RoundtripMs = sw.ElapsedMilliseconds;
                                r.StatusText = "TCP :" + t.Port;
                            }
                            else
                            {
                                r.Success = false;
                                r.StatusText = "NoReply";
                            }
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = "Timeout";
                        }
                    }
                }
                else if (t.Kind == "HTTP" || t.Kind == "HTTPS")
                {
                    EnsureTls12();
                    int httpTimeout = Math.Max(timeoutMs, 4000);
                    HttpWebRequest req = (HttpWebRequest)WebRequest.Create(t.ProbeHost);
                    req.Method = "GET";
                    req.Timeout = httpTimeout;
                    req.ReadWriteTimeout = httpTimeout;
                    req.AllowAutoRedirect = true;
                    req.UserAgent = "NetPulseMonitor/2.0";
                    int sslDays = -999;
                    if (t.Kind == "HTTPS")
                    {
                        req.ServerCertificateValidationCallback = delegate(object sender, X509Certificate cert, X509Chain chain, SslPolicyErrors errs)
                        {
                            if (cert != null)
                            {
                                try
                                {
                                    X509Certificate2 c2 = new X509Certificate2(cert);
                                    sslDays = (int)Math.Floor((c2.NotAfter - DateTime.Now).TotalDays);
                                }
                                catch { }
                            }
                            return errs == SslPolicyErrors.None;
                        };
                    }
                    try
                    {
                        using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                        {
                            sw.Stop();
                            int code = (int)resp.StatusCode;
                            r.Success = (code >= 200 && code < 400);
                            r.RoundtripMs = sw.ElapsedMilliseconds;
                            r.SslDaysLeft = sslDays;
                            r.StatusText = "HTTP " + code;
                        }
                    }
                    catch (WebException wex)
                    {
                        sw.Stop();
                        r.SslDaysLeft = sslDays;
                        HttpWebResponse errResp = wex.Response as HttpWebResponse;
                        if (errResp != null)
                        {
                            int code = (int)errResp.StatusCode;
                            r.Success = false;
                            r.RoundtripMs = sw.ElapsedMilliseconds;
                            r.StatusText = "HTTP " + code;
                            errResp.Close();
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = wex.Status.ToString();
                        }
                    }
                }
                else if (t.Kind == "DNS")
                {
                    IPAddress dnsIp;
                    if (IPAddress.TryParse(t.ProbeHost, out dnsIp))
                    {
                        // Standard 17-byte RFC 1035 root NS query (works even on offline/internal AD DNS servers)
                        byte[] q = new byte[] { 0x4A, 0x7C, 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x01 };
                        using (UdpClient udp = new UdpClient(dnsIp.AddressFamily))
                        {
                            udp.Client.SendTimeout = timeoutMs;
                            udp.Client.ReceiveTimeout = timeoutMs;
                            IPEndPoint ep = new IPEndPoint(dnsIp, 53);
                            udp.Send(q, q.Length, ep);
                            IPEndPoint remote = new IPEndPoint(dnsIp.AddressFamily == AddressFamily.InterNetworkV6 ? IPAddress.IPv6Any : IPAddress.Any, 0);
                            byte[] resp = udp.Receive(ref remote);
                            sw.Stop();
                            bool valid = (resp != null && resp.Length >= 12 && resp[0] == 0x4A && resp[1] == 0x7C && (resp[2] & 0x80) != 0);
                            r.Success = valid;
                            r.RoundtripMs = valid ? sw.ElapsedMilliseconds : -1;
                            r.StatusText = valid ? "DNS :53" : "Invalid";
                        }
                    }
                    else
                    {
                        IAsyncResult ar = Dns.BeginGetHostAddresses(t.ProbeHost, null, null);
                        if (ar.AsyncWaitHandle.WaitOne(timeoutMs))
                        {
                            IPAddress[] ips = Dns.EndGetHostAddresses(ar);
                            sw.Stop();
                            r.Success = (ips != null && ips.Length > 0);
                            r.RoundtripMs = r.Success ? sw.ElapsedMilliseconds : -1;
                            r.StatusText = r.Success ? ips[0].ToString() : "NoRecord";
                        }
                        else
                        {
                            r.Success = false;
                            r.StatusText = "Timeout";
                        }
                    }
                }
                else
                {
                    using (Ping p = new Ping())
                    {
                        PingReply rep = p.Send(t.ProbeHost, timeoutMs);
                        r.Success = (rep != null && rep.Status == IPStatus.Success);
                        r.RoundtripMs = r.Success ? rep.RoundtripTime : -1;
                        r.StatusText = rep != null ? rep.Status.ToString() : "NoReply";
                    }
                }
            }
            catch (SocketException sex)
            {
                r.Success = false;
                r.RoundtripMs = -1;
                if (sex.SocketErrorCode == SocketError.TimedOut) r.StatusText = "Timeout";
                else if (sex.SocketErrorCode == SocketError.ConnectionRefused) r.StatusText = "Refused";
                else if (sex.SocketErrorCode == SocketError.HostNotFound) r.StatusText = "HostNotFound";
                else r.StatusText = sex.SocketErrorCode.ToString();
            }
            catch (Exception ex)
            {
                r.Success = false;
                r.RoundtripMs = -1;
                SocketException innerSex = ex.InnerException as SocketException;
                if (innerSex != null)
                {
                    if (innerSex.SocketErrorCode == SocketError.TimedOut) r.StatusText = "Timeout";
                    else if (innerSex.SocketErrorCode == SocketError.ConnectionRefused) r.StatusText = "Refused";
                    else r.StatusText = innerSex.SocketErrorCode.ToString();
                }
                else r.StatusText = ex.InnerException != null ? ex.InnerException.Message : ex.Message;
            }
            r.CheckedAt = DateTime.Now;
            return r;
        }

        public static void PingBatchAsync(Control ui, TargetEntry[] targets, int timeoutMs, Action<PingCheckResult[]> onDone)
        {
            if (targets == null) targets = new TargetEntry[0];
            Task.Run(delegate
            {
                PingCheckResult[] results = new PingCheckResult[targets.Length];
                ParallelOptions po = new ParallelOptions();
                po.MaxDegreeOfParallelism = 32;
                Parallel.For(0, targets.Length, po, delegate(int idx)
                {
                    results[idx] = ProbeTarget(targets[idx], timeoutMs);
                });
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(results); }); } catch { }
                }
            });
        }

        public static Dictionary<string, string> LoadReportStrings(string langCode, string baseDir)
        {
            Dictionary<string, Dictionary<string, string>> all = new Dictionary<string, Dictionary<string, string>>(StringComparer.OrdinalIgnoreCase);
            /* @@REPORT_LANG_CS@@ */

            string code = NormalizeLangCode(langCode);
            Dictionary<string, string> res = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
            Dictionary<string, string> enMap;
            if (all.TryGetValue("en", out enMap))
                foreach (KeyValuePair<string, string> kv in enMap) res[kv.Key] = kv.Value;

            Dictionary<string, string> langMap;
            if (code != "en" && all.TryGetValue(code, out langMap))
                foreach (KeyValuePair<string, string> kv in langMap) res[kv.Key] = kv.Value;

            // Optional external override: <appDir>\report_lang\<code>.ini
            if (!string.IsNullOrEmpty(baseDir))
            {
                try
                {
                    string extPath = Path.Combine(Path.Combine(baseDir, "report_lang"), code + ".ini");
                    if (File.Exists(extPath))
                    {
                        using (FileStream fs = new FileStream(extPath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
                        using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                        {
                            string line;
                            while ((line = sr.ReadLine()) != null)
                            {
                                string r = line.Trim();
                                if (string.IsNullOrEmpty(r) || r.StartsWith("#") || r.StartsWith(";") || r.StartsWith("[")) continue;
                                int eq = r.IndexOf('=');
                                if (eq > 0) res[r.Substring(0, eq).Trim()] = r.Substring(eq + 1).Trim().Replace("\\n", "\n");
                            }
                        }
                    }
                }
                catch { }
            }
            return res;
        }

        private static string NormalizeLangCode(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return "en";
            string s = raw.Trim().ToLowerInvariant();
            if (s == "turkish" || s == "t\u00fcrk\u00e7e") return "tr";
            if (s == "english") return "en";
            if (s == "ukr" || s == "ukrainian") return "uk";
            return s;
        }

        private static string RT(Dictionary<string, string> map, string key, params object[] args)
        {
            string val;
            if (map == null || !map.TryGetValue(key, out val) || string.IsNullOrEmpty(val)) val = key;
            if (args != null && args.Length > 0)
            {
                try { return string.Format(val, args); } catch { return val; }
            }
            return val;
        }

        private static void AppendTestGroupHtml(StringBuilder sb, string title, string[] items, string bg, string border, string fg, string icon, bool muted)
        {
            if (items == null || items.Length == 0) return;
            sb.AppendFormat(
                "<div style='margin:10px 0;border:1px solid {0};border-left:4px solid {1};border-radius:8px;overflow:hidden;'>" +
                "<div style='background:{2};color:{3};padding:7px 12px;font-size:13px;font-weight:700;'>{4} {5}</div>" +
                "<div style='background:#ffffff;padding:8px 12px;font-size:13px;line-height:1.7;color:{6};'>",
                "#e2e8f0", border, bg, fg, icon, WebUtility.HtmlEncode(title), muted ? "#64748b" : "#1e293b");
            for (int i = 0; i < items.Length; i++)
            {
                if (i > 0) sb.Append("<br>");
                sb.Append(WebUtility.HtmlEncode(items[i]));
            }
            sb.Append("</div></div>");
        }

        public static string BuildGroupedTargetsHtml(string langCode, string baseDir, string[] downItems, string[] upItems, string[] pausedItems, string[] unknownItems)
        {
            Dictionary<string, string> rm = LoadReportStrings(langCode, baseDir);
            StringBuilder sb = new StringBuilder();
            if (downItems != null && downItems.Length > 0)
                AppendTestGroupHtml(sb, RT(rm, "grpDown", downItems.Length), downItems, "#fef2f2", "#dc2626", "#991b1b", "&#9679;", false);
            if (upItems != null && upItems.Length > 0)
                AppendTestGroupHtml(sb, RT(rm, "grpUp", upItems.Length), upItems, "#f0fdf4", "#16a34a", "#166534", "&#9679;", false);
            if (pausedItems != null && pausedItems.Length > 0)
                AppendTestGroupHtml(sb, RT(rm, "grpPaused", pausedItems.Length), pausedItems, "#f1f5f9", "#64748b", "#475569", "&#10074;&#10074;", true);
            if (unknownItems != null && unknownItems.Length > 0)
                AppendTestGroupHtml(sb, RT(rm, "grpUnknown", unknownItems.Length), unknownItems, "#f8fafc", "#94a3b8", "#475569", "&#9675;", false);
            return sb.Length > 0 ? sb.ToString() : "&mdash;";
        }

        public static string BuildTestMailHtml(string langCode, string baseDir, string targetSummaryHtml, out string subject)
        {
            Dictionary<string, string> rm = LoadReportStrings(langCode, baseDir);
            string app = "NetPulse Monitor";
            subject = RT(rm, "testSubject", app);
            string ts = WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
            string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>" + app + "</b>");
            string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");

            return string.Format(
                "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.6;background-color:#f1f5f9;padding:24px;'>" +
                "<div style='max-width:600px;margin:0 auto;background:#ffffff;padding:36px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid #6366f1;'>" +
                "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:8px;'>{0}</h2>" +
                "<p style='margin:0 0 18px 0;color:#64748b;font-size:13px;'>{1}</p>" +
                "<hr style='border:0;border-top:1px solid #e2e8f0;margin:18px 0;'>" +
                "<p style='font-size:15px;'><b>{2}:</b> <span style='color:#16a34a;font-weight:600;'>{3}</span></p>" +
                "<p style='font-size:14px;'><b>{4}:</b> {5}</p>" +
                "<div style='font-size:14px;margin:14px 0;'><b>{6}:</b>{7}</div>" +
                "<div style='background:#eef2ff;color:#312e81;padding:14px 16px;border-left:4px solid #6366f1;border-radius:6px;margin:20px 0;'>{8}</div>" +
                "<p style='font-size:12px;color:#64748b;margin-top:32px;'>{9}<br>{10}<br>" +
                "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                "</div></body></html>",
                WebUtility.HtmlEncode(RT(rm, "testHeading")),
                WebUtility.HtmlEncode(RT(rm, "testSubheading", app)),
                WebUtility.HtmlEncode(RT(rm, "lblStatus")),
                WebUtility.HtmlEncode(RT(rm, "testStatus")),
                WebUtility.HtmlEncode(RT(rm, "lblTimestamp")),
                ts,
                WebUtility.HtmlEncode(RT(rm, "lblTargets")),
                targetSummaryHtml,
                WebUtility.HtmlEncode(RT(rm, "testDetail", app)),
                genHtml,
                codedHtml);
        }

        private static bool IsVirtualAdapter(NetworkInterface ni)
        {
            string s = ((ni.Name ?? "") + " " + (ni.Description ?? "")).ToLowerInvariant();
            return s.Contains("virtual") || s.Contains("vmware") || s.Contains("vmnet") ||
                   s.Contains("hyper-v") || s.Contains("vethernet") || s.Contains("wsl") ||
                   s.Contains("docker") || s.Contains("vbox") || s.Contains("loopback") ||
                   s.Contains("tap-") || s.Contains("tailscale") || s.Contains("zerotier");
        }

        private static string GetPrimaryRouteIp()
        {
            try
            {
                using (Socket s = new Socket(AddressFamily.InterNetwork, SocketType.Dgram, ProtocolType.Udp))
                {
                    s.Connect("8.8.8.8", 53);
                    IPEndPoint ep = s.LocalEndPoint as IPEndPoint;
                    if (ep != null && !IPAddress.IsLoopback(ep.Address))
                    {
                        byte[] b = ep.Address.GetAddressBytes();
                        if (!(b[0] == 169 && b[1] == 254)) return ep.Address.ToString();
                    }
                }
            }
            catch { }
            return null;
        }

        public static string GetDefaultSubnetPrefix()
        {
            string routeIp = GetPrimaryRouteIp();
            if (!string.IsNullOrEmpty(routeIp))
            {
                string[] parts = routeIp.Split('.');
                if (parts.Length == 4) return parts[0] + "." + parts[1] + "." + parts[2];
            }
            string[] all = GetLocalSubnets();
            if (all.Length > 0)
            {
                int sep = all[0].IndexOf('|');
                if (sep > 0) return all[0].Substring(0, sep);
            }
            return "192.168.1";
        }

        // Returns "prefix|AdapterName (IP)" ordered with active default-route physical adapter first
        public static string[] GetLocalSubnets()
        {
            List<string> primary = new List<string>();
            List<string> physical = new List<string>();
            List<string> virtuals = new List<string>();
            HashSet<string> seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            string routeIp = GetPrimaryRouteIp();

            try
            {
                foreach (NetworkInterface ni in NetworkInterface.GetAllNetworkInterfaces())
                {
                    if (ni.OperationalStatus != OperationalStatus.Up) continue;
                    if (ni.NetworkInterfaceType == NetworkInterfaceType.Loopback || ni.NetworkInterfaceType == NetworkInterfaceType.Tunnel) continue;
                    IPInterfaceProperties props = ni.GetIPProperties();
                    bool hasGw = props.GatewayAddresses.Count > 0;
                    bool isVirt = IsVirtualAdapter(ni);
                    foreach (UnicastIPAddressInformation ua in props.UnicastAddresses)
                    {
                        if (ua.Address.AddressFamily != AddressFamily.InterNetwork || IPAddress.IsLoopback(ua.Address)) continue;
                        byte[] b = ua.Address.GetAddressBytes();
                        if (b[0] == 169 && b[1] == 254) continue;
                        string ip = ua.Address.ToString();
                        string pfx = b[0] + "." + b[1] + "." + b[2];
                        if (!seen.Add(pfx)) continue;
                        string entry = pfx + "|" + ni.Name + " (" + ip + ")";
                        if (!string.IsNullOrEmpty(routeIp) && ip == routeIp) primary.Add(entry);
                        else if (!isVirt && hasGw) physical.Insert(0, entry);
                        else if (!isVirt) physical.Add(entry);
                        else virtuals.Add(entry);
                    }
                }
            }
            catch { }

            List<string> result = new List<string>();
            result.AddRange(primary);
            result.AddRange(physical);
            result.AddRange(virtuals);
            return result.ToArray();
        }

        public static ScanSession StartSubnetScan(string prefix, int startHost, int endHost, bool scanPorts, bool resolveDns)
        {
            ScanSession session = new ScanSession();
            session.Start(prefix, startHost, endHost, scanPorts, resolveDns);
            return session;
        }

        public static PortProbeSession StartPortProbe(string host, int[] ports, int timeoutMs)
        {
            PortProbeSession session = new PortProbeSession();
            session.Start(host, ports, timeoutMs);
            return session;
        }

        public static void SendSummaryMailAsync(Control ui, string server, int port, string user, string pass,
            string senderAddr, string[] recipients, string tableRowsHtml, double avgUptime, int totalTargets,
            string langCode, string baseDir, Action<string> onDone)
        {
            Task.Run(delegate
            {
                string err = null;
                try
                {
                    Dictionary<string, string> rm = LoadReportStrings(langCode, baseDir);
                    string app = "NetPulse Monitor";
                    string subject = RT(rm, "sumSubject", app, DateTime.Now.ToString("yyyy-MM-dd"));
                    string ts = WebUtility.HtmlEncode(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
                    string genHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerGenerated")), "<b>" + app + "</b>");
                    string codedHtml = string.Format(WebUtility.HtmlEncode(RT(rm, "footerCodedBy")), "<b>Abdullah ERT&Uuml;RK</b>");
                    string avgColor = avgUptime >= 99.0 ? "#16a34a" : (avgUptime >= 95.0 ? "#d97706" : "#dc2626");

                    string html = string.Format(
                        "<html><body style='font-family:Segoe UI,Tahoma,Arial,sans-serif;color:#1e293b;line-height:1.5;background-color:#f1f5f9;padding:24px;'>" +
                        "<div style='max-width:680px;margin:0 auto;background:#ffffff;padding:32px;border-radius:12px;box-shadow:0 6px 20px rgba(15,23,42,0.08);border-top:5px solid #4f46e5;'>" +
                        "<h2 style='color:#4f46e5;margin-top:0;margin-bottom:6px;'>{0}</h2>" +
                        "<p style='margin:0 0 16px 0;color:#64748b;font-size:13px;'>{1}: {2} &middot; {3}: <b>{4}</b> &middot; {5}: <b style='color:{6};'>{7:F2}%</b></p>" +
                        "<table style='width:100%;border-collapse:collapse;font-size:13px;margin-top:12px;'>" +
                        "<thead><tr style='background:#f8fafc;color:#475569;text-align:left;border-bottom:2px solid #e2e8f0;'>" +
                        "<th style='padding:8px 10px;'>{8}</th><th style='padding:8px 10px;'>{9}</th><th style='padding:8px 10px;'>{10}</th><th style='padding:8px 10px;'>{11}</th><th style='padding:8px 10px;'>{12}</th></tr></thead>" +
                        "<tbody>{13}</tbody></table>" +
                        "<p style='font-size:12px;color:#64748b;margin-top:28px;'>{14}<br>{15}<br>" +
                        "<a href='https://github.com/abdullah-erturk' style='color:#4f46e5;text-decoration:none;'>github.com/abdullah-erturk</a> &middot; " +
                        "<a href='https://erturk-dev.netlify.app' style='color:#4f46e5;text-decoration:none;'>erturk-dev.netlify.app</a></p>" +
                        "</div></body></html>",
                        WebUtility.HtmlEncode(RT(rm, "sumHeading")),
                        WebUtility.HtmlEncode(RT(rm, "lblTimestamp")), ts,
                        WebUtility.HtmlEncode(RT(rm, "sumTargets")), totalTargets,
                        WebUtility.HtmlEncode(RT(rm, "sumAvgUptime")), avgColor, avgUptime,
                        WebUtility.HtmlEncode(RT(rm, "lblTarget")),
                        WebUtility.HtmlEncode(RT(rm, "sumColMethod")),
                        WebUtility.HtmlEncode(RT(rm, "sumColUptime")),
                        WebUtility.HtmlEncode(RT(rm, "sumColOutages")),
                        WebUtility.HtmlEncode(RT(rm, "sumColAvgMs")),
                        tableRowsHtml,
                        genHtml, codedHtml);

                    SmtpSender.Send(server, port, user, pass, senderAddr, app, recipients, subject, html, 15000);
                }
                catch (Exception ex)
                {
                    err = ex.InnerException != null ? (ex.Message + " (" + ex.InnerException.Message + ")") : ex.Message;
                }
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(err); }); } catch { }
                }
            });
        }

        public static void SendTestMailAsync(Control ui, string server, int port, string user, string pass,
            string senderAddr, string[] recipients, string targetSummaryHtml, string langCode, string baseDir, Action<string> onDone)
        {
            Task.Run(delegate
            {
                string err = null;
                try
                {
                    string subject;
                    string html = BuildTestMailHtml(langCode, baseDir, targetSummaryHtml, out subject);
                    SmtpSender.Send(server, port, user, pass, senderAddr, "NetPulse Monitor", recipients, subject, html, 15000);
                }
                catch (Exception ex)
                {
                    err = ex.InnerException != null ? (ex.Message + " (" + ex.InnerException.Message + ")") : ex.Message;
                }
                if (ui != null && !ui.IsDisposed && ui.IsHandleCreated)
                {
                    try { ui.BeginInvoke((Action)delegate { if (onDone != null) onDone(err); }); } catch { }
                }
            });
        }
    }
}
