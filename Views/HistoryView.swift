import SwiftUI
import SwiftData
import Charts

// MARK: - History View
struct HistoryView: View {
    @Query private var allLogs: [IntakeLog]
    @Query(sort: \Supplement.name) private var supplements: [Supplement]

    @State private var timeRange: TimeRange = .month
    @State private var selectedDay: Date? = nil

    enum TimeRange: String, CaseIterable {
        case week    = "Week"
        case month   = "Month"
        case allTime = "All Time"
    }

    // MARK: - Computed

    private var calendar: Calendar { Calendar.current }

    private var rangeStart: Date {
        switch timeRange {
        case .week:    return calendar.date(byAdding: .day, value: -6, to: Date.now.startOfDay)!
        case .month:   return calendar.date(byAdding: .day, value: -29, to: Date.now.startOfDay)!
        case .allTime: return allLogs.map(\.takenAt).min()?.startOfDay ?? Date.now.startOfDay
        }
    }

    private var logsInRange: [IntakeLog] {
        allLogs.filter { $0.takenAt >= rangeStart }
    }

    private var currentStreak: Int {
        var streak = 0
        var day = Date.now.startOfDay
        let activeCount = supplements.filter(\.isActive).count
        guard activeCount > 0 else { return 0 }
        while true {
            let taken = logsOnDay(day).count
            if taken >= activeCount {
                streak += 1
                day = calendar.date(byAdding: .day, value: -1, to: day)!
            } else { break }
        }
        return streak
    }

    private var bestStreak: Int {
        var best = 0
        var current = 0
        let activeCount = supplements.filter(\.isActive).count
        guard activeCount > 0 else { return 0 }
        var day = rangeStart
        while day <= Date.now.startOfDay {
            if logsOnDay(day).count >= activeCount {
                current += 1
                best = max(best, current)
            } else { current = 0 }
            day = calendar.date(byAdding: .day, value: 1, to: day)!
        }
        return best
    }

    private var completionRate: Double {
        let days = daysBetween(rangeStart, Date.now.startOfDay) + 1
        guard days > 0, !supplements.isEmpty else { return 0 }
        let activeCount = supplements.filter(\.isActive).count
        guard activeCount > 0 else { return 0 }
        let fullDays = (rangeStart...Date.now.startOfDay)
            .days(calendar: calendar)
            .filter { logsOnDay($0).count >= activeCount }
            .count
        return Double(fullDays) / Double(days)
    }

    private var dailyData: [DayData] {
        let activeCount = max(supplements.filter(\.isActive).count, 1)
        return (rangeStart...Date.now.startOfDay)
            .days(calendar: calendar)
            .map { day in
                let taken = logsOnDay(day).count
                return DayData(
                    date: day,
                    taken: taken,
                    total: activeCount,
                    completion: min(Double(taken) / Double(activeCount), 1.0)
                )
            }
    }

    private var perSupplementData: [SupplementStat] {
        supplements.filter(\.isActive).map { s in
            let taken = logsInRange.filter { $0.supplement?.id == s.id }.count
            let days = daysBetween(rangeStart, Date.now.startOfDay) + 1
            return SupplementStat(supplement: s, taken: taken, totalDays: days)
        }
        .sorted { $0.rate > $1.rate }
    }

    // MARK: - Helpers

    private func logsOnDay(_ day: Date) -> [IntakeLog] {
        let end = calendar.date(byAdding: .day, value: 1, to: day)!
        return allLogs.filter { $0.takenAt >= day && $0.takenAt < end }
    }

    private func daysBetween(_ a: Date, _ b: Date) -> Int {
        calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    statsRow
                    rangeChart
                    if timeRange != .week { calendarGrid }
                    perSupplementChart
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Picker("Range", selection: $timeRange) {
                        ForEach(TimeRange.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 220)
                }
            }
        }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(
                value: "\(currentStreak)",
                label: "Current streak",
                icon: "flame.fill",
                color: currentStreak > 0 ? .orange : .secondary
            )
            statCard(
                value: "\(bestStreak)",
                label: "Best streak",
                icon: "trophy.fill",
                color: .yellow
            )
            statCard(
                value: "\(Int(completionRate * 100))%",
                label: "Completion",
                icon: "checkmark.seal.fill",
                color: completionRate >= 0.8 ? .green : completionRate >= 0.5 ? .orange : .red
            )
        }
    }

    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Range Bar Chart

    private var rangeChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Daily completion")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            if dailyData.isEmpty {
                Text("No data yet")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                Chart(dailyData) { day in
                    BarMark(
                        x: .value("Date", day.date, unit: .day),
                        y: .value("Completion", day.completion)
                    )
                    .foregroundStyle(barColor(day.completion))
                    .cornerRadius(4)
                }
                .chartYAxis {
                    AxisMarks(values: [0, 0.5, 1.0]) { val in
                        AxisGridLine()
                        AxisValueLabel {
                            if let v = val.as(Double.self) {
                                Text("\(Int(v * 100))%")
                                    .font(.system(size: 10))
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: xAxisStride)) { val in
                        AxisValueLabel(format: xAxisFormat)
                            .font(.system(size: 10))
                    }
                }
                .frame(height: 160)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var xAxisStride: Int {
        switch timeRange {
        case .week:    return 1
        case .month:   return 5
        case .allTime: return 14
        }
    }

    private var xAxisFormat: Date.FormatStyle {
        switch timeRange {
        case .week:    return .dateTime.weekday(.abbreviated)
        case .month:   return .dateTime.day()
        case .allTime: return .dateTime.month(.abbreviated)
        }
    }

    private func barColor(_ completion: Double) -> Color {
        if completion >= 1.0 { return .green }
        if completion >= 0.5 { return .blue }
        if completion > 0    { return .orange }
        return Color(.systemGray4)
    }

    // MARK: - Calendar Grid (month / all time)

    private var calendarGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Calendar")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            let months = monthsInRange()
            ForEach(months, id: \.self) { monthStart in
                monthBlock(monthStart)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func monthBlock(_ monthStart: Date) -> some View {
        let days = daysInMonth(monthStart)
        let firstWeekday = calendar.component(.weekday, from: monthStart)
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7

        return VStack(alignment: .leading, spacing: 6) {
            Text(monthStart.formatted(.dateTime.month(.wide).year()))
                .font(.system(size: 13, weight: .semibold))

            // Weekday headers
            HStack(spacing: 4) {
                ForEach(["M","T","W","T","F","S","S"], id: \.self) { d in
                    Text(d)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }

            // Day grid
            let cells = offset + days.count
            let rows = Int(ceil(Double(cells) / 7.0))
            ForEach(0..<rows, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<7, id: \.self) { col in
                        let index = row * 7 + col - offset
                        if index >= 0 && index < days.count {
                            dayDot(days[index])
                        } else {
                            Color.clear.frame(maxWidth: .infinity, minHeight: 24)
                        }
                    }
                }
            }
        }
    }

    private func dayDot(_ day: Date) -> some View {
        let activeCount = max(supplements.filter(\.isActive).count, 1)
        let taken = logsOnDay(day).count
        let completion = min(Double(taken) / Double(activeCount), 1.0)
        let isToday = calendar.isDateInToday(day)
        let isFuture = day > Date.now.startOfDay
        let isSelected = selectedDay.map { calendar.isDate($0, inSameDayAs: day) } ?? false

        return Button {
            selectedDay = isSelected ? nil : day
        } label: {
            ZStack {
                Circle()
                    .fill(isFuture ? Color.clear : dotColor(completion))
                if isToday {
                    Circle().strokeBorder(Color.accentColor, lineWidth: 1.5)
                }
                if isSelected {
                    Circle().strokeBorder(Color.primary, lineWidth: 1.5)
                }
                Text("\(calendar.component(.day, from: day))")
                    .font(.system(size: 9, weight: isToday ? .bold : .regular))
                    .foregroundStyle(isFuture ? Color(.systemGray3) : dotTextColor(completion))
            }
            .frame(maxWidth: .infinity, minHeight: 26)
        }
        .buttonStyle(.plain)
    }

    private func dotColor(_ completion: Double) -> Color {
        if completion >= 1.0 { return .green.opacity(0.85) }
        if completion >= 0.5 { return .blue.opacity(0.6) }
        if completion > 0    { return .orange.opacity(0.6) }
        return Color(.systemGray5)
    }

    private func dotTextColor(_ completion: Double) -> Color {
        completion >= 0.5 ? .white : .primary
    }

    // MARK: - Per-Supplement Chart

    private var perSupplementChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Per supplement")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            if perSupplementData.isEmpty {
                Text("No supplements tracked yet")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 80)
            } else {
                VStack(spacing: 10) {
                    ForEach(perSupplementData) { stat in
                        HStack(spacing: 10) {
                            Text(stat.supplement.emoji)
                                .font(.system(size: 16))
                                .frame(width: 28)
                            Text(stat.supplement.name)
                                .font(.system(size: 13, weight: .medium))
                                .frame(width: 110, alignment: .leading)
                                .lineLimit(1)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(.systemGray5))
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(barColor(stat.rate))
                                        .frame(width: geo.size.width * stat.rate)
                                }
                            }
                            .frame(height: 8)
                            Text("\(Int(stat.rate * 100))%")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(.secondary)
                                .frame(width: 36, alignment: .trailing)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Calendar helpers

    private func monthsInRange() -> [Date] {
        var months: [Date] = []
        var components = calendar.dateComponents([.year, .month], from: rangeStart)
        let endComponents = calendar.dateComponents([.year, .month], from: Date.now)
        while true {
            if let date = calendar.date(from: components) {
                months.append(date)
                if components.year == endComponents.year && components.month == endComponents.month { break }
                components.month! += 1
                if components.month! > 12 { components.month = 1; components.year! += 1 }
            } else { break }
        }
        return months
    }

    private func daysInMonth(_ monthStart: Date) -> [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        return range.compactMap { day -> Date? in
            var c = calendar.dateComponents([.year, .month], from: monthStart)
            c.day = day
            return calendar.date(from: c)?.startOfDay
        }
    }
}

// MARK: - Supporting Types

struct DayData: Identifiable {
    let id = UUID()
    let date: Date
    let taken: Int
    let total: Int
    let completion: Double
}

struct SupplementStat: Identifiable {
    let id = UUID()
    let supplement: Supplement
    let taken: Int
    let totalDays: Int
    var rate: Double { totalDays > 0 ? min(Double(taken) / Double(totalDays), 1.0) : 0 }
}

// MARK: - Date Extensions

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}

extension ClosedRange where Bound == Date {
    func days(calendar: Calendar) -> [Date] {
        var days: [Date] = []
        var current = lowerBound.startOfDay
        let end = upperBound.startOfDay
        while current <= end {
            days.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }
        return days
    }
}
