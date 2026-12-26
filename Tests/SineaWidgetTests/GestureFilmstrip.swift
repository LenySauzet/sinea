import SwiftUI

@testable import Sinea

struct GestureFilmstrip: View {
    static let frameWidth: CGFloat = 300
    static let columns = 5

    let demo: GestureDemo
    let times: [Double]

    static func times(for demo: GestureDemo) -> [Double] {
        (0..<14).map { 0.08 + Double($0) * (demo.loopDuration - 0.3) / 13 }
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
