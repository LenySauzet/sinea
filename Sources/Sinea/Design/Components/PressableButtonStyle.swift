import SwiftUI

struct PressableButtonStyle: ButtonStyle {
    var scale = Motion.pressScale

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .pressFeedback(configuration.isPressed, scale: scale)
            .interactivePointer()
    }
}

extension ButtonStyle where Self == PressableButtonStyle {
    static var pressable: PressableButtonStyle { PressableButtonStyle() }
    static var pressableRow: PressableButtonStyle { PressableButtonStyle(scale: Motion.rowPressScale) }
}
