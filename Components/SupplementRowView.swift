import SwiftUI
import SwiftData

struct SupplementRowView: View {
    let supplement: Supplement
    let isTaken: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {

            AnimatedCheckbox(isTaken: isTaken, onToggle: onToggle)

            Text(supplement.emoji)
                .font(.system(size: 22))
                .frame(width: 36, height: 36)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(supplement.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(isTaken ? .secondary : .primary)
                    .strikethrough(isTaken, color: .secondary)
                Text("\(supplement.dosage) \(supplement.unit) · \(supplement.capsuleCount) \(supplement.capsuleCount == 1 ? "capsule" : "capsules")")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Label(supplement.timeOfDay.rawValue, systemImage: supplement.timeOfDay.icon)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .labelStyle(.iconOnly)
                .padding(6)
                .background(Color(.systemGray6))
                .clipShape(Circle())
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
