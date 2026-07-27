import SwiftUI

struct SongRowView: View {
    let song: Song
    let index: Int?
    let isCurrent: Bool
    let onPlay: () -> Void
    let onAddToPlaylist: ((Playlist) -> Void)?
    let onRemove: (() -> Void)?

    @Environment(ThemeManager.self) private var theme
    @Environment(PlaylistViewModel.self) private var playlistVM
    @State private var isHovering = false
    @ObserveInjection var inject

    private var isSelectable: Bool { playlistVM.selectedPlaylistID != nil }

    var body: some View {
        HStack(spacing: 10) {
            if isCurrent {
                AnimatedEqualizer()
                    .frame(width: 10)
            } else if let idx = index, isSelectable {
                Text("\(idx + 1)")
                    .font(.caption)
                    .foregroundStyle(theme.colors.textSecondary)
                    .frame(width: 20, alignment: .trailing)
            } else {
                Image(systemName: "music.note")
                    .foregroundStyle(theme.colors.textSecondary)
                    .font(.caption)
                    .frame(width: 20)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(song.title)
                    .font(.callout)
                    .fontWeight(isCurrent ? .semibold : .regular)
                    .foregroundStyle(isCurrent ? theme.colors.accent : theme.colors.textPrimary)
                    .lineLimit(1)
                Text(song.artist)
                    .font(.caption)
                    .foregroundStyle(theme.colors.textSecondary.opacity(0.7))
                    .lineLimit(1)
            }

            Spacer()

            Text(song.formattedDuration)
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(theme.colors.textSecondary.opacity(0.7))
                .frame(width: 44, alignment: .trailing)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Group {
                if isCurrent {
                    Color.clear
                        .neumorphicRecessed(cornerRadius: 12)
                } else {
                    Color.clear
                        .neumorphicRaised(cornerRadius: 12)
                }
            }
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isHovering && !isCurrent ? theme.colors.accent.opacity(0.04) : .clear)
                )
        )
        .scaleEffect(isHovering && !isCurrent ? 1.01 : 1)
        .animation(.easeInOut(duration: 0.15), value: isHovering)
        .onHover { hovering in
            isHovering = hovering
        }
        .onTapGesture(count: 2) {
            onPlay()
        }
        .contextMenu {
            Button("Play") { onPlay() }
            if let addTo = onAddToPlaylist {
                Divider()
                Menu("Add to Playlist") {
                    ForEach(playlistVM.playlists) { pl in
                        Button(pl.name) { addTo(pl) }
        }
        .enableInjection()
                }
            }
            if let remove = onRemove {
                Divider()
                Button("Remove from Playlist", role: .destructive) { remove() }
            }
        }
    }
}

#Preview("Song Row") {
    @Previewable @State var library = LibraryViewModel()
    @Previewable @State var playlist = PlaylistViewModel()
    @Previewable @State var theme = ThemeManager()
    let song = Song(title: "Blinding Lights", artist: "The Weeknd", album: "After Hours", duration: 200, fileURL: URL(fileURLWithPath: "/dev/null"))
    SongRowView(
        song: song,
        index: 0,
        isCurrent: false,
        onPlay: {},
        onAddToPlaylist: { _ in },
        onRemove: nil
    )
    .environment(playlist)
    .environment(theme)
    .onAppear { playlist.loadMockPlaylists(from: library.songs) }
    .frame(width: 300)
    .padding()
}
