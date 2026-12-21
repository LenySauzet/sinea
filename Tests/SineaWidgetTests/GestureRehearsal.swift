import SwiftUI
import Testing

@testable import Sinea

@Suite(.enabled(if: WidgetStage.output != nil), .serialized)
struct GestureRehearsal {
    @Test func filmstrips() async {
        for demo in GestureDemo.allCases {
            let strip = GestureFilmstrip(demo: demo, times: GestureFilmstrip.times(for: demo))
            await ShellStage.snapshot(strip, size: strip.size, "gesture-\(demo.rawValue)", dark: true, settle: .milliseconds(150))
        }
    }
}
