import argparse
import json
from collections.abc import Iterator

import numpy as np
import torch
import torch.nn.functional as F

from flow import corpus, data, keyboard, model, synth
from flow.model import FlowModel


def variants(words: list[str]) -> Iterator[list[str]]:
    yield words
    for end in range(len(words) - 1, max(len(words) // 2, 1) - 1, -1):
        yield words[:end]
    for index in range(1, len(words) - 1):
        yield words[:index] + words[index + 1 :]


def cost(log_probs: torch.Tensor, frames: torch.Tensor, words: list[str]) -> float:
    target = torch.tensor(keyboard.labels(synth.letters_of(words)))
    return F.ctc_loss(
        log_probs.transpose(0, 1),
        target[None],
        frames,
        torch.tensor([len(target)]),
        blank=keyboard.BLANK,
        reduction="sum",
    ).item()


def repairs(network: FlowModel, records: list[dict], margin: float) -> dict[str, str]:
    found = {}
    for record in records:
        points = np.concatenate([np.array(s["points"], dtype=np.float32) for s in record["strokes"]])
        resampled = synth.resample(points, data.SPACING)
        with torch.no_grad():
            log_probs, frames = network(torch.from_numpy(resampled)[None], torch.tensor([len(resampled)]))
        words = corpus.tokens(record["sentence"])
        best_cost, best = min((cost(log_probs, frames, v), v) for v in variants(words))
        complete = cost(log_probs, frames, words)
        if best != words and complete - best_cost > margin:
            found[record["id"]] = " ".join(best)
            print(f"{complete - best_cost:6.1f}  {' '.join(words)}\n        → {' '.join(best)}")
    return found


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--name", default="v2-best")
    parser.add_argument("--margin", type=float, default=20.0)
    options = parser.parse_args()
    network, _ = model.load(options.name)
    records = corpus.recorded_phrases()
    found = repairs(network, records, options.margin)
    corpus.REPAIRS.write_text(json.dumps(found, ensure_ascii=False, indent=1))
    print(f"{len(found)} phrases réparées sur {len(records)}")


if __name__ == "__main__":
    main()
