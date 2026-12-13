class Keyboard:

    @staticmethod
    def pressed(key: str) -> bool:
        """
        Whether the key is held down now. key is the character the key types
        without modifiers ("a", ";"), or a key name: Cardputer "enter" "space"
        "tab" "backspace" "shift" "fn" "ctrl" "opt" "alt"; T-Deck "enter"
        "space" "backspace" "mic" "shift" "alt" "sym". On Cardputer a key held
        for 2 seconds reads False.
        """
        ...
