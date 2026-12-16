from __future__ import annotations

import json
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from capture_manager import CaptureManager
from file_manager import FileManager
from hotkey_manager import HotkeyManager
from opencode_client import OpenCodeClient
from rule_manager import RuleManager
from text_transformer import TextTransformer


class ApplicationController:
    def __init__(self, root: Path, config: dict):
        self.root = root
        self.config = config
        self.logs = root / "logs"
        self.logs.mkdir(parents=True, exist_ok=True)
        rules = RuleManager(root).config
        transformer = TextTransformer(config, rules)
        self.files = FileManager(root, config)
        self.capture = CaptureManager(transformer, self.files, config)
        self.capture.clipboard.deduplicate = bool(config.get("deduplicate_paste", True))
        opencode_config = dict(config)
        opencode_config.update(config.get("opencode", {}))
        opencode_config["append_responses"] = opencode_config.get("append_responses", False)
        opencode_config["selected_model"] = opencode_config.get("selected_model", "")
        opencode_config["timeout_seconds"] = opencode_config.get("timeout_seconds", 180)
        self.opencode = OpenCodeClient(root, opencode_config)
        self.hotkeys = HotkeyManager(self)
        self._stop = threading.Event()

    def submit(self) -> dict:
        save = self.capture.save()
        prompt_file = Path(save["path"])
        prompt_text = self.capture.transformed_text()
        if not prompt_text.strip():
            return {"ok": False, "error": "The prompt buffer is empty"}
        if not prompt_file.exists():
            return {"ok": False, "error": "The saved prompt file is unavailable"}
        return self.opencode.submit_file(prompt_file, prompt_text)

    def log(self, message: str) -> None:
        timestamp = time.strftime("%Y-%m-%d %H:%M:%S")
        with (self.logs / "prompt_collector.log").open("a", encoding="utf-8") as handle:
            handle.write(f"[{timestamp}] {message}\n")

    def run(self) -> int:
        controller = self
        interval = int(self.config.get("periodic_save_seconds", 30))

        def periodic_save() -> None:
            while not self._stop.is_set():
                time.sleep(max(5, interval))
                if self.capture.active and not self.capture.paused:
                    self.capture.save()

        threading.Thread(target=periodic_save, daemon=True).start()

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self):
                try:
                    length = int(self.headers.get("Content-Length", "0"))
                    body = json.loads(self.rfile.read(length).decode("utf-8") or "{}")
                except Exception:
                    body = {}
                action = body.pop("action", "")
                result = controller.hotkeys.dispatch(action, body)
                if action:
                    controller.log(f"action={action} ok={bool(result.get('ok'))}")
                payload = json.dumps(result, ensure_ascii=False).encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(payload)))
                self.end_headers()
                self.wfile.write(payload)

            def do_GET(self):
                if self.path == "/status":
                    result = controller.capture.status()
                    result["opencode"] = controller.opencode.status()
                    payload = json.dumps(result, ensure_ascii=False).encode("utf-8")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/json")
                    self.send_header("Content-Length", str(len(payload)))
                    self.end_headers()
                    self.wfile.write(payload)
                elif self.path == "/shutdown":
                    payload = b'{"ok": true}'
                    self.send_response(200)
                    self.send_header("Content-Length", str(len(payload)))
                    self.end_headers()
                    self.wfile.write(payload)
                    threading.Thread(target=controller._stop.set, daemon=True).start()
                else:
                    self.send_error(404)

            def log_message(self, format, *args):
                return

        host = str(self.config.get("ipc_host", "127.0.0.1"))
        port = int(self.config.get("ipc_port", 47691))
        server = ThreadingHTTPServer((host, port), Handler)
        self.log("PromptCollector started")
        try:
            while not self._stop.is_set():
                server.handle_request()
        except KeyboardInterrupt:
            pass
        finally:
            server.server_close()
            self.capture.save()
            self.log("PromptCollector stopped")
        return 0
