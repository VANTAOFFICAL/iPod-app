import Foundation
import AVFoundation
import MediaPlayer
import SwiftUI

@MainActor
final class MusicPlayer: NSObject, ObservableObject {
    @Published private(set) var currentTrack: Track?
    @Published private(set) var currentArtwork: UIImage?
    @Published private(set) var isPlaying = false
    @Published var progress: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var queue: [Track] = []
    @Published var shuffle = false {
        didSet { if isAppleMusicMode { appleMusicPlayer.shuffleMode = shuffle ? .songs : .off } }
    }
    @Published var repeatMode = 0 { // 0 off, 1 all, 2 one
        didSet {
            guard isAppleMusicMode else { return }
            switch repeatMode {
            case 1: appleMusicPlayer.repeatMode = .all
            case 2: appleMusicPlayer.repeatMode = .one
            default: appleMusicPlayer.repeatMode = .none
            }
        }
    }

    private var player: AVPlayer?
    private let appleMusicPlayer = MPMusicPlayerController.systemMusicPlayer
    private var isAppleMusicMode = false
    private var timeObserver: Any?
    private var endObserver: NSObjectProtocol?
    private var appleMusicTimer: Timer?
    private var currentIndex = 0

    override init() {
        super.init()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        try? AVAudioSession.sharedInstance().setActive(true)
        configureRemoteCommands()
        appleMusicPlayer.beginGeneratingPlaybackNotifications()
        NotificationCenter.default.addObserver(self, selector: #selector(appleMusicPlaybackChanged), name: .MPMusicPlayerControllerPlaybackStateDidChange, object: appleMusicPlayer)
        NotificationCenter.default.addObserver(self, selector: #selector(appleMusicItemChanged), name: .MPMusicPlayerControllerNowPlayingItemDidChange, object: appleMusicPlayer)
    }

    deinit {
        appleMusicTimer?.invalidate()
        appleMusicPlayer.endGeneratingPlaybackNotifications()
        NotificationCenter.default.removeObserver(self)
    }

    func play(_ track: Track, from tracks: [Track]) {
        appleMusicPlayer.pause()
        isAppleMusicMode = false
        appleMusicTimer?.invalidate()
        appleMusicTimer = nil
        queue = tracks
        currentIndex = tracks.firstIndex(of: track) ?? 0
        start(track)
    }

    /// Plays the items selected by the system Apple Music media picker.
    func playAppleMusic(_ collection: MPMediaItemCollection) {
        let items = collection.items
        guard !items.isEmpty else { return }
        if let observer = timeObserver, let player { player.removeTimeObserver(observer); timeObserver = nil }
        if let endObserver { NotificationCenter.default.removeObserver(endObserver); self.endObserver = nil }
        player?.pause()
        player = nil
        isAppleMusicMode = true
        queue = items.map(track(from:))
        currentIndex = 0
        appleMusicPlayer.setQueue(with: collection)
        appleMusicPlayer.shuffleMode = shuffle ? .songs : .off
        switch repeatMode {
        case 1: appleMusicPlayer.repeatMode = .all
        case 2: appleMusicPlayer.repeatMode = .one
        default: appleMusicPlayer.repeatMode = .none
        }
        syncAppleMusicState()
        appleMusicPlayer.play()
        startAppleMusicPolling()
    }

    func togglePlayback() {
        if isAppleMusicMode {
            if appleMusicPlayer.playbackState == .playing { appleMusicPlayer.pause() }
            else { appleMusicPlayer.play() }
            syncAppleMusicState()
        } else {
            guard let player else { return }
            if isPlaying { player.pause(); isPlaying = false }
            else { player.play(); isPlaying = true }
            updateNowPlaying()
        }
    }

    func seek(to value: Double) {
        if isAppleMusicMode {
            appleMusicPlayer.currentPlaybackTime = value
            progress = value
        } else {
            let target = CMTime(seconds: value, preferredTimescale: 600)
            player?.seek(to: target)
            progress = value
        }
    }

    func next() {
        if isAppleMusicMode {
            appleMusicPlayer.skipToNextItem()
            syncAppleMusicState()
            return
        }
        guard !queue.isEmpty else { return }
        if shuffle && queue.count > 1 {
            var nextIndex = currentIndex
            while nextIndex == currentIndex { nextIndex = Int.random(in: queue.indices) }
            currentIndex = nextIndex
        } else if currentIndex + 1 < queue.count { currentIndex += 1 }
        else if repeatMode == 1 { currentIndex = 0 }
        else { isPlaying = false; return }
        start(queue[currentIndex])
    }

    func previous() {
        if isAppleMusicMode {
            if progress > 3 { seek(to: 0) }
            else { appleMusicPlayer.skipToPreviousItem(); syncAppleMusicState() }
            return
        }
        if progress > 3 { seek(to: 0); return }
        guard !queue.isEmpty else { return }
        currentIndex = currentIndex > 0 ? currentIndex - 1 : (repeatMode == 1 ? queue.count - 1 : 0)
        start(queue[currentIndex])
    }

    private func start(_ track: Track) {
        if let observer = timeObserver, let player { player.removeTimeObserver(observer); timeObserver = nil }
        if let endObserver { NotificationCenter.default.removeObserver(endObserver); self.endObserver = nil }
        currentTrack = track
        currentArtwork = nil
        progress = 0
        duration = track.duration
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("PodiumMusic", isDirectory: true).appendingPathComponent(track.fileName)
        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        player?.play()
        isPlaying = true
        timeObserver = player?.addPeriodicTimeObserver(forInterval: CMTime(seconds: 0.5, preferredTimescale: 600), queue: .main) { [weak self] time in
            Task { @MainActor in
                guard let self else { return }
                self.progress = time.seconds.isFinite ? time.seconds : 0
                if let d = self.player?.currentItem?.duration.seconds, d.isFinite && d > 0 { self.duration = d }
                self.updateNowPlaying()
            }
        }
        endObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: item, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.repeatMode == 2 { self.seek(to: 0); self.player?.play(); self.isPlaying = true }
                else { self.next() }
            }
        }
        loadArtwork(for: url)
        updateNowPlaying()
    }

    private func track(from item: MPMediaItem) -> Track {
        Track(
            title: item.title ?? "Unknown Song",
            artist: item.artist ?? "Unknown Artist",
            album: item.albumTitle ?? "Unknown Album",
            duration: item.playbackDuration,
            fileName: "",
            appleMusicPersistentID: item.persistentID
        )
    }

    private func startAppleMusicPolling() {
        appleMusicTimer?.invalidate()
        appleMusicTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.syncAppleMusicState() }
        }
    }

    private func syncAppleMusicState() {
        let item = appleMusicPlayer.nowPlayingItem
        if let item {
            let newTrack = track(from: item)
            if currentTrack?.appleMusicPersistentID != newTrack.appleMusicPersistentID {
                currentTrack = newTrack
                currentArtwork = item.artwork?.image(at: CGSize(width: 700, height: 700))
            }
            duration = item.playbackDuration
        }
        let currentTime = appleMusicPlayer.currentPlaybackTime
        progress = currentTime.isFinite ? max(0, currentTime) : 0
        isPlaying = appleMusicPlayer.playbackState == .playing
    }

    @objc private func appleMusicPlaybackChanged() {
        Task { @MainActor in syncAppleMusicState() }
    }

    @objc private func appleMusicItemChanged() {
        Task { @MainActor in syncAppleMusicState() }
    }

    private func loadArtwork(for url: URL) {
        Task {
            let asset = AVURLAsset(url: url)
            if let items = try? await asset.load(.commonMetadata),
               let item = AVMetadataItem.metadataItems(from: items, filteredByIdentifier: .commonIdentifierArtwork).first,
               let data = try? await item.load(.dataValue), let image = UIImage(data: data) {
                currentArtwork = image
                updateNowPlaying()
            }
        }
    }

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in Task { @MainActor in self?.togglePlayback() }; return .success }
        center.pauseCommand.addTarget { [weak self] _ in Task { @MainActor in
            if self?.isAppleMusicMode == true { self?.appleMusicPlayer.pause() }
            else { self?.player?.pause(); self?.isPlaying = false }
        }; return .success }
        center.nextTrackCommand.addTarget { [weak self] _ in Task { @MainActor in self?.next() }; return .success }
        center.previousTrackCommand.addTarget { [weak self] _ in Task { @MainActor in self?.previous() }; return .success }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else { return .commandFailed }
            Task { @MainActor in self?.seek(to: event.positionTime) }
            return .success
        }
    }

    private func updateNowPlaying() {
        guard let track = currentTrack else { return }
        var info: [String: Any] = [MPMediaItemPropertyTitle: track.title, MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album, MPNowPlayingInfoPropertyElapsedPlaybackTime: progress,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0, MPMediaItemPropertyPlaybackDuration: duration]
        if let currentArtwork { info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: currentArtwork.size) { _ in currentArtwork } }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }
}
