import Foundation
import Observation
import SineaCore

@Observable
final class TypingState {
    var draft = Draft()
    var composing: String? {
        didSet {
            guard composing == nil else { return }
            composingSettled = 0
            composingSteady = 0
        }
    }
    var composingSettled = 0
    var composingSteady = 0
    var suggestions: [String] = []
    var suggestionKind = SuggestionKind.predictions
    var selectedSuggestion: Int?
    var completion: Completion?
    var caretGlide: CaretGlide?
    var selectionFocus: Int?
    @ObservationIgnored var lineTarget: ((Int, TextMotion, Bool) -> Int?)?
    var expectsQuestion = false
    var doubtfulWord: Range<Int>?
    var language = Language.french
    var replacesSelection = false
    var shift: ShiftState = .off
    var emphasizedLetters: Set<Character> = []
    var layout: KeyboardLayout
    var contactKeyID: Int?
    var flashedKeyID: Int?
    var trail: Trail?
    var phrasePrompt: PhrasePrompt?
    var animatesEdits = true

    init(layout: KeyboardLayout) {
        self.layout = layout
    }
}
