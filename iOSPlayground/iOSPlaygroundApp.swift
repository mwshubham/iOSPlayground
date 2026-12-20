//
//  iOSPlaygroundApp.swift
//  iOSPlayground
//
//  Created by Shubham A on 12/12/26.
//

import SwiftData
import SwiftUI

@main
struct iOSPlaygroundApp: App {
    var sharedModelContainer: ModelContainer = {
        // Register additional SwiftData @Model types here when new topics need persistence.
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
