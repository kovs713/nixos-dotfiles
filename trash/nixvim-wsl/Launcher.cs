using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
[assembly: AssemblyTitle("Nixvim WSL")]
[assembly: AssemblyProduct("Nixvim WSL")]
class Launcher {
 static string Quote(string value) { return "\"" + value.Replace("\"", "\\\"") + "\""; }
 [STAThread] static void Main(string[] args) {
  var p = new ProcessStartInfo(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Neovide\neovide.exe"));
  p.UseShellExecute = false;
  p.WorkingDirectory = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
  p.EnvironmentVariables["NEOVIDE_CONFIG"] = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), @"neovide\config.toml");

  p.EnvironmentVariables["PATH"] = Environment.GetFolderPath(Environment.SpecialFolder.System) + ";" + p.EnvironmentVariables["PATH"];
  p.Arguments = "--wsl";
  foreach (var a in args) p.Arguments += " " + Quote(a);
  Process.Start(p);
 }
}
