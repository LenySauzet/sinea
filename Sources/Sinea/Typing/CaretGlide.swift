import CoreGraphics

struct CaretGlide: Equatable {
    var travel = CGSize.zero
    var selectionAnchor: Int?
    var reach: Int?
    var keptReach: Int?
}
