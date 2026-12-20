//
//  VideoPlayerController.swift
//  iOSPlayground
//

import AVFoundation
import CoreMedia
import Foundation
import Observation

@Observable
final class VideoPlayerController {
    static let availableRates: [Float] = [0.5, 1.0, 1.25, 1.5, 2.0]

    let player = AVPlayer()

    private(set) var currentSample: VideoSample?
    private(set) var itemStatus: AVPlayerItem.Status = .unknown
    private(set) var timeControlStatus: AVPlayer.TimeControlStatus = .paused
    private(set) var duration: Double = 0
    private(set) var errorMessage: String?
    private(set) var isMuted: Bool = false
    private(set) var isLooping: Bool = false
    private(set) var playbackRate: Float = 1.0

    var currentTime: Double = 0
    var isScrubbing: Bool = false

    var isPlaying: Bool {
        timeControlStatus == .playing
    }

    var isBuffering: Bool {
        itemStatus == .unknown || timeControlStatus == .waitingToPlayAtSpecifiedRate
    }

    var hasFiniteDuration: Bool {
        duration.isFinite && duration > 0
    }

    var itemStatusLabel: String {
        switch itemStatus {
        case .unknown:
            return "Unknown (Loading)"
        case .readyToPlay:
            return "Ready to Play"
        case .failed:
            return "Failed"
        @unknown default:
            return "Other"
        }
    }

    var timeControlStatusLabel: String {
        switch timeControlStatus {
        case .paused:
            return "Paused"
        case .waitingToPlayAtSpecifiedRate:
            return "Waiting / Buffering"
        case .playing:
            return "Playing"
        @unknown default:
            return "Other"
        }
    }

    private var timeObserverToken: Any?
    private var playerStatusObservation: NSKeyValueObservation?
    private var itemStatusObservation: NSKeyValueObservation?
    private var itemDurationObservation: NSKeyValueObservation?
    private var didPlayToEndObserver: NSObjectProtocol?
    private var durationLoadTask: Task<Void, Never>?

    init() {
        player.defaultRate = playbackRate
        player.isMuted = isMuted
        attachPlayerObservers()
    }

    isolated deinit {
        cleanUp()
    }

    func loadInitialSampleIfNeeded() {
        guard currentSample == nil, let first = VideoSample.allPresets.first else {
            return
        }
        load(sample: first, autoPlay: false)
    }

    func load(sample: VideoSample, autoPlay: Bool = true) {
        tearDownItemObservers()

        currentSample = sample
        currentTime = 0
        duration = 0
        errorMessage = nil
        itemStatus = .unknown
        isScrubbing = false

        let item = AVPlayerItem(url: sample.url)
        player.defaultRate = playbackRate
        player.isMuted = isMuted
        player.replaceCurrentItem(with: item)
        attachItemObservers(to: item)

        durationLoadTask = Task { [weak self, asset = item.asset] in
            do {
                let loadedDuration = try await asset.load(.duration)
                let seconds = loadedDuration.seconds
                guard !Task.isCancelled, seconds.isFinite, seconds > 0 else { return }
                self?.duration = seconds
            } catch {
                // Status observer surfaces playback errors to the UI.
            }
        }

        if autoPlay {
            player.play()
        } else {
            player.pause()
        }
    }

    func reloadCurrentSource() {
        guard let currentSample else { return }
        load(sample: currentSample, autoPlay: true)
    }

    func togglePlayPause() {
        if timeControlStatus == .paused {
            play()
        } else {
            pause()
        }
    }

    func play() {
        if hasFiniteDuration && currentTime >= duration - 0.1 {
            player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero)
            currentTime = 0
        }
        player.defaultRate = playbackRate
        player.play()
    }

    func pause() {
        player.pause()
    }

    func seek(to seconds: Double) {
        let target = VideoPlayerHelpers.clampedSeekTime(to: seconds, duration: duration)
        currentTime = target
        let cmTime = CMTime(seconds: target, preferredTimescale: 600)
        player.seek(to: cmTime, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    func skip(by delta: Double) {
        let target = VideoPlayerHelpers.skippedTime(from: currentTime, by: delta, duration: duration)
        seek(to: target)
    }

    func setRate(_ rate: Float) {
        playbackRate = rate
        player.defaultRate = rate
        // Updating player.rate while paused starts playback in AVPlayer.
        if timeControlStatus != .paused {
            player.rate = rate
        }
    }

    func toggleMute() {
        isMuted.toggle()
        player.isMuted = isMuted
    }

    func toggleLoop() {
        isLooping.toggle()
    }

    func handleScrubbingChanged(_ editing: Bool) {
        isScrubbing = editing
        if !editing {
            seek(to: currentTime)
        }
    }

    func cleanUp() {
        player.pause()
        tearDownItemObservers()
        if let timeObserverToken {
            player.removeTimeObserver(timeObserverToken)
            self.timeObserverToken = nil
        }
        playerStatusObservation?.invalidate()
        playerStatusObservation = nil
    }

    private func attachPlayerObservers() {
        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            MainActor.assumeIsolated {
                guard let self, !self.isScrubbing else { return }
                let seconds = time.seconds
                if seconds.isFinite && seconds >= 0 {
                    self.currentTime = seconds
                }
            }
        }

        playerStatusObservation = player.observe(\.timeControlStatus, options: [.initial, .new]) { [weak self] player, _ in
            let status = player.timeControlStatus
            Task { @MainActor [weak self] in
                self?.timeControlStatus = status
            }
        }
    }

    private func attachItemObservers(to item: AVPlayerItem) {
        itemStatusObservation = item.observe(\.status, options: [.initial, .new]) { [weak self] observedItem, _ in
            let status = observedItem.status
            let errorDescription = observedItem.error?.localizedDescription
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.itemStatus = status
                switch status {
                case .failed:
                    self.errorMessage = errorDescription ?? "Unable to load this video."
                case .readyToPlay:
                    self.errorMessage = nil
                    let seconds = observedItem.duration.seconds
                    if seconds.isFinite && seconds > 0 {
                        self.duration = seconds
                    }
                case .unknown:
                    break
                @unknown default:
                    break
                }
            }
        }

        itemDurationObservation = item.observe(\.duration, options: [.initial, .new]) { [weak self] observedItem, _ in
            let seconds = observedItem.duration.seconds
            Task { @MainActor [weak self] in
                guard let self, seconds.isFinite, seconds > 0 else { return }
                self.duration = seconds
            }
        }

        didPlayToEndObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if self.isLooping {
                    self.currentTime = 0
                    self.player.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero)
                    self.player.defaultRate = self.playbackRate
                    self.player.play()
                } else {
                    self.player.pause()
                    if self.hasFiniteDuration {
                        self.currentTime = self.duration
                    }
                }
            }
        }
    }

    private func tearDownItemObservers() {
        durationLoadTask?.cancel()
        durationLoadTask = nil
        itemStatusObservation?.invalidate()
        itemStatusObservation = nil
        itemDurationObservation?.invalidate()
        itemDurationObservation = nil
        if let didPlayToEndObserver {
            NotificationCenter.default.removeObserver(didPlayToEndObserver)
            self.didPlayToEndObserver = nil
        }
    }
}
