import Foundation
import Observation

@Observable
final class LibraryViewModel {
    var songs: [Song] = []
    var searchText = ""
    var sortKeyPath: KeyPath<Song, String> = \Song.title
    var sortAscending = true

    var filteredSongs: [Song] {
        let result: [Song]
        if searchText.isEmpty {
            result = songs
        } else {
            result = songs.filter { song in
                song.title.localizedCaseInsensitiveContains(searchText) ||
                song.artist.localizedCaseInsensitiveContains(searchText) ||
                song.album.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result.sorted { a, b in
            let lhs = a[keyPath: sortKeyPath]
            let rhs = b[keyPath: sortKeyPath]
            return sortAscending ? lhs < rhs : lhs > rhs
        }
    }

    init() {
        loadMockData()
    }

    func loadMockData() {
        let durations: [TimeInterval] = [200, 355, 390, 482, 301, 294, 184, 521, 356, 125, 326, 228, 226, 253, 258, 431, 292, 248, 255, 388, 321, 239, 306, 512, 337]
        let mock = [
            (title: "Blinding Lights", artist: "The Weeknd", album: "After Hours"),
            (title: "Bohemian Rhapsody", artist: "Queen", album: "A Night at the Opera"),
            (title: "Hotel California", artist: "Eagles", album: "Hotel California"),
            (title: "Stairway to Heaven", artist: "Led Zeppelin", album: "Led Zeppelin IV"),
            (title: "Smells Like Teen Spirit", artist: "Nirvana", album: "Nevermind"),
            (title: "Billie Jean", artist: "Michael Jackson", album: "Thriller"),
            (title: "Imagine", artist: "John Lennon", album: "Imagine"),
            (title: "Purple Rain", artist: "Prince", album: "Purple Rain"),
            (title: "Sweet Child O' Mine", artist: "Guns N' Roses", album: "Appetite for Destruction"),
            (title: "Yesterday", artist: "The Beatles", album: "Help!"),
            (title: "Lose Yourself", artist: "Eminem", album: "8 Mile Soundtrack"),
            (title: "Rolling in the Deep", artist: "Adele", album: "21"),
            (title: "Take On Me", artist: "a-ha", album: "Hunting High and Low"),
            (title: "Every Breath You Take", artist: "The Police", album: "Synchronicity"),
            (title: "Wonderwall", artist: "Oasis", album: "(What's the Story) Morning Glory?"),
            (title: "Hey Jude", artist: "The Beatles", album: "The Beatles (White Album)"),
            (title: "Thunderstruck", artist: "AC/DC", album: "The Razors Edge"),
            (title: "Under Pressure", artist: "Queen & David Bowie", album: "Hot Space"),
            (title: "Back in Black", artist: "AC/DC", album: "Back in Black"),
            (title: "Nothing Else Matters", artist: "Metallica", album: "Metallica"),
            (title: "Californication", artist: "Red Hot Chili Peppers", album: "Californication"),
            (title: "Creep", artist: "Radiohead", album: "Pablo Honey"),
            (title: "Zombie", artist: "The Cranberries", album: "No Need to Argue"),
            (title: "Kashmir", artist: "Led Zeppelin", album: "Physical Graffiti"),
            (title: "Piano Man", artist: "Billy Joel", album: "Piano Man"),
        ]
        songs = zip(mock, durations).map { (m, d) in
            Song(title: m.title, artist: m.artist, album: m.album, duration: d, fileURL: URL(fileURLWithPath: "/dev/null"))
        }
    }

    func importSongs() {
    }
}
