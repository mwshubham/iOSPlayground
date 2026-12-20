//
//  VideoPlayerHelpers.swift
//  iOSPlayground
//

import Foundation

nonisolated enum VideoPlayerHelpers {
    static func formatTime(seconds: Double) -> String {
        guard seconds.isFinite, !seconds.isNaN, seconds >= 0 else {
            return "--:--"
        }

        let totalSeconds = Int(seconds.rounded(.down))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let remainingSeconds = totalSeconds % 60

        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, remainingSeconds)
        }
        return String(format: "%02d:%02d", minutes, remainingSeconds)
    }

    static func clampedSeekTime(to targetSeconds: Double, duration: Double) -> Double {
        guard targetSeconds.isFinite, !targetSeconds.isNaN else {
            return 0
        }
        guard duration.isFinite, !duration.isNaN, duration > 0 else {
            return max(0, targetSeconds)
        }
        return min(max(0, targetSeconds), duration)
    }

    static func skippedTime(from currentSeconds: Double, by delta: Double, duration: Double) -> Double {
        clampedSeekTime(to: currentSeconds + delta, duration: duration)
    }

    static func validatedCustomURL(from rawValue: String) -> URL? {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let url = URL(string: trimmed),
              let scheme = url.scheme?.lowercased(),
              ["http", "https", "file"].contains(scheme)
        else {
            return nil
        }

        if scheme == "file" {
            return url
        }
        guard let host = url.host, !host.isEmpty else {
            return nil
        }
        return url
    }
}
