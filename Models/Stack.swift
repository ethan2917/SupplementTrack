import Foundation
import SwiftData

// MARK: - Stack Model
@Model
final class SupplementStack {
    var id: UUID
    var name: String
    var emoji: String
    var colorHex: String
    var sortOrder: Int
    @Relationship(deleteRule: .nullify) var supplements: [Supplement] = []

    init(name: String, emoji: String = "📦", colorHex: String = "007AFF", sortOrder: Int = 0) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.colorHex = colorHex
        self.sortOrder = sortOrder
    }
}
