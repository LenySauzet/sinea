import Foundation
import SineaCore

struct Trail: Equatable {
    struct Mark: Equatable {
        let location: Point
        let date: Date
    }

    struct Ending: Equatable {
        let isAccepted: Bool
        let date: Date
    }

    var marks: [Mark]
    var ending: Ending?

    init(startingAt location: Point) {
        marks = [Mark(location: location, date: .now)]
    }

    mutating func extend(to location: Point) {
        marks.append(Mark(location: location, date: .now))
    }
}
