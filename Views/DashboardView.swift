import SwiftUI
import SwiftData

// MARK: - Dashboard View (Today Screen)
struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var supplements: [Supplement]
    @Query private var allLogs: [IntakeLog]

    @State private var showingAddSheet = false
    @State private var selectedTimeFilter: TimeOfDay? = nil

    // MARK: - Computed helpers

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<21: return "Good evening"
        default:      return "Good night"
        }
    }

    private var todayStart: Date {
        Calendar.current.startOfDay(for: Date())
    }

    private var todayLogs: [IntakeLog] {
        allLogs.filter { $0.takenAt >= todayStart }
    }

    private var activeSupplements: [Supplement] {
        supplements.filter { $0.isActive }
    }

    private var filteredSupplements: [Supplement] {
        guard let filter = selectedTimeFilter else { return activeSupplements }
        return activeSupplements.filter { $0.timeOfDay == filter }
    }

    private var takenCount: Int {
        activeSupplements.filter { isTaken($0) }.count
    }

    private var progress: Double {
        guard !activeSupplements.isEmpty else { return 0 }
        return Double(takenCount) / Double(activeSupplements.count)
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    progressHeader
                    supplementList
                }
                .padding(.horizontal)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(greeting)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                // AddSupplementView() — build in next step
                Text("Add Supplement — coming next!")
                    .presentationDetents([.medium])
            }
        }
    }

    // MARK: - Progress Header Card

    private var progressHeader: some View {
        HStack(spacing: 20) {
            AnimatedProgressRing(
                progress: progress,
                taken: takenCount,
                total: activeSupplements.count,
                size: 84
            )

            VStack(alignment: .leading, spacing: 6) {
                if activeSupplements.isEmpty {
                    Text("No supplements yet")
                        .font(.headline)
                    Text("Tap + to add your first one")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if takenCount == activeSupplements.count {
                    Text("All done! 🎉")
                        .font(.headline)
                    Text("Great consistency today")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Today's progress")
                        .font(.headline)
                    Text("\(activeSupplements.count - takenCount) remaining")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ProgressView(value: progress)
                        .tint(progress >= 1 ? .green : .accentColor)
                        .frame(maxWidth: 140)
                }
            }

            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Time Filter Chips

    private var timeFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(
                    title: "All",
                    icon: "list.bullet",
                    isSelected: selectedTimeFilter == nil
                ) {
                    selectedTimeFilter = nil
                }
                ForEach(TimeOfDay.allCases, id: \.self) { time in
                    FilterChip(
                        title: time.rawValue,
                        icon: time.icon,
                        isSelected: selectedTimeFilter == time
                    ) {
                        selectedTimeFilter = (selectedTimeFilter == time) ? nil : time
                    }
                }
            }
        }
    }

    // MARK: - Supplement List

    private var supplementList: some View {
        VStack(spacing: 12) {
            timeFilterChips

            if filteredSupplements.isEmpty {
                ContentUnavailableView(
                    "No supplements",
                    systemImage: "pills.fill",
                    description: Text("Add some supplements to get started")
                )
                .padding(.top, 40)
            } else {
                // Group by time of day
                ForEach(TimeOfDay.allCases, id: \.self) { time in
                    let group = filteredSupplements.filter { $0.timeOfDay == time }
                    if !group.isEmpty {
                        supplementSection(time: time, items: group)
                    }
                }
            }
        }
    }

    private func supplementSection(time: TimeOfDay, items: [Supplement]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Section header
            HStack {
                Label(time.rawValue, systemImage: time.icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Spacer()
                let doneCount = items.filter { isTaken($0) }.count
                Text("\(doneCount)/\(items.count)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)

            // Rows
            VStack(spacing: 0) {
                ForEach(items) { supplement in
                    SupplementRowView(
                        supplement: supplement,
                        isTaken: isTaken(supplement),
                        onToggle: { toggle(supplement) }
                    )
                    .padding(.horizontal, 12)

                    if supplement.id != items.last?.id {
                        Divider().padding(.leading, 54)
                    }
                }
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    // MARK: - Helpers

    private func isTaken(_ supplement: Supplement) -> Bool {
        todayLogs.contains { $0.supplement?.id == supplement.id }
    }

    private func toggle(_ supplement: Supplement) {
        if let log = todayLogs.first(where: { $0.supplement?.id == supplement.id }) {
            // Un-take: remove the log
            modelContext.delete(log)
        } else {
            // Take: insert a new log
            let log = IntakeLog(supplement: supplement)
            modelContext.insert(log)
        }
        try? modelContext.save()
    }
}

// MARK: - Filter Chip Component
struct FilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

// MARK: - Preview
#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Supplement.self, IntakeLog.self, configurations: config)

    // Sample data
    let vitD = Supplement(name: "Vitamin D3", dosage: "2000", unit: "IU", capsuleCount: 1, timeOfDay: .morning, emoji: "☀️")
    let omega = Supplement(name: "Omega-3", dosage: "1000", unit: "mg", capsuleCount: 2, timeOfDay: .morning, emoji: "🐟")
    let mag = Supplement(name: "Magnesium", dosage: "400", unit: "mg", capsuleCount: 2, timeOfDay: .evening, emoji: "💊")
    let ash = Supplement(name: "Ashwagandha", dosage: "600", unit: "mg", capsuleCount: 1, timeOfDay: .evening, emoji: "🌿")

    container.mainContext.insert(vitD)
    container.mainContext.insert(omega)
    container.mainContext.insert(mag)
    container.mainContext.insert(ash)

    // Mark first two as taken
    container.mainContext.insert(IntakeLog(supplement: vitD))
    container.mainContext.insert(IntakeLog(supplement: omega))

    return DashboardView()
        .modelContainer(container)
}
