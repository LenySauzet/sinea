import numpy as np

from flow import corpus, synth
from flow.calibrate import study


def main() -> None:
    rng = np.random.default_rng(3)
    samples = []
    for record in corpus.recorded_phrases():
        traced = synth.trace(corpus.tokens(record["sentence"]), rng)
        if traced is not None:
            samples.append((traced.points, "".join(traced.letters)))
    study(samples, "Synthétique, mêmes phrases")


if __name__ == "__main__":
    main()
