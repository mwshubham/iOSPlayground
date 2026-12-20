# iOS Playground

A SwiftUI learning sandbox organized as self-contained topics inside a single `NavigationStack` app. Each topic lives under `iOSPlayground/Topics/` and is registered in `TopicRegistry.swift` so new experiments can be added quickly without cluttering the rest of the app.

## Screenshots

Captured on **iPhone 17 Pro (iOS 26.5 Simulator)** in light mode:

<table>
  <tr>
    <th align="center">Home</th>
    <th align="center">SwiftData CRUD Basics</th>
    <th align="center">Video Player Basics</th>
    <th align="center">AVPlayer State Inspector</th>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="200" alt="iOS Playground home screen listing learning topics" /></td>
    <td align="center"><img src="docs/screenshots/swiftdata-crud.png" width="200" alt="SwiftData CRUD Basics screen with timestamped items" /></td>
    <td align="center"><img src="docs/screenshots/video-player.png" width="200" alt="Video Player Basics screen showing bundled sample MP4 and custom controls" /></td>
    <td align="center"><img src="docs/screenshots/video-player-inspector.png" width="200" alt="Video Player Basics scrolled to custom URL field and live AVPlayer state inspector" /></td>
  </tr>
</table>

## Topics

| Topic | Path | What It Covers |
| --- | --- | --- |
| **SwiftData CRUD Basics** | [`iOSPlayground/Topics/SwiftDataCrud/`](iOSPlayground/Topics/SwiftDataCrud/) | Create, list, inspect, and delete persistent timestamped items with SwiftData (`@Model`, `@Query`, and `ModelContext`), including list/detail navigation and edit mode. |
| **Video Player Basics** | [`iOSPlayground/Topics/VideoPlayer/`](iOSPlayground/Topics/VideoPlayer/) | Play a bundled offline H.264 MP4 (`sample_clip.mp4`), remote MP4/HLS presets, or a validated custom URL using `AVKit`'s `VideoPlayer` and a custom `@Observable` `AVPlayer` controller with scrubbing, ±10s skip, playback rates (`0.5×`–`2×`), mute, looping, error recovery, and a live state inspector. |

## Requirements

- **Xcode** 26.6 or later
- **iOS Deployment Target** 26.5
- **Swift** 5.0

## Getting Started

1. Clone the repository:
   ```bash
   git clone git@github.com:mwshubham/iOSPlayground.git
   cd iOSPlayground
   ```
2. Open `iOSPlayground.xcodeproj` in Xcode.
3. Select the **`iOSPlayground`** scheme and pick an iOS 26.5 Simulator (for example, *iPhone 17 Pro*).
4. Press `Cmd + R` to build and run.

## Running Tests

Unit tests use **Swift Testing** and cover topic registry invariants, video time formatting, seek/skip clamping, custom URL validation, and paused playback-rate behavior.

- **In Xcode:** press `Cmd + U`.
- **From the terminal:**
  ```bash
  xcodebuild test \
    -project iOSPlayground.xcodeproj \
    -scheme iOSPlayground \
    -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
  ```

## Project Structure

```text
iOSPlayground/
├── iOSPlaygroundApp.swift            # App entry point & SwiftData ModelContainer
├── ContentView.swift                 # NavigationStack root listing TopicRegistry.topics
├── Assets.xcassets/                  # App icon and accent color
├── Playground/
│   ├── PlaygroundTopic.swift         # Topic model & type-erased view builder
│   ├── TopicRegistry.swift           # Central registry of learning topics
│   └── TopicRowView.swift            # Home screen row layout
└── Topics/
    ├── SwiftDataCrud/
    │   ├── Item.swift                # @Model entity
    │   └── SwiftDataCrudView.swift   # CRUD list & detail view
    └── VideoPlayer/
        ├── VideoPlayerTopicView.swift
        ├── VideoPlayerController.swift
        ├── VideoPlayerHelpers.swift
        ├── VideoSample.swift
        └── sample_clip.mp4           # 10s offline H.264 sample clip
iOSPlaygroundTests/
└── iOSPlaygroundTests.swift          # Swift Testing unit tests
iOSPlaygroundUITests/
├── iOSPlaygroundUITests.swift        # UI test target
└── iOSPlaygroundUITestsLaunchTests.swift
docs/
└── screenshots/                      # Screenshots used in this README
```

## Adding a New Topic

1. Create a new folder under `iOSPlayground/Topics/<TopicName>/` with your views and supporting files.
2. Register the topic in [`TopicRegistry.swift`](iOSPlayground/Playground/TopicRegistry.swift) with a unique `id`, `title`, `description`, `systemImage`, and destination view.
3. If the topic introduces a new SwiftData `@Model` type, add it to the `Schema` array in [`iOSPlaygroundApp.swift`](iOSPlayground/iOSPlaygroundApp.swift).
