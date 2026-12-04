using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

namespace SimSmkSas
{
    public class Program
    {
        [STAThread]
        public static void Main(string[] args)
        {
            try
            {
                string targetUrl = "https://smk.wifiku.site";
                string appData = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SIM_SMK_SAS");

                if (!Directory.Exists(appData))
                {
                    Directory.CreateDirectory(appData);
                }

                // Cari path Edge atau Chrome untuk App Mode (Window mandiri tanpa tab/address bar)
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
                        Arguments = string.Format("--app=\"{0}\" --user-data-dir=\"{1}\" --window-size=1440,900 --start-maximized --app-id=\"sim_smk_sas\"", targetUrl, appData),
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
                        Arguments = string.Format("--app=\"{0}\" --user-data-dir=\"{1}\" --window-size=1440,900 --start-maximized --app-id=\"sim_smk_sas\"", targetUrl, appData),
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
                MessageBox.Show("Gagal membuka SIM-SMK SAS Desktop: " + ex.Message, "SIM-SMK SAS", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}
