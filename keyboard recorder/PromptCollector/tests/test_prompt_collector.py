import os
import tempfile
import threading
import unittest
from pathlib import Path
from unittest.mock import patch

import sys
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from capture_manager import CaptureManager
from clipboard_capture import ClipboardCapture
from file_manager import FileManager
from opencode_client import OpenCodeClient
from text_transformer import TextTransformer


class CaptureTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        config = {"session_mode": "separate", "deduplicate_paste": True}
        self.files = FileManager(self.root, config)
        self.transformer = TextTransformer({"case_sensitive": False, "whole_word_matching": True})
        self.capture = CaptureManager(self.transformer, self.files, config)

    def tearDown(self):
        self.temp.cleanup()

    def test_enter_backspace_delete_and_navigation(self):
        self.capture.start()
        self.capture.collect_char("abc")
        self.capture.collect_key("Enter")
        self.capture.collect_char("de")
        self.capture.collect_key("Left")
        self.capture.collect_key("Backspace")
        self.capture.collect_key("Delete")
        self.assertEqual(self.capture.raw_text, "abc\n")

    def test_capture_stopped_and_paused_collect_nothing(self):
        self.capture.collect_char("ignored")
        self.assertEqual(self.capture.raw_text, "")
        self.capture.start()
        self.capture.pause()
        self.capture.collect_char("ignored")
        self.capture.collect_key("Enter")
        self.assertEqual(self.capture.raw_text, "")
        self.capture.resume()
        self.capture.collect_char("kept")
        self.assertEqual(self.capture.raw_text, "kept")
        self.capture.stop()
        self.capture.collect_char("ignored")
        self.assertEqual(self.capture.raw_text, "kept")

    def test_repeated_start_preserves_existing_buffer(self):
        self.capture.start()
        self.capture.collect_char("keep this")
        self.capture.start()
        self.capture.collect_char(" too")
        self.assertEqual(self.capture.raw_text, "keep this too")

    def test_multiline_clipboard_copy_and_paste_deduplication(self):
        self.capture.start()
        text = "line one\nline two\n"
        self.capture.clipboard.capture_copy(text)
        self.assertFalse(self.capture.clipboard.capture_paste(text))
        self.assertEqual(self.capture.raw_text.count("line one"), 1)

    def test_concurrent_save(self):
        self.capture.start()
        self.capture.collect_char("safe")
        threads = [threading.Thread(target=self.capture.save) for _ in range(8)]
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
        self.assertTrue((self.root / "current_prompt.md").exists())


class TransformerTests(unittest.TestCase):
    def test_ignored_token_replacement_and_example(self):
        transformer = TextTransformer(
            {
                "ignored_tokens": ["back"],
                "replacements": {"num2": "back"},
                "case_sensitive": False,
                "whole_word_matching": True,
            }
        )
        self.assertEqual(
            transformer.transform("Please go num2 and check back."),
            "Please go back and check.",
        )

    def test_case_sensitive_and_whole_word(self):
        sensitive = TextTransformer({"replacements": {"cat": "dog"}, "case_sensitive": True, "whole_word_matching": True})
        self.assertEqual(sensitive.transform("cat scatter CAT"), "dog scatter CAT")
        insensitive = TextTransformer({"replacements": {"cat": "dog"}, "case_sensitive": False, "whole_word_matching": True})
        self.assertEqual(insensitive.transform("cat scatter CAT"), "dog scatter dog")

    def test_disabled_individual_rule(self):
        transformer = TextTransformer(
            {
                "replacements": {
                    "old": {"enabled": False, "from": "old", "to": "new"}
                }
            }
        )
        self.assertEqual(transformer.transform("old"), "old")


class FileTests(unittest.TestCase):
    def test_atomic_save_and_recovery(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            manager = FileManager(root, {"session_mode": "separate"})
            manager.start_session()
            manager.save_current("crash-safe text")
            self.assertIn("crash-safe text", (root / "current_prompt.md").read_text(encoding="utf-8"))
            self.assertEqual(manager.recover(), "crash-safe text")
            manager.finish_session("crash-safe text")
            self.assertFalse(manager.recovery.exists())


class OpenCodeTests(unittest.TestCase):
    def test_native_run_includes_prompt_message_and_file(self):
        import subprocess
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prompt = root / "prompt.md"
            prompt.write_text("hello\nworld", encoding="utf-8")
            client = OpenCodeClient(root, {
                "executable": "mock-opencode",
                "selected_model": "opencode/beam-free",
            })
            mock_result = subprocess.CompletedProcess([], 0, stdout="mock response", stderr="")
            with patch.object(client, "validate_free_model", return_value=(True, "")):
                with patch("subprocess.run", return_value=mock_result) as run_mock:
                    client._run(prompt, "hello\nworld")
            args = run_mock.call_args.args[0]
            self.assertIn("--file", args)
            self.assertIn(str(prompt), args)
            self.assertEqual(args[-1], "hello\nworld")

    def test_detected_executable_is_native_when_cmd_is_configured(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            cmd = root / "opencode.cmd"
            cmd.write_text("@echo off", encoding="utf-8")
            native = root / "node_modules" / "@opencode" / "cli" / "bin" / "opencode.exe"
            native.parent.mkdir(parents=True)
            native.write_bytes(b"mock")
            client = OpenCodeClient(root, {"executable": str(cmd)})
            self.assertEqual(client.detect_executable(), str(native))

    def test_free_model_is_required_and_must_be_available(self):
        with tempfile.TemporaryDirectory() as directory:
            client = OpenCodeClient(Path(directory), {"selected_model": "opencode/beam-free"})
            with patch.object(client, "list_models", return_value=["opencode/beam-free"]):
                valid, reason = client.validate_free_model("opencode/beam-free")
                self.assertTrue(valid)
                self.assertEqual(reason, "")
            with patch.object(client, "list_models", return_value=["github-copilot/gpt-5.4-nano"]):
                valid, reason = client.validate_free_model("github-copilot/gpt-5.4-nano")
                self.assertFalse(valid)

    def test_timeout_is_reported(self):
        import subprocess
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prompt = root / "prompt.md"
            prompt.write_text("hello", encoding="utf-8")
            client = OpenCodeClient(root, {
                "executable": "mock-opencode",
                "selected_model": "opencode/beam-free",
                "timeout_seconds": 1,
            })
            with patch.object(client, "validate_free_model", return_value=(True, "")):
                with patch("subprocess.run", side_effect=subprocess.TimeoutExpired("opencode", 1)):
                    client._run(prompt)
            self.assertEqual(client.last_error, "OpenCode timed out")

    def test_mock_process_writes_separate_response(self):
        import subprocess
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prompt = root / "prompt.md"
            prompt.write_text("hello\nworld", encoding="utf-8")
            client = OpenCodeClient(root, {
                "executable": "mock-opencode",
                "selected_model": "opencode/beam-free",
            })
            mock_result = subprocess.CompletedProcess([], 0, stdout="mock response", stderr="")
            with patch.object(client, "validate_free_model", return_value=(True, "")):
                with patch("subprocess.run", return_value=mock_result):
                    client._run(prompt)
            responses = list((root / "responses").glob("response-*.txt"))
            self.assertEqual(len(responses), 1)
            self.assertEqual(responses[0].read_text(encoding="utf-8"), "mock response")

    def test_concurrent_submit_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prompt = root / "prompt.md"
            prompt.write_text("hello", encoding="utf-8")
            client = OpenCodeClient(root, {"selected_model": "opencode/beam-free"})
            client.lock.acquire()
            try:
                result = client.submit_file(prompt)
                self.assertFalse(result["ok"])
            finally:
                client.lock.release()


if __name__ == "__main__":
    unittest.main()
