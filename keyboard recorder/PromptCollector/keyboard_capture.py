class KeyboardCapture:
    def __init__(self, manager):
        self.manager = manager

    def collect_char(self, text: str) -> bool:
        return self.manager.collect_char(text)

    def collect_key(self, key: str) -> bool:
        return self.manager.collect_key(key)
