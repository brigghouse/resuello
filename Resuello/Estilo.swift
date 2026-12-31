import SwiftUI
import UIKit

extension Color {
    init(_ h: UInt32) { self.init(red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255) }
    private static func par(_ a: UInt32, _ b: UInt32) -> Color { Color(UIColor { UIColor(Color($0.userInterfaceStyle == .dark ? b : a)) }) }
    /// Arena arriba, mar abajo.
    static let arena = par(0xF6E3D3, 0x10222B)
    static let mar = par(0x8FC9CF, 0x1E5663)
    static let tinta = par(0x12333D, 0xF6E3D3)
    static let sobreTinta = par(0xF6E3D3, 0x12333D)
    static let suave = par(0x43606A, 0xB9C9CB)
}

struct BotonLleno: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.title3.weight(.semibold)).multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 60).padding(.horizontal, 16)
            .background(Color.tinta, in: .rect(cornerRadius: 20)).foregroundStyle(Color.sobreTinta)
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}
