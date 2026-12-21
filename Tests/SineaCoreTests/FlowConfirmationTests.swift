import SineaCore
import Testing

struct FlowConfirmationTests {
    @Test func keepsWhatWasSentAfterACorrection() {
        let confirmed = FlowConfirmation.confirmed([["je", "l'ai", "réveillé", "ce", "matin"]], in: "Je l'ai réveillée ce matin.")
        #expect(confirmed == [["je", "l'ai", "réveillée", "ce", "matin"]])
    }

    @Test func followsSeveralPhrasesInOrder() {
        let confirmed = FlowConfirmation.confirmed([["on", "se", "voit"], ["à", "demain"]], in: "On se voit demain ? À demain !")
        #expect(confirmed == [["on", "se", "voit"], ["à", "demain"]])
    }

    @Test func acceptsANewCut() {
        let confirmed = FlowConfirmation.confirmed([["la", "page", "charge", "correcte", "ment"]], in: "la page charge correctement")
        #expect(confirmed == [["la", "page", "charge", "correctement"]])
    }

    @Test func dropsAPhraseThatWasRewritten() {
        let confirmed = FlowConfirmation.confirmed([["il", "fait", "beau", "aujourd'hui"]], in: "Finalement je reste chez moi")
        #expect(confirmed == [nil])
    }
}
