from __future__ import annotations

import threading


class ClipboardCapture:
    def __init__(self, manager, enabled: bool = True):
        self.manager = manager
        self.enabled = enabled
        self._lock = threading.RLock()
        self.last_copied = ""
        self.last_pasted = ""
        self.deduplicate = True

    def capture(self, text: str) -> bool:
        with self._lock:
            if not self.enabled or not text:
                return False
            if len(text) > 5 * 1024 * 1024:
                text = text[:5 * 1024 * 1024]
            if self.deduplicate and text == self.last_copied:
                self.last_pasted = text
                return False
            self.last_copied = text
            return self.manager.append_text(text)

    def capture_copy(self, text: str) -> bool:
        with self._lock:
            if not self.enabled or not text:
                return False
            if len(text) > 5 * 1024 * 1024:
                text = text[:5 * 1024 * 1024]
            self.last_copied = text
            self.last_pasted = ""
            return self.manager.append_text(text)

    def capture_paste(self, text: str) -> bool:
        with self._lock:
            if not self.enabled or not text:
                return False
            if self.deduplicate and text == self.last_pasted:
                return False
            self.last_pasted = text
            if self.deduplicate and text == self.last_copied:
                return False
            return self.manager.append_text(text)
