//
//  ContentView.swift
//  iOSPlayground
//

import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List(TopicRegistry.topics) { topic in
                NavigationLink(value: topic) {
                    TopicRowView(topic: topic)
                }
            }
            .navigationTitle("iOS Playground")
            .navigationDestination(for: PlaygroundTopic.self) { topic in
                topic.destinationView()
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
