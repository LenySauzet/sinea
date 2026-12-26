import SineaCore
import SwiftUI

struct DraftView: View {
    private struct PointerSelection {
        let anchor: Int
        let word: Range<Int>?
        var dragged = false
    }

    private nonisolated struct PlacedSegment: Equatable {
        let range: Range<Int>
        let frame: CGRect
    }

    private static let dragThreshold: CGFloat = 3
    private static let bulkChangeThreshold = 3
    private static let selectionInset: CGFloat = 1.5
    private static let selectionRadius: CGFloat = 5
    private static let lineSnap: CGFloat = 0.45
    private static let ghostVisibility: ClosedRange<CGFloat> = 3...11
    private static let ghostOpacityLimit = 0.75
    private static let glideOvershoot = CGSize(width: 12, height: Metrics.draftLineHeight / 2)
    private static let landingDelay = Duration.milliseconds(140)
    private static let caretBleed: CGFloat = 8
    private static let placeholderGap: CGFloat = 3
    private static let overflowTolerance: CGFloat = 0.5

    let typing: TypingState
    let placeholder: String
    let isPlaceholderActive: Bool
    var marks: [PracticeVerdict.Mark]?
    let maximumHeight: CGFloat
    let isDeparting: Bool
    let onSelect: (Range<Int>) -> Void
    let onGlide: (Int) -> Void
    @Binding var height: CGFloat

    @State private var contentHeight: CGFloat = 0
    @State private var scrollOffset: CGFloat = 0
    @State private var caretFrame: CGRect?
    @State private var glideOrigin: CGPoint?
    @State private var floatingPoint: CGPoint?
    @State private var textWidth: CGFloat = 0
    @State private var settledSegmentCount = 0
    @State private var segmentFrames: [Range<Int>: CGRect] = [:]
    @State private var pointerSelection: PointerSelection?
    @State private var lastClick: (time: Date, offset: Int)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let arrangement = DraftArrangement(typing: typing)
        let transition = wordTransition(segmentCount: arrangement.segments.count)
        ZStack(alignment: .topLeading) {
            selectionHighlight(geometry(of: arrangement.segments))
            FlowLayout(spaceWidth: Metrics.draftSpaceWidth, lineHeight: Metrics.draftLineHeight) {
                ForEach(isDeparting ? [] : arrangement.items) { item in
                    itemView(item, focus: arrangement.selectionFocus, transition: transition)
                }
            }
            .transaction { $0.animation = nil }
            if typing.draft.isBlank, typing.composing == nil, !isDeparting {
                placeholderText
                    .id(placeholder)
                    .transition(
                        .asymmetric(
                            insertion: .materialize(scale: 0.97, blur: 6, anchor: .leading).animation(
                                Motion.settle.delay(isPlaceholderActive ? 0 : 0.18)),
                            removal: isPlaceholderActive ? .lift : .materialize(scale: 0.97, blur: 6, anchor: .leading)
                        ))
            }
        }
        .font(.system(size: Metrics.draftFontSize))
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { textWidth = $0 }
        .coordinateSpace(.draftText)
        .onPreferenceChange(CaretFrameKey.self) { caretFrame = $0 }
        .contentShape(Rectangle())
        .gesture(pointerGesture)
        .padding(.vertical, Metrics.draftVerticalPadding)
        .animation(Motion.reveal, value: isDeparting)
        .animation(Motion.settle, value: placeholder)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { contentHeight = $0 }
        .offset(y: -scrollOffset)
        .frame(maxHeight: height, alignment: .top)
        .clipShape(HorizontalBleed(amount: Self.caretBleed))
        .mask {
            DraftFadeMask(top: fade(scrollOffset), bottom: fade(contentHeight - scrollOffset - height)).padding(
                .horizontal, -Self.caretBleed)
        }
        .overlay(alignment: .topLeading) { floatingCaret }
        .onChange(of: contentHeight) { fit() }
        .onChange(of: maximumHeight) { fit() }
        .onChange(of: isDeparting) { fit() }
        .onChange(of: typing.draft.revision) {
            let segments = DraftSegment.segments(of: typing.draft.text)
            settledSegmentCount = segments.count
            let ranges = Set(segments.map(\.range))
            segmentFrames = segmentFrames.filter { ranges.contains($0.key) }
            revealCaret()
        }
        .onChange(of: caretFrame) { revealCaret() }
        .onChange(of: typing.caretGlide == nil) { _, ended in ended ? land() : liftCaret() }
        .onChange(of: typing.caretGlide?.travel) { glide() }
        .onAppear {
            fit()
            typing.lineTarget = { offset, motion, forward in lineTarget(from: offset, by: motion, forward: forward) }
        }
    }

    private var placeholderText: some View {
        let words = placeholder.split(separator: " ")
        let marks = marks.flatMap { $0.count == words.count ? $0 : nil }
        return FlowLayout(spaceWidth: Metrics.draftSpaceWidth, lineHeight: Metrics.draftLineHeight) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                let mark = marks?[index]
                Text(word)
                    .foregroundStyle(placeholderInk(mark))
                    .overlay(alignment: .bottom) {
                        if let mark, !mark.isMatched {
                            MissMark()
                                .transition(.opacity)
                        }
                    }
                    .padding(.leading, index == 0 ? Caret.width + Self.placeholderGap : 0)
                    .flowItem(.inline(spaced: index > 0))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: isPlaceholderActive)
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: marks)
        .accessibilityElement(children: .combine)
    }

    private func placeholderInk(_ mark: PracticeVerdict.Mark?) -> Color {
        guard isPlaceholderActive else { return Palette.tertiaryText }
        return mark.map { $0.isMatched ? Palette.primaryText : Palette.secondaryText } ?? Palette.primaryText
    }

    @ViewBuilder
    private func itemView(_ item: DraftItem, focus: Int?, transition: AnyTransition) -> some View {
        switch item {
        case .segment(let segment):
            segmentView(segment, focus: focus, transition: transition)
        case .composing(let text, _, let settled, let steady, let spaced):
            composingText(text, settled: settled, steady: steady)
                .contentTransition(.opacity)
                .flowItem(.inline(spaced: spaced))
                .transition(.opacity.animation(Motion.quick))
        case .caret(let spaced):
            Caret(height: Metrics.draftLineHeight - 1, ghost: ghostOpacity)
                .flowItem(.inline(spaced: spaced))
        case .completion(let remainder):
            Text(remainder)
                .foregroundStyle(Palette.tertiaryText)
                .flowItem(.inline(spaced: false))
                .transition(.opacity.animation(Motion.quick))
        }
    }

    private func composingText(_ text: String, settled: Int, steady: Int) -> Text {
        let firm = text.index(text.startIndex, offsetBy: min(max(settled, 0), text.count))
        let live = text.index(text.startIndex, offsetBy: min(max(steady, settled, 0), text.count))
        let settledText = Text(text[..<firm]).foregroundStyle(Palette.primaryText)
        let steadyText = Text(text[firm..<live]).foregroundStyle(Palette.primaryText.opacity(0.62))
        let liveText = Text(text[live...]).foregroundStyle(
            LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
        return Text("\(settledText)\(steadyText)\(liveText)")
    }

    @ViewBuilder
    private func segmentView(_ segment: DraftSegment, focus: Int?, transition: AnyTransition) -> some View {
        switch segment.kind {
        case .lineBreak:
            Color.clear
                .frame(width: 0, height: 0)
                .flowItem(.lineBreak)
        case .word, .mark:
            let selection = typing.draft.selection
            let count = segment.text.count
            let start = min(max(selection.lowerBound - segment.range.lowerBound, 0), count)
            let end = min(max(selection.upperBound - segment.range.lowerBound, start), count)
            let caret = (selection.isEmpty && typing.composing == nil ? selection.lowerBound : focus).map { $0 - segment.range.lowerBound }
            Text(Self.styled(segment.text, selected: start..<end))
                .foregroundStyle(Palette.primaryText.opacity(end > start && typing.composing != nil ? 0.35 : 1))
                .overlay(alignment: .leading) {
                    if let caret, caret > 0, caret < count {
                        Caret(height: Metrics.draftLineHeight - 1, ghost: ghostOpacity)
                            .padding(.leading, TextAdvance.offset(to: caret, in: segment.text))
                    }
                }
                .overlay(alignment: .bottom) {
                    if segment.range == typing.doubtfulWord {
                        DoubtMark()
                            .transition(.opacity.animation(Motion.quick))
                    }
                }
                .onGeometryChange(for: PlacedSegment.self) {
                    PlacedSegment(range: segment.range, frame: $0.frame(in: .draftText))
                } action: {
                    segmentFrames[$0.range] = $0.frame
                }
                .flowItem(.inline(spaced: segment.isSpaced))
                .transition(transition)
        }
    }

    private func wordTransition(segmentCount: Int) -> AnyTransition {
        guard typing.animatesEdits, abs(segmentCount - settledSegmentCount) <= Self.bulkChangeThreshold else { return .identity }
        return .asymmetric(
            insertion: AnyTransition.word.animation(Motion.settle),
            removal: AnyTransition.opacity.animation(Motion.quick)
        )
    }

    private func selectionHighlight(_ geometry: DraftGeometry) -> some View {
        let selection = typing.draft.selection
        let lines = selection.isEmpty || typing.composing != nil ? [] : geometry.selectionLines(for: selection, inset: Self.selectionInset)
        return ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
            RoundedRectangle(cornerRadius: Self.selectionRadius, style: .continuous)
                .fill(Palette.selection)
                .frame(width: line.width, height: line.height)
                .offset(x: line.minX, y: line.minY)
        }
        .transaction { $0.animation = nil }
    }

    private func geometry(of segments: [DraftSegment]) -> DraftGeometry {
        DraftGeometry(segments: segments, frames: segmentFrames, textLength: typing.draft.text.count)
    }

    private var currentGeometry: DraftGeometry {
        geometry(of: DraftSegment.segments(of: typing.draft.text))
    }

    private var caretPoint: CGPoint? {
        caretFrame.map { CGPoint(x: $0.minX, y: $0.midY) }
    }

    private var ghostOpacity: Double? {
        guard typing.caretGlide != nil, let floatingPoint else { return nil }
        guard let caretPoint else { return 0.5 }
        let distance = hypot(floatingPoint.x - caretPoint.x, floatingPoint.y - caretPoint.y)
        let reveal = (distance - Self.ghostVisibility.lowerBound) / (Self.ghostVisibility.upperBound - Self.ghostVisibility.lowerBound)
        return Double(min(max(reveal, 0), 1)) * Self.ghostOpacityLimit
    }

    @ViewBuilder
    private var floatingCaret: some View {
        if let floatingPoint {
            FloatingCaret(height: Metrics.draftLineHeight)
                .offset(x: floatingPoint.x, y: floatingPoint.y + Metrics.draftVerticalPadding - scrollOffset)
                .transition(.opacity.animation(Motion.quick))
                .allowsHitTesting(false)
        }
    }

    private func liftCaret() {
        glideOrigin = caretPoint
        floatingPoint = caretPoint
    }

    private func land() {
        glideOrigin = nil
        guard floatingPoint != nil else { return }
        withAnimation(Motion.quick) { floatingPoint = caretPoint ?? floatingPoint }
        Task {
            try? await Task.sleep(for: Self.landingDelay)
            guard typing.caretGlide == nil else { return }
            floatingPoint = nil
        }
    }

    private func glide() {
        let geometry = currentGeometry
        let lineCenters = geometry.lineCenters
        guard let glide = typing.caretGlide, let origin = glideOrigin, let first = lineCenters.first, let last = lineCenters.last else {
            return
        }
        let raw = CGPoint(x: origin.x + glide.travel.width, y: origin.y + glide.travel.height)
        let reach = CGRect(
            x: -Self.glideOvershoot.width, y: first - Self.glideOvershoot.height, width: textWidth + 2 * Self.glideOvershoot.width,
            height: last - first + 2 * Self.glideOvershoot.height)
        let point = CGPoint(x: min(max(raw.x, reach.minX), reach.maxX), y: min(max(raw.y, reach.minY), reach.maxY))
        if point != raw { glideOrigin = CGPoint(x: origin.x + point.x - raw.x, y: origin.y + point.y - raw.y) }
        let visibleTop = scrollOffset - Metrics.draftVerticalPadding - Self.glideOvershoot.height / 2
        let visibleBottom = scrollOffset + height - Metrics.draftVerticalPadding + Self.glideOvershoot.height / 2
        let line = lineCenters.min { abs($0 - point.y) < abs($1 - point.y) } ?? point.y
        floatingPoint = CGPoint(x: point.x, y: min(max(point.y + (line - point.y) * Self.lineSnap, visibleTop), visibleBottom))
        onGlide(geometry.offset(at: CGPoint(x: min(max(point.x, 0), textWidth), y: point.y)))
    }

    private var pointerGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .draftText)
            .onChanged { value in
                guard typing.composing == nil, typing.caretGlide == nil else { return }
                if pointerSelection == nil {
                    let anchor = currentGeometry.offset(at: value.startLocation)
                    let isDoubleClick =
                        lastClick.map { Date.now.timeIntervalSince($0.time) < NSEvent.doubleClickInterval && abs($0.offset - anchor) <= 1 }
                        ?? false
                    pointerSelection = PointerSelection(anchor: anchor, word: isDoubleClick ? word(around: anchor) : nil)
                    if let word = pointerSelection?.word { onSelect(word) }
                }
                guard let selection = pointerSelection, hypot(value.translation.width, value.translation.height) > Self.dragThreshold else {
                    return
                }
                pointerSelection?.dragged = true
                let focus = currentGeometry.offset(at: value.location)
                if let word = selection.word, let reached = self.word(around: focus) {
                    onSelect(min(word.lowerBound, reached.lowerBound)..<max(word.upperBound, reached.upperBound))
                } else {
                    onSelect(min(selection.anchor, focus)..<max(selection.anchor, focus))
                }
            }
            .onEnded { _ in
                defer { pointerSelection = nil }
                guard let selection = pointerSelection, typing.caretGlide == nil else { return }
                let isClick = !selection.dragged && selection.word == nil
                if isClick { onSelect(selection.anchor..<selection.anchor) }
                lastClick = isClick ? (.now, selection.anchor) : nil
            }
    }

    private func lineTarget(from offset: Int, by motion: TextMotion, forward: Bool) -> Int? {
        let geometry = currentGeometry
        let lineCenters = geometry.lineCenters
        guard let point = geometry.position(of: offset), let first = lineCenters.first, let last = lineCenters.last else { return nil }
        switch motion {
        case .line:
            return geometry.lineEdge(nearest: point.y, forward: forward)
        case .verticalLine:
            let y = point.y + (forward ? Metrics.draftLineHeight : -Metrics.draftLineHeight)
            guard y >= first - 1, y <= last + 1 else { return forward ? typing.draft.text.count : 0 }
            return geometry.offset(at: CGPoint(x: point.x, y: y))
        default:
            return nil
        }
    }

    private func word(around offset: Int) -> Range<Int>? {
        DraftSegment.segments(of: typing.draft.text).first {
            $0.kind == .word && $0.range.lowerBound <= offset && offset <= $0.range.upperBound
        }?.range
    }

    private static func styled(_ text: String, selected: Range<Int>) -> AttributedString {
        var styled = AttributedString(text)
        guard !selected.isEmpty else { return styled }
        let start = styled.index(styled.startIndex, offsetByCharacters: selected.lowerBound)
        let end = styled.index(styled.startIndex, offsetByCharacters: selected.upperBound)
        styled[start..<end].foregroundColor = Palette.selectedText
        return styled
    }

    private func fit() {
        let fitting = isDeparting ? Metrics.draftMinimumHeight : min(max(contentHeight, Metrics.draftMinimumHeight), maximumHeight)
        if fitting != height { height = fitting }
        revealCaret()
    }

    private func fade(_ hidden: CGFloat) -> Double {
        guard contentHeight > maximumHeight + Self.overflowTolerance else { return 0 }
        return Double(min(max(hidden, 0) / DraftFadeMask.length, 1))
    }

    private func revealCaret() {
        let limit = max(contentHeight - maximumHeight, 0)
        var target = min(scrollOffset, limit)
        if limit > 0 {
            if typing.draft.isCaretAtEnd || typing.composing != nil {
                target = limit
            } else if let caretFrame {
                let bottom = caretFrame.maxY + Metrics.draftVerticalPadding * 2
                if caretFrame.minY < target { target = caretFrame.minY }
                if bottom > target + maximumHeight { target = bottom - maximumHeight }
            }
        }
        target = min(max(target, 0), limit)
        guard target != scrollOffset else { return }
        withAnimation(Motion.settle) { scrollOffset = target }
    }
}

private nonisolated struct HorizontalBleed: Shape {
    let amount: CGFloat

    func path(in rect: CGRect) -> Path {
        Path(rect.insetBy(dx: -amount, dy: 0))
    }
}
