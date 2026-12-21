import math
import struct
from dataclasses import dataclass
from pathlib import Path

import numpy as np

MAGIC = b"GLM1"
BITS = 20
UNKNOWN = 1
BOUNDARY = 2
FIRST_WORD = 3
ORDERS = (2, 3, 4)
BACKOFF = math.log(0.4)
UNKNOWN_PENALTY = -20.0
KEY_MASK = (1 << 64) - 1


@dataclass
class Grams:
    bits: int
    end: float
    words: list[str]
    unigram: np.ndarray
    tables: dict[int, tuple[np.ndarray, np.ndarray]]


def read(path: Path) -> Grams:
    raw = Path(path).read_bytes()
    if raw[:4] != MAGIC:
        raise ValueError(f"{path} n'est pas un modèle GLM1")
    bits, count, end = struct.unpack_from("<IIf", raw, 4)
    offset = 16
    (size,) = struct.unpack_from("<I", raw, offset)
    offset += 4
    words = raw[offset : offset + size].decode("utf-8").split("\n")
    offset += size
    unigram = np.frombuffer(raw, dtype=np.float32, count=count, offset=offset)
    offset += 4 * count
    tables = {}
    for n in ORDERS:
        (length,) = struct.unpack_from("<Q", raw, offset)
        offset += 8
        keys = np.frombuffer(raw, dtype=np.uint64, count=length, offset=offset)
        offset += 8 * length
        scores = np.frombuffer(raw, dtype=np.float16, count=length, offset=offset)
        offset += 2 * length
        tables[n] = (keys, scores)
    return Grams(bits, end, words, unigram, tables)


def write(path: Path, grams: Grams) -> None:
    encoded = "\n".join(grams.words).encode("utf-8")
    with path.open("wb") as handle:
        handle.write(MAGIC)
        handle.write(struct.pack("<IIf", grams.bits, len(grams.words), grams.end))
        handle.write(struct.pack("<I", len(encoded)))
        handle.write(encoded)
        handle.write(grams.unigram.astype(np.float32).tobytes())
        for n in ORDERS:
            keys, scores = grams.tables[n]
            handle.write(struct.pack("<Q", len(keys)))
            handle.write(np.ascontiguousarray(keys, dtype=np.uint64).tobytes())
            handle.write(np.ascontiguousarray(scores, dtype=np.float16).tobytes())


class CompactModel:
    def __init__(self, path: Path):
        self.grams = read(path)
        self.ids = {w: i + FIRST_WORD for i, w in enumerate(self.grams.words)}
        self.unigram = {w: float(s) for w, s in zip(self.grams.words, self.grams.unigram, strict=True)}
        self.cache: dict[tuple[str, tuple[str, ...]], float] = {}

    def identifier(self, word: str) -> int:
        if word in ("<s>", "</s>"):
            return BOUNDARY
        return self.ids.get(word, UNKNOWN)

    def lower_bound(self, n: int, key: int) -> tuple[np.ndarray, int]:
        keys, _ = self.grams.tables[n]
        return keys, int(np.searchsorted(keys, np.uint64(key & KEY_MASK)))

    def score(self, word: str, context: tuple[str, ...]) -> float:
        cached = self.cache.get((word, context))
        if cached is None:
            cached = self.cache[(word, context)] = self.compute(word, context)
        return cached

    def compute(self, word: str, context: tuple[str, ...]) -> float:
        bits = self.grams.bits
        target = self.identifier(word)
        history_ids = [self.identifier(w) for w in context]
        penalty = 0.0
        for n in sorted(ORDERS, reverse=True):
            if len(history_ids) < n - 1:
                continue
            history = 0
            for i in history_ids[-(n - 1) :]:
                history = ((history << bits) | i) & KEY_MASK
            key = ((history << bits) | target) & KEY_MASK
            keys, index = self.lower_bound(n, key)
            if index < len(keys) and int(keys[index]) == key:
                return penalty + float(self.grams.tables[n][1][index])
            keys, start = self.lower_bound(n, (history << bits) & KEY_MASK)
            if start < len(keys) and int(keys[start]) >> bits == history:
                penalty += BACKOFF
        if target == BOUNDARY:
            return penalty + self.grams.end
        if target == UNKNOWN:
            return penalty + UNKNOWN_PENALTY
        return penalty + float(self.grams.unigram[target - FIRST_WORD])
