import Testing

@testable import Sinea

struct TitlebarNoticeTests {
    @Test func aProblemOutranksAnUpdateWhichOutranksTheTrialWhichOutranksPause() {
        let problem = "Sinea can’t type into apps"
        #expect(TitlebarNotice.current(problem: problem, update: "0.2.0", license: "3 days left", isPaused: true) == .problem(problem))
        #expect(TitlebarNotice.current(problem: nil, update: "0.2.0", license: "3 days left", isPaused: true) == .update(version: "0.2.0"))
        #expect(TitlebarNotice.current(problem: nil, update: nil, license: "3 days left", isPaused: true) == .license("3 days left"))
        #expect(TitlebarNotice.current(problem: nil, update: nil, license: nil, isPaused: true) == .paused)
        #expect(TitlebarNotice.current(problem: nil, update: nil, license: nil, isPaused: false) == nil)
    }

    @Test func eachNoticeSaysWhatClickingDoes() {
        #expect(TitlebarNotice.update(version: "0.2.0").title == "Update to 0.2.0")
        #expect(TitlebarNotice.paused.title == "Paused · Resume")
        #expect(TitlebarNotice.license("Trial ended").title == "Trial ended")
    }
}
