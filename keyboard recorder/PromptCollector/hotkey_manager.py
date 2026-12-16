class HotkeyManager:
    def __init__(self, app_controller):
        self.app = app_controller

    def dispatch(self, action: str, payload: dict) -> dict:
        dispatch = {
            "start": lambda: self.app.capture.start(),
            "stop": lambda: self.app.capture.stop(),
            "save": lambda: self.app.capture.save(),
            "submit": lambda: self.app.submit(),
            "clear": lambda: self.app.capture.clear(),
            "pause": lambda: self.app.capture.pause(),
            "resume": lambda: self.app.capture.resume(),
            "char": lambda: self.app.capture.collect_char(payload.get("text", "")),
            "key": lambda: self.app.capture.collect_key(payload.get("key", "")),
            "copy": lambda: self.app.capture.clipboard.capture_copy(payload.get("text", "")),
            "paste": lambda: self.app.capture.clipboard.capture_paste(payload.get("text", "")),
            "status": lambda: self.app.capture.status(),
        }
        handler = dispatch.get(action)
        return handler() if handler else {"ok": False, "error": "Unknown action"}
