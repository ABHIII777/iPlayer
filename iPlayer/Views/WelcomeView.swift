import SwiftUI

enum ScanOption: String, CaseIterable {
    case chooseFolder = "Choose Music Folder"
    case commonLocations = "Scan Common Locations"
    case homeFolder = "Scan Entire Home Folder"
}

struct WelcomeView: View {
    @Environment(ThemeManager.self) private var theme
    @State private var selectedOption: ScanOption?
    var onDismiss: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 48))
                        .foregroundStyle(theme.colors.accent)

                    Text("Welcome to iPlayer")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(theme.colors.textPrimary)

                    Text("How would you like to build your library?")
                        .font(.body)
                        .foregroundStyle(theme.colors.textSecondary)
                }

                VStack(spacing: 12) {
                    ForEach(ScanOption.allCases, id: \.self) { option in
                        optionCard(option)
                    }
                }
                .padding(.horizontal, 32)

                Button("Continue") {
                    onDismiss?()
                }
                .buttonStyle(NeumorphicButtonStyle(cornerRadius: 14))
                .font(.body)
                .fontWeight(.semibold)
                .foregroundStyle(theme.colors.textPrimary)
                .padding(.horizontal, 32)
                .opacity(selectedOption != nil ? 1 : 0.4)
                .disabled(selectedOption == nil)
            }
            .padding(40)
            .neumorphicRaised(cornerRadius: 24)

            Spacer()
        }
        .padding(60)
    }

    private func optionCard(_ option: ScanOption) -> some View {
        let isSelected = selectedOption == option
        let subtitle = subtitle(for: option)

        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(isSelected ? theme.colors.accent : theme.colors.textSecondary, lineWidth: 2)
                    .frame(width: 22, height: 22)
                if isSelected {
                    Circle()
                        .fill(theme.colors.accent)
                        .frame(width: 12, height: 12)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(option.rawValue)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(theme.colors.textPrimary)
                if let subtitle {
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
                .fill(isSelected ? theme.colors.accent.opacity(0.08) : theme.colors.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? theme.colors.accent.opacity(0.3) : .clear, lineWidth: 1)
        )
        .neumorphicRaised(cornerRadius: 14)
        .contentShape(.rect)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedOption = option
            }
        }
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
