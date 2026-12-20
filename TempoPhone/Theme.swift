import SwiftUI

/// Палитра и общие элементы оформления Tempo (версия для iPhone, те же цвета, что и на Mac).
enum Theme {
    static let blue = Color(red: 0.30, green: 0.42, blue: 1.00)
    static let violet = Color(red: 0.56, green: 0.36, blue: 0.97)
    static let pink = Color(red: 0.95, green: 0.30, blue: 0.62)
    static let mint = Color(red: 0.20, green: 0.84, blue: 0.70)

    static var brand: LinearGradient {
        LinearGradient(colors: [blue, violet, pink], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Фон экрана: мягкие цветные пятна. Размеры считаются от ширины, потому что экран телефона узкий и высокий.
struct AuroraBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            let k: Double = scheme == .dark ? 0.34 : 0.22
            ZStack(alignment: .topLeading) {
                Color(uiColor: .systemGroupedBackground)
                blob(Theme.blue, w * 1.30, k)
                    .offset(x: -w * 0.35, y: -w * 0.25)
                blob(Theme.violet, w * 1.20, k * 0.9)
                    .offset(x: w * 0.40, y: h * 0.12)
                blob(Theme.pink, w * 1.10, k * 0.7)
                    .offset(x: -w * 0.30, y: h * 0.55)
                blob(Theme.mint, w * 0.90, k * 0.55)
                    .offset(x: w * 0.45, y: h * 0.78)
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private func blob(_ c: Color, _ size: CGFloat, _ opacity: Double) -> some View {
        Circle()
            .fill(RadialGradient(colors: [c.opacity(opacity), c.opacity(0)], center: .center, startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
    }
}

/// Стеклянная панель: полупрозрачный материал и тонкая светлая кромка.
struct GlassPanel: ViewModifier {
    var radius: CGFloat = 22
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content
            .background(scheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.62),
                        in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(LinearGradient(
                        colors: [Color.white.opacity(scheme == .dark ? 0.22 : 0.85), Color.white.opacity(scheme == .dark ? 0.04 : 0.15)],
                        startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
            )
            .shadow(color: .black.opacity(scheme == .dark ? 0.35 : 0.08), radius: 10, y: 4)
    }
}

extension View {
    func glass(radius: CGFloat = 22) -> some View { modifier(GlassPanel(radius: radius)) }
}

/// Кнопка в виде капсулы с градиентом.
struct PillButtonStyle: ButtonStyle {
    var tint: AnyShapeStyle = AnyShapeStyle(Theme.brand)
    var foreground: Color = .white
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(foreground)
            .padding(.horizontal, 16).padding(.vertical, 9)
            .background(tint, in: Capsule())
            .shadow(color: Theme.violet.opacity(0.35), radius: configuration.isPressed ? 2 : 8, y: configuration.isPressed ? 1 : 4)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Лёгкое «вдавливание» карточки при нажатии (на телефоне вместо наведения мыши).
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
