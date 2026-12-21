import math
import random
from collections.abc import Iterable, Iterator

import numpy as np
import torch
from torch.utils.data import IterableDataset

from flow import corpus, keyboard, synth
from flow.align import align

SPACING = 0.1
SPLITS = ("test", "validation", "train", "train", "train")
MAXIMUM_WORDS = 16
ROTATION_CENTER = np.array([5.0, 1.5], dtype=np.float32)

Item = tuple[torch.Tensor, torch.Tensor]
Recorded = tuple[np.ndarray, list[int], list[str]]


def training_sentences(lexicon: dict[str, float], excluded: list[str]) -> list[list[str]]:
    held = {corpus.normalized(p) for p in excluded}
    kept = []
    for sentence in corpus.sentences("fr"):
        words = corpus.tokens(sentence)
        if words and len(words) <= MAXIMUM_WORDS and " ".join(words) not in held and all(w in lexicon for w in words):
            kept.append(words)
    return kept


def split_of(sentence: str, prompts: dict[str, int]) -> str:
    index = prompts.get(corpus.normalized(sentence))
    return "train" if index is None else SPLITS[index % len(SPLITS)]


def truncate(
    points: np.ndarray, anchors: list[int], letters: list[str], rng: np.random.Generator
) -> tuple[np.ndarray, list[str]]:
    keep = int(rng.integers(2, len(letters)))
    arc = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
    cut = int(np.searchsorted(arc, arc[anchors[keep - 1]] + rng.uniform(0.05, 0.4)))
    if cut >= anchors[keep]:
        return points, letters
    return points[: cut + 1], letters[:keep]


def warp(points: np.ndarray, rng: np.random.Generator) -> np.ndarray:
    arc = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
    knots = np.linspace(0, arc[-1], max(int(arc[-1] / 1.5), 2) + 1)
    offsets = rng.normal(0, rng.uniform(0.0, 0.06), (len(knots), 2))
    shift = np.stack([np.interp(arc, knots, offsets[:, axis]) for axis in range(2)], axis=1)
    return (points + shift + rng.normal(0, 0.05, 2)).astype(np.float32)


def augment(points: np.ndarray, rng: np.random.Generator) -> np.ndarray:
    angle = math.radians(rng.uniform(-4, 4))
    scale = rng.uniform(0.94, 1.06)
    rotation = (
        np.array([[math.cos(angle), -math.sin(angle)], [math.sin(angle), math.cos(angle)]], dtype=np.float32) * scale
    )
    return (points - ROTATION_CENTER) @ rotation.T + ROTATION_CENTER


def item(points: np.ndarray, letters: list[str]) -> Item:
    return torch.from_numpy(synth.resample(points, SPACING)), torch.tensor(keyboard.labels(letters), dtype=torch.long)


class SyntheticPhrases(IterableDataset):
    def __init__(
        self,
        sentences: list[list[str]],
        seed: int,
        prefix_rate: float = 0.15,
        single_rate: float = 0.1,
        real: synth.RealWords | None = None,
        real_rate: float = 0.0,
        recorded: Iterable[Recorded] = (),
        recorded_rate: float = 0.0,
    ):
        self.sentences = sentences
        self.recorded = list(recorded)
        self.recorded_rate = recorded_rate
        self.real = real
        self.real_rate = real_rate
        self.seed = seed
        self.prefix_rate = prefix_rate
        self.single_rate = single_rate

    def sample_recorded(self, rng: np.random.Generator) -> Item:
        points, _, letters = self.recorded[rng.integers(len(self.recorded))]
        return item(augment(warp(points, rng), rng), letters)

    def sample(self, rng: np.random.Generator) -> Item | None:
        if self.recorded and rng.random() < self.recorded_rate:
            return self.sample_recorded(rng)
        words = self.sentences[rng.integers(len(self.sentences))]
        if rng.random() < self.single_rate:
            start = rng.integers(len(words))
            words = words[start : start + rng.integers(1, 3)]
        elif len(words) > 3 and rng.random() < 0.3:
            start = rng.integers(len(words) - 1)
            words = words[start : start + rng.integers(2, len(words) - start + 1)]
        traced = synth.trace(words, rng, real=self.real, real_rate=self.real_rate)
        if traced is None:
            return None
        points, letters = traced.points, traced.letters
        if rng.random() < self.prefix_rate and len(letters) > 3:
            points, letters = truncate(points, traced.anchors, letters, rng)
        sample = item(augment(points, rng), letters)
        return sample if len(sample[0]) >= 4 else None

    def __iter__(self) -> Iterator[Item]:
        info = torch.utils.data.get_worker_info()
        rng = np.random.default_rng(self.seed + (info.id if info else 0) * 7919 + random.randrange(1 << 30))
        while True:
            sample = self.sample(rng)
            if sample is not None:
                yield sample


class Batches(IterableDataset):
    def __init__(self, phrases: Iterable[Item], budget: int = 48_000, pool: int = 1024):
        self.phrases = phrases
        self.budget = budget
        self.pool = pool

    def __iter__(self) -> Iterator[tuple[torch.Tensor, ...]]:
        stream = iter(self.phrases)
        while True:
            items = sorted((next(stream) for _ in range(self.pool)), key=lambda entry: len(entry[0]))
            batches, current = [], []
            for entry in items:
                if current and bucket(len(entry[0])) * (len(current) + 1) > self.budget:
                    batches.append(current)
                    current = []
                current.append(entry)
            if current:
                batches.append(current)
            random.shuffle(batches)
            for batch in batches:
                yield collate(batch)


def bucket(length: int, size: int = 128) -> int:
    return -(-length // size) * size


def collate(batch: list[Item]) -> tuple[torch.Tensor, torch.Tensor, torch.Tensor, torch.Tensor]:
    points = [b[0] for b in batch]
    targets = [b[1] for b in batch]
    lengths = torch.tensor([len(p) for p in points])
    padded = torch.zeros(len(batch), bucket(int(lengths.max())), 2)
    for i, p in enumerate(points):
        padded[i, : len(p)] = p
        padded[i, len(p) :] = p[-1]
    return padded, lengths, torch.cat(targets), torch.tensor([len(t) for t in targets])


def recorded_items(split: str) -> Iterator[tuple[np.ndarray, list[str], list[str]]]:
    repairs = corpus.repairs()
    prompts = {corpus.normalized(p): i for i, p in enumerate(corpus.prompts("fr"))}
    usage = corpus.confirmed_flows() if split == "train" else []
    for record in corpus.recorded_phrases() + usage:
        if split_of(record["sentence"], prompts) != split:
            continue
        points = np.concatenate([np.array(s["points"], dtype=np.float32) for s in record["strokes"]])
        words = corpus.tokens(repairs.get(record["id"], record["sentence"]))
        yield points, words, synth.letters_of(words)


def real_phrases(split: str = "validation") -> list[tuple[torch.Tensor, torch.Tensor, list[str]]]:
    return [(*item(points, letters), words) for points, words, letters in recorded_items(split)]


def recorded_phrases(split: str = "train") -> list[Recorded]:
    centers = keyboard.key_centers()
    items = []
    for points, _, letters in recorded_items(split):
        collapsed = keyboard.collapse(letters)
        anchors, _ = align(points, np.stack([centers[c] for c in collapsed]))
        items.append((points, anchors.tolist(), collapsed))
    return items
