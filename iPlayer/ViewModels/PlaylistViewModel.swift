import Foundation
import Observation

@Observable
final class PlaylistViewModel {
    var playlists: [Playlist] = []
    var selectedPlaylistID: UUID? = nil

    var selectedPlaylist: Playlist? {
        get { playlists.first { $0.id == selectedPlaylistID } }
        set { selectedPlaylistID = newValue?.id }
    }

    var allSongsLibrary: [Song] = []

    func loadMockPlaylists(from songs: [Song]) {
        allSongsLibrary = songs
        playlists = [
            Playlist(name: "Favorites", songs: Array(songs[0...4])),
            Playlist(name: "Road Trip", songs: [songs[4], songs[16], songs[13], songs[18], songs[3], songs[8]]),
            Playlist(name: "Chill Vibes", songs: [songs[6], songs[9], songs[11], songs[21], songs[20], songs[24]]),
            Playlist(name: "Classics", songs: [songs[1], songs[2], songs[3], songs[5], songs[7], songs[9], songs[13]]),
        ]
    }

    func createPlaylist(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        playlists.append(Playlist(name: trimmed, songs: []))
    }

    func deletePlaylist(_ playlist: Playlist) {
        playlists.removeAll { $0.id == playlist.id }
        if selectedPlaylistID == playlist.id {
            selectedPlaylistID = nil
        }
    }

    func addSong(_ song: Song, to playlist: Playlist) {
        guard !playlist.songs.contains(song) else { return }
        guard let idx = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[idx].songs.append(song)
    }

    func removeSong(_ song: Song, from playlist: Playlist) {
        guard let idx = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[idx].songs.removeAll { $0.id == song.id }
    }

    func renamePlaylist(_ playlist: Playlist, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        guard let idx = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[idx].name = trimmed
    }
}
