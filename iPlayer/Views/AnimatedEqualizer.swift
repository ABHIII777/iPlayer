import SwiftUI

struct AnimatedEqualizer: View {
    @Environment(ThemeManager.self) private var theme
    @State private var date = Date()
    @ObserveInjection var inject

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<4) { i in
                RoundedRectangle(cornerRadius: 12)
                    .fill(theme.colors.accent)
                    .frame(width: 3, height: barHeight(index: i))
            }
        }
        .frame(height: 16)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 200_000_000)
                date = Date()
            }
        }
        .enableInjection()
    }

    private func barHeight(index: Int) -> CGFloat {
        let v = sin(date.timeIntervalSinceReferenceDate * 4 + Double(index) * 1.5)
        return CGFloat((v + 1) * 5 + 2)
    }
}

#Preview("Equalizer") {
    @Previewable @State var theme = ThemeManager()
    AnimatedEqualizer()
        .environment(theme)
        .frame(width: 30, height: 20)
        .padding()
}
