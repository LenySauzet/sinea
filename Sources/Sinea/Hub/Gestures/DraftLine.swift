import AppKit
import SwiftUI

struct DraftLine: View {
    static let sentence = "sounds good to me"
    private static let cleaned = "Sounds good to me."
    private static let placeholder = "Point at a letter, tap, trace, lift"
    private static let fontSize = Metrics.draftFontSize * MiniWidget.scale * 1.2
    private static let font = NSFont.systemFont(ofSize: fontSize)
    private static let flight: CGFloat = 54

    let demo: GestureDemo
    let frame: GestureFrame

    var body: some View {
        content
            .font(.system(size: Self.fontSize))
            .foregroundStyle(Palette.primaryText)
            .lineLimit(1)
            .fixedSize()
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        let e = frame.effect
        switch demo {
        case .openAnywhere, .openFromPill, .close:
            HStack(spacing: 0) {
                caret
                Text(Self.placeholder).foregroundStyle(Palette.tertiaryText)
            }
        case .send, .sendAsTraced:
            let rise = Easing.segment(e, 0.18, 1)
            let clean = demo == .send ? Easing.easeInOut(Easing.segment(e, 0, 0.3)) : 0
            ZStack(alignment: .leading) {
                ZStack(alignment: .leading) {
                    Text(Self.sentence).opacity(1 - clean)
                    Text(Self.cleaned).opacity(clean)
                }
                .offset(y: -Self.flight * rise)
                .scaleEffect(1 - 0.06 * rise, anchor: .leading)
                .blur(radius: 3 * Easing.segment(rise, 0.5, 1))
                .opacity(1 - Easing.segment(rise, 0.55, 1))
                caret
                    .offset(x: Self.width(Self.sentence))
                    .opacity(1 - Easing.segment(e, 0, 0.15))
                caret.opacity(Easing.segment(e, 0.3, 0.6))
            }
        case .trace:
            HStack(spacing: 0) {
                Text("sinea")
                    .blur(radius: 4 * (1 - e))
                    .scaleEffect(0.92 + 0.08 * e, anchor: .leading)
                    .opacity(e)
                    .revealed(Self.width("sinea") * e)
                caret
            }
        case .sentence:
            HStack(spacing: 0) {
                ForEach(Array(demo.tracedWords.enumerated()), id: \.offset) { index, word in
                    let reveal = index < frame.reveals.count ? frame.reveals[index] : 0
                    let spaced = index == 0 ? word : " " + word
                    Text(spaced)
                        .blur(radius: 4 * (1 - reveal))
                        .scaleEffect(0.9 + 0.1 * reveal, anchor: .leading)
                        .opacity(reveal)
                        .revealed(Self.width(spaced) * reveal)
                }
                caret
            }
        case .typeKey:
            HStack(spacing: 0) {
                Text("sounds good to m")
                Text("e")
                    .scaleEffect(0.6 + 0.4 * e, anchor: .bottomLeading)
                    .opacity(e)
                    .revealed(Self.width("e") * e)
                caret
            }
        case .deleteLetter:
            HStack(spacing: 0) {
                Text("sounds good to m")
                Text("e")
                    .scaleEffect(1 - 0.4 * e, anchor: .bottomLeading)
                    .opacity(1 - e)
                    .revealed(Self.width("e") * (1 - e))
                caret
            }
        case .deleteWord:
            HStack(spacing: 0) {
                Text("sounds good to ")
                Text("me")
                    .blur(radius: 3 * e)
                    .offset(x: -4 * e)
                    .opacity(1 - e)
                    .revealed(Self.width("me") * (1 - e))
                caret
            }
        case .undo:
            HStack(spacing: 0) {
                Text("sounds good to ")
                Text("me")
                    .foregroundStyle(Palette.selectedText.mix(with: Palette.primaryText, by: Easing.segment(e, 0.5, 1)))
                    .blur(radius: 3 * (1 - e))
                    .offset(x: -4 * (1 - e))
                    .opacity(e)
                    .revealed(Self.width("me") * e)
                caret
            }
        case .redo:
            HStack(spacing: 0) {
                Text("sounds good to ")
                Text("me")
                    .blur(radius: 3 * e)
                    .offset(x: -4 * e)
                    .opacity(1 - e)
                    .revealed(Self.width("me") * (1 - e))
                caret
            }
        case .moveCursor:
            let start = Self.width(Self.sentence)
            let end = Self.width("sounds good")
            Text(Self.sentence)
                .overlay(alignment: .leading) {
                    caret.offset(x: start + (end - start) * frame.caret - Self.caretWidth / 2)
                }
        case .otherReadings:
            let lit = Easing.segment(e, 0, 0.3)
            HStack(spacing: 0) {
                Text("sounds ")
                Text("good")
                    .foregroundStyle(Palette.selectedText.mix(with: Palette.primaryText, by: 1 - lit))
                    .padding(.horizontal, 1.5)
                    .background(RoundedRectangle(cornerRadius: 2.5, style: .continuous).fill(Palette.selection.opacity(lit)))
                    .padding(.horizontal, -1.5)
                Text(" to me")
            }
        }
    }

    private static var caretWidth: CGFloat { Caret.width * MiniWidget.scale }

    private var caret: some View {
        Capsule()
            .fill(Palette.caret)
            .frame(width: Self.caretWidth, height: Metrics.draftLineHeight * MiniWidget.scale)
            .shadow(color: Palette.caret.opacity(0.7), radius: 2)
            .padding(.horizontal, 0.5)
    }

    static func width(_ text: String) -> CGFloat {
        ceil(NSAttributedString(string: text, attributes: [.font: font]).size().width)
    }
}

extension View {
    fileprivate func revealed(_ width: CGFloat) -> some View {
        fixedSize().frame(width: max(width, 0), alignment: .leading)
    }
}
