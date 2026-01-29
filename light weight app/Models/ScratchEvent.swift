//
//  ScratchEvent.swift
//  ScratchTracker
//
//  Data models for scratch events
//

import Foundation
import SwiftUI

enum EventIntensity: String, CaseIterable, Codable {
    case high = "High Intensity"
    case mild = "Mild Irritation"
    case localized = "Localized Scratching"
    
    var color: Color {
        switch self {
        case .high: return .red
        case .mild: return .orange
        case .localized: return .green
        }
    }
    
    var icon: String {
        switch self {
        case .high: return "chart.bar.fill"
        case .mild: return "exclamationmark.triangle.fill"
        case .localized: return "hand.tap.fill"
        }
    }
}

struct ScratchEvent: Identifiable, Codable {
    let id: UUID
    let intensity: EventIntensity
    let time: Date
    let duration: TimeInterval // in seconds
    
    init(intensity: EventIntensity, time: Date, duration: TimeInterval, id: UUID = UUID()) {
        self.id = id
        self.intensity = intensity
        self.time = time
        self.duration = duration
    }
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
    
    var durationString: String {
        "\(Int(duration)) seconds"
    }

    // MARK: - Codable
    // Store intensity as its raw string for forward compatibility (and easy JSON readability).
    enum CodingKeys: String, CodingKey {
        case id
        case intensity
        case time
        case duration
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // Support both UUID and String forms for id (backwards compatibility).
        if let decodedUUID = try? container.decode(UUID.self, forKey: .id) {
            self.id = decodedUUID
        } else {
            let idString = try container.decode(String.self, forKey: .id)
            self.id = UUID(uuidString: idString) ?? UUID()
        }

        // Intensity stored as string rawValue.
        let intensityString = try container.decode(String.self, forKey: .intensity)
        self.intensity = EventIntensity(rawValue: intensityString) ?? .localized

        self.time = try container.decode(Date.self, forKey: .time)
        self.duration = try container.decode(TimeInterval.self, forKey: .duration)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(intensity.rawValue, forKey: .intensity)
        try container.encode(time, forKey: .time)
        try container.encode(duration, forKey: .duration)
    }
}

struct DailyStats {
    let minutes: Int
    let goal: Int
    let percentage: Double
    let vsYesterday: Double
}

