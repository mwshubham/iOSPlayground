//
//  PlaygroundTopic.swift
//  iOSPlayground
//

import SwiftUI

struct PlaygroundTopic: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let systemImage: String
    private let makeDestination: @MainActor () -> AnyView

    init<Destination: View>(
        id: String,
        title: String,
        description: String,
        systemImage: String,
        @ViewBuilder destination: @escaping @MainActor () -> Destination
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.systemImage = systemImage
        self.makeDestination = { AnyView(destination()) }
    }

    @MainActor
    func destinationView() -> some View {
        makeDestination()
    }

    nonisolated static func == (lhs: PlaygroundTopic, rhs: PlaygroundTopic) -> Bool {
        lhs.id == rhs.id
    }

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
