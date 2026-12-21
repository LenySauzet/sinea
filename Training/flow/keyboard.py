import unicodedata

import numpy as np

ROWS = {
    "azerty": [("azertyuiop", 0.0), ("qsdfghjklm", 0.25), ("wxcvbn", 1.0)],
    "qwerty": [("qwertyuiop", 0.0), ("asdfghjkl", 0.25), ("zxcvbnm", 1.0)],
}

LETTERS = "abcdefghijklmnopqrstuvwxyz"
KEY = {letter: index for index, letter in enumerate(LETTERS)}
BLANK = 0
CLASSES = 1 + len(LETTERS)


def key_centers(layout: str = "azerty") -> dict[str, np.ndarray]:
    centers = {}
    for row, (letters, start) in enumerate(ROWS[layout]):
        for offset, letter in enumerate(letters):
            centers[letter] = np.array([start + offset + 0.5, row + 0.5], dtype=np.float32)
    return centers


def collapse(letters: list[str] | str) -> list[str]:
    return [c for i, c in enumerate(letters) if i == 0 or c != letters[i - 1]]


def gesture_path(word: str) -> str:
    folded = word.lower().replace("œ", "oe").replace("æ", "ae")
    folded = "".join(c for c in unicodedata.normalize("NFD", folded) if not unicodedata.combining(c))
    return "".join(collapse([c for c in folded if c in KEY]))


def labels(letters: list[str]) -> list[int]:
    return [KEY[c] + 1 for c in collapse(letters)]
