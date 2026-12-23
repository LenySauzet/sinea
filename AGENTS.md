# Sinea

macOS 26+ menu-bar app: a floating keyboard you write on by swiping on the trackpad, then the text is inserted into the frontmost app. SwiftPM only (no Xcode project), Swift 6.4 toolchain (Xcode 27.3), Swift 6 language mode. The README is the French, user-facing document; this file is for contributors and coding agents.

## Commands

- Everything CI checks: `Scripts/check.sh` (format lint, comment grep, warning-free build, tests, ruff).
- Build: `swift build`. Tests: `swift test`, with `--filter <Suite>` while iterating; the full suite must pass.
- Format: `swift format -i -r -p Package.swift Sources Tests`. Lint: `swift format lint --strict -r -p Package.swift Sources Tests`.
- App bundle: `Scripts/bundle.sh` writes `build/Sinea.app` and signs it. It needs `Resources/Flow/language-fr.glm`, which is not in git (see below).
- Bench: `swift run -c release SineaBench` (word vs phrase decoding), `--flow <model>`, `--flow-tune <model>`, `--flow-revise <model>`, `--export-lexicon <path>`. `<model>` is a `.mlpackage` name inside `~/Library/Caches/Sinea/flow`, not a path.
- Bench environment overrides: phrase decoder `LM`, `BONUS`, `GAP`, `STEP`; Flow beam (`--flow`) `LM`, `BONUS`, `BEAM`, `TEMPERATURE`, `PRUNE`, `LIVEPRUNE`; live transcript `SETTLE`, `AGREE`, `CONFIRM`; `TEMPERATURES=a,b` (`--flow-tune` grid); `SPLIT=test|validation|train`, `PHRASES=<phrases.jsonl>`, `FLOWLM=<.glm name in the flow cache>`; `WORDS=1` evaluates single words instead of phrases.
- Training (Python, uv): `cd Training && uv run python -m flow.<module>`. Lint: `uv run --only-group dev ruff check . && uv run --only-group dev ruff format --check .`.
- Parallel agents: give each its own build directory, `swift build --scratch-path <dir>` / `swift test --scratch-path <dir>` (or `SINEA_SCRATCH_PATH=<dir> Scripts/check.sh`), to avoid `.build` lock contention.

## Layout

- `Sources/SineaCore`: pure logic, no AppKit. Draft and text editing, composer rules, keyboard layouts, lexicon, gesture decoder, phrase decoder, personal model, multitouch recognisers. Most tests live here.
- `Sources/SineaFlow`: whole-sentence mode. CoreML CTC network, gesture trie, beam decoder, n-gram language model (`GLM1` format up to 4-grams, shipped pruned to trigrams, memory-mapped).
- `Sources/SineaSimulation`: synthetic traces for tests and the bench.
- `Sources/SineaAssist`: text clean-up with Apple Foundation Models.
- `Sources/SineaCore/Activity`: per-day activity (`Day`, `ActivityTotals`, `ActivityLog`) and the derived values for progress screens (activity grid, writing milestones).
- `Sources/Sinea` (the app): `App` (entry point, wiring, menu bar icon, `DockPresence` switching to a regular app while a titled window is open; `App/Menu` holds `AppMenu`, the single menu model rendered both in the menu bar and in the pill's context menu), `Hub` (the "Sinea" window: `HubWindow`, `HubView` with its custom `HubSidebar` (collapsible to an icon rail by `SidebarToggle` or ⌃⌘S; `SidebarBrand` with the monochrome `BrandMark`; `SidebarRow`, one sliding `SidebarSelection` pill placed by anchor preference and a `SidebarHoverHighlight` that follows the pointer), a constant titlebar row (`SidebarToggle` at left, `HubTitlebarActions` at right: pause, appearance, open keyboard), the inset content panel and the `SettingsOverlay`, one file per sidebar section; `Hub/Gestures` holds `GestureStage`, the animated gesture demo, and the `GestureDemo` cases it plays), `Onboarding` (always-dark welcome window: `OnboardingModel`, `OnboardingView`, one file per step in `Onboarding/Steps`; the trackpad and first-sentence steps use the real widget: the three-finger swipe opens it and moves on, and `OverlayController.sendCapture` hands the sent sentence to `TracingSandbox` instead of typing it, while the page only plays a looping example), `Permissions` (`PermissionCenter`: live status and System Settings pane of every capability, plus feature availability with reasons), `Data` (`Journal`, `StoredValue` for JSON files written off the main thread, `DataStore` erasing data by `DataCategory`), `Design` (metrics, palette, motion, `PointerWindow` holding the pointing-hand areas (`PointingHandView`), re-asserted by `App/SineaApplication` (the `NSPrincipalClass`) once each mouse event has reached every window, since the menu bar item's window resets the arrow on every move, `rigidScrollEdges()` which every ScrollView content applies, `scrollEdgeFade()` which every ScrollView applies (a fixed `Metrics.scrollFade` eased gradient per edge whose strength eases in over the first points of hidden content, measured past the scroll view's content insets since hub scroll views extend under the titlebar), locking elasticity; SwiftUI scroll views still overshoot on real trackpad gestures, so `SineaApplication` also hands every scroll event to `RigidScrollEdgesView.holdEdges(after:)`, which pulls the scroll views under the pointer back inside their range after each event and for a second of display frames after the gesture, typography with the serif `DisplayRole`, flow layout, the window tokens of the design contract; `Design/Components` holds the component kit shared by several screens: pill and icon button styles, chips, sliding segment, stat card, tooltips, toasts, banners (part of each page, never dismissable), `EmptyHero` (the empty-list card: serif title, actions right below, italic caption at the bottom), the `ribbonFlourish` background (a constant-width chain of large round loops running from top left to bottom right, for large, airy cards: About and the empty Dictionary and Text Shortcuts lists) and the procedural exposure plates; `ShellRehearsal/kit` renders all of it), `Overlay` (panel, SwiftUI views, AppKit pointer and key input; `Overlay/Draft` renders the text being written), `Typing` (observable typing state and the `TypingSession` split by concern), `Settings` (the store; `SettingsView`, the panel the hub presents over itself for ⌘, and every Settings deep link, with its `SettingsSidebar`; one file per Settings tab, and the grouped-card pieces they share: `SettingsPane`, `SettingsGroup`, `SettingsRow`, `SettingsToggle`; the chosen `Appearance` is applied app-wide through `NSApp.appearance`), `System` (hotkey, event tap, private `MultitouchSupport` via dlopen in `TrackpadSurface`, insertion).
- `Sources/SineaBench`: command-line evaluation.
- `Resources/`: lexicons, test phrases, Flow model files, the menu bar template icons (`MenuBar`: the app icon's own lighting turned into opacity, one variant for a light menu bar and one for a dark one picked at draw time from the menu bar appearance, plus attention variants, dedicated 1x and 2x; generated by `sinea-archive/design/menubar-v4`), the brand mark (`Brand/SineaMark.png` and `SineaMarkDark.png`, the same lighting-to-opacity rendering as the menu bar icon, drawn by `BrandMark` as a template for the current colour scheme; tests load them through `ShellStage.registerFonts`), the Instrument Serif display font (`Fonts`, OFL, loaded through `ATSApplicationFontsPath`; render tests register it with `ShellStage.registerFonts`). Loaded with `Bundle.main` and copied by `Scripts/bundle.sh`; they are not SwiftPM resources. Tests read fixtures through `#filePath`.
- `Training/`: Python pipeline for the Flow network and language model (see `Training/README.md`).
- `Bench/index.html`: standalone typing-speed bench page.

## Language model

`Resources/Flow/language-fr.glm` (about 250 MB) is built from Tatoeba and OpenSubtitles and is not distributed: it is git-ignored and rebuilt with `flow.lmbuild` then `flow.prune` (exact commands and corpus locations in the README, "Modèle de langue"). `Resources/Flow/language-fr.glm.sha256` is committed and checked by `bundle.sh`; update it when you retrain. Without the file, the app still runs with whole-sentence tracing disabled (`DecoderStore.loadFlowParts` returns nil), and no test needs it.

## Conventions (hard rules)

- No comments of any kind (`//`, `///`, `/* */`, MARK) in Swift or Python. Names carry the meaning. Only the `// swift-tools-version` line is allowed.
- No speculative abstractions, single-conformer protocols, forwarding wrappers, defensive noise or TODOs.
- One main type per file, file name = type name. `public` only when another module needs it, `private` by default, `final` classes.
- The app and widget-test targets default to `MainActor`; value types used by SwiftUI off the main actor (`Shape`, `Layout`, layout keys) are `nonisolated`. Heavy work (decoding, model loading, file I/O) is `@concurrent` or on a background queue. Zero warnings: warnings are errors.
- Swift Testing (`@Test`, `#expect`), no XCTest. Tests must not need the `.glm`, the network or Apple Intelligence, and must stay fast and deterministic.
- UI strings in English. Don't change tuned constants (thresholds, weights, timings, colours) without a measurement.

## Verifying UI without a screen capture

`SINEA_FRAMES=/tmp/sinea-frames swift test --filter WidgetRehearsal` (overlay) or `--filter ShellRehearsal` (hub, Settings, onboarding, menu bar icon) renders the scenes off-screen and writes PNGs to that folder; open them to check visuals. Never take real screen captures, and never launch or kill the installed app, unless asked.

## Data

The app writes local JSON-lines journals to `~/Library/Application Support/Sinea` (`traces`, `flows`, `phrases`, `sends`), plus `personal.json` and `activity.json`. They are personal data: never commit them or copy them into the repo.
