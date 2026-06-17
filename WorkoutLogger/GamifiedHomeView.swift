import SwiftUI

struct GamifiedHomeView: View {
    @EnvironmentObject private var store: WorkoutStore
    @AppStorage("last-mascot-tier") private var lastMascotTier = "starter"
    @State private var unlockedMascot: MascotKind?

    private var recommendation: GameRecommendation {
        GameRecommendation.today(splits: store.splits)
    }

    private var workoutDoneToday: Bool {
        store.isWorkoutComplete()
    }

    private var dietDoneToday: Bool {
        store.isDietDayComplete()
    }

    private var dayComplete: Bool {
        workoutDoneToday && dietDoneToday && store.isUnderCalorieGoal()
    }

    private var missedYesterday: Bool {
        let calendar = Calendar.current
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) else { return false }
        let hadAnyLog = store.workouts.contains { calendar.isDate($0.date, inSameDayAs: yesterday) } ||
            store.macroEntries.contains { calendar.isDate($0.date, inSameDayAs: yesterday) } ||
            store.progressPhotos.contains { calendar.isDate($0.date, inSameDayAs: yesterday) }
        return !hadAnyLog || !store.isUnderCalorieGoal(for: yesterday)
    }

    private var prCount: Int {
        store.exercises.filter { store.bestPR(for: $0.id) != nil }.count
    }

    private var unlockedCoach: Bool {
        store.workouts.count >= 8 && store.macroStreak() >= 7
    }

    private var dietOnTrackToday: Bool {
        store.isUnderCalorieGoal()
    }

    private var prCountsByDay: [Date: Int] {
        let calendar = Calendar.current
        var bestVolumeByExercise: [String: Double] = [:]
        var counts: [Date: Int] = [:]

        for workout in store.workouts.sorted(by: { $0.date < $1.date }) {
            let day = calendar.startOfDay(for: workout.date)

            for entry in workout.entries {
                let entryBest = entry.sets.map(\.estimatedVolumeInPounds).max() ?? 0
                guard entryBest > 0 else { continue }

                if entryBest > (bestVolumeByExercise[entry.exerciseID] ?? 0) {
                    counts[day, default: 0] += 1
                    bestVolumeByExercise[entry.exerciseID] = entryBest
                }
            }
        }

        return counts
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    GameHeroCard(
                        streak: store.loggedDayStreak(),
                        recommendation: recommendation,
                        missedYesterday: missedYesterday,
                        workoutDone: workoutDoneToday,
                        dietDone: dietDoneToday,
                        dayComplete: dayComplete,
                        dietOnTrack: dietOnTrackToday,
                        macroStreak: store.macroStreak(),
                        workouts: store.workouts.count,
                        unlockedCoach: unlockedCoach
                    )

                    DailyQuestPath(
                        hasWorkout: workoutDoneToday,
                        hasMacros: dietDoneToday,
                        hasPhoto: store.progressPhotos.contains { Calendar.current.isDateInToday($0.date) }
                    )

                    PRHeatMapCard(dailyPRs: prCountsByDay)

                    QuickStartGrid(recommendation: recommendation)

                    MascotUnlockFocusCard(
                        workouts: store.workouts.count,
                        macroStreak: store.macroStreak(),
                        unlockedCoach: unlockedCoach
                    )

                    MascotEvolutionShelf(
                        streak: store.loggedDayStreak(),
                        macroStreak: store.macroStreak(),
                        workouts: store.workouts.count,
                        prCount: prCount,
                        photos: store.progressPhotos.count,
                        unlockedCoach: unlockedCoach
                    )

                    MascotNudge(missedYesterday: missedYesterday, hasLoggedToday: dayComplete)
                }
                .padding()
            }
            .navigationTitle("GetFit")
            .background(Color(.systemGroupedBackground))
            .onAppear {
                syncMascotTier(animate: false)
            }
            .onChange(of: store.workouts.count) { _, _ in syncMascotTier(animate: true) }
            .onChange(of: store.macroStreak()) { _, _ in syncMascotTier(animate: true) }
            .sheet(item: $unlockedMascot) { mascot in
                MascotUnlockCelebration(kind: mascot)
            }
        }
    }

    private var currentMascotTier: (id: String, kind: MascotKind) {
        if unlockedCoach { return ("coach", .coachGorilla) }
        if store.workouts.count >= 5 && store.macroStreak() >= 4 { return ("hypertrophy", .hypertrophyGorilla) }
        if store.workouts.count >= 3 && store.macroStreak() >= 2 { return ("strength", .strengthGorilla) }
        if store.workouts.count >= 1 && store.macroStreak() >= 1 { return ("ego", .egoElephant) }
        return ("starter", .starterChicken)
    }

    private func syncMascotTier(animate: Bool) {
        let tier = currentMascotTier
        guard tier.id != lastMascotTier else { return }
        lastMascotTier = tier.id
        if animate {
            unlockedMascot = tier.kind
        }
    }
}

private struct GameHeroCard: View {
    let streak: Int
    let recommendation: GameRecommendation
    let missedYesterday: Bool
    let workoutDone: Bool
    let dietDone: Bool
    let dayComplete: Bool
    let dietOnTrack: Bool
    let macroStreak: Int
    let workouts: Int
    let unlockedCoach: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(dayComplete ? "Day Complete" : (workoutDone ? "Workout Complete" : "Today's Quest"))
                        .font(.largeTitle.bold())
                    Text(recommendation.displayName)
                        .font(.title3.bold())
                        .foregroundStyle(.orange)
                    Text(heroMessage)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                MascotView(kind: heroMascot, size: 112)
            }

            HStack(spacing: 10) {
                GameStat(title: "Streak", value: "\(streak)", icon: "flame.fill")
                GameStat(title: "Macros", value: "\(macroStreak)", icon: "fork.knife")
                GameStat(title: "Form", value: heroFormName, icon: missedYesterday ? "exclamationmark.triangle.fill" : "bolt.fill")
            }
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.orange.opacity(0.35), lineWidth: 2))
    }

    private var heroMascot: MascotKind {
        if missedYesterday { return .angryGorilla }
        if unlockedCoach { return .coachGorilla }
        if workouts >= 5 && macroStreak >= 4 { return .hypertrophyGorilla }
        if workouts >= 3 && macroStreak >= 2 { return .strengthGorilla }
        if workouts >= 1 && macroStreak >= 1 { return .egoElephant }
        return .starterChicken
    }

    private var heroFormName: String {
        if missedYesterday { return "Alarm" }
        if unlockedCoach { return "Coach" }
        if workouts >= 5 && macroStreak >= 4 { return "Growth" }
        if workouts >= 3 && macroStreak >= 2 { return "Strength" }
        if workouts >= 1 && macroStreak >= 1 { return "Ego" }
        return "Starter"
    }

    private var heroMessage: String {
        if missedYesterday { return "Coach Kong noticed the gap. Time to earn back respect." }
        if unlockedCoach { return "Coach Kong is unlocked. He expects the log before the excuses." }
        if dayComplete { return "Quest complete. Workout and diet are locked for today." }
        if workoutDone && !dietDone { return "Workout complete. End diet day to claim the streak." }
        if !dietOnTrack { return "The streak only counts under calories. Log macros or call a cheat day." }
        if recommendation.isRestDay { return "Recovery day still counts. Mobility, walk, or true rest." }
        return "One session. A few sets. Stack the win."
    }
}

private struct GameStat: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.orange)
            Text(value)
                .font(.headline.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct DailyQuestPath: View {
    let hasWorkout: Bool
    let hasMacros: Bool
    let hasPhoto: Bool

    private var quests: [(title: String, icon: String, done: Bool)] {
        [
            ("Train", "dumbbell.fill", hasWorkout),
            ("Macros", "fork.knife", hasMacros),
            ("Progress", "camera.fill", hasPhoto),
            ("Claim", "gift.fill", hasWorkout || hasMacros || hasPhoto)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quest Path")
                .font(.title2.bold())

            HStack(spacing: 0) {
                ForEach(Array(quests.enumerated()), id: \.offset) { index, quest in
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(quest.done ? Color.orange : Color.secondary.opacity(0.18))
                                .frame(width: 58, height: 58)
                            Image(systemName: quest.icon)
                                .font(.title3.bold())
                                .foregroundStyle(quest.done ? .white : .secondary)
                        }
                        Text(quest.title)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(quest.done ? .primary : .secondary)
                    }
                    .frame(maxWidth: .infinity)

                    if index < quests.count - 1 {
                        Capsule()
                            .fill(quests[index].done ? Color.orange : Color.secondary.opacity(0.18))
                            .frame(width: 22, height: 5)
                            .offset(y: -14)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

private enum PRMapRange: String, CaseIterable, Identifiable {
    case month = "30 days"
    case year = "1 year"
    case all = "All"

    var id: String { rawValue }
}

private struct PRHeatMapCard: View {
    let dailyPRs: [Date: Int]
    @State private var selectedRange: PRMapRange = .year

    private let calendar = Calendar.current
    private let squareSize: CGFloat = 13
    private let spacing: CGFloat = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("Range", selection: $selectedRange) {
                ForEach(PRMapRange.allCases) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title2.bold())
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(visiblePRTotal)")
                    .font(.title3.bold())
                    .foregroundStyle(.orange)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: spacing) {
                        ForEach(Array(weeks.enumerated()), id: \.offset) { _, week in
                            Text(monthLabel(for: week))
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.secondary)
                                .frame(width: squareSize, alignment: .leading)
                        }
                    }

                    LazyHGrid(rows: Array(repeating: GridItem(.fixed(squareSize), spacing: spacing), count: 7), spacing: spacing) {
                        ForEach(days, id: \.self) { day in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(color(for: day))
                                .frame(width: squareSize, height: squareSize)
                                .accessibilityLabel(accessibilityLabel(for: day))
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            HStack(spacing: 6) {
                Text("Less")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                ForEach(0..<5, id: \.self) { level in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(levelColor(level))
                        .frame(width: squareSize, height: squareSize)
                }
                Text("More")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var title: String {
        selectedRange == .year ? "\(calendar.component(.year, from: Date())) PR Map" : "PR Map"
    }

    private var subtitle: String {
        switch selectedRange {
        case .month: return "Last 30 days of personal records."
        case .year: return "This year's PR heat, GitHub style."
        case .all: return "Every logged PR from your training history."
        }
    }

    private var visiblePRTotal: Int {
        visibleDays.reduce(0) { $0 + (dailyPRs[calendar.startOfDay(for: $1)] ?? 0) }
    }

    private var visibleDays: [Date] {
        strideDays(from: rawStartDate, through: Date())
    }

    private var days: [Date] {
        strideDays(from: alignedStartDate, through: alignedEndDate)
    }

    private var weeks: [[Date]] {
        stride(from: 0, to: days.count, by: 7).map { index in
            Array(days[index..<min(index + 7, days.count)])
        }
    }

    private var rawStartDate: Date {
        let today = calendar.startOfDay(for: Date())
        switch selectedRange {
        case .month:
            return calendar.date(byAdding: .day, value: -29, to: today) ?? today
        case .year:
            let year = calendar.component(.year, from: today)
            return calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? today
        case .all:
            return dailyPRs.keys.min() ?? (calendar.date(byAdding: .day, value: -29, to: today) ?? today)
        }
    }

    private var alignedStartDate: Date {
        let start = calendar.startOfDay(for: rawStartDate)
        let weekdayOffset = calendar.component(.weekday, from: start) - 1
        return calendar.date(byAdding: .day, value: -weekdayOffset, to: start) ?? start
    }

    private var alignedEndDate: Date {
        let today = calendar.startOfDay(for: Date())
        let daysUntilWeekEnd = 7 - calendar.component(.weekday, from: today)
        return calendar.date(byAdding: .day, value: daysUntilWeekEnd, to: today) ?? today
    }

    private func strideDays(from start: Date, through end: Date) -> [Date] {
        var result: [Date] = []
        var cursor = calendar.startOfDay(for: start)
        let final = calendar.startOfDay(for: end)

        while cursor <= final {
            result.append(cursor)
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }

        return result
    }

    private func monthLabel(for week: [Date]) -> String {
        guard let labelDay = week.first(where: { calendar.component(.day, from: $0) <= 7 }) else {
            return ""
        }
        return labelDay.formatted(.dateTime.month(.abbreviated))
    }

    private func color(for day: Date) -> Color {
        guard day <= calendar.startOfDay(for: Date()) else {
            return Color(.tertiarySystemGroupedBackground)
        }

        let count = dailyPRs[calendar.startOfDay(for: day)] ?? 0
        return levelColor(min(count, 4))
    }

    private func levelColor(_ level: Int) -> Color {
        switch level {
        case 0: return Color(.tertiarySystemGroupedBackground)
        case 1: return .green.opacity(0.35)
        case 2: return .green.opacity(0.55)
        case 3: return .green.opacity(0.78)
        default: return .green
        }
    }

    private func accessibilityLabel(for day: Date) -> String {
        let count = dailyPRs[calendar.startOfDay(for: day)] ?? 0
        let date = day.formatted(.dateTime.month(.abbreviated).day().year())
        return "\(date), \(count) PRs"
    }
}

private struct QuickStartGrid: View {
    let recommendation: GameRecommendation

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Play")
                .font(.title2.bold())

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                NavigationLink {
                    LogWorkoutView()
                } label: {
                    GameActionCard(title: recommendation.isRestDay ? "Recovery" : "Start Lift", subtitle: recommendation.displayName, icon: "play.fill")
                }

                NavigationLink {
                    ProgressDashboardView()
                } label: {
                    GameActionCard(title: "PR Arena", subtitle: "Graphs + photos", icon: "chart.xyaxis.line")
                }

                NavigationLink {
                    DietView()
                } label: {
                    GameActionCard(title: "Fuel Quest", subtitle: "Macros", icon: "fork.knife")
                }

                NavigationLink {
                    SplitsView()
                } label: {
                    GameActionCard(title: "Training Map", subtitle: "Plans", icon: "map.fill")
                }
            }
            .buttonStyle(.plain)
        }
    }
}

private struct GameActionCard: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.title2.bold())
                .foregroundStyle(.orange)
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct MascotUnlockFocusCard: View {
    let workouts: Int
    let macroStreak: Int
    let unlockedCoach: Bool

    private var nextMilestone: (name: String, workouts: Int, macros: Int) {
        if workouts < 1 || macroStreak < 1 { return ("Egolift Elephant", 1, 1) }
        if workouts < 3 || macroStreak < 2 { return ("Strength Silverback", 3, 2) }
        if workouts < 5 || macroStreak < 4 { return ("Hypertrophy Hypebeast", 5, 4) }
        return ("Coach Kong", 8, 7)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                MascotView(kind: unlockedCoach ? .coachGorilla : .locked, size: 86)
                VStack(alignment: .leading, spacing: 5) {
                    Text(unlockedCoach ? "Coach Kong Unlocked" : "Next Mascot")
                        .font(.title2.bold())
                    Text(unlockedCoach ? "Trainer mode is yours. Keep the diet streak alive." : nextMilestone.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.orange)
                    Text("Mascots unlock from training plus macro discipline.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            UnlockProgressRow(title: "Workouts", current: workouts, goal: nextMilestone.workouts, icon: "dumbbell.fill")
            UnlockProgressRow(title: "Macro streak", current: macroStreak, goal: nextMilestone.macros, icon: "fork.knife")
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.orange.opacity(0.32), lineWidth: 1.5))
    }
}

private struct UnlockProgressRow: View {
    let title: String
    let current: Int
    let goal: Int
    let icon: String

    private var progress: Double {
        min(Double(current) / Double(max(goal, 1)), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Label(title, systemImage: icon)
                    .font(.caption.bold())
                Spacer()
                Text("\(min(current, goal))/\(goal)")
                    .font(.caption.bold())
                    .monospacedDigit()
                    .foregroundStyle(progress >= 1 ? .green : .secondary)
            }
            ProgressView(value: progress)
                .tint(progress >= 1 ? .green : .orange)
        }
    }
}

private struct MascotEvolutionShelf: View {
    let streak: Int
    let macroStreak: Int
    let workouts: Int
    let prCount: Int
    let photos: Int
    let unlockedCoach: Bool

    private var forms: [MascotForm] {
        [
            MascotForm(
                title: "Chud Chicken",
                subtitle: "Shows up before confidence does.",
                requirement: "Start here",
                mascot: .starterChicken,
                unlocked: true,
                progress: 1,
                progressText: "Default"
            ),
            MascotForm(
                title: "Egolift Elephant",
                subtitle: "First log energy. Slightly too proud.",
                requirement: "1 workout + 1 macro day",
                mascot: .egoElephant,
                unlocked: workouts >= 1 && macroStreak >= 1,
                progress: combinedProgress(workoutGoal: 1, macroGoal: 1),
                progressText: "\(min(workouts, 1))/1 lift • \(min(macroStreak, 1))/1 macro"
            ),
            MascotForm(
                title: "Strength Silverback",
                subtitle: "Heavy-day discipline, no drama.",
                requirement: "3 workouts + 2 macro streak",
                mascot: .strengthGorilla,
                unlocked: workouts >= 3 && macroStreak >= 2,
                progress: combinedProgress(workoutGoal: 3, macroGoal: 2),
                progressText: "\(min(workouts, 3))/3 lifts • \(min(macroStreak, 2))/2 macro"
            ),
            MascotForm(
                title: "Hypertrophy Hypebeast",
                subtitle: "Volume, pump, mirror check.",
                requirement: "5 workouts + 4 macro streak",
                mascot: .hypertrophyGorilla,
                unlocked: workouts >= 5 && macroStreak >= 4,
                progress: combinedProgress(workoutGoal: 5, macroGoal: 4),
                progressText: "\(min(workouts, 5))/5 lifts • \(min(macroStreak, 4))/4 macro"
            ),
            MascotForm(
                title: "Coach Kong",
                subtitle: "Unlocked trainer mode.",
                requirement: "8 workouts + 7 macro streak",
                mascot: .coachGorilla,
                unlocked: unlockedCoach,
                progress: combinedProgress(workoutGoal: 8, macroGoal: 7),
                progressText: "\(min(workouts, 8))/8 lifts • \(min(macroStreak, 7))/7 macro"
            )
        ]
    }

    private func combinedProgress(workoutGoal: Int, macroGoal: Int) -> Double {
        let liftProgress = min(Double(workouts) / Double(workoutGoal), 1)
        let macroProgress = min(Double(macroStreak) / Double(macroGoal), 1)
        return (liftProgress + macroProgress) / 2
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Mascot Evolution")
                        .font(.title2.bold())
                    Text("Unlock new gym personalities as your logs stack up.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(forms.filter(\.unlocked).count)/\(forms.count)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.orange.opacity(0.14), in: Capsule())
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(forms) { form in
                        MascotFormCard(form: form)
                    }
                }
                .padding(.vertical, 2)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                MiniUnlock(title: "PR Hunter", unlocked: prCount > 0, icon: "trophy.fill")
                MiniUnlock(title: "Proof Pic", unlocked: photos > 0, icon: "camera.fill")
                MiniUnlock(title: "3-Day Heat", unlocked: streak >= 3, icon: "flame.fill")
                MiniUnlock(title: "Chicken Alarm", unlocked: streak == 0, icon: "exclamationmark.triangle.fill")
            }
        }
    }
}

private struct MascotForm: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let requirement: String
    let mascot: MascotKind
    let unlocked: Bool
    let progress: Double
    let progressText: String
}

private struct MascotFormCard: View {
    let form: MascotForm

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                MascotView(kind: form.unlocked ? form.mascot : .locked, size: 78)
                Spacer()
                Image(systemName: form.unlocked ? "checkmark.seal.fill" : "lock.fill")
                    .font(.headline)
                    .foregroundStyle(form.unlocked ? .orange : .secondary)
            }
            Text(form.title)
                .font(.headline)
                .foregroundStyle(form.unlocked ? .primary : .secondary)
                .multilineTextAlignment(.center)
            Text(form.subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(form.unlocked ? "Unlocked" : form.requirement)
                .font(.caption2.bold())
                .foregroundStyle(form.unlocked ? .orange : .secondary)
            ProgressView(value: form.progress)
                .tint(form.unlocked ? .green : .orange)
            Text(form.progressText)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(width: 174, height: 220, alignment: .topLeading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(form.unlocked ? .orange.opacity(0.35) : .clear, lineWidth: 1.5))
    }
}

private struct MiniUnlock: View {
    let title: String
    let unlocked: Bool
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: unlocked ? icon : "lock.fill")
                .font(.caption.bold())
                .foregroundStyle(unlocked ? .orange : .secondary)
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(unlocked ? .primary : .secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct MascotNudge: View {
    let missedYesterday: Bool
    let hasLoggedToday: Bool

    var body: some View {
        HStack(spacing: 14) {
            MascotView(kind: missedYesterday ? .angryGorilla : (hasLoggedToday ? .championGorilla : .chicken), size: 92)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var title: String {
        if missedYesterday { return "Coach Kong is not amused" }
        if hasLoggedToday { return "Reward chest warming up" }
        return "Chicken mode is watching"
    }

    private var message: String {
        if missedYesterday { return "Missed logs summon the angry gorilla. A short session calms him down." }
        if hasLoggedToday { return "You logged today. Come back tomorrow to keep the streak alive." }
        return "Skip too long and the chicken badge gets louder."
    }
}

private struct MascotUnlockCelebration: View {
    let kind: MascotKind
    @Environment(\.dismiss) private var dismiss
    @State private var bounce = false

    var body: some View {
        VStack(spacing: 22) {
            Text("Mascot Unlocked")
                .font(.largeTitle.bold())
            MascotView(kind: kind, size: 190)
                .scaleEffect(bounce ? 1.08 : 0.86)
                .rotationEffect(.degrees(bounce ? 3 : -3))
                .animation(.spring(response: 0.45, dampingFraction: 0.5).repeatCount(3, autoreverses: true), value: bounce)
            Text(title)
                .font(.title2.bold())
            Text("Workout and diet progress opened the next form. Keep the streak alive to keep evolving.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button {
                dismiss()
            } label: {
                Text("Claim")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
        }
        .padding(28)
        .presentationDetents([.medium])
        .onAppear {
            bounce = true
        }
    }

    private var title: String {
        switch kind {
        case .egoElephant: return "Egolift Elephant"
        case .strengthGorilla: return "Strength Silverback"
        case .hypertrophyGorilla: return "Hypertrophy Hypebeast"
        case .coachGorilla: return "Coach Kong"
        case .championGorilla: return "Champion Kong"
        case .angryGorilla: return "Angry Coach"
        case .starterChicken, .chicken: return "Chud Chicken"
        case .egoGorilla: return "Ego Gorilla"
        case .locked: return "Locked Mascot"
        }
    }
}

private struct GameRecommendation {
    let displayName: String
    let isRestDay: Bool

    static func today(splits: [WorkoutSplit], date: Date = Date()) -> GameRecommendation {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let index = (weekday + 5) % 7
        let code = ["Push", "Pull", "Legs", "Rest", "Upper", "Lower", "Rest"][index]
        let splitID = ["push-day", "pull-day", "leg-day", "", "upper-day", "leg-day", ""][index]
        let split = splits.first { $0.id == splitID }
        return GameRecommendation(displayName: code == "Lower" ? "Lower" : (split?.name ?? code), isRestDay: split == nil)
    }
}
