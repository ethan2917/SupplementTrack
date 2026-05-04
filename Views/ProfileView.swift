import SwiftUI
import SwiftData
import UserNotifications

// MARK: - Profile View
struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var supplements: [Supplement]
    @Query private var allLogs: [IntakeLog]

    @State private var showingEditProfile = false
    @State private var showingExportSheet = false
    @State private var showingClearAlert = false
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined
    @State private var healthKitGranted = false
    @State private var exportText = ""

    private var profile: UserProfile {
        if let p = profiles.first { return p }
        let p = UserProfile()
        modelContext.insert(p)
        return p
    }

    var body: some View {
        NavigationStack {
            List {
                profileHeaderSection
                goalsSection
                conditionsSection
                notificationsSection
                healthKitSection
                dataSection
                appInfoSection
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") { showingEditProfile = true }
                }
            }
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(profile: profile)
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportSheet(csvText: exportText)
            }
            .alert("Clear all history?", isPresented: $showingClearAlert) {
                Button("Clear", role: .destructive) { clearHistory() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This permanently deletes all intake logs. Your supplements will remain.")
            }
            .task { await checkNotificationStatus() }
        }
    }

    // MARK: - Profile Header

    private var profileHeaderSection: some View {
        Section {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.accentColor.opacity(0.15))
                        .frame(width: 72, height: 72)
                    Text(profile.avatarEmoji)
                        .font(.system(size: 38))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(profile.name.isEmpty ? "Add your name" : profile.name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(profile.name.isEmpty ? Color.secondary : Color.primary)

                    HStack(spacing: 12) {
                        Label("\(supplements.filter(\.isActive).count) supplements",
                              systemImage: "pills.fill")
                        Label("\(allLogs.count) doses logged",
                              systemImage: "checkmark.circle.fill")
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(Color.secondary)
                }
            }
            .padding(.vertical, 6)
        }
    }

    // MARK: - Goals

    private var goalsSection: some View {
        Section {
            if profile.healthGoals.isEmpty {
                Button { showingEditProfile = true } label: {
                    Label("Add health goals", systemImage: "plus.circle")
                        .foregroundStyle(Color.accentColor)
                }
            } else {
                FlowLayout(tags: profile.healthGoals, color: .blue)
            }
        } header: {
            Text("Health goals")
        }
    }

    // MARK: - Conditions

    private var conditionsSection: some View {
        Section {
            if profile.healthConditions.isEmpty {
                Button { showingEditProfile = true } label: {
                    Label("Add health conditions", systemImage: "plus.circle")
                        .foregroundStyle(Color.accentColor)
                }
            } else {
                FlowLayout(tags: profile.healthConditions, color: .purple)
            }
        } header: {
            Text("Health conditions")
        }
    }

    // MARK: - Notifications

    private var notificationsSection: some View {
        Section {
            HStack {
                Label("Reminders", systemImage: "bell.fill")
                Spacer()
                Toggle("", isOn: Binding(
                    get: { profile.notificationsEnabled },
                    set: { newVal in
                        Task { await toggleNotifications(newVal) }
                    }
                ))
                .labelsHidden()
            }

            if profile.notificationsEnabled {
                HStack {
                    Label("Remind me", systemImage: "clock")
                    Spacer()
                    Picker("", selection: Binding(
                        get: { profile.reminderMinutesBefore },
                        set: { profile.reminderMinutesBefore = $0; scheduleNotifications() }
                    )) {
                        Text("At dose time").tag(0)
                        Text("5 min before").tag(5)
                        Text("15 min before").tag(15)
                        Text("30 min before").tag(30)
                    }
                    .pickerStyle(.menu)
                }

                if notificationStatus == .denied {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color.orange)
                        Text("Notifications are blocked. Enable them in Settings.")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.secondary)
                        Spacer()
                        Button("Open Settings") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        .font(.system(size: 12))
                    }
                }
            }
        } header: {
            Text("Notifications")
        } footer: {
            if profile.notificationsEnabled {
                Text("You'll receive reminders based on each supplement's scheduled time of day.")
            }
        }
    }

    // MARK: - HealthKit

    private var healthKitSection: some View {
        Section {
            HStack {
                Label("Sync with Health app", systemImage: "heart.fill")
                Spacer()
                Toggle("", isOn: Binding(
                    get: { profile.healthKitEnabled },
                    set: { newVal in
                        Task { await toggleHealthKit(newVal) }
                    }
                ))
                .labelsHidden()
            }

            if profile.healthKitEnabled && healthKitGranted {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.green)
                    Text("Supplement logs are being written to the Health app.")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.secondary)
                }
            }

            if profile.healthKitEnabled && !healthKitGranted {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color.orange)
                    Text("Health access not granted. Check permissions in Settings.")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.secondary)
                    Spacer()
                    Button("Open Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.system(size: 12))
                }
            }
        } header: {
            Text("HealthKit")
        } footer: {
            Text("Logs supplement intake as nutrition data in Apple Health.")
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        Section {
            Button {
                exportText = generateCSV()
                showingExportSheet = true
            } label: {
                Label("Export intake history (CSV)", systemImage: "square.and.arrow.up")
            }

            Button(role: .destructive) {
                showingClearAlert = true
            } label: {
                Label("Clear all history", systemImage: "trash")
                    .foregroundStyle(Color.red)
            }
        } header: {
            Text("Data")
        }
    }

    // MARK: - App Info

    private var appInfoSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0").foregroundStyle(Color.secondary)
            }
            HStack {
                Text("Supplements tracked")
                Spacer()
                Text("\(supplements.count)").foregroundStyle(Color.secondary)
            }
            HStack {
                Text("Total doses logged")
                Spacer()
                Text("\(allLogs.count)").foregroundStyle(Color.secondary)
            }
        } header: {
            Text("About")
        }
    }

    // MARK: - Notification Logic

    private func checkNotificationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run { notificationStatus = settings.authorizationStatus }
    }

    private func toggleNotifications(_ enabled: Bool) async {
        if enabled {
            let granted = try? await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                notificationStatus = granted == true ? .authorized : .denied
                profile.notificationsEnabled = granted == true
                if granted == true { scheduleNotifications() }
                try? modelContext.save()
            }
        } else {
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            profile.notificationsEnabled = false
            try? modelContext.save()
        }
        await checkNotificationStatus()
    }

    private func scheduleNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        guard profile.notificationsEnabled else { return }

        for supplement in supplements.filter(\.isActive) {
            let content = UNMutableNotificationContent()
            content.title = "Time for \(supplement.name)"
            content.body = "\(supplement.dosage) \(supplement.unit) · \(supplement.capsuleCount) \(supplement.capsuleCount == 1 ? "capsule" : "capsules")"
            content.sound = .default

            var hour = supplement.timeOfDay.hour
            var minute = 0
            if profile.reminderMinutesBefore > 0 {
                let total = hour * 60 + minute - profile.reminderMinutesBefore
                hour = total / 60
                minute = total % 60
            }

            var components = DateComponents()
            components.hour = hour
            components.minute = minute

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: "supplement-\(supplement.id)",
                content: content,
                trigger: trigger
            )
            UNUserNotificationCenter.current().add(request)
        }
    }

    // MARK: - HealthKit Logic

    private func toggleHealthKit(_ enabled: Bool) async {
        await MainActor.run {
            profile.healthKitEnabled = enabled
            healthKitGranted = false
            try? modelContext.save()
        }
    }

    // MARK: - Data Export

    private func generateCSV() -> String {
        var rows = ["Date,Time,Supplement,Dosage,Unit,Capsules"]
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"

        for log in allLogs.sorted(by: { $0.takenAt < $1.takenAt }) {
            guard let s = log.supplement else { continue }
            rows.append([
                formatter.string(from: log.takenAt),
                timeFormatter.string(from: log.takenAt),
                s.name, s.dosage, s.unit,
                "\(s.capsuleCount)"
            ].joined(separator: ","))
        }
        return rows.joined(separator: "\n")
    }

    private func clearHistory() {
        allLogs.forEach { modelContext.delete($0) }
        try? modelContext.save()
    }
}

// MARK: - Flow Layout
struct FlowLayout: View {
    let tags: [String]
    let color: Color

    var body: some View {
        GeometryReader { geo in
            self.layout(in: geo.size.width)
        }
        .frame(minHeight: 36)
    }

    private func layout(in width: CGFloat) -> some View {
        var x: CGFloat = 0
        var y: CGFloat = 0
        let chipHeight: CGFloat = 28
        let hSpacing: CGFloat = 6
        let vSpacing: CGFloat = 6

        return ZStack(alignment: .topLeading) {
            ForEach(tags, id: \.self) { tag in
                tagChip(tag)
                    .alignmentGuide(.leading) { d in
                        if x + d.width > width {
                            x = 0; y -= chipHeight + vSpacing
                        }
                        let result = -x
                        x += d.width + hSpacing
                        return result
                    }
                    .alignmentGuide(.top) { _ in y }
            }
        }
    }

    private func tagChip(_ tag: String) -> some View {
        Text(tag)
            .font(.system(size: 12, weight: .medium))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.12))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

// MARK: - Edit Profile Sheet
struct EditProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var profile: UserProfile

    private let avatarOptions = ["🧑","👩","👨","🧔","👩‍🦰","👨‍🦱","🧑‍🦳","👩‍🦳","🧑‍🦲","🥷","🧑‍💻","🏃","🏋️","🧘"]

    var body: some View {
        NavigationStack {
            List {
                Section("Avatar") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(avatarOptions, id: \.self) { emoji in
                                Button {
                                    profile.avatarEmoji = emoji
                                } label: {
                                    Text(emoji)
                                        .font(.system(size: 32))
                                        .frame(width: 52, height: 52)
                                        .background(profile.avatarEmoji == emoji
                                            ? Color.accentColor.opacity(0.2)
                                            : Color(.systemGray6))
                                        .clipShape(Circle())
                                        .overlay(
                                            Circle().strokeBorder(
                                                profile.avatarEmoji == emoji
                                                    ? Color.accentColor : Color.clear,
                                                lineWidth: 2
                                            )
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("Name") {
                    TextField("Your name", text: $profile.name)
                }

                tagPickerSection(
                    title: "Health goals",
                    options: UserProfile.presetGoals,
                    selected: $profile.healthGoals,
                    color: .blue
                )

                tagPickerSection(
                    title: "Health conditions",
                    options: UserProfile.presetConditions,
                    selected: $profile.healthConditions,
                    color: .purple
                )
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        try? modelContext.save()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func tagPickerSection(
        title: String,
        options: [String],
        selected: Binding<[String]>,
        color: Color
    ) -> some View {
        Section(title) {
            ForEach(options, id: \.self) { option in
                Button {
                    if selected.wrappedValue.contains(option) {
                        selected.wrappedValue.removeAll { $0 == option }
                    } else {
                        selected.wrappedValue.append(option)
                    }
                } label: {
                    HStack {
                        Text(option)
                            .foregroundStyle(Color.primary)
                        Spacer()
                        if selected.wrappedValue.contains(option) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(color)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Export Sheet
struct ExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    let csvText: String

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(csvText)
                    .font(.system(size: 11, design: .monospaced))
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle("Export CSV")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    ShareLink(item: csvText, subject: Text("Supplement History"))
                }
            }
        }
    }
}
