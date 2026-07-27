import SwiftUI

@main
struct iPlayerApp: App {
    @State private var library = LibraryViewModel()
    @State private var player = PlayerViewModel()
    @State private var playlist = PlaylistViewModel()
    @State private var theme = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(library)
                .environment(player)
                .environment(playlist)
                .environment(theme)
                .onAppear {
                    playlist.loadMockPlaylists(from: library.songs)
                }
        }
        .windowResizability(.contentMinSize)
    }
}
