//
//  TopicRegistry.swift
//  iOSPlayground
//

import SwiftUI

enum TopicRegistry {
    /// Add new learning topics here to display them on the Playground home screen.
    static let topics: [PlaygroundTopic] = [
        PlaygroundTopic(
            id: "swiftdata-crud-basics",
            title: "SwiftData CRUD Basics",
            description: "Create, list, inspect, and delete persistent timestamped items with SwiftData (@Model, @Query, and ModelContext).",
            systemImage: "externaldrive.fill"
        ) {
            SwiftDataCrudView()
        },
        PlaygroundTopic(
            id: "video-player-basics",
            title: "Video Player Basics",
            description: "Play a bundled local MP4 or remote MP4/HLS streams with AVKit's VideoPlayer, custom AVPlayer controls, scrubbing, rate, looping, and error handling.",
            systemImage: "play.rectangle.fill"
        ) {
            VideoPlayerTopicView()
        },
    ]
}
