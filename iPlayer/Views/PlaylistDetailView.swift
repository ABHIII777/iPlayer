import SwiftUI

struct PlaylistDetailView: View {
    @Environment(PlaylistViewModel.self) private var playlistVM
    @Environment(PlayerViewModel.self) private var player
    @Environment(ThemeManager.self) private var theme
    @ObserveInjection var inject

    var body: some View {
        Group {
            if let pl = playlistVM.selectedPlaylist {
                VStack(spacing: 0) {
                    header(pl)
                    if pl.songs.isEmpty {
                        emptyState
                    } else {
                        songList(pl)
                    }
                }
                .neumorphicRaised(cornerRadius: 24)
                .padding(14)
            } else {
                ContentUnavailableView(
                    "Select a Playlist",
                    systemImage: "music.note.list",
                    description: Text("Choose a playlist from the sidebar")
                )
            }
        }
        .enableInjection()
    }

    private func header(_ pl: Playlist) -> some View {
        HStack {
            Image(systemName: "music.note.list")
                .foregroundStyle(theme.colors.accent)
            Text(pl.name)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(theme.colors.textPrimary)
            Text("\(pl.songs.count)")
                .font(.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(theme.colors.accent.opacity(0.12))
                .clipShape(Capsule())
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "Empty Playlist",
            systemImage: "music.note.list",
            description: Text("Add songs via context menu or drag & drop")
        )
    }

    private func songList(_ pl: Playlist) -> some View {
        List(Array(pl.songs.enumerated()), id: \.element.id) { idx, song in
            SongRowView(
                song: song,
                index: idx,
                isCurrent: song == player.currentSong,
                onPlay: { player.play(song) },
                onAddToPlaylist: nil,
                onRemove: { playlistVM.removeSong(song, from: pl) }
            )
            .listRowInsets(EdgeInsets(top: 9, leading: 4, bottom: 9, trailing: 4))
            .listRowSeparator(.hidden)
        }
        .scrollContentBackground(.hidden)
    }
}

#Preview("Playlist Detail") {
    @Previewable @State var library = LibraryViewModel()
    @Previewable @State var player = PlayerViewModel()
    @Previewable @State var playlist = PlaylistViewModel()
    @Previewable @State var theme = ThemeManager()
    PlaylistDetailView()
        .environment(playlist)
        .environment(player)
        .environment(theme)
        .onAppear { playlist.loadMockPlaylists(from: library.songs) }
        .frame(width: 400, height: 500)
}
