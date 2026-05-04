import SwiftUI
import SwiftData

// MARK: - Library View
struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Supplement.name) private var supplements: [Supplement]
    @Query(sort: \SupplementStack.sortOrder) private var stacks: [SupplementStack]

    @State private var searchText = ""
    @State private var showingAdd = false
    @State private var showingNewStack = false
    @State private var newStackName = ""
    @State private var selectedFilter: LibraryFilter = .all
    @State private var supplementToDelete: Supplement? = nil
    @State private var showingDeleteAlert = false

    enum LibraryFilter: Hashable {
        case all, unstacked, stack(SupplementStack)

        var title: String {
            switch self {
            case .all:          return "All"
            case .unstacked:    return "Unstacked"
            case .stack(let s): return s.name
            }
        }
    }

    private var filteredSupplements: [Supplement] {
        let base: [Supplement]
        switch selectedFilter {
        case .all:
            base = supplements
        case .unstacked:
            base = supplements.filter { s in
                !stacks.contains { $0.supplements.contains { $0.id == s.id } }
            }
        case .stack(let stack):
            base = stack.supplements.sorted { $0.name < $1.name }
        }
        if searchText.isEmpty { return base }
        return base.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar
                    .padding(.vertical, 8)

                if filteredSupplements.isEmpty && searchText.isEmpty {
                    emptyState
                } else {
                    supplementList
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Library")
            .searchable(text: $searchText, prompt: "Search supplements…")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    if !stacks.isEmpty {
                        Button {
                            showingNewStack = true
                        } label: {
                            Image(systemName: "rectangle.stack.badge.plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddSupplementView()
            }
            .alert("New Stack", isPresented: $showingNewStack) {
                TextField("Stack name", text: $newStackName)
                Button("Create") { createStack() }
                Button("Cancel", role: .cancel) { }
            }
            .alert("Delete Supplement", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let s = supplementToDelete { delete(s) }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will also remove all intake history for this supplement.")
            }
        }
    }

    // MARK: - Filter Bar
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(.all)
                filterChip(.unstacked)
                ForEach(stacks) { stack in
                    filterChip(.stack(stack))
                }
                // Create stack button if none exist
                if stacks.isEmpty {
                    Button {
                        showingNewStack = true
                    } label: {
                        Label("New Stack", systemImage: "plus")
                            .font(.system(size: 12, weight: .medium))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
        }
    }

    private func filterChip(_ filter: LibraryFilter) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedFilter = filter
            }
        } label: {
            HStack(spacing: 4) {
                if case .stack(let s) = filter {
                    Text(s.emoji).font(.system(size: 11))
                }
                Text(filter.title)
                    .font(.system(size: 12, weight: .medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(selectedFilter == filter ? Color.accentColor : Color(.secondarySystemGroupedBackground))
            .foregroundStyle(selectedFilter == filter ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Supplement List
    private var supplementList: some View {
        List {
            // Stacked view — show by stack groups
            if case .all = selectedFilter, !stacks.isEmpty, searchText.isEmpty {
                ForEach(stacks) { stack in
                    stackSection(stack)
                }
                let unstacked = filteredSupplements.filter { s in
                    !stacks.contains { $0.supplements.contains { $0.id == s.id } }
                }
                if !unstacked.isEmpty {
                    Section("Unstacked") {
                        ForEach(unstacked) { supplement in
                            supplementRow(supplement)
                        }
                    }
                }
            } else {
                Section {
                    ForEach(filteredSupplements) { supplement in
                        supplementRow(supplement)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func stackSection(_ stack: SupplementStack) -> some View {
        Section {
            ForEach(stack.supplements.sorted { $0.name < $1.name }) { supplement in
                supplementRow(supplement)
            }
        } header: {
            HStack {
                Text(stack.emoji)
                Text(stack.name)
                Spacer()
                Text("\(stack.supplements.count)")
                    .foregroundStyle(.secondary)
                    .font(.system(size: 12))
            }
        }
    }

    private func supplementRow(_ supplement: Supplement) -> some View {
        HStack(spacing: 12) {
            Text(supplement.emoji)
                .font(.system(size: 20))
                .frame(width: 36, height: 36)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(supplement.name)
                    .font(.system(size: 15, weight: .semibold))
                Text("\(supplement.dosage) \(supplement.unit) · \(supplement.timeOfDay.rawValue)")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Active toggle
            Toggle("", isOn: Binding(
                get: { supplement.isActive },
                set: { supplement.isActive = $0; try? modelContext.save() }
            ))
            .labelsHidden()
            .scaleEffect(0.8)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                supplementToDelete = supplement
                showingDeleteAlert = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading) {
            Button {
                supplement.isActive.toggle()
                try? modelContext.save()
            } label: {
                Label(supplement.isActive ? "Pause" : "Resume",
                      systemImage: supplement.isActive ? "pause.circle" : "play.circle")
            }
            .tint(supplement.isActive ? .orange : .green)
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        ContentUnavailableView {
            Label("No supplements yet", systemImage: "pills.fill")
        } description: {
            Text("Tap + to add your first supplement")
        } actions: {
            Button("Add Supplement") { showingAdd = true }
                .buttonStyle(.borderedProminent)
        }
    }

    // MARK: - Actions
    private func createStack() {
        guard !newStackName.isEmpty else { return }
        let stack = SupplementStack(
            name: newStackName,
            sortOrder: stacks.count
        )
        modelContext.insert(stack)
        newStackName = ""
        try? modelContext.save()
    }

    private func delete(_ supplement: Supplement) {
        modelContext.delete(supplement)
        try? modelContext.save()
    }
}
