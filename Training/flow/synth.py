import itertools
from dataclasses import dataclass

import numpy as np
from scipy.ndimage import gaussian_filter1d

from flow import keyboard
from flow.align import align

CENTERS = keyboard.key_centers("azerty")
KEYBOARD_CENTER = np.array([5.0, 1.2], dtype=np.float32)
DENSITY = 0.02
MAXIMUM_REAL_COST = 0.6


@dataclass
class Style:
    spread: np.ndarray
    contraction: float
    offset: np.ndarray
    bias: dict[str, np.ndarray]
    smoothing: float
    wobble: float
    wobble_scale: float
    shortfall: float
    overshoot: float
    jitter: float
    bow: float

    @staticmethod
    def sample(rng: np.random.Generator) -> "Style":
        return Style(
            spread=np.array([rng.uniform(0.12, 0.32), rng.uniform(0.08, 0.2)], dtype=np.float32),
            contraction=rng.uniform(0.95, 1.02),
            offset=rng.normal(0, 0.07, 2).astype(np.float32),
            bias={c: rng.normal(0, 0.1, 2).astype(np.float32) for c in CENTERS},
            smoothing=rng.uniform(0.01, 0.08),
            wobble=rng.uniform(0.0, 0.08),
            wobble_scale=rng.uniform(0.15, 1.2),
            shortfall=rng.uniform(0.0, 0.25),
            overshoot=rng.uniform(0.0, 0.2),
            jitter=rng.uniform(0.0, 0.004),
            bow=rng.uniform(0.01, 0.07),
        )


@dataclass
class Trace:
    points: np.ndarray
    anchors: list[int]
    letters: list[str]


def letters_of(words: list[str]) -> list[str]:
    letters = []
    for word in words:
        path = keyboard.gesture_path(word)
        if path:
            letters.extend(path[1:] if letters and letters[-1] == path[0] else path)
    return letters


def densify(targets: np.ndarray, bows: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    pieces, anchors, total = [targets[:1]], [0], 0
    for index, (a, b) in enumerate(itertools.pairwise(targets)):
        length = np.linalg.norm(b - a)
        steps = max(int(np.ceil(length * 1.05 / DENSITY)), 1)
        t = np.linspace(0, 1, steps + 1, dtype=np.float32)[1:, None]
        if length > 1e-3:
            normal = np.array([a[1] - b[1], b[0] - a[0]], dtype=np.float32) / length
            control = (a + b) / 2 + normal * bows[index] * length * 2
            pieces.append(((1 - t) ** 2) * a + 2 * (1 - t) * t * control + (t**2) * b)
        else:
            pieces.append(a + (b - a) * t)
        total += steps
        anchors.append(total)
    return np.concatenate(pieces), np.array(anchors)


class RealWords:
    def __init__(self, records: list[dict]):
        self.traces: dict[str, list[tuple[np.ndarray, np.ndarray]]] = {}
        for record in records:
            path = keyboard.gesture_path(record["word"])
            points = np.array(record["points"], dtype=np.float32)
            if len(path) < 2 or len(points) < 4:
                continue
            dense = resample(points, DENSITY)
            indices, cost = align(dense, np.stack([CENTERS[c] for c in path]))
            if cost < MAXIMUM_REAL_COST:
                self.traces.setdefault(path, []).append((dense, indices))

    def pick(self, path: str, rng: np.random.Generator) -> tuple[np.ndarray, np.ndarray] | None:
        options = self.traces.get(path)
        return options[rng.integers(len(options))] if options else None


def word_spans(words: list[str]) -> list[tuple[int, int]]:
    spans, cursor, previous = [], 0, None
    for word in words:
        path = keyboard.gesture_path(word)
        if not path:
            continue
        start = cursor - 1 if previous == path[0] else cursor
        end = start + len(path) - 1
        spans.append((start, end))
        cursor, previous = end + 1, path[-1]
    return spans


def splice(
    dense: np.ndarray,
    anchors: list[int],
    letters: list[str],
    spans: list[tuple[int, int]],
    real: RealWords,
    rate: float,
    rng: np.random.Generator,
) -> tuple[np.ndarray, list[int]]:
    chosen = []
    for first, last in spans:
        if last > first and rng.random() < rate:
            choice = real.pick("".join(letters[first : last + 1]), rng)
            if choice is not None and (not chosen or first > chosen[-1][1]):
                chosen.append((first, last, choice))
    if not chosen:
        return dense, anchors
    pieces, mapped, cursor, shift, length = [], list(anchors), 0, 0, 0
    for first, last, (segment, indices) in chosen:
        a, b = anchors[first], anchors[last]
        pieces.append(dense[cursor:a])
        length += a - cursor
        for letter, anchor in enumerate(anchors):
            if cursor <= anchor < a:
                mapped[letter] = anchor + shift
        body = segment[indices[0] : indices[-1] + 1]
        fraction = np.linspace(0, 1, len(body), dtype=np.float32)[:, None]
        body = body + (dense[a] - body[0]) * (1 - fraction) + (dense[b] - body[-1]) * fraction
        for k, letter in enumerate(range(first, last + 1)):
            mapped[letter] = length + int(indices[k] - indices[0])
        length += len(body)
        pieces.append(body)
        shift = length - (b + 1)
        cursor = b + 1
    pieces.append(dense[cursor:])
    for letter, anchor in enumerate(anchors):
        if anchor >= cursor:
            mapped[letter] = anchor + shift
    return np.concatenate(pieces), mapped


def trace(
    words: list[str], rng: np.random.Generator, real: RealWords | None = None, real_rate: float = 0.0
) -> Trace | None:
    style = Style.sample(rng)
    letters = letters_of(words)
    if not letters:
        return None
    base = np.stack([CENTERS[c] for c in letters])
    base = KEYBOARD_CENTER + (base - KEYBOARD_CENTER) * style.contraction + style.offset
    noise = rng.normal(0, 1, base.shape).astype(np.float32) * style.spread
    noise[0] *= 0.4
    targets = base + noise + np.stack([style.bias[c] for c in letters])
    if len(targets) == 1:
        targets = np.concatenate([targets, targets + rng.normal(0, 0.08, 2).astype(np.float32)])
    direction = targets[-1] - targets[-2]
    norm = np.linalg.norm(direction)
    if norm > 1e-3:
        targets = np.concatenate([targets, targets[-1:] + direction / norm * style.overshoot])
    bows = np.zeros(len(targets) - 1, dtype=np.float32)
    for index in range(len(bows)):
        previous = bows[index - 1] if index else 0
        bows[index] = 0.5 * previous + rng.normal(0, style.bow)
    dense, anchors = densify(targets, bows)
    if real is not None and real_rate > 0:
        dense, spliced = splice(dense, list(anchors), letters, word_spans(words), real, real_rate, rng)
        anchors = np.array(spliced)
    smooth = gaussian_filter1d(dense, style.smoothing / DENSITY, axis=0, mode="nearest")
    if style.wobble > 0:
        walk = rng.normal(0, 1, dense.shape).astype(np.float32)
        walk = gaussian_filter1d(walk, style.wobble_scale / DENSITY, axis=0, mode="nearest")
        walk /= max(np.abs(walk).max(), 1e-6)
        smooth = smooth + walk * style.wobble
    tremor = gaussian_filter1d(rng.normal(0, 1, dense.shape).astype(np.float32), 0.25 / DENSITY, axis=0, mode="nearest")
    smooth = smooth + tremor / max(tremor.std(), 1e-6) * style.jitter
    end = anchors[len(letters) - 1]
    cut = int(rng.uniform(0, style.shortfall) / DENSITY)
    end = max(end - cut, anchors[len(letters) - 2] + 1 if len(letters) > 1 else 1)
    end = min(end + int(style.overshoot / DENSITY * rng.uniform(0, 1)), len(smooth) - 1)
    points = smooth[: end + 1]
    stride = max(round(rng.uniform(0.03, 0.05) / DENSITY), 1)
    kept = np.arange(0, len(points), stride)
    sampled = points[kept] + rng.normal(0, rng.uniform(0.0, 0.003), (len(kept), 2)).astype(np.float32)
    positions = [min(int(np.searchsorted(kept, anchors[i])), len(kept) - 1) for i in range(len(letters))]
    return Trace(sampled.astype(np.float32), positions, letters)


def resample(points: np.ndarray, spacing: float) -> np.ndarray:
    distance = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
    if distance[-1] < spacing:
        return points[:1].copy()
    grid = np.arange(0, distance[-1] + 1e-6, spacing)
    return np.stack([np.interp(grid, distance, points[:, 0]), np.interp(grid, distance, points[:, 1])], axis=1).astype(
        np.float32
    )
