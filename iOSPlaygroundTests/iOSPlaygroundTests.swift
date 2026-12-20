//
//  iOSPlaygroundTests.swift
//  iOSPlaygroundTests
//
//  Created by Shubham A on 12/12/26.
//

import Foundation
@testable import iOSPlayground
import Testing

struct iOSPlaygroundTests {

    @Test func registryContainsSwiftDataCrudTopic() {
        let topics = TopicRegistry.topics
        #expect(!topics.isEmpty)
        #expect(topics.contains(where: { $0.id == "swiftdata-crud-basics" }))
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
