import SwiftUI
import Observation

struct LibraryView: View {
    @Environment(LibraryViewModel.self) private var library
    @Environment(PlayerViewModel.self) private var player
    @Environment(PlaylistViewModel.self) private var playlistVM
    @Environment(ThemeManager.self) private var theme
    @ObserveInjection var inject

    var body: some View {
        VStack(spacing: 0) {
            header
            songList
        }
        //  .background(theme.colors.surface)
        .neumorphicRaised(cornerRadius: 12)
        .padding(10)
        .enableInjection()
    }

    private var header: some View {
        HStack {
            Text("Songs")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(theme.colors.textPrimary)
            Text("\(library.filteredSongs.count)")
                .font(.caption)
                .foregroundStyle(theme.colors.textSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                // .background(theme.colors.accent.opacity(0.15))
                .clipShape(Capsule())
            Spacer()
            searchField
            Button("Import", systemImage: "plus") { library.importSongs() }
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .foregroundStyle(theme.colors.textSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .neumorphicRaised(cornerRadius: 16)
    }

    private var searchField: some View {
        HStack(spacing: 4) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.colors.textSecondary)
                .font(.caption)
            TextField("Search", text: Bindable(library).searchText)
                .textFieldStyle(.plain)
                .foregroundStyle(theme.colors.textPrimary)
                .frame(width: 160)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .neumorphicRecessed(cornerRadius: 12)
    }

    private var songList: some View {
        List(library.filteredSongs, id: \.id) { song in
            SongRowView(
                song: song,
                index: nil,
                isCurrent: song == player.currentSong,
                onPlay: { player.play(song) },
                onAddToPlaylist: { pl in playlistVM.addSong(song, to: pl) },
                onRemove: nil
            )
            .listRowInsets(EdgeInsets(top: 9, leading: 4, bottom: 9, trailing: 4))
            .listRowSeparator(Visibility.hidden)
        }
        .scrollContentBackground(.hidden)
        .neumorphicRaised(cornerRadius: 14)
        .padding(.vertical, 10)
    }
}

#Preview("Library") {
    @Previewable @State var library = LibraryViewModel()
    @Previewable @State var player = PlayerViewModel()
    @Previewable @State var playlist = PlaylistViewModel()
    @Previewable @State var theme = ThemeManager()
    LibraryView()
        .environment(library)
        .environment(player)
        .environment(playlist)
        .environment(theme)
        .onAppear { playlist.loadMockPlaylists(from: library.songs) }
        .frame(width: 800, height: 500)
}
