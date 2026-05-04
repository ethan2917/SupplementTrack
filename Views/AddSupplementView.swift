import SwiftUI
import SwiftData

// MARK: - Stack Row (isolated top-level view)
struct StackRow: View {
    let name: String
    let emoji: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(emoji)
                Text(name)
                    .foregroundStyle(.primary)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.accentColor)
                }
            }
        }
    }
}

// MARK: - Add Supplement Sheet
struct AddSupplementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var stacks: [SupplementStack]

    @State private var mode: AddMode = .preset
    @State private var searchText = ""
    @State private var selectedPreset: PresetSupplement? = nil
    @State private var selectedStack: SupplementStack? = nil
    @State private var name = ""
    @State private var emoji = "💊"
    @State private var dosage = ""
    @State private var unit = "mg"
    @State private var capsuleCount = 1
    @State private var timeOfDay: TimeOfDay = .morning
    @State private var showingEmojiPicker = false
    @State private var showingNewStack = false
    @State private var newStackName = ""

    enum AddMode { case preset, manual }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !dosage.isEmpty
    }

    private var filteredPresets: [PresetSupplement] {
        if searchText.isEmpty { return PresetSupplement.all }
        return PresetSupplement.all.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $mode) {
                    Text("Browse presets").tag(AddMode.preset)
                    Text("Manual entry").tag(AddMode.manual)
                }
                .pickerStyle(.segmented)
                .padding()

                if mode == .preset {
                    presetBrowser
                } else {
                    manualForm
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add Supplement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") { save() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                }
            }
            .alert("New Stack", isPresented: $showingNewStack) {
                TextField("Stack name", text: $newStackName)
                Button("Create") { createStack() }
                Button("Cancel", role: .cancel) { }
            }
        }
    }

    // MARK: - Preset Browser

    private var presetBrowser: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search supplements…", text: $searchText)
            }
            .padding(10)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
            .padding(.bottom, 8)

            if let preset = selectedPreset {
                presetDetailForm(preset)
            } else {
                presetList
            }
        }
    }

    private var presetList: some View {
        List {
            ForEach(PresetSupplement.PresetCategory.allCases, id: \.self) { cat in
                let items = filteredPresets.filter { $0.category == cat }
                if !items.isEmpty {
                    Section(cat.rawValue) {
                        ForEach(items) { preset in
                            Button {
                                selectPreset(preset)
                            } label: {
                                HStack(spacing: 12) {
                                    Text(preset.emoji)
                                        .font(.system(size: 20))
                                        .frame(width: 36, height: 36)
                                        .background(Color(.systemGray6))
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(preset.name)
                                            .foregroundStyle(.primary)
                                            .font(.system(size: 15, weight: .medium))
                                        Text("\(preset.defaultDosage) \(preset.defaultUnit) · \(preset.defaultTime.rawValue)")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func presetDetailForm(_ preset: PresetSupplement) -> some View {
        List {
            Section {
                HStack {
                    Button {
                        showingEmojiPicker = true
                    } label: {
                        Text(emoji)
                            .font(.system(size: 28))
                            .frame(width: 52, height: 52)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    TextField("Name", text: $name)
                        .font(.system(size: 17, weight: .semibold))
                }
            } header: {
                Button {
                    withAnimation { selectedPreset = nil }
                } label: {
                    Label("Back to presets", systemImage: "chevron.left")
                        .font(.system(size: 12))
                }
                .textCase(nil)
            }

            Section("Dosage") {
                HStack {
                    Text("Amount")
                    Spacer()
                    TextField("0", text: $dosage)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    TextField("mg", text: $unit)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 50)
                }
                Stepper("Capsules: \(capsuleCount)", value: $capsuleCount, in: 1...10)
            }

            Section("Schedule") {
                Picker("Time of day", selection: $timeOfDay) {
                    ForEach(TimeOfDay.allCases, id: \.self) { t in
                        Label(t.rawValue, systemImage: t.icon).tag(t)
                    }
                }
            }

            stackSection
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Manual Form

    private var manualForm: some View {
        List {
            Section {
                HStack {
                    Button {
                        showingEmojiPicker = true
                    } label: {
                        Text(emoji)
                            .font(.system(size: 28))
                            .frame(width: 52, height: 52)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    TextField("Supplement name", text: $name)
                        .font(.system(size: 17, weight: .semibold))
                }
            }

            Section("Dosage") {
                HStack {
                    Text("Amount")
                    Spacer()
                    TextField("0", text: $dosage)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    TextField("mg", text: $unit)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 50)
                }
                Stepper("Capsules: \(capsuleCount)", value: $capsuleCount, in: 1...10)
            }

            Section("Schedule") {
                Picker("Time of day", selection: $timeOfDay) {
                    ForEach(TimeOfDay.allCases, id: \.self) { t in
                        Label(t.rawValue, systemImage: t.icon).tag(t)
                    }
                }
            }

            stackSection
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Stack Section
    // Uses index-based iteration to avoid SwiftData + ForEach type checker issues

    @ViewBuilder
    private var stackSection: some View {
        Section("Stack (optional)") {
            if stacks.isEmpty {
                Button {
                    showingNewStack = true
                } label: {
                    Label("Create your first stack", systemImage: "plus.circle")
                }
            } else {
                ForEach(stacks.indices, id: \.self) { index in
                    StackRow(
                        name: stacks[index].name,
                        emoji: stacks[index].emoji,
                        isSelected: selectedStack?.id == stacks[index].id,
                        onTap: {
                            if selectedStack?.id == stacks[index].id {
                                selectedStack = nil
                            } else {
                                selectedStack = stacks[index]
                            }
                        }
                    )
                }
                Button {
                    showingNewStack = true
                } label: {
                    Label("New stack…", systemImage: "plus.circle")
                }
            }
        }
    }

    // MARK: - Actions

    private func selectPreset(_ preset: PresetSupplement) {
        selectedPreset = preset
        name = preset.name
        emoji = preset.emoji
        dosage = preset.defaultDosage
        unit = preset.defaultUnit
        capsuleCount = preset.defaultCapsuleCount
        timeOfDay = preset.defaultTime
    }

    private func createStack() {
        guard !newStackName.isEmpty else { return }
        let stack = SupplementStack(name: newStackName)
        modelContext.insert(stack)
        selectedStack = stack
        newStackName = ""
    }

    private func save() {
        let supplement = Supplement(
            name: name.trimmingCharacters(in: .whitespaces),
            dosage: dosage,
            unit: unit,
            capsuleCount: capsuleCount,
            timeOfDay: timeOfDay,
            emoji: emoji
        )
        modelContext.insert(supplement)
        selectedStack?.supplements.append(supplement)
        try? modelContext.save()
        dismiss()
    }
}
