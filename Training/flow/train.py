import argparse
import json
import math
import time

import torch
from torch.nn import functional as F
from torch.utils.data import DataLoader

from flow import corpus, data, keyboard, synth
from flow.model import FlowModel


def cached_sentences(lexicon: dict[str, float]) -> list[list[str]]:
    path = corpus.WORK / "sentences-fr.txt"
    if not path.exists():
        kept = data.training_sentences(lexicon, corpus.prompts("fr"))
        path.write_text("\n".join(" ".join(w) for w in kept))
    return [line.split(" ") for line in path.read_text().splitlines() if line]


def greedy(log_probs: torch.Tensor, frames: torch.Tensor) -> list[list[int]]:
    results = []
    for row, length in zip(log_probs.argmax(-1), frames, strict=True):
        sequence, previous = [], keyboard.BLANK
        for token in row[:length].tolist():
            if token != previous and token != keyboard.BLANK:
                sequence.append(token)
            previous = token
        results.append(sequence)
    return results


def edit_distance(a: list, b: list) -> int:
    previous = list(range(len(b) + 1))
    for i, x in enumerate(a):
        current = [i + 1]
        for j, y in enumerate(b):
            current.append(min(previous[j + 1] + 1, current[j] + 1, previous[j] + (x != y)))
        previous = current
    return previous[-1]


@torch.no_grad()
def evaluate(model: FlowModel, real: list, device: torch.device) -> float:
    model.eval()
    errors = total = 0
    for points, target, _ in real:
        padded, lengths, _, _ = data.collate([(points, target)])
        log_probs, frames = model(padded.to(device), lengths.to(device))
        decoded = greedy(log_probs.cpu(), frames.cpu())[0]
        errors += edit_distance(decoded, target.tolist())
        total += len(target)
    model.train()
    return errors / total


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--name", default="flow")
    parser.add_argument("--steps", type=int, default=40000)
    parser.add_argument("--budget", type=int, default=48_000)
    parser.add_argument("--kernel", type=int, default=15)
    parser.add_argument("--attention", type=int, nargs="*", default=[2, 5])
    parser.add_argument("--rate", type=float, default=8e-4)
    parser.add_argument("--width", type=int, default=192)
    parser.add_argument("--depth", type=int, default=6)
    parser.add_argument("--workers", type=int, default=8)
    parser.add_argument("--resume", action="store_true")
    parser.add_argument("--every", type=int, default=500)
    parser.add_argument("--real", type=float, default=0.0)
    parser.add_argument("--dropout", type=float, default=0.1)
    parser.add_argument("--initial", default=None)
    parser.add_argument("--recorded", type=float, default=0.0)
    parser.add_argument("--warmup", type=int, default=1500)
    options = parser.parse_args()

    corpus.WORK.mkdir(parents=True, exist_ok=True)
    device = torch.device("mps")
    sentences = cached_sentences(corpus.lexicon_words())
    real = data.real_phrases("validation")
    recorded = data.recorded_phrases("train") if options.recorded > 0 else []
    print(
        f"{len(sentences)} phrases d'entraînement, {len(recorded)} tracées par toi, {len(real)} de validation",
        flush=True,
    )

    real_words = synth.RealWords(corpus.recorded_words()) if options.real > 0 else None
    phrases = data.SyntheticPhrases(
        sentences, seed=1, real=real_words, real_rate=options.real, recorded=recorded, recorded_rate=options.recorded
    )
    loader = DataLoader(
        data.Batches(phrases, budget=options.budget),
        batch_size=None,
        num_workers=options.workers,
        persistent_workers=True,
        prefetch_factor=4,
    )
    config = {
        "width": options.width,
        "depth": options.depth,
        "kernel": options.kernel,
        "attention": options.attention,
        "dropout": options.dropout,
    }
    model = FlowModel(**config).to(device)
    optimizer = torch.optim.AdamW(model.parameters(), lr=options.rate, weight_decay=0.01)
    checkpoint = corpus.WORK / f"{options.name}.pt"
    if options.initial:
        model.load_state_dict(torch.load(corpus.WORK / f"{options.initial}.pt", map_location=device)["model"])
    step = 0
    if options.resume and checkpoint.exists():
        state = torch.load(checkpoint, map_location=device)
        model.load_state_dict(state["model"])
        optimizer.load_state_dict(state["optimizer"])
        step = state["step"]

    def rate(at: int) -> float:
        if at < options.warmup:
            return at / options.warmup
        progress = (at - options.warmup) / max(options.steps - options.warmup, 1)
        return 0.05 + 0.95 * 0.5 * (1 + math.cos(math.pi * min(progress, 1)))

    scheduler = torch.optim.lr_scheduler.LambdaLR(optimizer, rate, last_epoch=step - 1 if step else -1)
    best = float("inf")
    started, running = time.time(), 0.0
    with (corpus.WORK / f"{options.name}.log").open("a") as log:
        for points, lengths, targets, target_lengths in loader:
            points, lengths = points.to(device), lengths.to(device)
            log_probs, frames = model(points, lengths)
            loss = F.ctc_loss(
                log_probs.transpose(0, 1),
                targets.to(device),
                frames,
                target_lengths.to(device),
                blank=keyboard.BLANK,
                zero_infinity=True,
            )
            optimizer.zero_grad(set_to_none=True)
            loss.backward()
            torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
            optimizer.step()
            scheduler.step()
            step += 1
            running = 0.98 * running + 0.02 * loss.item() if step > 1 else loss.item()
            if step % options.every == 0 or step == options.steps:
                error = evaluate(model, real, device)
                entry = json.dumps(
                    {
                        "step": step,
                        "loss": round(running, 4),
                        "real_key_error": round(error, 4),
                        "minutes": round((time.time() - started) / 60, 1),
                    }
                )
                print(entry, flush=True)
                log.write(entry + "\n")
                log.flush()
                state = {
                    "model": model.state_dict(),
                    "optimizer": optimizer.state_dict(),
                    "step": step,
                    "config": config,
                }
                torch.save(state, checkpoint)
                if error < best:
                    best = error
                    torch.save(state, corpus.WORK / f"{options.name}-best.pt")
            if step >= options.steps:
                break


if __name__ == "__main__":
    main()
