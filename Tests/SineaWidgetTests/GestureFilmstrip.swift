import SwiftUI

@testable import Sinea

struct GestureFilmstrip: View {
    static let frameWidth: CGFloat = 300
    static let columns = 5

    let demo: GestureDemo
    let times: [Double]

    static func times(for demo: GestureDemo) -> [Double] {
        demo == .sentence ? [0.1, 0.6, 1.2, 1.8, 2.4, 3.0, 3.35, 3.9] : [0.08, 0.26, 0.45, 0.6, 0.75, 0.95, 1.25, 1.6, 2.3]
    }

    var size: CGSize {
        let rows = (times.count + Self.columns) / Self.columns
        return CGSize(
            width: 48 + CGFloat(Self.columns) * (Self.frameWidth + 10),
            height: 80 + CGFloat(rows) * (GestureScene.size.height * Self.frameWidth / GestureScene.size.width + 32))
    }

    var body: some View {
        let scale = Self.frameWidth / GestureScene.size.width
        VStack(alignment: .leading, spacing: 12) {
            Text(demo.rawValue).font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(Self.frameWidth), spacing: 10), count: Self.columns), spacing: 10) {
                ForEach([nil] + times.map(Optional.some), id: \.self) { time in
                    VStack(spacing: 6) {
                        GestureScene(demo: demo, time: time)
                            .scaleEffect(scale, anchor: .topLeading)
                            .frame(width: Self.frameWidth, height: GestureScene.size.height * scale, alignment: .topLeading)
                            .background(Palette.Surface.well)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Text(time.map { String(format: "%.2f s", $0) } ?? "rest")
                            .font(.system(size: 11, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(Color(hex: 0xAAA8BC))
                    }
                }
            }
        }
        .padding(24)
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .background(Color(hex: 0x12121B))
        .environment(\.colorScheme, .dark)
    }
}
