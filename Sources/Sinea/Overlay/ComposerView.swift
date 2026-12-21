import SineaCore
import SwiftUI

struct ComposerView: View {
    private static let draftInset: CGFloat = 8

    let typing: TypingState
    @Binding var draftHeight: CGFloat
    let maximumDraftHeight: CGFloat
    let departure: Departure?
    let actions: OverlayActions
    var prompt: String?

    var body: some View {
        VStack(spacing: 0) {
            DraftView(
                typing: typing, placeholder: placeholder, isPlaceholderActive: isPromptActive, maximumHeight: maximumDraftHeight,
                isDeparting: departure != nil, onSelect: actions.select, onGlide: actions.placeCaret, height: $draftHeight
            )
            .padding(.horizontal, Self.draftInset)
            Spacer(minLength: 0)
            Group {
                if let prompt = typing.phrasePrompt {
                    RecordingProgress(prompt: prompt, onExport: actions.exportRecordings)
                } else {
                    SuggestionStrip(typing: typing, onSelect: actions.selectSuggestion)
                }
            }
            .opacity(typing.caretGlide == nil ? 1 : 0)
            .animation(Motion.quick, value: typing.caretGlide == nil)
            .frame(height: Metrics.suggestionHeight)
            KeyboardSurface(typing: typing, onInput: actions.pointer)
        }
        .padding(Metrics.panelPadding)
        .overlay {
            if let departure {
                DepartingText(
                    text: departure.text,
                    horizontalInset: Metrics.panelPadding + Self.draftInset,
                    bottomInset: Metrics.panelPadding + Metrics.suggestionHeight + Metrics.keyboardSize(typing.layout).height
                )
                .id(departure.id)
            }
        }
    }

    private var isPromptActive: Bool {
        typing.phrasePrompt.map { $0.isTraced || $0.isFinished } ?? false
    }

    private var placeholder: String {
        if let prompt = typing.phrasePrompt { return prompt.sentence ?? "All sentences traced. Thank you for helping Sinea learn!" }
        if let prompt { return prompt }
        return "Point at a letter, tap, trace, lift"
    }
}
