import SineaCore

enum DecodingMethod: CustomStringConvertible {
    case wordByWord
    case phrase(PhraseSegmentation)

    var description: String {
        switch self {
        case .wordByWord: "mot par mot (actuel)"
        case .phrase(.atLifts): "phrase, mots = gestes"
        case .phrase(.free): "phrase, découpage libre"
        }
    }
}
