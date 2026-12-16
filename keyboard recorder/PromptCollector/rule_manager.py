from __future__ import annotations

import json
from pathlib import Path


class RuleManager:
    def __init__(self, root: Path):
        self.root = root
        self.rules_path = root / "rules.json"
        self.config = self.load()

    def load(self) -> dict:
        if not self.rules_path.exists():
            return {}
        with self.rules_path.open("r", encoding="utf-8") as handle:
            return json.load(handle)
