import math
from dataclasses import dataclass, field

import torch

from flow import keyboard
from flow.language import CompactModel


class Node:
    __slots__ = ("best", "children", "words")

    def __init__(self):
        self.children: dict[int, Node] = {}
        self.words: list = []
        self.best = -math.inf


class Trie:
    def __init__(self, lexicon: dict[str, float], unigram: dict[str, float], surfaces: int = 3):
        self.root = Node()
        for word in lexicon:
            path = keyboard.gesture_path(word)
            if not path:
                continue
            node = self.root
            score = unigram[word]
            node.best = max(node.best, score)
            for c in path:
                node = node.children.setdefault(keyboard.KEY[c], Node())
                node.best = max(node.best, score)
            node.words.append((score, word))
        stack = [self.root]
        while stack:
            current = stack.pop()
            current.words = [w for _, w in sorted(current.words, reverse=True)[:surfaces]]
            stack.extend(current.children.values())


@dataclass(frozen=True)
class Hypothesis:
    words: tuple[str, ...]
    node: Node = field(compare=False, hash=False)
    path: tuple[int, ...]
    language: float = field(compare=False, hash=False)

    @property
    def last(self) -> int | None:
        return self.path[-1] if self.path else None


@dataclass
class Result:
    score: float
    words: list[str]
    path: tuple[int, ...] = ()


def logsumexp(a: float, b: float) -> float:
    if a == -math.inf:
        return b
    if b == -math.inf:
        return a
    m = max(a, b)
    return m + math.log(math.exp(a - m) + math.exp(b - m))


def accumulate(
    beams: dict[Hypothesis, tuple[float, float]], hypothesis: Hypothesis, blank: float, emitted: float
) -> None:
    old = beams.get(hypothesis, (-math.inf, -math.inf))
    beams[hypothesis] = (logsumexp(old[0], blank), logsumexp(old[1], emitted))


def context(words: tuple[str, ...]) -> tuple[str, ...]:
    return ("<s>", "<s>", "<s>", *words)[-3:]


class BeamDecoder:
    def __init__(
        self,
        trie: Trie,
        model: CompactModel,
        weight: float = 0.8,
        bonus: float = 1.0,
        lookahead: float = 0.5,
        beam: int = 48,
        prune: float = -9.0,
    ):
        self.trie = trie
        self.model = model
        self.weight = weight
        self.bonus = bonus
        self.lookahead = lookahead
        self.beam = beam
        self.prune = prune

    def closings(self, hypothesis: Hypothesis) -> list[tuple[tuple[str, ...], float]]:
        return [
            (
                (*hypothesis.words, word),
                hypothesis.language + self.weight * self.model.score(word, context(hypothesis.words)) + self.bonus,
            )
            for word in hypothesis.node.words
        ]

    def total(self, hypothesis: Hypothesis, ctc: float) -> float:
        partial = self.lookahead * self.weight * hypothesis.node.best if hypothesis.path else 0.0
        return ctc + hypothesis.language + partial

    def extend(self, hypothesis: Hypothesis, key: int) -> list[Hypothesis]:
        options = []
        child = hypothesis.node.children.get(key)
        if child is not None:
            options.append(Hypothesis(hypothesis.words, child, (*hypothesis.path, key), hypothesis.language))
        for words, language in self.closings(hypothesis):
            start = self.trie.root.children.get(key)
            if start is not None:
                options.append(Hypothesis(words, start, (key,), language))
            shared = self.trie.root.children.get(hypothesis.last)
            if shared is not None and key in shared.children:
                options.append(Hypothesis(words, shared.children[key], (hypothesis.last, key), language))
        return options

    def decode(self, log_probs: torch.Tensor, finish: bool = True, best: int = 5) -> list[Result]:
        beams = {Hypothesis((), self.trie.root, (), 0.0): (0.0, -math.inf)}
        for row in log_probs:
            frame = row.tolist()
            keys = [k for k in range(1, len(frame)) if frame[k] > self.prune]
            following: dict[Hypothesis, tuple[float, float]] = {}
            for hypothesis, (blank, emitted) in beams.items():
                everything = logsumexp(blank, emitted)
                accumulate(following, hypothesis, everything + frame[keyboard.BLANK], -math.inf)
                if hypothesis.path:
                    accumulate(following, hypothesis, -math.inf, emitted + frame[hypothesis.last + 1])
                for k in keys:
                    key = k - 1
                    if key == hypothesis.last:
                        continue
                    for extended in self.extend(hypothesis, key):
                        accumulate(following, extended, -math.inf, everything + frame[k])
            ranked = sorted(following.items(), key=lambda item: -self.total(item[0], logsumexp(*item[1])))
            beams = dict(ranked[: self.beam])
        results = []
        for hypothesis, (blank, emitted) in beams.items():
            ctc = logsumexp(blank, emitted)
            if finish:
                for words, language in self.closings(hypothesis):
                    ending = self.weight * self.model.score("</s>", context(words))
                    results.append(Result(ctc + language + ending, list(words)))
            else:
                results.append(Result(self.total(hypothesis, ctc), list(hypothesis.words), hypothesis.path))
        results.sort(key=lambda r: -r.score)
        unique, seen = [], set()
        for result in results:
            if tuple(result.words) not in seen:
                seen.add(tuple(result.words))
                unique.append(result)
        return unique[:best]
