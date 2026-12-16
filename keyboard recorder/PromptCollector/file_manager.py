from __future__ import annotations

import json
import os
import shutil
import threading
import uuid
from datetime import datetime
from pathlib import Path


class FileManager:
    def __init__(self, root: Path, config: dict):
        self.root = root
        self.config = config
        self.prompts = root / "prompts"
        self.archive = root / "archive"
        self.logs = root / "logs"
        self.responses = root / "responses"
        self.current = root / "current_prompt.md"
        self.recovery = root / "logs" / "capture.recovery.json"
        self._lock = threading.RLock()
        self.session_id: str | None = None
        self.session_path: Path | None = None
        self.append_base = ""
        for directory in (self.prompts, self.archive, self.logs, self.responses):
            directory.mkdir(parents=True, exist_ok=True)

    def _atomic_write(self, path: Path, text: str) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        temp = path.with_name(path.name + ".tmp")
        with temp.open("w", encoding="utf-8", newline="\n") as handle:
            handle.write(text)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temp, path)

    def start_session(self) -> str:
        with self._lock:
            timestamp = datetime.now()
            self.session_id = timestamp.strftime("%Y%m%d-%H%M%S") + "-" + uuid.uuid4().hex[:8]
            mode = self.config.get("session_mode", "separate")
            if mode == "separate":
                self.session_path = self.prompts / f"{self.session_id}.md"
            elif mode == "replace":
                self.session_path = self.current
            else:
                self.session_path = self.current
                if mode == "append" and self.current.exists():
                    try:
                        self.append_base = self.current.read_text(encoding="utf-8").rstrip()
                    except Exception:
                        self.append_base = ""
            self._write_recovery({"session_id": self.session_id, "mode": mode})
            return self.session_id

    def _write_recovery(self, data: dict) -> None:
        data["updated"] = datetime.now().isoformat(timespec="seconds")
        self._atomic_write(self.recovery, json.dumps(data, ensure_ascii=False, indent=2))

    def save_current(self, text: str) -> Path:
        with self._lock:
            mode = self.config.get("session_mode", "separate")
            header = f"# Prompt Capture\n\nSession: {self.session_id or 'unsaved'}\n\n"
            current_text = header + text
            mode = self.config.get("session_mode", "separate")
            if mode == "append":
                session_text = header + text
                current_text = (self.append_base.rstrip() + "\n\n---\n\n" + session_text).strip()
            self._atomic_write(self.current, current_text)
            if mode == "append" and self.current.exists():
                pass
            if mode == "separate" and self.session_path:
                self._atomic_write(self.session_path, current_text)
            elif mode == "replace" and self.session_path:
                self._atomic_write(self.session_path, current_text)
            elif mode == "append" and self.session_path:
                self._atomic_write(self.session_path, current_text)
            self._write_recovery({"session_id": self.session_id, "text": text})
            return self.current

    def finish_session(self, text: str) -> Path:
        with self._lock:
            if not self.session_id:
                return self.save_current(text)
            final = self.save_current(text)
            mode = self.config.get("session_mode", "separate")
            if mode == "separate" and self.session_path:
                archived = self.archive / self.session_path.name
                shutil.copy2(self.session_path, archived)
            elif mode in ("replace", "append"):
                archived = self.archive / f"{self.session_id}.md"
                shutil.copy2(self.current, archived)
            if self.recovery.exists():
                self.recovery.unlink()
            return final

    def recover(self) -> str:
        if not self.recovery.exists():
            return ""
        try:
            data = json.loads(self.recovery.read_text(encoding="utf-8"))
            return data.get("text", "")
        except Exception:
            return ""
