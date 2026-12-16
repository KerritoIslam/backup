from __future__ import annotations

import threading
from typing import Iterable

from clipboard_capture import ClipboardCapture
from keyboard_capture import KeyboardCapture


class CaptureManager:
    def __init__(self, transformer, file_manager, config: dict):
        self.transformer = transformer
        self.files = file_manager
        self.config = config
        self._lock = threading.RLock()
        self._chars: list[str] = []
        self._cursor = 0
        self.active = False
        self.paused = False
        self.session_id: str | None = None
        self.keyboard = KeyboardCapture(self)
        self.clipboard = ClipboardCapture(self, bool(config.get("clipboard_capture", True)))

    @property
    def raw_text(self) -> str:
        with self._lock:
            return "".join(self._chars)

    def start(self) -> dict:
        with self._lock:
            if self.active and not self.paused:
                text = "".join(self._chars)
                session_id = self.session_id
                already_active = True
            else:
                already_active = False
        if already_active:
            self.save()
            return {"ok": True, "active": True, "paused": False, "idempotent": True}
        with self._lock:
            self.active = True
            self.paused = False
            self._chars = []
            self._cursor = 0
            self.session_id = self.files.start_session()
        self.save()
        return {"ok": True, "active": True, "paused": False}

    def stop(self) -> dict:
        with self._lock:
            self.active = False
            self.paused = False
        result = self.save()
        self.files.finish_session(self.raw_text)
        return result

    def pause(self) -> dict:
        with self._lock:
            self.paused = True
        self.save()
        return {"ok": True, "active": self.active, "paused": True}

    def resume(self) -> dict:
        with self._lock:
            if self.active:
                self.paused = False
        return {"ok": True, "active": self.active, "paused": self.paused}

    def clear(self) -> dict:
        with self._lock:
            self._chars = []
            self._cursor = 0
        self.save()
        return {"ok": True}

    def collect_char(self, text: str) -> bool:
        if not text:
            return False
        with self._lock:
            if not self.active or self.paused:
                return False
            if len(text) > 1000:
                text = text[:1000]
            self._chars[self._cursor:self._cursor] = list(text)
            self._cursor += len(text)
        return True

    def collect_key(self, key: str) -> bool:
        with self._lock:
            if not self.active or self.paused:
                return False
            if key == "Backspace":
                if self._cursor > 0:
                    del self._chars[self._cursor - 1]
                    self._cursor -= 1
            elif key == "Delete":
                if self._cursor < len(self._chars):
                    del self._chars[self._cursor]
            elif key == "Enter":
                self._chars[self._cursor:self._cursor] = ["\n"]
                self._cursor += 1
            elif key == "Left":
                self._cursor = max(0, self._cursor - 1)
            elif key == "Right":
                self._cursor = min(len(self._chars), self._cursor + 1)
            elif key == "Home":
                self._cursor = 0
            elif key == "End":
                self._cursor = len(self._chars)
            else:
                return False
        return True

    def collect_clipboard(self, text: str) -> bool:
        if not self.active or self.paused:
            return False
        return self.clipboard.capture(text)

    def append_text(self, text: str) -> bool:
        if not text:
            return False
        with self._lock:
            if not self.active or self.paused:
                return False
            if len(text) > 5 * 1024 * 1024:
                text = text[:5 * 1024 * 1024]
            self._chars[self._cursor:self._cursor] = list(text)
            self._cursor += len(text)
        return True

    def transformed_text(self) -> str:
        with self._lock:
            raw = "".join(self._chars)
        return self.transformer.transform(raw)

    def save(self) -> dict:
        text = self.transformed_text()
        path = self.files.save_current(text)
        return {"ok": True, "path": str(path), "active": self.active, "paused": self.paused}

    def status(self) -> dict:
        with self._lock:
            return {
                "ok": True,
                "active": self.active,
                "paused": self.paused,
                "characters": len(self._chars),
            }
