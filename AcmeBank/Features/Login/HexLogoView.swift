import SwiftUI

/// Hexagonal "A" logo in the Acme Bank navy colour.
///
/// Draws a regular hexagon (pointy-top orientation) filled with `#1B2A4A` and
/// overlays a bold white "A" centred inside. The view is purely decorative;
/// the page title "Acme Bank" conveys the same meaning to assistive technology.
struct HexLogoView: View {

    var size: CGFloat = 80

    var body: some View {
        ZStack {
            HexagonShape()
                .fill(Color(hex: "#1B2A4A"))
                .frame(width: size, height: size)

            Text("A")
                .font(.system(size: size * 0.45, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
        // Decorative — screen title conveys the same information to VoiceOver.
        .accessibilityHidden(true)
    }
}

// MARK: - Hexagon shape

private struct HexagonShape: Shape {

    /// Pointy-top hexagon: starts at 30° offset so a vertex points upward.
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) / 2.0

        for i in 0..<6 {
            let angle = CGFloat(i) * (.pi / 3) - .pi / 6   // pointy-top
            let x = cx + r * cos(angle)
            let y = cy + r * sin(angle)
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Color hex initialiser

extension Color {
    /// Convenience initialiser for 6-digit hex colour strings (e.g. `"#1B2A4A"`).
    /// Available to all files in the AcmeBank module.
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >>  8) & 0xFF) / 255
        let b = Double((int      ) & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

#Preview {
    HexLogoView(size: 80)
        .padding()
}
