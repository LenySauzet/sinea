import Testing

@testable import SineaCore

struct SentenceAdvisorTests {
    @Test(arguments: [
        "Pourquoi tu ne viens pas ",
        "Est-ce que tu viens demain ",
        "Est ce que tu viens ",
        "Viens tu avec nous ",
        "Voulez-vous du café ",
        "Qu'est ce que tu fais ",
        "A t il fini ",
        "Pourquoi pas",
    ])
    func recognizesFrenchQuestions(_ text: String) {
        #expect(SentenceAdvisor(language: .french).expectsQuestionMark(after: text))
    }

    @Test(arguments: ["Je viens demain ", "Pourquoi ", "C'est fini. Comment ", "Je pense que tu as raison ", "Ou alors demain "])
    func leavesStatementsAlone(_ text: String) {
        #expect(!SentenceAdvisor(language: .french).expectsQuestionMark(after: text))
    }

    @Test func recognizesEnglishQuestions() {
        #expect(SentenceAdvisor(language: .english).expectsQuestionMark(after: "Do you want some "))
    }
}
