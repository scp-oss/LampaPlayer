// Lampa Player: обработчик ссылок lampavlc:// (вместо wscript + launcher.vbs).
// Сам ничего не разбирает и путь к программе из ссылки не берёт: передаёт ссылку в open.ps1 рядом с собой
// (там список разрешённых плееров и проверка адресов http/https).
//   LampaPlayer.exe "lampavlc://open?..."   — открыть видео в выбранном плеере
//   LampaPlayer.exe /register               — зарегистрировать lampavlc:// для текущего пользователя
//   LampaPlayer.exe /uninstall              — убрать регистрацию (и запустить uninstall.exe, если есть)
using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;
using Microsoft.Win32;

static class Program
{
    const string Key = @"Software\Classes\lampavlc";

    [STAThread]
    static int Main(string[] args)
    {
        string dir = Path.GetDirectoryName(Application.ExecutablePath);
        string a = args.Length > 0 ? args[0].Trim() : "";
        if (a.Equals("/register", StringComparison.OrdinalIgnoreCase)) return Register(dir);
        if (a.Equals("/uninstall", StringComparison.OrdinalIgnoreCase)) return Unregister(dir);
        if (!a.StartsWith("lampavlc://", StringComparison.OrdinalIgnoreCase) || a.IndexOf('"') >= 0 || a.Length > 32000)
        {
            MessageBox.Show("Lampa Player открывает видео из Lampa во внешнем плеере.\n\n" +
                "Выберите плеер в Lampa: Настройки → Плеер → «Тип плеера (Windows)».\n\n" +
                "Ключи: /register — зарегистрировать ссылки lampavlc://, /uninstall — удалить регистрацию.",
                "Lampa Player", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return 0;
        }
        string ps1 = Path.Combine(dir, "open.ps1");
        if (!File.Exists(ps1)) { MessageBox.Show("Не найден " + ps1 + ". Переустановите Lampa Player.", "Lampa Player", MessageBoxButtons.OK, MessageBoxIcon.Error); return 1; }
        var psi = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"),
            "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \"" + ps1 + "\" \"" + a + "\"")
        { UseShellExecute = false, CreateNoWindow = true, WindowStyle = ProcessWindowStyle.Hidden, WorkingDirectory = dir };
        try { Process.Start(psi); return 0; }
        catch (Exception e) { MessageBox.Show("Не удалось запустить PowerShell: " + e.Message, "Lampa Player", MessageBoxButtons.OK, MessageBoxIcon.Error); return 1; }
    }

    static int Register(string dir)
    {
        string exe = Application.ExecutablePath;
        using (var k = Registry.CurrentUser.CreateSubKey(Key))
        {
            k.SetValue("", "URL:Lampa Player"); k.SetValue("URL Protocol", "");
            using (var i = k.CreateSubKey("DefaultIcon")) i.SetValue("", "\"" + exe + "\",0");
            using (var c = k.CreateSubKey(@"shell\open\command")) c.SetValue("", "\"" + exe + "\" \"%1\"");
        }
        return 0;
    }

    static int Unregister(string dir)
    {
        string un = Path.Combine(dir, "uninstall.exe");
        if (File.Exists(un)) { Process.Start(un); return 0; }   // установлен установщиком — полное удаление
        try { Registry.CurrentUser.DeleteSubKeyTree(Key); } catch (ArgumentException) { }
        MessageBox.Show("Ссылки lampavlc:// удалены. Плагин удалите в Lampa (Настройки → Расширения).", "Lampa Player", MessageBoxButtons.OK, MessageBoxIcon.Information);
        return 0;
    }
}
