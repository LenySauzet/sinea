# Third-party notices

## Word lists

`Resources/Lexicons/en.txt` and `Resources/Lexicons/fr.txt` are derived from [FrequencyWords](https://github.com/hermitdave/FrequencyWords) by Hermit Dave (2018 OpenSubtitles frequency lists), filtered and trimmed by `Scripts/build-lexicons.swift`. FrequencyWords content is licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); these two files are distributed under the same licence, not under the licence of the code (see LICENSE).

## Test phrases

`Resources/Phrases/fr.txt` was written for this project. It is not taken from a third-party corpus.

## Font

`Resources/Fonts/InstrumentSerif-Regular.ttf` and `Resources/Fonts/InstrumentSerif-Italic.ttf` are [Instrument Serif](https://github.com/Instrument/instrument-serif), Copyright 2022 The Instrument Serif Project Authors, licensed under the [SIL Open Font License 1.1](https://openfontlicense.org) (`Resources/Fonts/OFL.txt`). They are bundled unmodified and are not covered by the licence of the code.

## Flow network

`Resources/Flow/FlowDecoder.mlpackage` is distributed. It was trained by `Training/flow/train.py` on synthetic traces of French sentences from [Tatoeba](https://tatoeba.org), licensed under [CC BY 2.0 FR](https://creativecommons.org/licenses/by/2.0/fr/), calibrated on and mixed with traces recorded by the author. Tatoeba sentences are the work of the Tatoeba contributors.

## Language model (not distributed)

`Resources/Flow/language-fr.glm` is built locally by `Training/flow/lmbuild.py` from:

- [Tatoeba](https://tatoeba.org) French sentences, licensed under [CC BY 2.0 FR](https://creativecommons.org/licenses/by/2.0/fr/);
- the French [OpenSubtitles](https://www.opensubtitles.org) corpus from [OPUS](https://opus.nlpl.eu/OpenSubtitles/corpus/version/OpenSubtitles): P. Lison and J. Tiedemann, "OpenSubtitles2016: Extracting Large Parallel Corpora from Movie and TV Subtitles", LREC 2016.

The model is a derived work of these corpora. It is not part of this repository and is not redistributed.

## Private framework

Raw trackpad contacts are read through Apple's private `MultitouchSupport` framework, loaded at run time with `dlopen` (`Sources/Sinea/System/TrackpadSurface.swift`). It is not shipped with Sinea, its interface is undocumented and may change with any macOS release, and its use rules out distribution through the Mac App Store.
