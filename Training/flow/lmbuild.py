import argparse
import gzip
import math
from collections.abc import Iterable, Iterator
from multiprocessing import Pool
from pathlib import Path

import numpy as np

from flow import corpus, language
from flow.language import BITS, BOUNDARY, FIRST_WORD, ORDERS, UNKNOWN

CHUNK = 200_000
MERGE_EVERY = 4_000_000
WORKERS = 10
OBSERVED_SHARE = 0.7

Counts = tuple[np.ndarray, np.ndarray]

vocabulary: dict[str, int] = {}
excluded: set[str] = set()


def setup(words: dict[str, int], prompts: set[str]) -> None:
    vocabulary.update(words)
    excluded.update(prompts)


def encode(lines: list[str]) -> tuple[dict[int, Counts], np.ndarray]:
    grams: dict[int, list[np.ndarray]] = {n: [] for n in ORDERS}
    unigrams = np.zeros(len(vocabulary) + FIRST_WORD, dtype=np.int64)
    for line in lines:
        words = corpus.tokens(line)
        if not words or " ".join(words) in excluded:
            continue
        ids = [BOUNDARY] + [vocabulary.get(w, UNKNOWN) for w in words] + [BOUNDARY]
        if sum(i == UNKNOWN for i in ids) * 3 > len(ids):
            continue
        array = np.array(ids, dtype=np.uint64)
        np.add.at(unigrams, array[1:], 1)
        for n in ORDERS:
            if len(array) >= n:
                key = np.zeros(len(array) - n + 1, dtype=np.uint64)
                for k in range(n):
                    key = (key << BITS) | array[k : len(array) - n + 1 + k]
                grams[n].append(key)
    counted = {n: np.unique(np.concatenate(keys), return_counts=True) for n, keys in grams.items() if keys}
    return counted, unigrams


def merge(tables: list[Counts]) -> Counts:
    keys = np.concatenate([t[0] for t in tables])
    counts = np.concatenate([t[1] for t in tables])
    order = np.argsort(keys, kind="stable")
    keys, counts = keys[order], counts[order]
    starts = np.concatenate([[True], keys[1:] != keys[:-1]])
    index = np.cumsum(starts) - 1
    total = np.zeros(int(index[-1]) + 1, dtype=np.int64)
    np.add.at(total, index, counts)
    return keys[starts], total


def lines(paths: list[Path], limit: int) -> Iterator[str]:
    count = 0
    for path in paths:
        opener = gzip.open if path.suffix == ".gz" else open
        with opener(path, "rt", encoding="utf-8", errors="ignore") as handle:
            previous = None
            for line in handle:
                line = line.split("\t")[-1].strip()
                if line and line != previous:
                    yield line
                    count += 1
                    if count >= limit:
                        return
                previous = line


def chunks(iterator: Iterable[str], size: int) -> Iterator[list[str]]:
    batch = []
    for item in iterator:
        batch.append(item)
        if len(batch) == size:
            yield batch
            batch = []
    if batch:
        yield batch


def grams(
    words: list[str], lexicon: dict[str, float], unigrams: np.ndarray, tables: dict[int, Counts]
) -> language.Grams:
    total = unigrams.sum()
    frequency = np.array([math.exp(lexicon[w]) for w in words])
    prior = frequency / frequency.sum()
    observed = unigrams[FIRST_WORD:] / max(total, 1)
    unigram = np.log(OBSERVED_SHARE * observed + (1 - OBSERVED_SHARE) * prior + 1e-9).astype(np.float32)
    end = math.log(max(unigrams[BOUNDARY], 1) / total)
    scored = {}
    for n in ORDERS:
        keys, counts = tables[n]
        unique, inverse = np.unique(keys >> BITS, return_inverse=True)
        sums = np.zeros(len(unique), dtype=np.int64)
        np.add.at(sums, inverse, counts)
        scored[n] = (keys, np.log(counts / sums[inverse]).astype(np.float16))
    return language.Grams(BITS, end, words, unigram, scored)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--limit", type=int, default=10**9)
    parser.add_argument("--minimum", type=int, nargs=3, default=[2, 3, 4])
    parser.add_argument("--output", default=str(corpus.WORK / "language-fr.glm"))
    options = parser.parse_args()

    lexicon = corpus.lexicon_words()
    words = list(lexicon)
    ids = {w: i + FIRST_WORD for i, w in enumerate(words)}
    prompts = {corpus.normalized(p) for p in corpus.prompts("fr")}
    sources = [corpus.CACHE / "corpora/fra_sentences.tsv", corpus.CACHE / "corpora/opensubtitles/fr.txt.gz"]

    partial: dict[int, list[Counts]] = {n: [] for n in ORDERS}
    unigrams = np.zeros(len(words) + FIRST_WORD, dtype=np.int64)
    seen = 0
    with Pool(WORKERS, initializer=setup, initargs=(ids, prompts)) as pool:
        for counted, unigram in pool.imap_unordered(encode, chunks(lines(sources, options.limit), CHUNK)):
            unigrams += unigram
            for n, table in counted.items():
                partial[n].append(table)
            seen += CHUNK
            if seen % MERGE_EVERY == 0:
                for n in partial:
                    partial[n] = [merge(partial[n])]
                print(f"{seen // 1_000_000} M lignes", flush=True)
    tables = {}
    for n, minimum in zip(ORDERS, options.minimum, strict=True):
        keys, counts = merge(partial[n])
        keep = counts >= minimum
        tables[n] = (keys[keep], counts[keep])
        print(f"{n}-grammes gardés : {keep.sum():,} sur {len(keys):,}", flush=True)
    language.write(options.output, grams(words, lexicon, unigrams, tables))
    print(f"modèle écrit : {options.output}")


if __name__ == "__main__":
    main()
