import Foundation
import SwiftData

// MARK: - Supplement Model
@Model
final class Supplement {
    var id: UUID
    var name: String
    var dosage: String
    var unit: String
    var capsuleCount: Int
    var timeOfDay: TimeOfDay
    var emoji: String
    var colorHex: String
    var isActive: Bool
    var notes: String

    @Relationship(deleteRule: .cascade) var intakeLogs: [IntakeLog] = []

    init(
        name: String,
        dosage: String,
        unit: String,
        capsuleCount: Int = 1,
        timeOfDay: TimeOfDay = .morning,
        emoji: String = "💊",
        colorHex: String = "007AFF",
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.dosage = dosage
        self.unit = unit
        self.capsuleCount = capsuleCount
        self.timeOfDay = timeOfDay
        self.emoji = emoji
        self.colorHex = colorHex
        self.isActive = true
        self.notes = notes
    }
}

// MARK: - Intake Log Model
@Model
final class IntakeLog {
    var id: UUID
    var takenAt: Date
    var supplement: Supplement?

    init(supplement: Supplement) {
        self.id = UUID()
        self.takenAt = Date()
        self.supplement = supplement
    }
}

// MARK: - Time of Day Enum
enum TimeOfDay: String, Codable, CaseIterable {
    case morning   = "Morning"
    case afternoon = "Afternoon"
    case evening   = "Evening"
    case night     = "Night"

    var icon: String {
        switch self {
        case .morning:   return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening:   return "sunset.fill"
        case .night:     return "moon.stars.fill"
        }
    }

    var hour: Int {
        switch self {
        case .morning:   return 8
        case .afternoon: return 13
        case .evening:   return 18
        case .night:     return 21
        }
    }
}
