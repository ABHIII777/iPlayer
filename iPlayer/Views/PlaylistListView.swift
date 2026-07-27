import SwiftUI

struct PlaylistListView: View {
    @Environment(PlaylistViewModel.self) private var playlistVM
    @Environment(ThemeManager.self) private var theme
    @State private var showingNewPlaylist = false
    @State private var newPlaylistName = ""
    @ObserveInjection var inject

    private var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

    var body: some View {
         contentList
            .scrollContentBackground(.hidden)
            .frame(minWidth: 170)
            .neumorphicRaised(cornerRadius: 24)
            .padding(10)
            .sheet(isPresented: $showingNewPlaylist) {
                newPlaylistSheet
            }
            .enableInjection()
    }

    @ViewBuilder
    private var contentList: some View {
        if isPreview {
            listContent.listStyle(.plain)
        } else {
            listContent.listStyle(.sidebar)
        }
    }

    private var listContent: some View {
        List {
            Section {
                allSongsRow
                    .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
                    .listRowBackground(Color.clear)
            }

            if !playlistVM.playlists.isEmpty {
                Section("Playlists") {
                    ForEach(playlistVM.playlists) { playlist in
                        playlistRow(playlist)
                            .listRowInsets(EdgeInsets(top: 6, leading: 8, bottom: 6, trailing: 8))
                            .listRowBackground(Color.clear)
                            .padding(.vertical, 6)
                            .listRowSeparator(.hidden)
                    }
                    .onMove { from, to in
                        playlistVM.playlists.move(fromOffsets: from, toOffset: to)
                    }
                }
            }

            Section {
                newPlaylistRow
                    .listRowInsets(EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8))
                    .listRowBackground(Color.clear)
            }
        }
    }

    private var allSongsRow: some View {
        Button {
            playlistVM.selectedPlaylistID = nil
        } label: {
            Label("All Songs", systemImage: "square.stack.3d.up")
                .foregroundStyle(playlistVM.selectedPlaylistID == nil ? theme.colors.accent : theme.colors.textPrimary)
                .fontWeight(playlistVM.selectedPlaylistID == nil ? .medium : .regular)
        }
        .buttonStyle(.plain)
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(playlistVM.selectedPlaylistID == nil ? theme.colors.surface : Color.clear)
        )
        .neumorphicRaised(cornerRadius: 12)
    }

    private func playlistRow(_ playlist: Playlist) -> some View {
        Button {
            playlistVM.selectedPlaylistID = playlist.id
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "music.note")
                    .foregroundStyle(theme.colors.textSecondary)
                    .font(.caption)

                Text(playlist.name)
                    .foregroundStyle(playlistVM.selectedPlaylistID == playlist.id ? theme.colors.accent : theme.colors.textPrimary)
                    .padding(.vertical, 8)
                    .font(.system(size: 13, weight: .semibold, design: .default))

                Spacer()

                Text("\(playlist.songs.count)")
                    .font(.caption2)
                    .foregroundStyle(theme.colors.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(theme.colors.accent.opacity(0.12))
                    .clipShape(Capsule())
            }
        }
        .buttonStyle(.plain)
        .padding(.vertical, 10)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(playlistVM.selectedPlaylistID == playlist.id ? theme.colors.surface : Color.clear)
        )
        .neumorphicRaised(cornerRadius: 12)
        .contextMenu {
            Button("Rename") { }
            Button("Export as M3U") { }
            Divider()
            Button("Delete", role: .destructive) {
                playlistVM.deletePlaylist(playlist)
            }
        }
    }

    private var newPlaylistRow: some View {
        Button {
            showingNewPlaylist = true
        } label: {
            Label("New Playlist", systemImage: "plus.circle")
                .foregroundStyle(theme.colors.textSecondary)
                .font(.callout)
        }
        .buttonStyle(.plain)
        .padding(.vertical, 6)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var newPlaylistSheet: some View {
        VStack(spacing: 16) {
            Text("New Playlist")
                .font(.headline)
                .foregroundStyle(theme.colors.textPrimary)
            TextField("Playlist name", text: $newPlaylistName)
                .textFieldStyle(.roundedBorder)
                .frame(width: 250)
            HStack {
                Button("Cancel") {
                    newPlaylistName = ""
                    showingNewPlaylist = false
                }
                .buttonStyle(.plain)
                Button("Create") {
                    playlistVM.createPlaylist(name: newPlaylistName)
                    newPlaylistName = ""
                    showingNewPlaylist = false
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 300)
        .background(theme.colors.background)
    }
}

struct PlaylistList_Previews: PreviewProvider {
    static var previews: some View {
        PlaylistListHost()
            .frame(width: 220, height: 500)
    }
}

private struct PlaylistListHost: View {
    @State private var playlist = PlaylistViewModel()
    @State private var theme = ThemeManager()

    var body: some View {
        PlaylistListView()
            .environment(playlist)
            .environment(theme)
    }
}
