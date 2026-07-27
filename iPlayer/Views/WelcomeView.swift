import SwiftUI

enum ScanOption: String, CaseIterable {
    case chooseFolder = "Choose Music Folder"
    case commonLocations = "Scan Common Locations"
    case homeFolder = "Scan Entire Home Folder"
}

struct WelcomeView: View {
    @Environment(ThemeManager.self) private var theme
    @State private var selectedOption: ScanOption?
    @State private var appeared = false
    @State private var iconPulse = false
    @State private var hoveredOption: ScanOption?
    var onDismiss: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 28) {
                iconSection
                titleSection
                optionsSection
                continueButton
            }
            .padding(40)
            .neumorphicRaised(cornerRadius: 24)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
            .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: appeared)

            Spacer()
        }
        .padding(60)
        .onAppear { appeared = true }
    }

    private var iconSection: some View {
        VStack(spacing: 4) {
            Image(systemName: "music.note.list")
                .font(.system(size: 52))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.colors.accent, theme.colors.accent.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolEffect(.bounce, options: .repeat(.periodic(3)), value: iconPulse)
                .scaleEffect(iconPulse ? 1.05 : 0.95)
                .onAppear { iconPulse = true }

            Text("Welcome to iPlayer")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.colors.textPrimary, theme.colors.accent],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("How would you like to build your library?")
                .font(.body)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 20)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: appeared)
    }

    private var titleSection: some View {
        EmptyView()
    }

    private var optionsSection: some View {
        VStack(spacing: 12) {
            ForEach(Array(ScanOption.allCases.enumerated()), id: \.element) { index, option in
                optionCard(option)
                    .opacity(appeared ? 1 : 0)
                    .offset(x: appeared ? 0 : -30)
                    .animation(.spring(response: 0.5, dampingFraction: 0.75).delay(0.3 + Double(index) * 0.1), value: appeared)
            }
        }
        .padding(.horizontal, 32)
    }

    private var continueButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                onDismiss?()
            }
        } label: {
            HStack(spacing: 8) {
                Text("Continue")
                    .fontWeight(.semibold)
                Image(systemName: "arrow.right")
                    .fontWeight(.semibold)
                    .opacity(selectedOption != nil ? 1 : 0.3)
            }
            .font(.body)
            .foregroundStyle(selectedOption != nil ? theme.colors.textPrimary : theme.colors.textSecondary)
            .padding(.horizontal, 40)
            .padding(.vertical, 12)
        }
        .buttonStyle(NeumorphicButtonStyle(cornerRadius: 14))
        .padding(.horizontal, 32)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 15)
        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.6), value: appeared)
        .scaleEffect(selectedOption != nil ? 1 : 0.95)
        .animation(.spring(response: 0.3), value: selectedOption)
    }

    private func optionCard(_ option: ScanOption) -> some View {
        let isSelected = selectedOption == option
        let isHovered = hoveredOption == option

        return HStack(spacing: 14) {
            radioCircle(isSelected: isSelected)

            VStack(alignment: .leading, spacing: 2) {
                Text(option.rawValue)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(theme.colors.textPrimary)
                if let subtitle = subtitle(for: option) {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(theme.colors.textSecondary)
                }
            }

            Spacer()

            if option == .chooseFolder {
                Image(systemName: "folder")
                    .foregroundStyle(theme.colors.textSecondary)
                    .font(.caption)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? theme.colors.accent.opacity(0.1) : theme.colors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? theme.colors.accent.opacity(0.4) : .clear, lineWidth: 1.5)
        )
        .neumorphicRaised(cornerRadius: 14)
        .scaleEffect(isHovered && !isSelected ? 1.02 : 1)
        .contentShape(.rect)
        .onTapGesture {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                if selectedOption == option {
                    selectedOption = nil
                } else {
                    selectedOption = option
                }
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                hoveredOption = hovering ? option : nil
            }
        }
    }

    private func radioCircle(isSelected: Bool) -> some View {
        ZStack {
            Circle()
                .stroke(isSelected ? theme.colors.accent : theme.colors.textSecondary, lineWidth: 2)
                .frame(width: 22, height: 22)

            if isSelected {
                Circle()
                    .fill(theme.colors.accent)
                    .frame(width: 12, height: 12)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
    }

    private func subtitle(for option: ScanOption) -> String? {
        switch option {
        case .chooseFolder:
            return "Select a specific folder to scan for music"
        case .commonLocations:
            return "Scan Music, Downloads, and Desktop folders"
        case .homeFolder:
            return "Scan entire home directory (may take several minutes)"
        }
    }
}

#Preview("Welcome") {
    @Previewable @State var theme = ThemeManager()
    WelcomeView()
        .environment(theme)
        .background(theme.colors.background)
        .frame(width: 700, height: 600)
}
