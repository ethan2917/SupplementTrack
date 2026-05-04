import Foundation
import SwiftData

// MARK: - User Profile Model
@Model
final class UserProfile {
    var name: String
    var avatarEmoji: String
    var healthGoals: [String]
    var healthConditions: [String]
    var notificationsEnabled: Bool
    var healthKitEnabled: Bool
    var reminderMinutesBefore: Int
    var createdAt: Date

    init(name: String = "") {
        self.name = name
        self.avatarEmoji = "🧑"
        self.healthGoals = []
        self.healthConditions = []
        self.notificationsEnabled = false
        self.healthKitEnabled = false
        self.reminderMinutesBefore = 0
        self.createdAt = Date()
    }
}

// MARK: - Preset Goals & Conditions
extension UserProfile {
    static let presetGoals: [String] = [
        "Build muscle", "Lose weight", "Improve sleep",
        "Boost energy", "Reduce stress", "Improve focus",
        "Support immunity", "Improve gut health", "Increase endurance",
        "Bone health", "Heart health", "Hormone balance"
    ]

    static let presetConditions: [String] = [
        "Vitamin D deficiency", "Iron deficiency", "Thyroid condition",
        "Digestive issues", "Anxiety", "Chronic fatigue",
        "High blood pressure", "Diabetes", "Autoimmune condition",
        "Celiac disease", "Vegan / plant-based", "Athlete"
    ]
}
