Add-Type -ReferencedAssemblies System.Drawing @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class Janela {
    [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
    [DllImport("user32.dll")] static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
    [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out R r);
    [DllImport("user32.dll")] static extern uint GetDpiForWindow(IntPtr h);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern IntPtr SendMessageTimeout(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int t, uint f);
    struct R { public int l, t, r, b; }
    static double K(IntPtr h) { return GetDpiForWindow(h) / 96.0; }
    public static void Esconder(IntPtr h) { SetWindowPos(h, (IntPtr)1, -3000, 100, 0, 0, 0x11); }
    public static Bitmap Foto(IntPtr h) {
        R r; GetClientRect(h, out r);
        if (r.r == 0) return null;
        var b = new Bitmap(r.r, r.b);
        using (var g = Graphics.FromImage(b)) { var d = g.GetHdc(); PrintWindow(h, d, 3); g.ReleaseHdc(d); }
        return b;
    }
    public static bool TemTexto(IntPtr h, int x, int y, int w, int t) {
        using (var b = Foto(h)) {
            if (b == null) return false;
            double k = K(h); int claros = 0;
            for (int i = (int)(x * k); i < (x + w) * k; i++)
                for (int j = (int)(y * k); j < (y + t) * k; j++)
                    if (b.GetPixel(i, j).GetBrightness() > 0.6f) claros++;
            return claros > 20;
        }
    }
    public static void Clicar(IntPtr h, double x, double y) {
        double k = K(h); var l = (IntPtr)(((int)(y * k) << 16) | (int)(x * k));
        PostMessage(h, 0x200, IntPtr.Zero, l); PostMessage(h, 0x201, (IntPtr)1, l); PostMessage(h, 0x202, IntPtr.Zero, l);
    }
    public static bool Digitar(IntPtr h, char c) { return PostMessage(h, 0x102, (IntPtr)c, (IntPtr)1); }
    public static double Resposta(IntPtr h) {
        var s = System.Diagnostics.Stopwatch.StartNew(); IntPtr r;
        return SendMessageTimeout(h, 0, IntPtr.Zero, IntPtr.Zero, 2, 5000, out r) == IntPtr.Zero ? 5000 : s.Elapsed.TotalMilliseconds;
    }
}
'@
$null = [Janela]::SetThreadDpiAwarenessContext([IntPtr](-4))

function Abrir-App([string]$app) {
    $relogio = [Diagnostics.Stopwatch]::StartNew()
    $p = Start-Process $app -PassThru
    while ($p.MainWindowHandle -eq 0 -and !$p.HasExited) { Start-Sleep -Milliseconds 5; $p.Refresh() }
    [pscustomobject]@{ Processo = $p; Janela = $p.MainWindowHandle; Relogio = $relogio; Criada = $relogio.ElapsedMilliseconds }
}

function Fechar-App($p) {
    $null = $p.CloseMainWindow()
    if (!$p.WaitForExit(6000)) { $p.Kill(); 'o app nao fechou sozinho' }
}

function Mediana($lista) { $o = @($lista | Sort-Object); $o[[math]::Floor($o.Count / 2)] }
