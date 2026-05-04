import Foundation

// MARK: - Preset Supplement (not stored in SwiftData, just a catalog)
struct PresetSupplement: Identifiable {
    let id = UUID()
    let name: String
    let emoji: String
    let defaultDosage: String
    let defaultUnit: String
    let defaultCapsuleCount: Int
    let defaultTime: TimeOfDay
    let category: PresetCategory

    enum PresetCategory: String, CaseIterable {
        case vitamins    = "Vitamins"
        case minerals    = "Minerals"
        case omega       = "Omega & Fats"
        case adaptogens  = "Adaptogens"
        case performance = "Performance"
        case gut         = "Gut Health"
    }
}

// MARK: - Preset Catalog
extension PresetSupplement {
    static let all: [PresetSupplement] = [
        // Vitamins
        PresetSupplement(name: "Vitamin D3",      emoji: "☀️", defaultDosage: "2000", defaultUnit: "IU",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "Vitamin C",       emoji: "🍊", defaultDosage: "500",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "Vitamin B12",     emoji: "🔴", defaultDosage: "1000", defaultUnit: "mcg", defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "Vitamin K2",      emoji: "🟢", defaultDosage: "100",  defaultUnit: "mcg", defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "Vitamin A",       emoji: "🥕", defaultDosage: "5000", defaultUnit: "IU",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "Vitamin E",       emoji: "🌻", defaultDosage: "400",  defaultUnit: "IU",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        PresetSupplement(name: "B-Complex",       emoji: "🟡", defaultDosage: "1",    defaultUnit: "cap", defaultCapsuleCount: 1, defaultTime: .morning,   category: .vitamins),
        // Minerals
        PresetSupplement(name: "Magnesium",       emoji: "💊", defaultDosage: "400",  defaultUnit: "mg",  defaultCapsuleCount: 2, defaultTime: .evening,   category: .minerals),
        PresetSupplement(name: "Zinc",            emoji: "⚪️", defaultDosage: "25",   defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .evening,   category: .minerals),
        PresetSupplement(name: "Iron",            emoji: "🔩", defaultDosage: "18",   defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .minerals),
        PresetSupplement(name: "Calcium",         emoji: "🦴", defaultDosage: "500",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .afternoon, category: .minerals),
        PresetSupplement(name: "Iodine",          emoji: "🌊", defaultDosage: "150",  defaultUnit: "mcg", defaultCapsuleCount: 1, defaultTime: .morning,   category: .minerals),
        // Omega & Fats
        PresetSupplement(name: "Omega-3",         emoji: "🐟", defaultDosage: "1000", defaultUnit: "mg",  defaultCapsuleCount: 2, defaultTime: .morning,   category: .omega),
        PresetSupplement(name: "Krill Oil",       emoji: "🦐", defaultDosage: "500",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .omega),
        PresetSupplement(name: "CoQ10",           emoji: "❤️", defaultDosage: "100",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .omega),
        // Adaptogens
        PresetSupplement(name: "Ashwagandha",     emoji: "🌿", defaultDosage: "600",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .evening,   category: .adaptogens),
        PresetSupplement(name: "Rhodiola Rosea",  emoji: "🌸", defaultDosage: "400",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .adaptogens),
        PresetSupplement(name: "Lions Mane",      emoji: "🍄", defaultDosage: "500",  defaultUnit: "mg",  defaultCapsuleCount: 2, defaultTime: .morning,   category: .adaptogens),
        PresetSupplement(name: "Reishi",          emoji: "🟤", defaultDosage: "500",  defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .evening,   category: .adaptogens),
        // Performance
        PresetSupplement(name: "Creatine",        emoji: "💪", defaultDosage: "5000", defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .morning,   category: .performance),
        PresetSupplement(name: "Protein Powder",  emoji: "🥤", defaultDosage: "30",   defaultUnit: "g",   defaultCapsuleCount: 1, defaultTime: .morning,   category: .performance),
        PresetSupplement(name: "Beta-Alanine",    emoji: "⚡️", defaultDosage: "3200", defaultUnit: "mg",  defaultCapsuleCount: 2, defaultTime: .morning,   category: .performance),
        PresetSupplement(name: "L-Glutamine",     emoji: "🔵", defaultDosage: "5000", defaultUnit: "mg",  defaultCapsuleCount: 1, defaultTime: .evening,   category: .performance),
        PresetSupplement(name: "Collagen",        emoji: "✨", defaultDosage: "10",   defaultUnit: "g",   defaultCapsuleCount: 1, defaultTime: .morning,   category: .performance),
        // Gut Health
        PresetSupplement(name: "Probiotics",      emoji: "🦠", defaultDosage: "10",   defaultUnit: "B CFU", defaultCapsuleCount: 1, defaultTime: .morning, category: .gut),
        PresetSupplement(name: "Digestive Enzymes",emoji: "🧬",defaultDosage: "1",    defaultUnit: "cap", defaultCapsuleCount: 1, defaultTime: .morning,   category: .gut),
        PresetSupplement(name: "Psyllium Husk",   emoji: "🌾", defaultDosage: "5",    defaultUnit: "g",   defaultCapsuleCount: 1, defaultTime: .morning,   category: .gut),
    ]

    static func byCategory(_ category: PresetCategory) -> [PresetSupplement] {
        all.filter { $0.category == category }
    }
}
