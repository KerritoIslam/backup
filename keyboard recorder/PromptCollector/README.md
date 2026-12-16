# PromptCollector

PromptCollector is a Windows-only, local-first prompt capture utility built from AutoHotkey v2 and Python 3. It collects text only after an explicit capture session starts and sends text to OpenCode only after Ctrl+Alt+Enter is pressed.

## Requirements

- Windows 11
- AutoHotkey v2.0 (detected at `C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe`)
- Python 3 (detected: Python 3.14)
- OpenCode CLI (detected: v2.1.4)

OpenCode is optional for local capture. If unavailable, install it, add it to PATH, and set `opencode.executable` in `config.json`.

OpenCode submissions use the native `opencode.exe` launcher when available. If only `opencode.cmd` is configured, PromptCollector translates that path to the npm-installed native executable. This avoids `.cmd` argument splitting in folders containing spaces.

## Install and start

1. Open PowerShell in this folder.
2. Run `.\install.ps1`.
3. Run `.\start_hidden.vbs` to start without a visible terminal or window.
4. Use the tray icon or global hotkeys.

### Notifications

Set `notifications_enabled` to `false` in `config.json` to disable all status toasts. Set `notify_on_launch` to `true` to show a single ready notification when `hotkeys.ahk` starts directly.

The provided hidden launchers start with `-Silent`, so they do not display notifications at launch. The tray menu contains a **Notifications** toggle that persists the setting to `config.json`.

No third-party Python packages are required.

## Default hotkeys

| Hotkey | Action |
|---|---|
| Ctrl+Alt+R | Start capture |
| Ctrl+Alt+X | Stop capture |
| Ctrl+Alt+S | Save current buffer |
| Ctrl+Alt+Enter | Submit saved prompt through OpenCode |
| Ctrl+Alt+C | Clear buffer after confirmation |
| Ctrl+Alt+P | Pause capture |
| Ctrl+Alt+Q | Resume capture |
| Ctrl+Alt+O | Turn Wi-Fi off |
| Ctrl+Alt+I | Turn Wi-Fi on and connect to "Access denied" |

The hotkeys are configured through `hotkeys.ahk`. Be careful to avoid application-specific shortcuts.

### Wi-Fi administrator approval

The Wi-Fi hotkeys use dedicated Windows Scheduled Tasks. Run `install.ps1` once and approve the administrator prompt; the tasks are then registered for elevated, prompt-free use. If the tasks are not registered yet, pressing Ctrl+Alt+O or Ctrl+Alt+I prompts once to create them, then subsequent presses do not show UAC prompts.

## Capture behavior

- Capture is inactive by default.
- Text is captured through AutoHotkey's InputHook and sent to the local Python controller.
- Normal typing, Ctrl+C, and Ctrl+V remain active. Ctrl+C and Ctrl+V are passed through normally.
- Backspace, Delete, Enter, arrow, Home, and End update the intended text buffer.
- Copy and paste are deduplicated while the capture session is active.
- Clipboard contents are never modified.
- Collection is skipped when the foreground executable or window title matches sensitive configuration entries.
- Password-field detection is limited by Windows UI APIs; sensitive processes and window title terms are conservative exclusions, not a security guarantee.
- Never start capture while entering credentials, recovery codes, API keys, tokens, or private authentication data.

## Files

- `current_prompt.md`: latest atomic crash-recovery and explicit-save copy
- `prompts/`: separate prompt sessions
- `archive/`: archived stopped sessions
- `responses/`: separate or appended OpenCode responses
- `logs/capture.recovery.json`: crash-recovery snapshot
- `logs/prompt_collector.log`: operational log, with no prompt or credential content

The session mode is configured by `session_mode`:

- `separate`: create a timestamped prompt for every session
- `replace`: replace the current prompt
- `append`: append each session to `current_prompt.md`

Periodic saves run every `periodic_save_seconds` while capture is active.

## Transformations

Edit `rules.json` or `config.json`. Example:

```json
{
  "ignored_tokens": ["back"],
  "replacements": {
    "num2": "back"
  },
  "case_sensitive": false,
  "whole_word_matching": true
}
```

For `Please go num2 and check back.`, the result is `Please go back and check.`.

Replacement objects can disable individual rules:

```json
"replacements": {
  "old": {"enabled": false, "from": "old", "to": "new"}
}
```

Rules are applied deterministically: ignored terms are processed before replacements, longest replacements are prioritized, and whole-word matching prevents accidental word fragments.

## OpenCode models

Run:

```powershell
opencode models
```

Select only a model explicitly marked free. This installation lists:

- `opencode/beam-free`
- `opencode/big-pickle`
- `opencode/deepseek-v4.1-flash-free`
- and other entries with `free` in the model ID

Set `opencode.selected_model` in `config.json`, for example:

```json
"selected_model": "opencode/beam-free"
```

The client verifies the model against `opencode models` before execution. It refuses any selected model that is absent or whose model ID does not contain `free`. This is a local safeguard based on the model names returned by the installed CLI; provider pricing or licensing can change, so review the model list whenever providers change.

Tested CLI syntax:

```text
opencode run --standalone --model provider/model --format default --file <prompt-file> "<prompt text>"
```

Only the Ctrl+Alt+Enter submission action or tray Submit action starts OpenCode. Responses are written under `responses/`. API keys and credentials are not added to source or logs.

## Automatic startup

Automatic startup is disabled by default. Enable it deliberately through the Windows Task Scheduler or registry. A PowerShell Task Scheduler example is intentionally not included as a one-click installer because startup permissions vary. `automatic_startup` is reserved in configuration and does not modify Windows settings.

## Stop

- Use the tray **Exit** action, or
- Run `.\stop.ps1`.

The application exits without leaving a foreground console.

## Testing

```powershell
python -m unittest discover -s tests -p "test_*.py" -v
```

The suite mocks OpenCode and never makes external API calls. It covers text collection, Enter/Backspace/Delete behavior, ignored tokens, replacement rules, case sensitivity, whole words, clipboard behavior, persistence, recovery, timeout handling, model policy, and concurrent saves/submissions.

## Troubleshooting capture that appears empty

1. Start capture with Ctrl+Alt+R once. Stop it with a separate Ctrl+Alt+X press.
2. Look for the tray tooltip to indicate `capture active`.
3. Type in the target application, or copy/paste text while the session is active.
4. Press Ctrl+Alt+S and open `current_prompt.md`. Text must appear below the session header.
5. Do not press Ctrl+Alt+Enter until text is visible in `current_prompt.md`.
6. `submit ok=False` means the Python controller found no transformed text. It does not mean a model or API response was produced.
7. Open `logs/prompt_collector.log` for controller action history. Prompt contents are not written to this log.

Starting capture while it is already active has no effect, stopping it is a separate action, and submission is rejected explicitly when the transformed prompt is empty.
