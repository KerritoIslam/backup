from __future__ import annotations

import subprocess
import ctypes


class NotificationManager:
    def notify(self, title: str, message: str) -> None:
        if ctypes.windll.shell32.IsUserAnAdmin() if hasattr(ctypes, "windll") else False:
            pass
