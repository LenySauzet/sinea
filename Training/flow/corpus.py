import json
import re
from collections.abc import Iterator
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SUPPORT = Path.home() / "Library/Application Support/Sinea"
CACHE = Path.home() / "Library/Caches/Sinea"
WORK = CACHE / "flow"
RECORDINGS = WORK / "recordings"
REPAIRS = WORK / "repairs.json"
TOKEN = re.compile(r"\w+(?:'\w+)*")


def tokens(sentence: str) -> list[str]:
    return [t for t in TOKEN.findall(sentence.lower().replace("’", "'")) if not any(c.isdigit() or c == "_" for c in t)]


def normalized(sentence: str) -> str:
    return " ".join(tokens(sentence))


def prompts(language: str = "fr") -> list[str]:
    return [line for line in (ROOT / f"Resources/Phrases/{language}.txt").read_text().splitlines() if line]


def sentences(language: str = "fr") -> Iterator[str]:
    path = CACHE / f"corpora/{'fra' if language == 'fr' else 'eng'}_sentences.tsv"
    for line in path.read_text().splitlines():
        yield line.split("\t", 2)[-1]


def lexicon_words(path: Path = WORK / "lexicon-fr.txt") -> dict[str, float]:
    words = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        word, score = line.rsplit(" ", 1)
        words[word] = float(score)
    return words


def recorded_phrases() -> list[dict]:
    records = _latest_phrases(SUPPORT / "phrases.jsonl", "me")
    for path in sorted(RECORDINGS.glob("*.jsonl")):
        records.update(_latest_phrases(path, path.stem))
    return list(records.values())


def confirmed_flows() -> list[dict]:
    return list(_latest_phrases(SUPPORT / "flows.jsonl", "usage", key="id").values())


def recorded_words(path: Path = SUPPORT / "traces.jsonl") -> list[dict]:
    latest = {}
    for line in path.read_text().splitlines():
        try:
            record = json.loads(line)
        except json.JSONDecodeError:
            continue
        latest[record["id"]] = record
    return [r for r in latest.values() if r.get("word") and r["layout"] == "azerty"]


def repairs() -> dict[str, str]:
    return json.loads(REPAIRS.read_text()) if REPAIRS.exists() else {}


def _latest_phrases(path: Path, recorder: str, key: str = "sentence") -> dict[tuple[str, str], dict]:
    latest = {}
    if not path.exists():
        return latest
    for line in path.read_text().splitlines():
        try:
            record = json.loads(line)
        except json.JSONDecodeError:
            continue
        if record["layout"] == "azerty":
            latest[(recorder, record[key])] = {**record, "recorder": recorder}
    return latest
