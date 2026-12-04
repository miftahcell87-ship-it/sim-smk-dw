using System;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Windows.Forms;

namespace SmkDharmaWanitaKromengan
{
    public class Program
    {
        [STAThread]
        public static void Main(string[] args)
        {
            try
            {
                // Auto-detect: prioritize local Docker portal (http://localhost:3300), fallback to Cloudflare Tunnel (https://smk.wifiku.site)
                string targetUrl = "https://smk.wifiku.site";
                try
                {
                    var req = (HttpWebRequest)WebRequest.Create("http://localhost:3300/api/health");
                    req.Timeout = 1500;
                    using (var resp = (HttpWebResponse)req.GetResponse())
                    {
                        if (resp.StatusCode == HttpStatusCode.OK)
                        {
                            targetUrl = "http://localhost:3300";
                        }
                    }
                }
                catch
                {
                    targetUrl = "https://smk.wifiku.site";
                }

                string appData = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SMK_Dharma_Wanita_Kromengan");

                if (!Directory.Exists(appData))
                {
                    Directory.CreateDirectory(appData);
                }

                // Cari path Edge atau Chrome untuk Native App Mode (Window mandiri tanpa address bar/tab)
                string edgePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Microsoft\Edge\Application\msedge.exe");
                if (!File.Exists(edgePath))
                {
                    edgePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Microsoft\Edge\Application\msedge.exe");
                }

                if (File.Exists(edgePath))
                {
                    ProcessStartInfo psi = new ProcessStartInfo
                    {
                        FileName = edgePath,
                        Arguments = string.Format("--app=\"{0}\" --user-data-dir=\"{1}\" --window-size=1440,900 --start-maximized --app-id=\"smk_dw_kromengan\"", targetUrl, appData),
                        UseShellExecute = true
                    };
                    Process.Start(psi);
                    return;
                }

                // Cek Google Chrome jika Edge tidak ada
                string chromePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Google\Chrome\Application\chrome.exe");
                if (!File.Exists(chromePath))
                {
                    chromePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Google\Chrome\Application\chrome.exe");
                }

                if (File.Exists(chromePath))
                {
                    ProcessStartInfo psi = new ProcessStartInfo
                    {
                        FileName = chromePath,
                        Arguments = string.Format("--app=\"{0}\" --user-data-dir=\"{1}\" --window-size=1440,900 --start-maximized --app-id=\"smk_dw_kromengan\"", targetUrl, appData),
                        UseShellExecute = true
                    };
                    Process.Start(psi);
                    return;
                }

                // Fallback default browser
                Process.Start(new ProcessStartInfo
                {
                    FileName = targetUrl,
                    UseShellExecute = true
                });
            }
            catch (Exception ex)
            {
                MessageBox.Show("Gagal membuka SMK Dharma Wanita Kromengan Desktop: " + ex.Message, "SMK Dharma Wanita Kromengan", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
