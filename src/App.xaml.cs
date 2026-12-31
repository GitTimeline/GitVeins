using System;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.UI.Xaml;
namespace TimelineVisualizer;
public partial class App : Application
{
    Window window;

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    static extern int MessageBox(IntPtr owner, string text, string caption, uint type);

    public App()
    {
        // needed for the Windows App SDK inside a single-file exe
        Environment.SetEnvironmentVariable("MICROSOFT_WINDOWSAPPRUNTIME_BASE_DIRECTORY", AppContext.BaseDirectory);
        AppDomain.CurrentDomain.UnhandledException += (_, e) => Report(e.ExceptionObject as Exception);
        UnhandledException += (_, e) => Report(e.Exception);
        InitializeComponent();
    }

    protected override void OnLaunched(LaunchActivatedEventArgs args)
    {
        try { window = new MainWindow(); window.Activate(); }
        catch (Exception ex) { Report(ex); Exit(); }
    }

    static void Report(Exception ex)
    {
        var log = Path.Combine(Path.GetTempPath(), "TimelineVisualizer-crash.txt");
        File.WriteAllText(log, ex?.ToString() ?? "Unknown error");
        MessageBox(IntPtr.Zero, $"{ex?.Message}\n\nDetails: {log}", "GitVeins", 0x10);
    }
}
