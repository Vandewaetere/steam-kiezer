import SwiftUI

/// Gedeelde glanzende tegel met een gloed in het midden.
struct IconTile<Content: View>: View {
    let colors: [Color]
    let glow: Color
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let shape = RoundedRectangle(cornerRadius: s * 0.225, style: .continuous)
            ZStack {
                shape.fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                shape.fill(RadialGradient(colors: [glow.opacity(0.75), .clear], center: .center, startRadius: 0, endRadius: s * 0.5))
                content().frame(width: s, height: s)
                shape.fill(LinearGradient(colors: [.white.opacity(0.28), .clear], startPoint: .top, endPoint: .center))
                shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.7), .white.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: s * 0.01)
            }
            .frame(width: s, height: s)
            .clipShape(shape)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// Native: het Apple-logo.
struct NativeIcon: View {
    var body: some View {
        IconTile(colors: [Color(red: 0.05, green: 0.55, blue: 0.95), Color(red: 0.03, green: 0.10, blue: 0.32)], glow: .cyan) {
            GeometryReader { geo in
                let s = geo.size.width
                Image(systemName: "apple.logo")
                    .resizable().scaledToFit()
                    .foregroundStyle(LinearGradient(colors: [.white, Color(red: 0.72, green: 0.9, blue: 1)], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black.opacity(0.35), radius: s * 0.03, y: s * 0.02)
                    .frame(width: s * 0.58, height: s * 0.58)
                    .position(x: s * 0.5, y: s * 0.48)
            }
        }
    }
}

/// CrossOver: twee banen die over elkaar kruisen, met een venster in het midden.
struct CrossOverIcon: View {
    private func band(_ s: CGFloat, _ angle: Double, _ colors: [Color]) -> some View {
        Capsule()
            .fill(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
            .frame(width: s * 0.94, height: s * 0.17)
            .rotationEffect(.degrees(angle))
            .shadow(color: .black.opacity(0.4), radius: s * 0.03)
    }

    var body: some View {
        IconTile(colors: [Color(red: 0.62, green: 0.16, blue: 0.85), Color(red: 0.2, green: 0.03, blue: 0.25)], glow: Color(red: 1, green: 0.3, blue: 0.5)) {
            GeometryReader { geo in
                let s = geo.size.width
                let pane = s * 0.155
                ZStack {
                    band(s, 45, [Color(red: 1, green: 0.75, blue: 0.2), Color(red: 1, green: 0.35, blue: 0.2)])
                    band(s, -45, [Color(red: 1, green: 0.25, blue: 0.55), Color(red: 0.75, green: 0.35, blue: 1)])
                    RoundedRectangle(cornerRadius: s * 0.09, style: .continuous)
                        .fill(Color(red: 0.13, green: 0.03, blue: 0.2))
                        .frame(width: s * 0.46, height: s * 0.46)
                        .shadow(color: .black.opacity(0.5), radius: s * 0.04)
                    VStack(spacing: s * 0.025) {
                        ForEach(0..<2, id: \.self) { _ in
                            HStack(spacing: s * 0.025) {
                                ForEach(0..<2, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: s * 0.025)
                                        .fill(LinearGradient(colors: [.white, Color(red: 1, green: 0.82, blue: 0.9)], startPoint: .top, endPoint: .bottom))
                                        .frame(width: pane, height: pane)
                                }
                            }
                        }
                    }
                }
                .frame(width: s, height: s)
            }
        }
    }
}
