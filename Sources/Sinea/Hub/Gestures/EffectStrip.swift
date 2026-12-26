import AppKit
import SwiftUI

struct EffectStrip: View {
    static let height: CGFloat = 32
    static let sentence = "sounds good to me"
    private static let font = NSFont.systemFont(ofSize: 14, weight: .medium)
    private static let caretColor = Color(hex: 0xB39BFF)

    let demo: GestureDemo
    let frame: GestureFrame
    var opacity = 1.0

    var body: some View {
        Group {
            switch demo {
            case .openAnywhere, .openFromPill, .close:
                MiniWidget(openness: frame.unfold)
            default:
                capsule
            }
        }
        .opacity(opacity)
        .accessibilityHidden(true)
    }

    private var capsule: some View {
        content
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white.opacity(0.92))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 14)
            .frame(minWidth: 72, minHeight: Self.height)
            .background(
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: 0x1D1D26), Color(hex: 0x14141A)], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(0.5), radius: 10, y: 6)
            )
            .overlay(
                Capsule(style: .continuous).strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.16), .white.opacity(0.05)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 0.75))
    }

    @ViewBuilder
    private var content: some View {
        let e = frame.effect
        switch demo {
        case .send, .sendAsTraced:
            ZStack {
                let out = Easing.segment(e, 0, 0.6)
                let into = Easing.segment(e, 0.3, 1)
                Text(Self.sentence)
                    .offset(y: -14 * out)
                    .blur(radius: 4 * out)
                    .opacity(1 - out)
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color(hex: 0x5FD39A))
                    Text(demo == .send ? "Sent" : "Sent as traced")
                }
                .scaleEffect(0.9 + 0.1 * into)
                .offset(y: 8 * (1 - into))
                .opacity(into)
            }
        case .trace:
            HStack(spacing: 0) {
                Text("sinea")
                    .blur(radius: 6 * (1 - e))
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
                        .blur(radius: 6 * (1 - reveal))
                        .scaleEffect(0.9 + 0.1 * reveal, anchor: .leading)
                        .opacity(reveal)
                        .overlay {
                            if index == demo.tracedWords.count - 1 {
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .strokeBorder(Self.caretColor.opacity(0.7 * Easing.bump(e)), lineWidth: 1)
                                    .padding(.leading, 3)
                                    .padding(-3)
                            }
                        }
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
                    .blur(radius: 5 * e)
                    .offset(x: -6 * e)
                    .opacity(1 - e)
                    .revealed(Self.width("me") * (1 - e))
                caret
            }
        case .undo, .redo:
            HStack(spacing: 0) {
                Text("sounds good to ")
                Text("me")
                    .blur(radius: 5 * (1 - e))
                    .opacity(e)
                    .revealed(Self.width("me") * e)
                caret
            }
        case .moveCursor:
            let start = Self.width("sounds")
            let end = Self.width("sounds good to")
            Text(Self.sentence)
                .overlay(alignment: .leading) {
                    caret.offset(x: start + (end - start) * frame.caret)
                }
        case .otherReadings:
            ZStack {
                HStack(spacing: 0) {
                    Text("sounds ")
                    Text("good")
                        .padding(.horizontal, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(GestureCanvas.accent.opacity(0.4 * min(e * 3, 1)))
                        )
                        .padding(.horizontal, -2)
                    Text(" to me")
                }
                .offset(y: -12 * Easing.segment(e, 0.3, 0.7))
                .blur(radius: 4 * Easing.segment(e, 0.3, 0.7))
                .opacity(1 - Easing.segment(e, 0.3, 0.7))
                HStack(spacing: 6) {
                    ForEach(["good", "food", "hood", "goods"], id: \.self) { word in
                        Text(word)
                            .font(.system(size: 13, weight: word == "good" ? .semibold : .medium))
                            .foregroundStyle(word == "good" ? .white : .white.opacity(0.7))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(
                                    word == "good" ? GestureCanvas.accent.opacity(0.55) : .white.opacity(0.06)))
                    }
                }
                .scaleEffect(0.94 + 0.06 * Easing.segment(e, 0.55, 1))
                .offset(y: 8 * (1 - Easing.segment(e, 0.55, 1)))
                .opacity(Easing.segment(e, 0.55, 1))
            }
        case .openAnywhere, .openFromPill, .close:
            EmptyView()
        }
    }

    private var caret: some View {
        RoundedRectangle(cornerRadius: 1, style: .continuous)
            .fill(Self.caretColor)
            .frame(width: 2, height: 17)
            .padding(.leading, 1)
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
