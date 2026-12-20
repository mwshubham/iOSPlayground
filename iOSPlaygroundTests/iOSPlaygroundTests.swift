//
//  iOSPlaygroundTests.swift
//  iOSPlaygroundTests
//
//  Created by Shubham A on 12/12/26.
//

import AVFoundation
import Foundation
@testable import iOSPlayground
import Testing

struct iOSPlaygroundTests {

    @Test func registryContainsSwiftDataCrudTopic() {
        let topics = TopicRegistry.topics
        #expect(!topics.isEmpty)
        #expect(topics.contains(where: { $0.id == "swiftdata-crud-basics" }))
    }

    @Test func registryContainsVideoPlayerTopic() {
        let topics = TopicRegistry.topics
        #expect(topics.contains(where: { $0.id == "video-player-basics" }))
    }

    @Test func videoSampleIncludesBundledAndRemotePresets() {
        let presets = VideoSample.allPresets
        #expect(presets.contains(where: { $0.kind == .bundledMP4 }))
        #expect(presets.contains(where: { $0.kind == .remoteHLS }))
        #expect(presets.contains(where: { $0.kind == .remoteMP4 }))
        #expect(presets.contains(where: { $0.kind == .invalid }))
    }

    @Test func videoTimeFormattingHandlesStandardAndInvalidValues() {
        #expect(VideoPlayerHelpers.formatTime(seconds: 0) == "00:00")
        #expect(VideoPlayerHelpers.formatTime(seconds: 65.9) == "01:05")
        #expect(VideoPlayerHelpers.formatTime(seconds: 3661) == "1:01:01")
        #expect(VideoPlayerHelpers.formatTime(seconds: -5) == "--:--")
        #expect(VideoPlayerHelpers.formatTime(seconds: .infinity) == "--:--")
        #expect(VideoPlayerHelpers.formatTime(seconds: .nan) == "--:--")
    }

    @Test func videoSeekAndSkipClampToValidRange() {
        #expect(VideoPlayerHelpers.clampedSeekTime(to: -10, duration: 100) == 0)
        #expect(VideoPlayerHelpers.clampedSeekTime(to: 42, duration: 100) == 42)
        #expect(VideoPlayerHelpers.clampedSeekTime(to: 150, duration: 100) == 100)
        #expect(VideoPlayerHelpers.clampedSeekTime(to: .nan, duration: 100) == 0)
        #expect(VideoPlayerHelpers.skippedTime(from: 5, by: -10, duration: 100) == 0)
        #expect(VideoPlayerHelpers.skippedTime(from: 95, by: 10, duration: 100) == 100)
        #expect(VideoPlayerHelpers.skippedTime(from: 10, by: 10, duration: 0) == 20)
    }

    @Test func customURLValidationAcceptsOnlySupportedSchemes() {
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "  https://example.com/video.mp4  ") != nil)
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "http://example.com/stream.m3u8") != nil)
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "file:///tmp/video.mp4") != nil)
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "") == nil)
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "ftp://example.com/video.mp4") == nil)
        #expect(VideoPlayerHelpers.validatedCustomURL(from: "https://") == nil)
    }

    @MainActor
    @Test func settingPlaybackRateWhilePausedUpdatesDefaultRateWithoutStartingPlayback() {
        let controller = VideoPlayerController()
        controller.setRate(1.5)
        #expect(controller.playbackRate == 1.5)
        #expect(controller.player.defaultRate == 1.5)
        #expect(controller.timeControlStatus == .paused)
        #expect(controller.player.rate == 0)
        controller.cleanUp()
    }

    @Test func registryTopicIdsAreUnique() {
        let ids = TopicRegistry.topics.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func registryTopicsHaveMetadata() {
        for topic in TopicRegistry.topics {
            #expect(!topic.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            #expect(!topic.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            #expect(!topic.systemImage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }
}
