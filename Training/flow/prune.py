import argparse

import numpy as np

from flow import corpus, language
from flow.language import BACKOFF, FIRST_WORD, ORDERS, UNKNOWN_PENALTY


def suffix(keys: np.ndarray, n: int, bits: int) -> np.ndarray:
    return keys & np.uint64((1 << (bits * (n - 1))) - 1)


def lower_estimate(keys: np.ndarray, n: int, grams: language.Grams) -> np.ndarray:
    if n == 1:
        ids = (keys & np.uint64((1 << grams.bits) - 1)).astype(np.int64) - FIRST_WORD
        valid = (ids >= 0) & (ids < len(grams.unigram))
        return np.where(valid, grams.unigram[np.clip(ids, 0, len(grams.unigram) - 1)], UNKNOWN_PENALTY).astype(
            np.float32
        )
    table_keys, table_scores = grams.tables[n]
    index = np.clip(np.searchsorted(table_keys, keys), 0, len(table_keys) - 1)
    found = table_keys[index] == keys
    deeper = lower_estimate(suffix(keys, n, grams.bits), n - 1, grams) + BACKOFF
    return np.where(found, table_scores[index].astype(np.float32), deeper)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", default=str(corpus.WORK / "language-fr.glm"))
    parser.add_argument("--output", required=True)
    parser.add_argument("--threshold", type=float, nargs=3, default=[0.5, 1.0, 1.5])
    options = parser.parse_args()
    grams = language.read(options.input)
    kept = {}
    for n, threshold in zip(ORDERS, options.threshold, strict=True):
        keys, scores = grams.tables[n]
        estimate = lower_estimate(suffix(keys, n, grams.bits), n - 1, grams) + BACKOFF
        keep = np.abs(scores.astype(np.float32) - estimate) > threshold
        kept[n] = (keys[keep], scores[keep])
        print(f"{n}-grammes : {keep.sum():,} gardés sur {len(keys):,}")
    language.write(options.output, language.Grams(grams.bits, grams.end, grams.words, grams.unigram, kept))
    print(f"écrit : {options.output}")


if __name__ == "__main__":
    main()
