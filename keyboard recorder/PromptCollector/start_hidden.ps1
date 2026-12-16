$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Start-Process -FilePath "$env:LOCALAPPDATA\Programs\Python\Python314\pythonw.exe" -ArgumentList "`"$root\main.py`"" -WindowStyle Hidden
Start-Process -FilePath "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" -ArgumentList "`"$root\hotkeys.ahk`" -Silent" -WindowStyle Hidden
