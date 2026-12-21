import numpy as np

from flow import corpus, keyboard
from flow.align import align

Sample = tuple[np.ndarray, str]


def arc_length(points: np.ndarray) -> float:
    return float(np.linalg.norm(np.diff(points, axis=0), axis=1).sum())


def describe(name: str, values: list[float] | np.ndarray) -> None:
    q = np.percentile(np.asarray(values), [10, 25, 50, 75, 90])
    print(f"  {name:34s} médiane {q[2]:6.3f}  q10 {q[0]:6.3f} q25 {q[1]:6.3f} q75 {q[3]:6.3f} q90 {q[4]:6.3f}")


def study(samples: list[Sample], label: str) -> None:
    centers = keyboard.key_centers()
    offsets, final_gaps, first_gaps, ratios, closest = [], [], [], [], []
    per_key: dict[str, list[np.ndarray]] = {}
    for points, letters in samples:
        if len(letters) < 2 or len(points) < len(letters):
            continue
        targets = np.stack([centers[c] for c in letters])
        indices, _ = align(points, targets)
        delta = points[indices] - targets
        offsets.append(delta)
        for c, d in zip(letters, delta, strict=True):
            per_key.setdefault(c, []).append(d)
        first_gaps.append(np.linalg.norm(points[0] - targets[0]))
        final_gaps.append(np.linalg.norm(points[-1] - targets[-1]))
        ideal = arc_length(targets)
        if ideal > 0:
            ratios.append(arc_length(points) / ideal)
        closest.extend(np.linalg.norm(delta[1:-1], axis=1))
    delta = np.concatenate(offsets)
    print(f"\n{label} : {len(offsets)} tracés, {len(delta)} lettres")
    describe("écart x à la touche", delta[:, 0])
    describe("écart y à la touche", delta[:, 1])
    describe("distance lettres intérieures", closest)
    describe("distance du départ à la 1re touche", first_gaps)
    describe("distance de la fin à la dernière", final_gaps)
    describe("longueur tracé / idéal", ratios)
    print(
        f"  biais moyen x {delta[:, 0].mean():+.3f} y {delta[:, 1].mean():+.3f}, écart-type x {delta[:, 0].std():.3f} y {delta[:, 1].std():.3f}"
    )
    rows = sorted(per_key.items(), key=lambda item: -len(item[1]))[:12]
    print(
        "  biais par touche : "
        + ", ".join(f"{k} {np.mean(v, axis=0)[0]:+.2f}/{np.mean(v, axis=0)[1]:+.2f}" for k, v in rows)
    )


def main() -> None:
    words = [
        (np.array(r["points"], dtype=np.float32), keyboard.gesture_path(r["word"])) for r in corpus.recorded_words()
    ]
    study(words, "Mots tracés un par un")
    phrases = []
    for record in corpus.recorded_phrases():
        points = np.concatenate([np.array(s["points"], dtype=np.float32) for s in record["strokes"]])
        letters = "".join(
            keyboard.collapse("".join(keyboard.gesture_path(w) for w in corpus.tokens(record["sentence"])))
        )
        phrases.append((points, letters))
    study(phrases, "Phrases d'un seul trait")


if __name__ == "__main__":
    main()
