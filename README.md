<div align="center">
  <img src="docs/assets/icon.png" width="96" height="96" alt="">
  <h1>Sinea</h1>
  <p><em>Write with one hand: swipe on the trackpad, and the words land in any Mac app.</em></p>
  <p>
    <a href="#getting-started">Getting started</a> ·
    <a href="#gestures">Gestures</a> ·
    <a href="#how-it-works">How it works</a> ·
    <a href="https://lenysauzet.com">Portfolio</a>
  </p>
</div>

<p align="center"><img src="docs/assets/sentence.webp" width="460" alt="A whole sentence traced in one stroke on the trackpad, written into the floating keyboard"></p>

Sinea is a floating keyboard for macOS that you write on by swiping on the trackpad, the
way you swipe on a phone keyboard. Trace a word, or a whole French sentence without
lifting your finger, then swipe up with two fingers: the text is cleaned up on device
and typed into the app in front. It was made for the moments a hand is busy, holding a
coffee, a phone or the laptop itself, and for anyone who types better with one hand.

## Features

- ✍️ **Swipe typing on the trackpad**: the pointer traces over a keyboard at the bottom
  of the screen, a word is read when the finger lifts, and the next one is predicted.
- 〰️ **Whole sentences in one stroke**: in French, a single continuous trace becomes a
  sentence, read live by a Core ML network, a beam search and a language model.
- ✨ **On-device clean-up**: on send, Apple Intelligence adds punctuation, capitals and
  accents and drops hesitations, but never swaps a word you traced.
- 🖐️ **One-handed gestures for everything**: open, send, delete a letter or a word, undo,
  redo, and a floating cursor that glides over the text, all from the trackpad.
- 🎯 **Practice**: trace imposed sentences, see word by word what Sinea read, and follow
  your accuracy, speed and streak.
- 📚 **Dictionary and snippets**: teach Sinea your own words, and turn a short word into
  an address, a signature or a link.
- 📈 **Home and Insights**: the history of what you sent, searchable, and how much and
  how fast you write.
- 🔒 **Everything stays on the Mac**: no account, no network call, and every kind of data
  can be erased on its own.

<table>
  <tr>
    <td><img src="docs/assets/trace.webp" alt="Tracing a word"></td>
    <td><img src="docs/assets/move-cursor.webp" alt="Moving the cursor with two resting fingers"></td>
  </tr>
  <tr>
    <td align="center"><sub>Trace a word: tap the first letter twice, keep the finger down, slide</sub></td>
    <td align="center"><sub>Rest two fingers, then glide the cursor over the text</sub></td>
  </tr>
</table>

<img src="docs/assets/home.jpg" alt="The Sinea window: the Home page with the daily banner, quick insights and the history of sent texts">

## How it works

```mermaid
flowchart LR
  pad([Trackpad]) -- "pointer" --> trace["Trace on the<br/>floating keyboard"]
  pad -- "raw contacts<br/>MultitouchSupport" --> gestures["Taps, swipes,<br/>resting fingers"]
  trace --> word["Word decoder<br/>shape matching, lexicon,<br/>personal model"]
  trace --> flow["Flow<br/>Core ML CTC network,<br/>beam search, n-gram model"]
  word --> draft["Draft"]
  flow --> draft
  gestures --> draft
  draft -- "send" --> cleanup["Clean-up<br/>Apple Foundation Models"]
  cleanup --> app([Frontmost app])
```

- **A word** is matched against the shapes of the words of the lexicon, weighted by the
  previous words and by what you wrote before (`Sources/SineaCore`).
- **A sentence** traced in one stroke is resampled and read by a small convolutional
  network with attention (CTC output, one key per step); a beam search walks the
  lexicon's trie with a French language model to decide where each word ends
  (`Sources/SineaFlow`, trained by `Training/`).
- **Gestures** come from the trackpad's raw contacts, read through Apple's private
  `MultitouchSupport` framework, since macOS does not send them to an inactive app
  (`Sources/Sinea/System`).
- **On send**, the text is cleaned up by the on-device Apple Intelligence model, checked
  so that no traced word is replaced, then pasted into the frontmost app and the
  clipboard restored (`Sources/SineaAssist`).

## Built with

| Product | What it does here |
|---|---|
| [Swift 6.4](https://swift.org) and SwiftPM | The whole app, strict concurrency, no Xcode project |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) and AppKit | The floating keyboard, the Sinea window, the onboarding |
| [Core ML](https://developer.apple.com/documentation/coreml) | The network that reads sentences traced in one stroke |
| [Foundation Models](https://developer.apple.com/documentation/foundationmodels) | The clean-up on send, on device |
| [Sparkle](https://sparkle-project.org) | Updates, outside the App Store |
| [Polar](https://polar.sh) | Licence keys and the free trial |
| [PyTorch](https://pytorch.org) and [coremltools](https://github.com/apple/coremltools) | Training the Flow network and exporting it |
| [Instrument Serif](https://github.com/Instrument/instrument-serif) | The display typeface |

Plus Swift Testing, swift-format, uv and Ruff.

## Getting started

### Prerequisites

- macOS 26 or later, on a Mac with a Force Touch trackpad
- Xcode 27.3 (Swift 6.4) to build
- Apple Intelligence turned on, for the clean-up (optional)

### Build and run

```bash
git clone https://github.com/LenySauzet/sinea.git
cd sinea
swift test
Scripts/bundle.sh
open build/Sinea.app
```

`Scripts/bundle.sh` writes `build/Sinea.app` and signs it with a local self-signed
certificate, created on the first build, so the Accessibility permission survives
rebuilds. Sinea asks for it to type into other apps; without it, the text stays on the
clipboard.

Whole-sentence tracing needs a French language model of about 250 MB that is not in the
repository (see [Language model](#language-model)). `Scripts/bundle.sh` refuses to
build without it; the tests do not need it.

### Environment

Every variable is optional and read by `Scripts/bundle.sh`.

| Variable | What it does |
|---|---|
| `SINEA_SIGNING_IDENTITY` | Signs with a real identity, such as a Developer ID, instead of the local certificate |
| `SINEA_POLAR_ORGANIZATION_ID` | Turns licensing on. Without it there is no trial and no reminder |
| `SINEA_TRIAL_DAYS` | Length of the trial, 14 days by default |
| `SINEA_PURCHASE_URL`, `SINEA_CUSTOMER_PORTAL_URL` | Where Buy and Manage lead |
| `SINEA_POLAR_SANDBOX` | `1` uses Polar's sandbox API |
| `SINEA_UPDATE_FEED_URL`, `SINEA_UPDATE_PUBLIC_KEY` | Turns updates on: the appcast and its EdDSA public key |
| `SINEA_FEEDBACK_URL` | Adds Send Feedback… to the menu |

## Gestures

| Gesture or key | What it does |
|---|---|
| Swipe down with three fingers, anywhere, or `⌥ Space` | Opens or closes the keyboard |
| Tap the first letter twice, keep the finger down, slide, lift | Writes the word, or the whole sentence traced in one stroke |
| Click a key | Types that key |
| Swipe up with two fingers, or `⏎` | Sends: the text is cleaned up, then typed into the app |
| `⌥⏎` | Sends as traced, without clean-up |
| Tap with two fingers | Deletes the previous letter, or the selection |
| Tap with three fingers, or click with two | Deletes the previous word; keep three fingers down to keep deleting |
| Swipe left or right with two fingers | Undo, redo |
| Rest two fingers, then move them | Floating cursor: it glides over the text and lands where you lift; hold the click to select |
| `⇥`, `⇧⇥` | Next or previous reading of the last word |
| `⎋` or `⌘W` | Cancels the gesture in progress, otherwise closes |

The usual macOS editing shortcuts work in the text, and the Gestures page of the Sinea
window shows each gesture as an animation.

## Privacy

Everything stays on the Mac and Sinea makes no network call, except for licence
checks and updates once they are configured. Traces, sent texts, learned words, Practice
progress and statistics are kept in `~/Library/Application Support/Sinea`, can be
turned off, and are erased one kind at a time in Settings › Privacy & Data. Practice
recordings leave the Mac only through an explicit export, to help improve
whole-sentence tracing.

## Language model

The language model is built from [Tatoeba](https://tatoeba.org) and
[OpenSubtitles](https://opus.nlpl.eu/OpenSubtitles/corpus/version/OpenSubtitles), and is
not redistributed. Put the French Tatoeba sentences in
`~/Library/Caches/Sinea/corpora/fra_sentences.tsv` and OpenSubtitles in
`~/Library/Caches/Sinea/corpora/opensubtitles/fr.txt.gz`, then:

```bash
swift run -c release SineaBench --export-lexicon ~/Library/Caches/Sinea/flow/lexicon-fr.txt
cd Training
uv run python -m flow.lmbuild
uv run python -m flow.prune --threshold -1 -1 1e9 --output ~/Library/Caches/Sinea/flow/language-fr-no4.glm
cp ~/Library/Caches/Sinea/flow/language-fr-no4.glm ../Resources/Flow/language-fr.glm
```

After a new build, update its checksum with
`cd Resources/Flow && shasum -a 256 language-fr.glm > language-fr.glm.sha256`. The
network, its data and the decoder are described in [Training/README.md](Training/README.md).

## Scripts

| Command | What it does |
|---|---|
| `Scripts/check.sh` | Everything CI checks: format, no comments, a build without warnings, the tests, Ruff |
| `Scripts/bundle.sh` | Builds and signs `build/Sinea.app` |
| `Scripts/renders.sh record`, `compare` | Renders every screen off-screen and lists the ones that changed |
| `swift run -c release SineaBench` | Measures word and sentence decoding on simulated and recorded traces |
| `swift Scripts/build-lexicons.swift` | Rebuilds the word lists |

`Bench/index.html` measures the typing speed of any input method in a browser.

## Project structure

```
Sources/
├── SineaCore/           # Pure logic: drafts, decoders, lexicons, personal model, Practice, activity
├── SineaFlow/           # Whole-sentence tracing: Core ML network, trie, beam search, language model
├── SineaAssist/         # The clean-up with Apple Foundation Models
├── SineaSimulation/     # Synthetic traces for the tests and the bench
├── SineaBench/          # The command-line bench
└── Sinea/               # The app
    ├── Overlay/         # The floating keyboard and the text being written
    ├── Typing/          # The typing session, split by concern
    ├── Hub/             # The Sinea window: Home, Insights, Practice, Dictionary, Snippets, Gestures
    ├── Onboarding/      # The welcome window
    ├── Settings/        # The settings and their panes
    ├── Design/          # Tokens, motion, and the component kit
    └── ...              # Permissions, data, licence, updates, inbox, system bridges
Tests/                   # Swift Testing, including off-screen renders of every screen
Training/                # The Python pipeline of the Flow network and language model
Resources/               # Lexicons, test sentences, the Flow network, icons, fonts, banners
```

[`AGENTS.md`](AGENTS.md) holds the architecture, the conventions and the commands in
detail.

## License

The code is under the [PolyForm Noncommercial License 1.0.0](LICENSE): it can be read,
studied, changed and used for any noncommercial purpose; commercial use is reserved.
Third-party data keeps its own licence, listed in [NOTICE.md](NOTICE.md). The banner
photographs in `Resources/Plates` stay © Lény Sauzet.
