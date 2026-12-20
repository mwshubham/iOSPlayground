//
//  VideoPlayerTopicView.swift
//  iOSPlayground
//

import AVKit
import SwiftUI

struct VideoPlayerTopicView: View {
    @State private var controller = VideoPlayerController()
    @State private var customURLText = ""
    @State private var customURLError: String?

    private let presets = VideoSample.allPresets

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                videoSurfaceSection
                transportControlsSection
                sourcePickerSection
                inspectorSection
            }
            .padding()
        }
        .navigationTitle("Video Player Basics")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            controller.loadInitialSampleIfNeeded()
        }
        .onDisappear {
            controller.pause()
        }
    }

    // MARK: - Video Surface

    private var videoSurfaceSection: some View {
        ZStack {
            VideoPlayer(player: controller.player)
                .aspectRatio(16 / 9, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if let errorMessage = controller.errorMessage {
                VStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundStyle(.yellow)
                    Text("Playback Failed")
                        .font(.headline)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                    Button("Retry") {
                        controller.reloadCurrentSource()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else if controller.isBuffering {
                ProgressView()
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Custom Transport Controls

    private var transportControlsSection: some View {
        VStack(spacing: 14) {
            VStack(spacing: 6) {
                Slider(
                    value: $controller.currentTime,
                    in: 0...max(controller.duration, 1),
                    onEditingChanged: controller.handleScrubbingChanged
                )
                .disabled(!controller.hasFiniteDuration)
                .accessibilityLabel("Playback position")

                HStack {
                    Text(VideoPlayerHelpers.formatTime(seconds: controller.currentTime))
                    Spacer()
                    Text(controller.hasFiniteDuration ? VideoPlayerHelpers.formatTime(seconds: controller.duration) : "Live / Unknown")
                }
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
            }

            HStack(spacing: 28) {
                Button {
                    controller.skip(by: -10)
                } label: {
                    Image(systemName: "gobackward.10")
                        .font(.title2)
                }
                .disabled(!controller.hasFiniteDuration)
                .accessibilityLabel("Skip back 10 seconds")

                Button {
                    controller.togglePlayPause()
                } label: {
                    Image(systemName: controller.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.borderedProminent)
                .clipShape(Circle())
                .accessibilityLabel(controller.isPlaying ? "Pause" : "Play")

                Button {
                    controller.skip(by: 10)
                } label: {
                    Image(systemName: "goforward.10")
                        .font(.title2)
                }
                .disabled(!controller.hasFiniteDuration)
                .accessibilityLabel("Skip forward 10 seconds")
            }

            Divider()

            HStack {
                Menu {
                    ForEach(VideoPlayerController.availableRates, id: \.self) { rate in
                        Button {
                            controller.setRate(rate)
                        } label: {
                            HStack {
                                Text(formattedRate(rate))
                                if controller.playbackRate == rate {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    Label(formattedRate(controller.playbackRate), systemImage: "speedometer")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Spacer()

                Button {
                    controller.toggleMute()
                } label: {
                    Label(
                        controller.isMuted ? "Muted" : "Sound",
                        systemImage: controller.isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill"
                    )
                }
                .buttonStyle(.bordered)
                .tint(controller.isMuted ? .orange : .accentColor)
                .controlSize(.small)

                Button {
                    controller.toggleLoop()
                } label: {
                    Label("Loop", systemImage: "repeat")
                }
                .buttonStyle(.bordered)
                .tint(controller.isLooping ? .green : .secondary)
                .controlSize(.small)
            }
        }
        .padding()
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Source Picker & Custom URL

    private var sourcePickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Video Sources")
                .font(.headline)

            VStack(spacing: 8) {
                ForEach(presets) { sample in
                    Button {
                        customURLError = nil
                        controller.load(sample: sample)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(sample.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.primary)

                                    Text(sample.kind.rawValue)
                                        .font(.caption2.weight(.medium))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(.tint.opacity(0.15), in: Capsule())
                                        .foregroundStyle(.tint)
                                }

                                Text(sample.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.leading)
                            }

                            Spacer()

                            if controller.currentSample?.id == sample.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.tint)
                                    .padding(.top, 2)
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    customURLField
                    Button("Load") {
                        loadCustomURL()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }

                if let customURLError {
                    Text(customURLError)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            .padding(.top, 4)
        }
    }

    @ViewBuilder
    private var customURLField: some View {
        let field = TextField("https://example.com/video.mp4", text: $customURLText)
            .textFieldStyle(.roundedBorder)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.go)
            .onSubmit(loadCustomURL)

        #if os(iOS)
        field.keyboardType(.URL)
        #else
        field
        #endif
    }

    // MARK: - Live Player Inspector

    private var inspectorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Live AVPlayer State")
                .font(.headline)

            VStack(spacing: 8) {
                inspectorRow("Source", value: controller.currentSample?.kind.rawValue ?? "None")
                inspectorRow("Item Status", value: controller.itemStatusLabel)
                inspectorRow("Time Control", value: controller.timeControlStatusLabel)
                inspectorRow("Current Time", value: String(format: "%.2f s", controller.currentTime))
                inspectorRow(
                    "Duration",
                    value: controller.hasFiniteDuration ? String(format: "%.2f s", controller.duration) : "Indefinite / 0"
                )
                inspectorRow("Selected Rate", value: formattedRate(controller.playbackRate))
                inspectorRow("player.rate", value: String(format: "%.2f×", controller.player.rate))
                inspectorRow("player.defaultRate", value: String(format: "%.2f×", controller.player.defaultRate))
                inspectorRow("Muted / Looping", value: "\(controller.isMuted ? "Yes" : "No") / \(controller.isLooping ? "Yes" : "No")")
            }
            .padding()
            .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private func inspectorRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
    }

    // MARK: - Helpers

    private func formattedRate(_ rate: Float) -> String {
        if rate.rounded() == rate {
            return String(format: "%.0f×", rate)
        }
        return String(format: "%.2g×", rate)
    }

    private func loadCustomURL() {
        guard let url = VideoPlayerHelpers.validatedCustomURL(from: customURLText) else {
            customURLError = "Enter a valid http, https, or file URL."
            return
        }
        customURLError = nil
        let sample = VideoSample(
            id: "custom-\(url.absoluteString)",
            title: url.lastPathComponent.isEmpty ? "Custom Stream" : url.lastPathComponent,
            subtitle: url.absoluteString,
            url: url,
            kind: .customURL
        )
        controller.load(sample: sample)
    }
}

#Preview {
    NavigationStack {
        VideoPlayerTopicView()
    }
}
