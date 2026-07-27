import SwiftUI

struct ContentView: View {
    @Environment(LibraryViewModel.self) private var library
    @Environment(PlayerViewModel.self) private var player
    @Environment(PlaylistViewModel.self) private var playlist
    @Environment(ThemeManager.self) private var theme
    @State private var showWelcome = true
    @ObserveInjection var inject

    var body: some View {
        if showWelcome {
            WelcomeView(onDismiss: { showWelcome = false })
                .preferredColorScheme(theme.preferredColorScheme)
                .background(theme.colors.background)
                .ignoresSafeArea()
                .frame(minWidth: 800, minHeight: 500)
                .onDisappear {
                    playlist.loadMockPlaylists(from: library.songs)
                }
        } else {
            NavigationSplitView {
                PlaylistListView()
            } content: {
                LibraryView()
            } detail: {
                PlaylistDetailView()
            }
            .overlay(alignment: .bottom) {
                PlayerBarView()
            }
            .preferredColorScheme(theme.preferredColorScheme)
            .background(theme.colors.background)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        theme.toggle()
                    } label: {
                        Image(systemName: theme.theme == .dark ? "sun.max.fill" : "moon.fill")
                            .foregroundStyle(theme.colors.accent)
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
            }
            .frame(minWidth: 800, minHeight: 500)
            .enableInjection()
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        PreviewContentView()
            .frame(width: 800, height: 500)
    }
}

private struct PreviewContentView: View {
    @State private var library = LibraryViewModel()
    @State private var player = PlayerViewModel()
    @State private var playlist = PlaylistViewModel()
    @State private var theme = ThemeManager()

    var body: some View {
        ContentView()
            .environment(library)
            .environment(player)
            .environment(playlist)
            .environment(theme)
            .onAppear {
                playlist.loadMockPlaylists(from: library.songs)
            }
    }
}
