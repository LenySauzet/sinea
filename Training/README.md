# Flow: reading a sentence traced in one stroke

The training pipeline of whole-sentence tracing: one continuous stroke over the keyboard becomes a sentence, without lifting the finger between words.

## How it works

1. **Network** (`flow/model.py`): a convolutional encoder with two attention layers reads the stroke, resampled every 0.1 key, and gives every 4 steps the probability of each key (CTC output, 26 keys and a blank). Doubled letters and a letter shared by two words are emitted once.
2. **Decoder** (`flow/decode.py`, ported to Swift in `Sources/SineaFlow`): a beam search over the trie of the lexicon's words, which decides where each word ends, with an n-gram language model.
3. **Language model** (`flow/lmbuild.py`, format in `flow/language.py`): counts over Tatoeba and OpenSubtitles, in the binary `GLM1` format the app maps into memory; `flow/prune.py` drops the n-grams the back-off already predicts.
4. **Data** (`flow/synth.py`, `flow/data.py`): synthetic sentences calibrated on real traces (`flow/calibrate.py`, `flow/compare.py`), some of their words replaced by real traced words.

## Real traces

- `flow/repair.py` finds the sentences whose stroke does not match the text (a forgotten ending, a skipped word) by comparing the network's alignment probability for each shortened variant; safe repairs go to `repairs.json`.
- Sentences are split by their rank in `Resources/Phrases/fr.txt`: rank mod 5 = 0 for test, 1 for validation, the rest for training (`--recorded`).
- `flow/evaluate.py` measures a checkpoint on validation with the Python decoder.
- The Swift bench tunes the decoder's weights on validation and measures them on test: `SineaBench --flow-tune FlowDecoder.mlpackage` writes `FlowDecoder.json`, to copy to `Resources/Flow/weights.json`.

## Commands

```sh
swift run -c release SineaBench --export-lexicon ~/Library/Caches/Sinea/flow/lexicon-fr.txt
cd Training
uv run python -m flow.train --name v2 --steps 30000 --real 0.3 --dropout 0.15
uv run python -m flow.export --name v2-best
uv run python -m flow.lmbuild
cd .. && swift run -c release SineaBench --flow FlowDecoder.mlpackage --failures
```

`--flow`, `--flow-tune` and `--flow-revise` take the name of a model in `~/Library/Caches/Sinea/flow`, not a path.

Working files go to `~/Library/Caches/Sinea/flow`; the chosen model (`FlowDecoder.mlpackage`, `keyboard.json`, `language-fr.glm`) is then copied to `Resources/Flow`. The sentences of `Resources/Phrases/fr.txt` are kept out of the training data and the language model: they are the test set.
