import SwiftUI
import Observation

@Observable
final class ThemeManager {
    var theme: AppTheme = .light

    var colors: ThemeColors {
        switch theme {
        case .light: return .light
        case .dark: return .dark
        }
    }

    func toggle() {
        withAnimation(.easeInOut(duration: 0.3)) {
            theme = theme == .light ? .dark : .light
        }
    }

    var preferredColorScheme: ColorScheme? {
        theme == .dark ? .dark : .light
    }
}

enum AppTheme: String, CaseIterable {
    case light, dark
}

struct ThemeColors: Equatable {
    let background: Color
    let surface: Color
    let lightShadow: Color
    let darkShadow: Color
    let textPrimary: Color
    let textSecondary: Color
    let accent: Color

    static let light = ThemeColors(
        background: Color(red: 0.88, green: 0.91, blue: 0.95),
        surface: Color(red: 0.88, green: 0.91, blue: 0.95),
        lightShadow: Color(red: 0.98, green: 0.99, blue: 1.00),
        darkShadow: Color(red: 0.74, green: 0.78, blue: 0.85),
        textPrimary: Color(red: 0.15, green: 0.18, blue: 0.25),
        textSecondary: Color(red: 0.45, green: 0.50, blue: 0.58),
        accent: Color(red: 0.35, green: 0.55, blue: 0.88)
    )

    static let dark = ThemeColors(
        background: Color(red: 0.06, green: 0.06, blue: 0.08),
        surface: Color(red: 0.06, green: 0.06, blue: 0.08),
        lightShadow: Color(red: 0.14, green: 0.15, blue: 0.20),
        darkShadow: Color(red: 0.01, green: 0.01, blue: 0.02),
        textPrimary: Color(red: 0.90, green: 0.91, blue: 0.94),
        textSecondary: Color(red: 0.50, green: 0.52, blue: 0.58),
        accent: Color(red: 0.45, green: 0.65, blue: 0.95)
    )
}

struct NeumorphicRaised: ViewModifier {
    @Environment(ThemeManager.self) private var theme
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let c = theme.colors
        let s = shadowValues(for: cornerRadius)
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(c.surface)
                    .shadow(color: c.darkShadow.opacity(s.darkOpacity), radius: s.radius, x: s.offset, y: s.offset)
                    .shadow(color: c.lightShadow.opacity(s.lightOpacity), radius: s.radius, x: -s.offset, y: -s.offset)
            )
    }

    private func shadowValues(for r: CGFloat) -> (radius: CGFloat, offset: CGFloat, darkOpacity: CGFloat, lightOpacity: CGFloat) {
        (radius: r * 0.6, offset: r * 0.38, darkOpacity: 0.7, lightOpacity: 0.95)
    }
}

struct NeumorphicRecessed: ViewModifier {
    @Environment(ThemeManager.self) private var theme
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let c = theme.colors
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(c.background)
                    .shadow(color: c.lightShadow.opacity(0.7), radius: cornerRadius * 0.3, x: -cornerRadius * 0.2, y: -cornerRadius * 0.2)
                    .shadow(color: c.darkShadow.opacity(0.6), radius: cornerRadius * 0.3, x: cornerRadius * 0.2, y: cornerRadius * 0.2)
            )
    }
}

struct NeumorphicButtonStyle: ButtonStyle {
    @Environment(ThemeManager.self) private var theme
    let cornerRadius: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let c = theme.colors
        let r = cornerRadius
        let sd = shadowValues(for: r)
        let sr = configuration.isPressed ? sd.pressedRadius : sd.radius
        let so = configuration.isPressed ? sd.pressedOffset : sd.offset
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: r)
                    .fill(configuration.isPressed ? c.background : c.surface)
                    .shadow(color: c.darkShadow.opacity(configuration.isPressed ? 0.35 : sd.darkOpacity), radius: sr, x: so, y: so)
                    .shadow(color: c.lightShadow.opacity(configuration.isPressed ? 0.35 : sd.lightOpacity), radius: sr, x: -so, y: -so)
            )
    }

    private func shadowValues(for r: CGFloat) -> (radius: CGFloat, offset: CGFloat, pressedRadius: CGFloat, pressedOffset: CGFloat, darkOpacity: CGFloat, lightOpacity: CGFloat) {
        (radius: r * 0.55, offset: r * 0.35, pressedRadius: r * 0.25, pressedOffset: r * 0.15, darkOpacity: 0.65, lightOpacity: 0.85)
    }
}

struct NeumorphicPlayButtonStyle: ButtonStyle {
    @Environment(ThemeManager.self) private var theme
    let size: CGFloat

    init(size: CGFloat = 38) {
        self.size = size
    }

    func makeBody(configuration: Configuration) -> some View {
        let c = theme.colors
        let s = size * 0.15
        configuration.label
            .background(
                Circle()
                    .fill(configuration.isPressed ? c.accent.opacity(0.85) : c.accent)
                    .shadow(color: c.darkShadow.opacity(0.65), radius: s, x: s * 0.6, y: s * 0.6)
                    .shadow(color: c.lightShadow.opacity(0.5), radius: s, x: -s * 0.4, y: -s * 0.4)
            )
    }
}

extension View {
    func neumorphicRaised(cornerRadius: CGFloat = 12) -> some View {
        modifier(NeumorphicRaised(cornerRadius: cornerRadius))
    }

    func neumorphicRecessed(cornerRadius: CGFloat = 12) -> some View {
        modifier(NeumorphicRecessed(cornerRadius: cornerRadius))
    }
}
