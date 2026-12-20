//
//  TopicRowView.swift
//  iOSPlayground
//

import SwiftUI

struct TopicRowView: View {
    let topic: PlaygroundTopic

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: topic.systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 28, alignment: .center)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title)
                    .font(.headline)

                Text(topic.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        TopicRowView(topic: TopicRegistry.topics[0])
    }
}
