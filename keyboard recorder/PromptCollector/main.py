from __future__ import annotations

import json
import sys
from pathlib import Path

from app_controller import ApplicationController


def load_config(root: Path) -> dict:
    path = root / "config.json"
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)


def main() -> int:
    root = Path(__file__).resolve().parent
    config = load_config(root)
    app = ApplicationController(root, config)
    return app.run()


if __name__ == "__main__":
    raise SystemExit(main())
