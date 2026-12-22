import Foundation
import SineaCore
import Testing

@testable import Sinea

struct TracingSandboxTests {
    @Test func aSentenceSentFromTheKeyboardBecomesTheFirstSentence() async throws {
        let fixture = ShellFixture()
        var recorded: FirstSentence?
        fixture.sandbox.onSend = { recorded = $0 }
        let confirmed = Date.now
        fixture.sandbox.record(
            "sounds good to me", tally: SessionTally(startedAt: confirmed.addingTimeInterval(-4), corrections: 1), confirmedAt: confirmed)
        #expect(fixture.sandbox.traced == "sounds good to me")
        for _ in 0..<50 where recorded == nil { try await Task.sleep(for: .milliseconds(10)) }
        let sentence = try #require(recorded)
        #expect(sentence.words == 4)
        #expect(sentence.rightFirstTime == 3)
        #expect(abs(sentence.duration - 4) < 0.01)
        fixture.sandbox.tryAgain()
        #expect(fixture.sandbox.traced == nil)
        #expect(fixture.sandbox.result == nil)
    }

    @Test func theExampleWalksThroughTheThreeBeats() {
        let fixture = ShellFixture()
        fixture.sandbox.showExample(at: .press)
        #expect(fixture.sandbox.ghost != nil)
        #expect(fixture.sandbox.typing.draft.isBlank)
        fixture.sandbox.showExample(at: .slide)
        #expect(fixture.sandbox.exampleBeat == .slide)
        #expect(!fixture.sandbox.typing.draft.isBlank)
    }
}
