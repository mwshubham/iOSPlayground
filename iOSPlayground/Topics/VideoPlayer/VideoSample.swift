//
//  VideoSample.swift
//  iOSPlayground
//

import Foundation

enum VideoSourceKind: String {
    case bundledMP4 = "Bundled MP4"
    case remoteMP4 = "Remote MP4"
    case remoteHLS = "Remote HLS"
    case customURL = "Custom URL"
    case invalid = "Error Demo"
}

struct VideoSample: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let url: URL
    let kind: VideoSourceKind

    static let bundledLocal: VideoSample? = {
        guard let url = Bundle.main.url(forResource: "sample_clip", withExtension: "mp4") else {
            return nil
        }
        return VideoSample(
            id: "local-sample-mp4",
            title: "Local Sample Clip",
            subtitle: "10s bundled H.264 MP4 with timecode & chime (works offline)",
            url: url,
            kind: .bundledMP4
        )
    }()

    static let remotePresets: [VideoSample] = [
        VideoSample(
            id: "apple-bipbop-hls",
            title: "Apple BipBop (HLS)",
            subtitle: "Adaptive bitrate fMP4 HLS test stream from Apple CDN",
            url: URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8")!,
            kind: .remoteHLS
        ),
        VideoSample(
            id: "big-buck-bunny-mp4",
            title: "Big Buck Bunny (MP4)",
            subtitle: "10s 720p progressive HTTPS MP4 stream",
            url: URL(string: "https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/720/Big_Buck_Bunny_720_10s_5MB.mp4")!,
            kind: .remoteMP4
        ),
        VideoSample(
            id: "invalid-stream-demo",
            title: "Broken URL (Error Demo)",
            subtitle: "Demonstrates AVPlayerItem.Status.failed handling",
            url: URL(string: "https://example.invalid/nonexistent-video.mp4")!,
            kind: .invalid
        ),
    ]

    static var allPresets: [VideoSample] {
        if let bundledLocal {
            return [bundledLocal] + remotePresets
        }
        return remotePresets
    }
}
