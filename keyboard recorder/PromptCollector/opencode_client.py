from __future__ import annotations

import os
import subprocess
import threading
from datetime import datetime
from pathlib import Path


class OpenCodeClient:
    def __init__(self, root: Path, config: dict):
        self.root = root
        self.config = config
        self.lock = threading.Lock()
        self.busy = False
        self.last_error = ""
        self._lock_owned = False
        self.responses = root / "responses"
        self.responses.mkdir(parents=True, exist_ok=True)

    def detect_executable(self) -> str:
        configured = str(self.config.get("executable", "")).strip()
        if configured:
            if configured.lower().endswith(".cmd"):
                configured_path = Path(configured)
                executable_candidate = configured_path.parent / "node_modules" / "@opencode" / "cli" / "bin" / "opencode.exe"
                if executable_candidate.exists():
                    return str(executable_candidate)
            return configured
        candidates = [
            Path(os.path.expandvars(r"%APPDATA%\npm\node_modules\@opencode\cli\bin\opencode.exe")),
            Path(os.path.expandvars(r"%APPDATA%\npm\opencode.cmd")),
            Path(os.path.expandvars(r"%LOCALAPPDATA%\Microsoft\WinGet\Links\opencode.exe")),
        ]
        for candidate in candidates:
            if candidate.exists():
                return str(candidate)
        return "opencode"

    def list_models(self) -> list[str]:
        executable = self.detect_executable()
        try:
            if executable.lower().endswith(".cmd"):
                cmd = [
                    os.environ.get("COMSPEC", "cmd.exe"),
                    "/d",
                    "/s",
                    "/c",
                    subprocess.list2cmdline([executable, "models"]),
                ]
            else:
                cmd = [executable, "models"]
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=30,
                stdin=subprocess.DEVNULL,
                creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
                check=False,
            )
            if result.returncode != 0:
                self.last_error = result.stderr.strip() or f"OpenCode exited {result.returncode}"
                return []
            return [line.strip() for line in result.stdout.splitlines() if "/" in line.strip()]
        except Exception as exc:
            self.last_error = str(exc)
            return []

    def validate_free_model(self, model: str) -> tuple[bool, str]:
        if not model:
            return False, "No model selected"
        models = self.list_models()
        if model not in models:
            return False, f"Model is not available: {model}"
        lowered = model.lower()
        if "free" not in lowered:
            return False, f"Refusing to use a model not explicitly marked free: {model}"
        return True, ""

    def submit_file(self, prompt_file: Path, prompt_text: str | None = None) -> dict:
        if not self.lock.acquire(blocking=False):
            return {"ok": False, "error": "An OpenCode submission is already running"}
        self.busy = True
        self._lock_owned = True
        thread = threading.Thread(target=self._run, args=(prompt_file, prompt_text), daemon=True)
        thread.start()
        return {"ok": True, "started": True}

    def _run(self, prompt_file: Path, prompt_text: str | None = None) -> None:
        model = str(self.config.get("selected_model", "")).strip()
        valid, reason = self.validate_free_model(model)
        if not valid:
            self.last_error = reason
            self.busy = False
            if self._lock_owned:
                self._lock_owned = False
                self.lock.release()
            return
        executable = self.detect_executable()
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        response_file = self.responses / f"response-{timestamp}.txt"
        append = bool(self.config.get("append_responses", False))
        if append:
            response_file = self.responses / "responses.txt"
        if prompt_text is None:
            prompt_text = prompt_file.read_text(encoding="utf-8")
            marker = "\n\nSession:"
            if prompt_text.startswith("# Prompt Capture") and marker in prompt_text:
                prompt_text = prompt_text.split(marker, 1)[1]
                prompt_text = prompt_text.split("\n\n", 1)[1] if "\n\n" in prompt_text else ""
        if not prompt_text.strip():
            self.last_error = "The prompt message is empty"
            self.busy = False
            if self._lock_owned:
                self._lock_owned = False
                self.lock.release()
            return
        args = ["run", "--standalone", "--model", model, "--format", "default", "--file", str(prompt_file), prompt_text]
        try:
            if executable.lower().endswith(".cmd"):
                cmd = [
                    os.environ.get("COMSPEC", "cmd.exe"),
                    "/d",
                    "/s",
                    "/c",
                    subprocess.list2cmdline([executable] + args),
                ]
            else:
                cmd = [executable] + args
            result = subprocess.run(
                cmd,
                cwd=str(self.root),
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=int(self.config.get("timeout_seconds", 180)),
                stdin=subprocess.DEVNULL,
                creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0),
                check=False,
            )
            output = result.stdout
            if result.stderr:
                output += "\n\n[stderr]\n" + result.stderr
            if append:
                with response_file.open("a", encoding="utf-8", newline="\n") as handle:
                    handle.write(f"\n\n# {datetime.now().isoformat(timespec='seconds')} - {model}\n\n")
                    handle.write(output)
            else:
                with response_file.open("w", encoding="utf-8", newline="\n") as handle:
                    handle.write(output)
            self.last_error = "" if result.returncode == 0 else f"OpenCode exited {result.returncode}"
        except subprocess.TimeoutExpired:
            self.last_error = "OpenCode timed out"
        except Exception as exc:
            self.last_error = str(exc)
        finally:
            self.busy = False
            if self._lock_owned:
                self._lock_owned = False
                self.lock.release()

    def status(self) -> dict:
        return {"busy": self.busy, "last_error": self.last_error}
