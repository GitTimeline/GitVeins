using System;
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Text.Json;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.Web.WebView2.Core;
using Windows.Storage.Pickers;
namespace TimelineVisualizer;

// The window hosts web\index.html unchanged; C# adds what a browser cannot do.
public sealed partial class MainWindow : Window
{
    static readonly string Output = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), "Downloads", "TimelineVisualizer");

    const string Bridge = """
        addEventListener('DOMContentLoaded', () => {
          const msg = document.getElementById('msg');
          const button = Object.assign(document.createElement('button'), { textContent: 'Open repository' });
          button.onclick = () => chrome.webview.postMessage('openRepo');
          document.getElementById('load').after(button);
          chrome.webview.addEventListener('message', async e => {
            const m = e.data;
            if (m.status !== undefined) { msg.textContent = m.status; return; }
            try {
              const res = await fetch('https://history.local/' + encodeURIComponent(m.file));
              if (!res.ok) throw Error('could not read ' + m.file);
              const parts = [], reader = res.body.getReader();
              for (let got = 0;;) {
                const { value, done } = await reader.read();
                if (done) break;
                parts.push(value); got += value.length;
                msg.textContent = 'Opening file… ' + Math.min(100, Math.floor(got * 100 / m.size)) + '%';
              }
              const file = new File(parts, m.file);
              await document.getElementById('file').onchange({ target: { files: [file], value: '' } });
            } catch (err) { msg.textContent = 'Could not load: ' + err.message; }
          });
        });
        """;

    bool busy;

    // keeps the PC from sleeping during a long export
    [DllImport("kernel32.dll")]
    static extern uint SetThreadExecutionState(uint flags);

    public MainWindow()
    {
        InitializeComponent();
        Title = "GitVeins";
        AppWindow.TitleBar.PreferredTheme = TitleBarTheme.Dark;
        var icon = Path.Combine(AppContext.BaseDirectory, "icon.ico");
        if (File.Exists(icon)) AppWindow.SetIcon(icon);
        Start();
    }

    async void Start()
    {
        try
        {
            // the default profile folder is next to the exe, which is read-only once installed
            Environment.SetEnvironmentVariable("WEBVIEW2_USER_DATA_FOLDER",
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "TimelineVisualizer"));
            Directory.CreateDirectory(Output);
            UseBundledRuntime();
            await Web.EnsureCoreWebView2Async();
            var core = Web.CoreWebView2;
            core.SetVirtualHostNameToFolderMapping("app.local", Path.Combine(AppContext.BaseDirectory, "web"), CoreWebView2HostResourceAccessKind.Allow);
            core.SetVirtualHostNameToFolderMapping("history.local", Output, CoreWebView2HostResourceAccessKind.Allow);
            core.NewWindowRequested += (_, e) =>
            {
                e.Handled = true;
                if (e.Uri.StartsWith("https://")) Process.Start(new ProcessStartInfo(e.Uri) { UseShellExecute = true });
            };
            core.ContainsFullScreenElementChanged += (_, _) =>
                AppWindow.SetPresenter(core.ContainsFullScreenElement ? AppWindowPresenterKind.FullScreen : AppWindowPresenterKind.Default);
            core.WebMessageReceived += (_, e) =>
            {
                if (!e.Source.StartsWith("https://app.local/")) return;
                var message = e.TryGetWebMessageAsString();
                if (message == "openRepo") OpenRepo();
                else if (message == "awake") SetThreadExecutionState(0x80000001);
                else if (message == "sleep") SetThreadExecutionState(0x80000000);
            };
            await core.AddScriptToExecuteOnDocumentCreatedAsync(Bridge);
            core.Navigate("https://app.local/index.html");
        }
        catch (Exception ex)
        {
            Content = new Microsoft.UI.Xaml.Controls.TextBlock
            {
                Text = "Could not start WebView2. Install the Microsoft Edge WebView2 Runtime.\n\n" + ex.Message,
                TextWrapping = TextWrapping.Wrap, Margin = new Thickness(24)
            };
        }
    }

    // Use the WebView2 runtime shipped next to the exe. Without that folder, the one in Windows is used.
    static void UseBundledRuntime()
    {
        // not AppContext.BaseDirectory: a single-file exe unpacks to a temporary folder
        var folder = Path.Combine(Path.GetDirectoryName(Environment.ProcessPath), "WebView2Runtime");
        if (!File.Exists(Path.Combine(folder, "msedgewebview2.exe"))) return;
        Environment.SetEnvironmentVariable("WEBVIEW2_BROWSER_EXECUTABLE_FOLDER", folder);
        if (Environment.OSVersion.Version.Build >= 22000) return;
        // Windows 10 needs these read permissions on the runtime folder (all application packages)
        foreach (var group in new[] { "*S-1-15-2-1", "*S-1-15-2-2" })
        {
            var info = new ProcessStartInfo("icacls") { UseShellExecute = false, CreateNoWindow = true };
            info.ArgumentList.Add(folder);
            info.ArgumentList.Add("/grant");
            info.ArgumentList.Add(group + ":(OI)(CI)(RX)");
            using var icacls = Process.Start(info);
            icacls.WaitForExit(); // fails harmlessly in Program Files, where the permissions already exist
        }
    }

    void Send(object message) => Web.CoreWebView2.PostWebMessageAsJson(JsonSerializer.Serialize(message));

    async void OpenRepo()
    {
        if (busy) return;
        busy = true;
        try
        {
            var picker = new FolderPicker();
            picker.FileTypeFilter.Add("*");
            WinRT.Interop.InitializeWithWindow.Initialize(picker, WinRT.Interop.WindowNative.GetWindowHandle(this));
            var folder = await picker.PickSingleFolderAsync();
            if (folder == null) return;
            var name = folder.Name.TrimStart('.');
            var file = $"{(name is "" or "git" ? "repo" : name)}-{DateTime.Now:yyyyMMdd-HHmmss}.history";
            var path = Path.Combine(Output, file);
            var info = new ProcessStartInfo("git") { UseShellExecute = false, CreateNoWindow = true, RedirectStandardError = true, RedirectStandardOutput = true };
            foreach (var a in new[] { "-C", folder.Path, "log", "--all", "--topo-order", "--reverse", "--date=iso-strict", "--decorate=short",
                "--encoding=UTF-8", "--pretty=format:%x1e%h%x1f%p%x1f%an%x1f%ad%x1f%B%x1f%D" }) info.ArgumentList.Add(a);
            Send(new { status = "Counting commits…" });
            var count = new ProcessStartInfo("git") { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true };
            foreach (var a in new[] { "-C", folder.Path, "rev-list", "--all", "--count" }) count.ArgumentList.Add(a);
            long total;
            using (var counter = Process.Start(count))
            {
                long.TryParse((await counter.StandardOutput.ReadToEndAsync()).Trim(), out total);
                await counter.WaitForExitAsync();
            }
            Send(new { status = "Loading commits… 0% (Git is sorting the history)" });
            using var git = Process.Start(info);
            var errors = git.StandardError.ReadToEndAsync();
            using (var output = File.Create(path + ".partial"))
            {
                var buffer = new byte[1 << 16];
                long done = 0, percent = 0;
                int read;
                while ((read = await git.StandardOutput.BaseStream.ReadAsync(buffer, 0, buffer.Length)) > 0)
                {
                    await output.WriteAsync(buffer, 0, read);
                    for (var i = 0; i < read; i++) if (buffer[i] == 0x1e) done++;
                    var now = total > 0 ? Math.Min(100, done * 100 / total) : 0;
                    if (now != percent) Send(new { status = $"Loading commits… {percent = now}% ({done:N0} of {total:N0})" });
                }
            }
            await git.WaitForExitAsync();
            var error = await errors;
            if (git.ExitCode != 0) throw new Exception(error.Trim());
            File.Move(path + ".partial", path);
            Send(new { file, size = new FileInfo(path).Length });
        }
        catch (System.ComponentModel.Win32Exception) { Send(new { status = "Git was not found. Install Git for Windows." }); }
        catch (Exception ex) { Send(new { status = ex.Message }); }
        finally { busy = false; }
    }
}
