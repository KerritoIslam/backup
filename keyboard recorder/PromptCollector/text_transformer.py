from __future__ import annotations

import re
from typing import Iterable


class TextTransformer:
    def __init__(self, config: dict, rules: dict | None = None):
        self.config = dict(config)
        rules = rules or {}
        self.ignored_tokens = set(rules.get("ignored_tokens", self.config.get("ignored_tokens", [])))
        replacements = rules.get("replacements", self.config.get("replacements", {}))
        self.replacements = [
            {"enabled": rule.get("enabled", True), "from": rule.get("from", ""), "to": rule.get("to", "")}
            if isinstance(rule, dict)
            else {"enabled": True, "from": source, "to": rule}
            for source, rule in replacements.items()
        ]
        self.case_sensitive = rules.get("case_sensitive", self.config.get("case_sensitive", True))
        self.whole_word = rules.get("whole_word_matching", self.config.get("whole_word_matching", True))

    def transform(self, text: str) -> str:
        ignored = sorted(self.ignored_tokens, key=len, reverse=True)
        replacements = sorted(
            (rule for rule in self.replacements if rule["enabled"] and rule["from"]),
            key=lambda rule: (-len(rule["from"]), rule["from"]),
        )
        flags = 0 if self.case_sensitive else re.IGNORECASE
        for token in ignored:
            pattern = r"\b" + re.escape(token) + r"\b" if self.whole_word else re.escape(token)
            text = re.sub(pattern, "", text, flags=flags)
            text = re.sub(r"[ \t]+(?=[,\.;:!?])", "", text)
        for rule in replacements:
            pattern = r"\b" + re.escape(rule["from"]) + r"\b" if self.whole_word else re.escape(rule["from"])
            text = re.sub(pattern, lambda match, to=rule["to"]: to, text, flags=flags)
        return re.sub(r"[ \t]{2,}", " ", text).strip()
