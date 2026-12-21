import SineaCore
import Testing

@testable import SineaFlow

struct TraceResamplerTests {
    @Test func spacesPointsEvenlyAlongThePath() {
        let points = TraceResampler.resample([Point(0, 0), Point(0.25, 0), Point(0.25, 0.2)], spacing: 0.1)
        #expect(points.count == 5)
        #expect(abs(points[2].x - 0.2) < 1e-5)
        #expect(abs(points[3].x - 0.25) < 1e-5 && abs(points[3].y - 0.05) < 1e-5)
    }

    @Test func keepsASinglePointForATap() {
        #expect(TraceResampler.resample([Point(1, 1), Point(1.02, 1)]) == [Point(1, 1)])
    }

    @Test func returnsNothingForAnEmptyTrace() {
        #expect(TraceResampler.resample([]).isEmpty)
    }
}
