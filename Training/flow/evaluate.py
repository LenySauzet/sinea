import argparse
import time

import torch

from flow import corpus, data, model, train
from flow.decode import BeamDecoder, Trie
from flow.language import CompactModel


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--name", default="base-best")
    parser.add_argument("--weight", type=float, default=0.8)
    parser.add_argument("--bonus", type=float, default=1.0)
    parser.add_argument("--beam", type=int, default=48)
    parser.add_argument("--failures", action="store_true")
    parser.add_argument("--language", default="language-fr.glm")
    options = parser.parse_args()

    network, step = model.load(options.name)
    started = time.time()
    language = CompactModel(corpus.WORK / options.language)
    trie = Trie(corpus.lexicon_words(), language.unigram)
    print(f"modèle étape {step}, langue prête en {time.time() - started:.0f} s")
    decoder = BeamDecoder(trie, language, weight=options.weight, bonus=options.bonus, beam=options.beam)
    phrases = data.real_phrases()
    errors = words = exact = 0
    elapsed = 0.0
    for points, _, expected in phrases:
        with torch.no_grad():
            log_probs, frames = network(points[None], torch.tensor([len(points)]))
        started = time.time()
        results = decoder.decode(log_probs[0, : frames[0]])
        elapsed += time.time() - started
        decoded = results[0].words if results else []
        errors += train.edit_distance(expected, decoded)
        words += len(expected)
        exact += decoded == expected
        if options.failures and decoded != expected:
            print(f"  « {' '.join(expected)} » → « {' '.join(decoded)} »")
    count = len(phrases)
    print(
        f"mots justes {100 * (1 - errors / words):.1f} %, phrases justes {100 * exact / count:.1f} %, décodage {1000 * elapsed / count:.0f} ms/phrase"
    )


if __name__ == "__main__":
    main()
