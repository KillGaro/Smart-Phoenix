using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace SmartPhoenix.Agent;

internal sealed class DesktopWindow : Form
{
    private readonly string _url;
    private readonly WebView2 _browser;
    private bool _initializing;

    public DesktopWindow(string url, bool requestPairing = false)
    {
        if (requestPairing)
        {
            var builder = new UriBuilder(new Uri(url));
            var query = builder.Query.TrimStart('?');
            builder.Query = string.IsNullOrEmpty(query) ? "pair=1" : query + "&pair=1";
            url = builder.Uri.ToString();
        }

        _url = url;

        Text = "Smart-Phoenix";
        Width = 1440;
        Height = 900;
        MinimumSize = new Size(900, 600);
        StartPosition = FormStartPosition.CenterScreen;

        _browser = new WebView2
        {
            Dock = DockStyle.Fill
        };

        Controls.Add(_browser);

        FormClosing += (_, e) =>
        {
            e.Cancel = true;
            Hide();
        };

        Shown += async (_, _) => await InitializeBrowserAsync();
    }

    private async Task InitializeBrowserAsync()
    {
        if (_initializing || _browser.CoreWebView2 != null)
            return;

        _initializing = true;

        try
        {
            var dataPath = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "Smart-Phoenix",
                "WebView2");

            Directory.CreateDirectory(dataPath);

            var environment = await CoreWebView2Environment.CreateAsync(
                userDataFolder: dataPath);

            await _browser.EnsureCoreWebView2Async(environment);
            _browser.Source = new Uri(_url);
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                "Не удалось открыть панель Smart-Phoenix:\n\n" + ex.Message,
                "Smart-Phoenix",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
        finally
        {
            _initializing = false;
        }
    }

    public void ShowWindow()
    {
        if (IsDisposed)
            return;

        if (!Visible)
            Show();

        if (WindowState == FormWindowState.Minimized)
            WindowState = FormWindowState.Normal;

        Activate();
    }
}
