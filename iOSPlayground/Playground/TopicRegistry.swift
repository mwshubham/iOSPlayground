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
    ]
}
