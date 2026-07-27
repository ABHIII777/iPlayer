import Foundation

struct Playlist: Identifiable, Hashable {
    let id = UUID()
    var name: String
    var songs: [Song]
}
