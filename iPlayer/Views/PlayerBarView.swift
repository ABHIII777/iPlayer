import SwiftUI

struct PlayerBarView: View {
    @Environment(PlayerViewModel.self) private var player
    @Environment(ThemeManager.self) private var theme
    @State private var showingVolume = false
    @State private var isDragging = false
    @ObserveInjection var inject

    var body: some View {
        HStack(spacing: 0) {
            trackSection
                .frame(width: 200, alignment: .leading)

            Spacer()

            controlsSection

            Spacer()

            seekAndVolumeSection
                .frame(width: 240, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: 640)
        .neumorphicRaised(cornerRadius: 24)
        .padding(.horizontal, 60)
        .padding(.bottom, 12)
        .enableInjection()
    }

    private var trackSection: some View {
        HStack(spacing: 10) {
            if player.currentSong != nil {
                AnimatedEqualizer()
                    .frame(width: 20)
            } else {
                Image(systemName: "music.note")
                    .foregroundStyle(theme.colors.textSecondary)
                    .font(.caption)
                    .frame(width: 20)
            }

            VStack(alignment: .leading, spacing: 1) {
                if let song = player.currentSong {
                    Text(song.title)
                        .font(.callout)
                        .fontWeight(.medium)
                        .foregroundStyle(theme.colors.textPrimary)
                        .lineLimit(1)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Text("\(song.artist)  ·  \(song.album)")
                        .font(.caption2)
                        .foregroundStyle(theme.colors.textSecondary)
                        .lineLimit(1)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Text("No Track")
                        .font(.callout)
                        .foregroundStyle(theme.colors.textSecondary)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: player.currentSong?.id)
        }
    }

    private var controlsSection: some View {
        HStack(spacing: 14) {
            Button { player.previous() } label: {
                Image(systemName: "backward.fill")
                    .font(.body)
                    .foregroundStyle(theme.colors.textPrimary)
            }
            .buttonStyle(NeumorphicButtonStyle(cornerRadius: 12))
            .disabled(!player.hasPrevious && player.repeatMode != .all)
            .opacity(player.hasPrevious || player.repeatMode == .all ? 1 : 0.4)

            Button { player.togglePlayPause() } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(NeumorphicPlayButtonStyle(size: 40))
            .keyboardShortcut(.space, modifiers: [])

            Button { player.next() } label: {
                Image(systemName: "forward.fill")
                    .font(.body)
                    .foregroundStyle(theme.colors.textPrimary)
            }
            .buttonStyle(NeumorphicButtonStyle(cornerRadius: 12))
            .disabled(!player.hasNext && player.repeatMode != .all)
            .opacity(player.hasNext || player.repeatMode == .all ? 1 : 0.4)
        }
    }

    private var seekAndVolumeSection: some View {
        HStack(spacing: 10) {
            Text(player.currentTime.formattedTime)
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(theme.colors.textSecondary)

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(theme.colors.darkShadow)
                    .frame(height: 4)
                RoundedRectangle(cornerRadius: 12)
                    .fill(theme.colors.accent.gradient)
                    .frame(width: max(0, CGFloat(player.progress) * 100), height: 4)
            }
            .frame(width: 100)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isDragging = true
                    let ratio = min(max(value.location.x / 100, 0), 1)
                    player.seek(to: Double(ratio) * player.duration)
                }
                .onEnded { _ in isDragging = false }
            )
            .onTapGesture { location in
                let ratio = location.x / 100
                player.seek(to: Double(ratio) * player.duration)
            }

            Text(player.duration.formattedTime)
                .font(.caption2)
                .monospacedDigit()
                .foregroundStyle(theme.colors.textSecondary)

            Divider()
                .frame(height: 16)
                .overlay(theme.colors.darkShadow.opacity(0.3))

            if showingVolume {
                Slider(value: Bindable(player).volume, in: 0...1)
                    .controlSize(.small)
                    .frame(width: 70)
                    .tint(theme.colors.accent)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            }

            Button { withAnimation(.easeInOut(duration: 0.2)) { showingVolume.toggle() } } label: {
                Image(systemName: player.volume == 0 ? "speaker.slash.fill" :
                                player.volume < 0.33 ? "speaker.wave.1.fill" :
                                player.volume < 0.66 ? "speaker.wave.2.fill" :
                                                      "speaker.wave.3.fill")
                    .font(.caption)
                    .foregroundStyle(theme.colors.textSecondary)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview("Player Bar") {
    @Previewable @State var player = PlayerViewModel()
    @Previewable @State var theme = ThemeManager()
    PlayerBarView()
        .environment(player)
        .environment(theme)
        .frame(width: 640, height: 60)
}

private extension TimeInterval {
    var formattedTime: String {
        let m = Int(self) / 60
        let s = Int(self) % 60
        return String(format: "%d:%02d", m, s)
    }
}
