import Foundation
import AVFoundation
import Observation

@Observable
final class MusicService {
    var isPlaying = false
    var volume: Float = 0.6

    private var player: AVPlayer?
    private var playerItem: AVPlayerItem?

    // A calm ambient/lofi stream — royalty-free, no login required.
    // This is Soma FM's "Drone Zone" ambient channel.
    private let defaultStreamURL = URL(string: "https://ice1.somafm.com/dronezone-128-mp3")!

    func play() {
        if player == nil {
            setupPlayer()
        }
        player?.play()
        isPlaying = true
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func setVolume(_ newVolume: Float) {
        volume = max(0, min(1, newVolume))
        player?.volume = volume
    }

    /// Fade volume to a target over a duration (used when YouTube phase starts)
    func fadeVolume(to target: Float, duration: TimeInterval = 1.5) {
        let steps = 30
        let stepDuration = duration / Double(steps)
        let stepSize = (target - volume) / Float(steps)
        var current = volume

        Task {
            for _ in 0..<steps {
                current += stepSize
                await MainActor.run { [weak self] in
                    self?.setVolume(current)
                }
                try? await Task.sleep(for: .seconds(stepDuration))
            }
            await MainActor.run { [weak self] in
                self?.setVolume(target)
            }
        }
    }

    // MARK: - Private

    private func setupPlayer() {
        configureAudioSession()
        playerItem = AVPlayerItem(url: defaultStreamURL)
        player = AVPlayer(playerItem: playerItem)
        player?.volume = volume

        // Loop: observe when playback ends and restart
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerItemDidEnd),
            name: .AVPlayerItemDidPlayToEndTime,
            object: playerItem
        )
    }

    private func configureAudioSession() {
        // On tvOS, AVAudioSession configuration keeps music playing in background
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }

    @objc private func playerItemDidEnd() {
        // Seek back to start for non-stream items; for streams just restart
        player?.seek(to: .zero)
        player?.play()
    }
}
