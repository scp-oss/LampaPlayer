' Lampa -> VLC: tihiy zapusk open.ps1 bez okna konsoli
If WScript.Arguments.Count = 0 Then WScript.Quit
a = WScript.Arguments(0)
If InStr(a, """") > 0 Then WScript.Quit
d = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & d & "\open.ps1"" """ & a & """", 0, False
