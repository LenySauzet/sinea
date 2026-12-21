import SineaCore

enum KeyboardInput {
    case hovered(Point?)
    case pressed(Point)
    case dragged(Point)
    case released(Point)
    case clicked
    case unclicked
    case secondaryClick
}
