import Foundation
import Observation

@Observable
final class PlayerViewModel {
    var currentSong: Song?
    var isPlaying = false
    var currentTime: TimeInterval = 0
    var volume: Float = 0.5
    var queue: [Song] = []
    var queueIndex: Int = 0
    var shuffleMode = false
    var repeatMode: RepeatMode = .off
    private var timer: Timer?

    enum RepeatMode: CaseIterable, CustomStringConvertible {
        case off, one, all
        var description: String {
            switch self {
            case .off: return "Off"
            case .one: return "One"
            case .all: return "All"
            }
        }
    }

    var duration: TimeInterval {
        currentSong?.duration ?? 0
    }

    var hasPrevious: Bool {
        !queue.isEmpty && queueIndex > 0
    }

    var hasNext: Bool {
        !queue.isEmpty && queueIndex < queue.count - 1
    }

    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }

    func play(_ song: Song) {
        currentSong = song
        isPlaying = true
        currentTime = 0
        queue = [song]
        queueIndex = 0
        startTimer()
    }

    func playFromQueue(_ songs: [Song], startIndex: Int) {
        queue = songs
        queueIndex = startIndex
        currentSong = songs[startIndex]
        isPlaying = true
        currentTime = 0
        startTimer()
    }

    func pause() {
        isPlaying = false
        stopTimer()
    }

    func resume() {
        isPlaying = true
        startTimer()
    }

    func togglePlayPause() {
        isPlaying ? pause() : resume()
    }

    func next() {
        guard !queue.isEmpty else { return }
        if shuffleMode {
            queueIndex = Int.random(in: 0..<queue.count)
        } else if queueIndex < queue.count - 1 {
            queueIndex += 1
        } else {
            switch repeatMode {
            case .all:
                queueIndex = 0
            case .one:
                currentTime = 0
                return
            case .off:
                isPlaying = false
                stopTimer()
                return
            }
        }
        currentSong = queue[queueIndex]
        currentTime = 0
    }

    func previous() {
        guard !queue.isEmpty else { return }
        if currentTime > 3 {
            currentTime = 0
            return
        }
        if queueIndex > 0 {
            queueIndex -= 1
        } else {
            switch repeatMode {
            case .all:
                queueIndex = queue.count - 1
            case .one:
                currentTime = 0
                return
            case .off:
                currentTime = 0
                return
            }
        }
        currentSong = queue[queueIndex]
        currentTime = 0
    }

    func seek(to time: TimeInterval) {
        currentTime = min(max(time, 0), duration)
    }

    func setVolume(_ v: Float) {
        volume = min(max(v, 0), 1)
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self, self.isPlaying else { return }
            self.currentTime += 0.1
            if self.currentTime >= self.duration {
                self.next()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    deinit {
        stopTimer()
    }
}
