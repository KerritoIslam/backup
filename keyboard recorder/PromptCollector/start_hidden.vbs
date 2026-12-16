Set shell = CreateObject("WScript.Shell")
root = Replace(WScript.ScriptFullName, "\start_hidden.vbs", "")
pythonExe = shell.ExpandEnvironmentStrings("%LOCALAPPDATA%\Programs\Python\Python314\pythonw.exe")
shell.Run Chr(34) & pythonExe & Chr(34) & " " & Chr(34) & root & "\main.py" & Chr(34), 0, False
shell.Run Chr(34) & "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" & Chr(34) & " " & Chr(34) & root & "\hotkeys.ahk" & Chr(34) & " -Silent", 0, False
