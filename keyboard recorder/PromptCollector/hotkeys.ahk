#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

global MainExe := EnvGet("LOCALAPPDATA") . "\Programs\Python\Python314\pythonw.exe"
global MainScript := A_ScriptDir . "\main.py"
global CaptureActive := false
global CapturePaused := false
global IHook := ""
global NotificationsEnabled := true
global NotifyOnLaunch := false

ReadNotificationSettings() {
    global NotificationsEnabled, NotifyOnLaunch
    configPath := A_ScriptDir . "\config.json"
    if !FileExist(configPath)
        return
    configText := FileRead(configPath, "UTF-8")
    if RegExMatch(configText, '"notifications_enabled"\s*:\s*(true|false)', &enabledMatch)
        NotificationsEnabled := StrLower(enabledMatch[1]) = "true"
    if RegExMatch(configText, '"notify_on_launch"\s*:\s*(true|false)', &launchMatch)
        NotifyOnLaunch := StrLower(launchMatch[1]) = "true"
    for arg in A_Args {
        if (StrLower(arg) = "-silent" || StrLower(arg) = "/silent" || StrLower(arg) = "--silent")
            NotificationsEnabled := false
    }
}

ShowTrayTip(title, message) {
    global NotificationsEnabled, NotifyOnLaunch
    if NotificationsEnabled
        TrayTip title, message
}

ToggleNotifications(*) {
    global NotificationsEnabled
    NotificationsEnabled := !NotificationsEnabled
    configPath := A_ScriptDir . "\config.json"
    if FileExist(configPath) {
        configText := FileRead(configPath, "UTF-8")
        if InStr(configText, '"notifications_enabled"') {
            configText := RegExReplace(configText, '"notifications_enabled"\s*:\s*(true|false)', '"notifications_enabled": ' . (NotificationsEnabled ? "true" : "false"))
        }
        FileDelete(configPath)
        FileAppend(configText, configPath, "UTF-8")
    }
    A_TrayMenu.ToggleCheck("Notifications")
    if NotificationsEnabled
        ShowTrayTip("Notifications enabled", "PromptCollector will show status notifications.")
}

ReadNotificationSettings()

JsonEscape(text) {
    text := StrReplace(text, "\", "\\")
    text := StrReplace(text, '"', '\"')
    text := StrReplace(text, "`r", "\r")
    text := StrReplace(text, "`n", "\n")
    text := StrReplace(text, "`t", "\t")
    return text
}

PostAction(action, extra := "") {
    global
    body := '{"action":"' . JsonEscape(action) . '"'
    if extra != ""
        body .= "," . extra
    body .= "}"
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("POST", "http://127.0.0.1:47691", false)
        req.SetRequestHeader("Content-Type", "application/json")
        req.Send(body)
        return req.ResponseText
    } catch {
        ShowTrayTip "PromptCollector is not running", "Could not reach the local controller."
        A_IconTip := "PromptCollector - controller unavailable"
        return ""
    }
}

StartController(*) {
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("GET", "http://127.0.0.1:47691/status", false)
        req.SetTimeouts(250, 250, 250, 250)
        req.Send()
        return
    } catch {
    }
    try {
        Run '"' . MainExe . '" "' . MainScript . '"', A_ScriptDir, "Hide"
    } catch {
        for pyExe in ["pythonw.exe", "pyw.exe"] {
            try {
                Run '"' . pyExe . '" "' . MainScript . '"', A_ScriptDir, "Hide"
                break
            }
        }
    }
}

IsSensitive() {
    global
    exe := StrLower(WinGetProcessName("A"))
    title := StrLower(WinGetTitle("A"))
    for name in ["credentialui.exe", "lockapp.exe", "logonui.exe"]
        if (exe = name)
            return true
    for term in ["password", "credential", "sign in", "login"]
        if (InStr(title, term))
            return true
    return false
}

OnChar(ih, text) {
    if !CaptureActive || CapturePaused || IsSensitive()
        return
    PostAction("char", '"text":"' . JsonEscape(text) . '"')
}

OnKeyDown(ih, vk, sc) {
    if !CaptureActive || CapturePaused || IsSensitive()
        return
    key := GetKeyName(Format("vk{:x}", vk))
    if key = ""
        return
    mapping := Map("Backspace","Backspace", "Delete","Delete", "Enter","Enter",
        "Left","Left", "Right","Right", "Up","Up", "Down","Down",
        "Home","Home", "End","End")
    if mapping.Has(key)
        PostAction("key", '"key":"' . key . '"')
}

StartHook() {
    global
    if IHook = ""
        IHook := InputHook("V")
    IHook.KeyOpt("{All}", "N")
    IHook.OnChar := OnChar
    IHook.OnKeyDown := OnKeyDown
    IHook.Start()
}

StopHook() {
    global
    if IHook != ""
        IHook.Stop()
}

StartCapture(*) {
    global CaptureActive
    if CaptureActive
        return
    CaptureActive := true
    CapturePaused := false
    result := PostAction("start")
    if result != "" {
        StartHook()
        A_IconTip := "PromptCollector - capture active"
        ShowTrayTip "Capture active", "Typed text is now being collected."
    } else {
        CaptureActive := false
    }
}

StopCapture(*) {
    global CaptureActive
    if !CaptureActive
        return
    StopHook()
    CaptureActive := false
    CapturePaused := false
    PostAction("stop")
    A_IconTip := "PromptCollector - capture stopped"
    ShowTrayTip "Capture stopped", "The prompt buffer was saved."
}

PauseCapture(*) {
    global CaptureActive, CapturePaused
    if !CaptureActive || CapturePaused
        return
    CapturePaused := true
    PostAction("pause")
    StopHook()
    A_IconTip := "PromptCollector - paused"
    ShowTrayTip "Capture paused", "Typing is no longer being collected."
}

ResumeCapture(*) {
    global CaptureActive, CapturePaused
    if !CaptureActive || !CapturePaused
        return
    CapturePaused := false
    PostAction("resume")
    StartHook()
    A_IconTip := "PromptCollector - capture active"
    ShowTrayTip "Capture resumed", "Typed text is being collected."
}

SavePrompt(*) {
    result := PostAction("save")
    ShowTrayTip "Prompt saved", "The current prompt was saved locally."
}

SubmitPrompt(*) {
    if CaptureActive
        PostAction("save")
    response := PostAction("submit")
    if InStr(response, '"ok":true') || InStr(response, '"started":true')
        ShowTrayTip "OpenCode submission started", "The response will be saved in the responses folder."
    else if InStr(response, "prompt buffer is empty")
        ShowTrayTip "Prompt is empty", "Type or paste text after starting capture, then submit again."
    else
        ShowTrayTip "Submission not started", "Check the controller status and prompt buffer."
}

ClearPrompt(*) {
    if MsgBox("Clear the current collected prompt buffer?", "PromptCollector", "YesNo Icon?") = "Yes" {
        PostAction("clear")
        ShowTrayTip "Buffer cleared", "The current prompt buffer is empty."
    }
}

RunWifiAction(action) {
    global
    wifiScript := A_ScriptDir . "\wifi_toggle.ps1"
    statusFile := A_ScriptDir . "\logs\wifi_toggle.status"
    taskName := "PromptCollectorWiFi" . action
    setupScript := A_ScriptDir . "\setup_wifi_tasks.ps1"

    taskExitCode := 1
    try {
        taskExitCode := RunWait('schtasks.exe /query /tn "' . taskName . '"', A_ScriptDir, "Hide")
    } catch {
    }

    if taskExitCode != 0 {
        try {
            RunWait '*RunAs powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' . setupScript . '"', A_ScriptDir, "Hide"
        } catch {
            ShowTrayTip "Wi-Fi setup cancelled", "Administrator approval is required once to register the Wi-Fi hotkeys."
            return
        }
    }

    try {
        if FileExist(statusFile)
            FileDelete(statusFile)
        taskExitCode := RunWait('schtasks.exe /run /tn "' . taskName . '"', A_ScriptDir, "Hide")
        if taskExitCode != 0 {
            ShowTrayTip "Wi-Fi action failed", "Windows could not start the Wi-Fi scheduled task."
            return
        }

        deadline := A_TickCount + 120000
        while !FileExist(statusFile) && A_TickCount < deadline
            Sleep 200

        if FileExist(statusFile) {
            status := FileRead(statusFile, "UTF-8")
            if InStr(status, "disabled")
                ShowTrayTip "Wi-Fi off", "The wireless adapter was disabled."
            else if InStr(status, "connected")
                ShowTrayTip "Wi-Fi on", status
            else
                ShowTrayTip "Wi-Fi status", status
        } else {
            ShowTrayTip "Wi-Fi action failed", "No status was returned by the Wi-Fi helper."
        }
    } catch {
        ShowTrayTip "Wi-Fi action cancelled", "Administrator approval is required to change the wireless adapter."
    }
}

WifiOff(*) {
    RunWifiAction("Off")
}

WifiOn(*) {
    RunWifiAction("On")
}

CopyCapture(*) {
    Send "^c"
    SetTimer ReadCopiedText, -100
}

ReadCopiedText() {
    if CaptureActive && !CapturePaused && !IsSensitive() {
        text := A_Clipboard
        if text != ""
            PostAction("copy", '"text":"' . JsonEscape(text) . '"')
    }
}

PasteCapture(*) {
    text := A_Clipboard
    Send "^v"
    SetTimer ReadPastedText, -100
}

ReadPastedText() {
    if CaptureActive && !CapturePaused && !IsSensitive() {
        text := A_Clipboard
        if text != ""
            PostAction("paste", '"text":"' . JsonEscape(text) . '"')
    }
}

PollStatus() {
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("GET", "http://127.0.0.1:47691/status", false)
        req.Send()
        response := req.ResponseText
        if InStr(response, '"active":true') {
            global CaptureActive
            CaptureActive := true
            A_IconTip := "PromptCollector - capture active"
        }
        if InStr(response, '"paused":true') {
            global CapturePaused
            CapturePaused := true
            A_IconTip := "PromptCollector - capture paused"
        }
    }
}

$^c::CopyCapture()
$^v::PasteCapture()

^!r::StartCapture()
^!x::StopCapture()
^!s::SavePrompt()
^!Enter::SubmitPrompt()
^!c::ClearPrompt()
^!p::PauseCapture()
^!q::ResumeCapture()
^!o::WifiOff()
^!i::WifiOn()

A_TrayMenu.Delete()
A_TrayMenu.Add("Start Capture", StartCapture)
A_TrayMenu.Add("Stop Capture", StopCapture)
A_TrayMenu.Add("Pause Capture", PauseCapture)
A_TrayMenu.Add("Resume Capture", ResumeCapture)
A_TrayMenu.Add("Save Prompt", SavePrompt)
A_TrayMenu.Add("Submit Prompt", SubmitPrompt)
A_TrayMenu.Add("Clear Buffer", ClearPrompt)
A_TrayMenu.Add("Turn Wi-Fi Off", WifiOff)
A_TrayMenu.Add("Turn Wi-Fi On", WifiOn)
A_TrayMenu.Add("Notifications", ToggleNotifications)
if NotificationsEnabled
    A_TrayMenu.Check("Notifications")
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())
A_TrayMenu.Default := "Start Capture"
Try {
    A_IconTip := "PromptCollector"
}
StartController()
SetTimer PollStatus, 1000
if NotifyOnLaunch && NotificationsEnabled
    ShowTrayTip "PromptCollector started", "Local capture controller is ready."

OnExit(*) {
    StopHook()
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.Open("GET", "http://127.0.0.1:47691/shutdown", false)
        req.Send()
    }
}
