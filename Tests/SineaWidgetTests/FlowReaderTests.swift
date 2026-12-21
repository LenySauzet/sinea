import SineaCore
import SineaFlow
import Testing

@testable import Sinea

struct FlowReaderTests {
    @Test func aCancelledReadingIsNeverDelivered() async {
        let source = GatedFlowSource()
        let reader = FlowReader(source: source)
        let (readings, delivered) = AsyncStream.makeStream(of: FlowReading.self)
        reader.onReading = { delivered.yield($0) }
        reader.track([[.zero]], after: [])
        await source.nextReadStarted()
        reader.cancel()
        source.release(0, with: GatedFlowSource.pending("stale"))
        reader.track([[.one]], after: [])
        await source.nextReadStarted()
        source.release(1, with: GatedFlowSource.pending("fresh"))
        var iterator = readings.makeAsyncIterator()
        #expect(await iterator.next()?.pendingLetters == "fresh")
    }

    @Test func strokesTrackedDuringAReadingAreReadOnceItEnds() async {
        let source = GatedFlowSource()
        let reader = FlowReader(source: source)
        let (readings, delivered) = AsyncStream.makeStream(of: FlowReading.self)
        reader.onReading = { delivered.yield($0) }
        reader.track([[.zero]], after: [])
        await source.nextReadStarted()
        reader.track([[.zero, .one]], after: [])
        reader.track([[.zero, .one, .zero]], after: [])
        source.release(0, with: GatedFlowSource.pending("first"))
        await source.nextReadStarted()
        source.release(1, with: GatedFlowSource.pending("latest"))
        var iterator = readings.makeAsyncIterator()
        #expect(await iterator.next()?.pendingLetters == "first")
        #expect(await iterator.next()?.pendingLetters == "latest")
        #expect(source.readStrokes == [[[.zero]], [[.zero, .one, .zero]]])
    }
}
