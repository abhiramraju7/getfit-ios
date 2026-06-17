import SwiftUI

struct LogWorkoutView: View {
    @EnvironmentObject private var store: WorkoutStore
    @State private var workout = WorkoutSession()
    @State private var showingExercisePicker = false
    @State private var workoutStarted = false
    @State private var workoutPaused = false
    @State private var elapsedSeconds = 0
    @State private var unit: WeightUnit = .lbs
    @State private var cardioActivity = "Treadmill"
    @State private var cardioMinutes = 20
    @State private var cardioCalories = 150
    @State private var safetyMessage: String?
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var todayRecommendation: TodayRecommendation {
        TodayRecommendation.today(splits: store.splits)
    }

    private var completedExerciseCount: Int {
        workout.entries.filter(\.isCompleted).count
    }

    private var hasCompletedWorkoutToday: Bool {
        store.isWorkoutComplete()
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if workoutStarted {
                        WorkoutTimerPanel(
                            elapsedSeconds: elapsedSeconds,
                            isPaused: workoutPaused,
                            plannedName: todayRecommendation.displayName,
                            exerciseCount: workout.entries.count,
                            completedExerciseCount: completedExerciseCount,
                            setCount: workout.totalSets,
                            onPauseToggle: { workoutPaused.toggle() }
                        )
                    } else if hasCompletedWorkoutToday {
                        WorkoutCompletePanel(workout: store.completedWorkout())
                    } else {
                        ReadyToTrainPanel(
                            streak: store.loggedDayStreak(),
                            recommendation: todayRecommendation,
                            lastWorkout: store.workouts.first,
                            caloriesBurned: workout.caloriesBurned,
                            onStartSuggested: {
                                startRecommendedWorkout()
                            },
                            onSetRest: {
                                saveRestDay()
                            },
                            onAddExercise: {
                                showingExercisePicker = true
                            }
                        )
                    }
                }
                .listRowInsets(EdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14))
                .listRowBackground(Color.clear)

                if workoutStarted || !workout.entries.isEmpty || !workout.cardioEntries.isEmpty {
                    Section {
                        ActiveWorkoutBanner(
                            exerciseCount: workout.entries.count,
                            completedExerciseCount: completedExerciseCount,
                            setCount: workout.totalSets,
                            caloriesBurned: workout.caloriesBurned,
                            volume: workout.totalVolume
                        )
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                    .listRowBackground(Color.clear)
                }

                if hasCompletedWorkoutToday && workout.entries.isEmpty && workout.cardioEntries.isEmpty && !workoutStarted {
                    Section {
                        Label("Today's lifting workout is complete. Save another day tomorrow.", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                            .font(.headline)
                    }
                } else if workout.entries.isEmpty && workout.cardioEntries.isEmpty && !workoutStarted {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Pick a plan or add your first movement", systemImage: "bolt.fill")
                                .font(.headline)
                                .foregroundStyle(.orange)
                            Text("GetFit will surface previous sets, PR chances, drop sets, and cardio burn once the session starts.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Button {
                                showingExercisePicker = true
                                workoutStarted = true
                            } label: {
                                Label("Build Workout", systemImage: "plus.circle.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.orange)
                        }
                        .padding(.vertical, 8)
                    }
                } else {
                    ForEach($workout.entries) { $entry in
                        if let exercise = store.exercise(for: entry.exerciseID) {
                            WorkoutEntryCard(
                                exercise: exercise,
                                entry: $entry,
                                unit: unit,
                                previous: store.previousPerformance(for: exercise.id),
                                bestPR: store.bestPR(for: exercise.id)
                            )
                        } else {
                            MissingExerciseCard(exerciseID: entry.exerciseID) {
                                removeExerciseEntry(id: entry.id)
                            }
                        }
                    }
                    .onDelete { removeExerciseEntries(at: $0) }

                    if !workout.cardioEntries.isEmpty {
                        Section("Cardio") {
                            ForEach(workout.cardioEntries) { cardio in
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(cardio.activity)
                                            .font(.headline)
                                        Text("\(cardio.minutes) min")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(cardio.caloriesBurned) kcal")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.orange)
                                }
                            }
                            .onDelete { removeCardioEntries(at: $0) }
                        }
                    }
                }

                Section("Add Cardio") {
                    TextField("Activity", text: $cardioActivity)
                    Stepper(value: $cardioMinutes, in: 1...300, step: 5) {
                        Text("\(cardioMinutes) min")
                    }
                    Stepper(value: $cardioCalories, in: 0...3000, step: 25) {
                        Text("\(cardioCalories) kcal burned")
                    }
                    Button {
                        workout.cardioEntries.append(CardioEntry(activity: cardioActivity, minutes: cardioMinutes, caloriesBurned: cardioCalories))
                        workoutStarted = true
                        workoutPaused = false
                    } label: {
                        Label("Add Cardio", systemImage: "figure.run")
                    }
                    .disabled(cardioActivity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Workout")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Picker("Unit", selection: $unit) {
                        ForEach(WeightUnit.allCases) { Text($0.label).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 116)
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        ForEach(store.splits) { split in
                            Button(split.name) {
                                addSplit(split)
                            }
                        }
                    } label: {
                        Image(systemName: "list.bullet.clipboard")
                    }
                    .accessibilityLabel("Add suggested split")

                    Button {
                        showingExercisePicker = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add exercise")

                    Button("Save Day") {
                        finishWorkout()
                    }
                    .fontWeight(.semibold)
                    .disabled(workout.totalSets == 0 && workout.cardioEntries.isEmpty)
                }
            }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePicker { exercise in
                    addExercise(exercise)
                    showingExercisePicker = false
                }
                .environmentObject(store)
            }
            .onReceive(ticker) { _ in
                if workoutStarted && !workoutPaused {
                    elapsedSeconds += 1
                }
            }
            .alert("Workout protected", isPresented: Binding(
                get: { safetyMessage != nil },
                set: { if !$0 { safetyMessage = nil } }
            )) {
                Button("OK", role: .cancel) { safetyMessage = nil }
            } message: {
                Text(safetyMessage ?? "")
            }
        }
    }

    private func addExercise(_ exercise: Exercise) {
        guard !hasCompletedWorkoutToday || workoutStarted else {
            safetyMessage = "Today's lifting workout is already complete. One lifting workout per day is saved."
            return
        }
        guard store.exercise(for: exercise.id) != nil else {
            safetyMessage = "That exercise is unavailable. Pick another movement."
            return
        }

        if workout.entries.contains(where: { $0.exerciseID == exercise.id }) {
            safetyMessage = "\(exercise.name) is already in this workout."
            return
        }

        workout.entries.append(WorkoutEntry(exerciseID: exercise.id, sets: [defaultSet()]))
        workoutStarted = true
        workoutPaused = false
    }

    private func addSplit(_ split: WorkoutSplit) {
        guard !hasCompletedWorkoutToday || workoutStarted else {
            safetyMessage = "Today's lifting workout is already complete. One lifting workout per day is saved."
            return
        }
        let validExerciseIDs = split.exerciseIDs.filter { store.exercise(for: $0) != nil }
        guard !validExerciseIDs.isEmpty else {
            safetyMessage = "This plan has no valid exercises yet."
            return
        }

        for exerciseID in validExerciseIDs where !workout.entries.contains(where: { $0.exerciseID == exerciseID }) {
            workout.entries.append(WorkoutEntry(exerciseID: exerciseID, sets: [defaultSet()]))
        }
        workoutStarted = true
        workoutPaused = false
    }

    private func startRecommendedWorkout() {
        guard !hasCompletedWorkoutToday else {
            safetyMessage = "Today's lifting workout is already complete."
            return
        }
        if let split = todayRecommendation.split {
            addSplit(split)
        } else {
            workoutStarted = true
            workoutPaused = false
        }
    }

    private func saveRestDay() {
        store.save(WorkoutSession(isRestDay: true, isCompleted: true))
        resetWorkout()
    }

    private func finishWorkout() {
        sanitizeWorkout()
        guard workout.totalSets > 0 || !workout.cardioEntries.isEmpty else {
            safetyMessage = "Add at least one set or cardio entry before finishing."
            return
        }
        workout.isCompleted = true
        store.save(workout)
        resetWorkout()
    }

    private func defaultSet() -> LoggedSet {
        LoggedSet(weight: 0, reps: 8, unit: unit)
    }

    private func removeExerciseEntry(id: UUID) {
        workout.entries.removeAll { $0.id == id }
        if workout.entries.isEmpty && workout.cardioEntries.isEmpty {
            workoutStarted = false
            workoutPaused = false
        }
    }

    private func removeExerciseEntries(at offsets: IndexSet) {
        guard offsets.allSatisfy({ workout.entries.indices.contains($0) }) else {
            sanitizeWorkout()
            return
        }
        workout.entries.remove(atOffsets: offsets)
    }

    private func removeCardioEntries(at offsets: IndexSet) {
        guard offsets.allSatisfy({ workout.cardioEntries.indices.contains($0) }) else {
            sanitizeWorkout()
            return
        }
        workout.cardioEntries.remove(atOffsets: offsets)
    }

    private func sanitizeWorkout() {
        var seenExerciseIDs = Set<String>()
        workout.entries = workout.entries.compactMap { entry in
            guard store.exercise(for: entry.exerciseID) != nil else { return nil }
            guard seenExerciseIDs.insert(entry.exerciseID).inserted else { return nil }
            var sanitized = entry
            sanitized.isCompleted = sanitized.isCompleted || !sanitized.sets.isEmpty
            sanitized.sets = sanitized.sets.isEmpty ? [defaultSet()] : sanitized.sets.map { set in
                LoggedSet(
                    id: set.id,
                    weight: max(0, set.weight.isFinite ? set.weight : 0),
                    reps: min(max(set.reps, 1), 100),
                    unit: set.unit,
                    side: sanitized.isUnilateral ? (set.side == .bilateral ? .left : set.side) : .bilateral,
                    isDropSet: set.isDropSet
                )
            }
            return sanitized
        }
        workout.cardioEntries = workout.cardioEntries.map {
            CardioEntry(
                id: $0.id,
                activity: $0.activity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Cardio" : $0.activity,
                minutes: min(max($0.minutes, 1), 300),
                caloriesBurned: min(max($0.caloriesBurned, 0), 3000)
            )
        }
    }

    private func resetWorkout() {
        workout = WorkoutSession()
        workoutStarted = false
        workoutPaused = false
        elapsedSeconds = 0
    }
}

private struct WorkoutEntryCard: View {
    let exercise: Exercise
    @Binding var entry: WorkoutEntry
    let unit: WeightUnit
    let previous: PreviousPerformance
    let bestPR: PRPoint?
    @State private var restRemaining = 0
    @State private var restTimer: Timer?

    private var currentBestVolume: Double {
        entry.sets.map(\.estimatedVolumeInPounds).max() ?? 0
    }

    private var isPRPace: Bool {
        guard let bestPR else { return currentBestVolume > 0 }
        return currentBestVolume > bestPR.volume
    }

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.name)
                                .font(.title3.bold())
                            Text(exercise.primaryMuscles.map(\.name).joined(separator: ", "))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if entry.isCompleted {
                            Label("Done", systemImage: "checkmark.seal.fill")
                                .font(.caption.bold())
                                .foregroundStyle(.green)
                        }
                        if let lastSet = previous.lastSet {
                            ProgressArrow(currentVolume: currentBestVolume, previousVolume: lastSet.estimatedVolumeInPounds)
                        }
                    }

                    HStack(spacing: 8) {
                        if isPRPace {
                            Label(bestPR == nil ? "First PR loading" : "PR pace", systemImage: "sparkles")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.yellow)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.yellow.opacity(0.18), in: Capsule())
                        }
                        if let bestPR {
                            Text("Best \(Int(bestPR.volume.rounded())) lb-vol")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if let lastSet = previous.lastSet {
                    Text("Last: \(lastSet.displayWeight) \(lastSet.unit.label) x \(lastSet.reps)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("No previous sets yet")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if exercise.isUnilateralFriendly && !entry.isCompleted {
                    Toggle(isOn: $entry.isUnilateral) {
                        Label("Track left / right", systemImage: "rectangle.split.2x1")
                    }
                    .font(.subheadline.weight(.semibold))
                    .onChange(of: entry.isUnilateral) { _, newValue in
                        entry.sets = entry.sets.map { set in
                            LoggedSet(
                                id: set.id,
                                weight: set.weight,
                                reps: set.reps,
                                unit: set.unit,
                                side: newValue ? (set.side == .bilateral ? .left : set.side) : .bilateral,
                                isDropSet: set.isDropSet
                            )
                        }
                    }
                }

                VStack(spacing: 10) {
                    HStack {
                        Text("Sets")
                            .font(.subheadline.bold())
                        Spacer()
                        Text("\(entry.sets.count)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }

                    ForEach(entry.sets) { set in
                        if let setBinding = bindingForSet(id: set.id) {
                            WorkoutSetRow(
                                set: setBinding,
                                unit: unit,
                                isUnilateral: entry.isUnilateral,
                                canRemove: !entry.isCompleted && entry.sets.count > 1,
                                onRemove: {
                                    removeSet(id: set.id)
                                }
                            )
                            .disabled(entry.isCompleted)
                        }
                    }
                    .onDelete { removeSets(at: $0) }
                }

                if entry.isCompleted {
                    Button {
                        entry.isCompleted = false
                    } label: {
                        Label("Edit Exercise", systemImage: "pencil")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                } else {
                    HStack(spacing: 10) {
                        Button {
                            addStandardSet()
                        } label: {
                            Label("Add Set", systemImage: "plus.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)

                        Button {
                            addDropSet()
                        } label: {
                            Label("Drop", systemImage: "arrow.down.circle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }

                    Button {
                        completeExercise()
                    } label: {
                        Label("Done Logging Exercise", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                }

                if restRemaining > 0 {
                    HStack {
                        Label("Rest \(restRemaining)s", systemImage: "timer")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.orange)
                        ProgressView(value: Double(90 - min(restRemaining, 90)), total: 90)
                            .tint(.orange)
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func bindingForSet(id: UUID) -> Binding<LoggedSet>? {
        guard entry.sets.contains(where: { $0.id == id }) else { return nil }
        return Binding(
            get: {
                entry.sets.first(where: { $0.id == id })
                    ?? LoggedSet(weight: 0, reps: 8, unit: unit, side: entry.isUnilateral ? .left : .bilateral)
            },
            set: { updatedSet in
                guard let index = entry.sets.firstIndex(where: { $0.id == id }) else { return }
                entry.sets[index] = sanitizedSet(updatedSet)
            }
        )
    }

    private func addStandardSet() {
        entry.isCompleted = false
        let previous = entry.sets.last
        entry.sets.append(
            LoggedSet(
                weight: previous?.weight ?? 0,
                reps: previous?.reps ?? 8,
                unit: unit,
                side: entry.isUnilateral ? .left : .bilateral
            )
        )
        startRestTimer(seconds: 90)
    }

    private func addDropSet() {
        entry.isCompleted = false
        let previous = entry.sets.last
        entry.sets.append(
            LoggedSet(
                weight: max((previous?.weight ?? 0) * 0.75, 0),
                reps: previous?.reps ?? 8,
                unit: unit,
                side: entry.isUnilateral ? .left : .bilateral,
                isDropSet: true
            )
        )
        startRestTimer(seconds: 45)
    }

    private func startRestTimer(seconds: Int) {
        restTimer?.invalidate()
        restRemaining = seconds
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if restRemaining <= 1 {
                restRemaining = 0
                timer.invalidate()
            } else {
                restRemaining -= 1
            }
        }
    }

    private func removeSet(id: UUID) {
        guard entry.sets.count > 1 else { return }
        entry.isCompleted = false
        entry.sets.removeAll { $0.id == id }
        if entry.sets.isEmpty {
            entry.sets = [LoggedSet(weight: 0, reps: 8, unit: unit, side: entry.isUnilateral ? .left : .bilateral)]
        }
    }

    private func removeSets(at offsets: IndexSet) {
        guard entry.sets.count > 1,
              offsets.allSatisfy({ entry.sets.indices.contains($0) }) else {
            return
        }
        entry.isCompleted = false
        entry.sets.remove(atOffsets: offsets)
        if entry.sets.isEmpty {
            entry.sets = [LoggedSet(weight: 0, reps: 8, unit: unit, side: entry.isUnilateral ? .left : .bilateral)]
        }
    }

    private func sanitizedSet(_ set: LoggedSet) -> LoggedSet {
        LoggedSet(
            id: set.id,
            weight: max(0, set.weight.isFinite ? set.weight : 0),
            reps: min(max(set.reps, 1), 100),
            unit: unit,
            side: entry.isUnilateral ? (set.side == .bilateral ? .left : set.side) : .bilateral,
            isDropSet: set.isDropSet
        )
    }

    private func completeExercise() {
        entry.sets = entry.sets
            .map(sanitizedSet)
            .filter { $0.reps > 0 }
        if entry.sets.isEmpty {
            entry.sets = [LoggedSet(weight: 0, reps: 8, unit: unit, side: entry.isUnilateral ? .left : .bilateral)]
        }
        entry.isCompleted = true
        restTimer?.invalidate()
        restRemaining = 0
    }
}

private struct WorkoutSetRow: View {
    @Binding var set: LoggedSet
    let unit: WeightUnit
    let isUnilateral: Bool
    let canRemove: Bool
    let onRemove: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            if isUnilateral {
                Picker("Side", selection: sideBinding) {
                    ForEach([SideMode.left, .right]) { side in
                        Text(side.label).tag(side)
                    }
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 10) {
                TextField("Weight", value: weightBinding, format: .number)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                Text(unit.label)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 34)
                Stepper(value: repsBinding, in: 1...100) {
                    Text("\(set.reps) reps")
                        .monospacedDigit()
                }
            }

            HStack {
                Toggle(isOn: $set.isDropSet) {
                    Label("Drop set", systemImage: "arrow.down.circle")
                }
                .font(.caption.weight(.semibold))

                Spacer()

                Button(role: .destructive, action: onRemove) {
                    Label("Remove Set", systemImage: "trash")
                        .labelStyle(.iconOnly)
                }
                .disabled(!canRemove)
                .accessibilityLabel("Remove set")
            }
        }
        .padding(10)
        .background(set.isDropSet ? Color.orange.opacity(0.10) : Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 8))
        .onChange(of: unit) { _, newValue in
            set.unit = newValue
        }
        .onChange(of: isUnilateral) { _, newValue in
            set.side = newValue ? (set.side == .bilateral ? .left : set.side) : .bilateral
        }
    }

    private var weightBinding: Binding<Double> {
        Binding(
            get: { set.weight.isFinite ? set.weight : 0 },
            set: { set.weight = max(0, $0.isFinite ? $0 : 0) }
        )
    }

    private var repsBinding: Binding<Int> {
        Binding(
            get: { min(max(set.reps, 1), 100) },
            set: { set.reps = min(max($0, 1), 100) }
        )
    }

    private var sideBinding: Binding<SideMode> {
        Binding(
            get: { set.side == .bilateral ? .left : set.side },
            set: { set.side = $0 }
        )
    }
}

private struct MissingExerciseCard: View {
    let exerciseID: String
    let onRemove: () -> Void

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Label("Exercise unavailable", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                Text("This workout references `\(exerciseID)`, but it is not in the exercise library anymore.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button(role: .destructive, action: onRemove) {
                    Label("Remove from workout", systemImage: "trash")
                }
                .buttonStyle(.borderless)
            }
            .padding(.vertical, 4)
        }
    }
}

private struct TodayRecommendation {
    let code: String
    let displayName: String
    let split: WorkoutSplit?

    var isRestDay: Bool { split == nil }

    static func today(splits: [WorkoutSplit], date: Date = Date()) -> TodayRecommendation {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        let index = (weekday + 5) % 7
        let code = ["Push", "Pull", "Legs", "Rest", "Upper", "Lower", "Rest"][index]
        let splitID = ["push-day", "pull-day", "leg-day", "", "upper-day", "leg-day", ""][index]
        let split = splits.first { $0.id == splitID }
        return TodayRecommendation(code: code, displayName: code == "Lower" ? "Lower" : (split?.name ?? code), split: split)
    }
}

private struct ReadyToTrainPanel: View {
    let streak: Int
    let recommendation: TodayRecommendation
    let lastWorkout: WorkoutSession?
    let caloriesBurned: Int
    let onStartSuggested: () -> Void
    let onSetRest: () -> Void
    let onAddExercise: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Ready to train")
                        .font(.largeTitle.bold())
                    Text("Today: \(recommendation.displayName)")
                        .font(.headline)
                        .foregroundStyle(.orange)
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                MascotView(kind: recommendation.isRestDay ? .chicken : .coachGorilla, size: 92)
            }

            HStack(spacing: 10) {
                MotivationStat(title: "Streak", value: "\(streak)", suffix: "days", color: .orange)
                MotivationStat(title: "Last", value: lastWorkout == nil ? "-" : "\(lastWorkout?.totalSets ?? 0)", suffix: "sets", color: .blue)
                MotivationStat(title: "Burn", value: "\(caloriesBurned)", suffix: "kcal", color: .green)
            }

            HStack(spacing: 10) {
                Button(action: onStartSuggested) {
                    Label(recommendation.isRestDay ? "Start Recovery" : "Start \(recommendation.displayName)", systemImage: "play.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                Button(action: onAddExercise) {
                    Image(systemName: "plus")
                        .frame(width: 42)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("Add exercise")
            }

            Button(action: onSetRest) {
                Label("Set Today as Rest", systemImage: "bed.double.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color.orange.opacity(0.18), Color.blue.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 8)
        )
    }

    private var message: String {
        if recommendation.isRestDay { return "Recovery is part of the plan. Log mobility, a walk, or keep it fully off." }
        if streak > 1 { return "Keep the chain alive. One focused session is enough." }
        if lastWorkout != nil { return "Last session is banked. Today is for the next mark." }
        return "Choose a plan, warm up, and start stacking wins."
    }
}

private struct WorkoutCompletePanel: View {
    let workout: WorkoutSession?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Workout complete")
                        .font(.largeTitle.bold())
                    Text("Today's lifting session is locked in.")
                        .font(.headline)
                        .foregroundStyle(.green)
                    Text("One lifting workout per day is saved. Diet completion is the next streak gate.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundStyle(.green)
            }

            HStack(spacing: 10) {
                MotivationStat(title: "Exercises", value: "\(workout?.entries.count ?? 0)", suffix: "done", color: .green)
                MotivationStat(title: "Sets", value: "\(workout?.totalSets ?? 0)", suffix: "logged", color: .orange)
                MotivationStat(title: "Burn", value: "\(workout?.caloriesBurned ?? 0)", suffix: "kcal", color: .blue)
            }
        }
        .padding(18)
        .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.green.opacity(0.35), lineWidth: 1))
    }
}

private struct WorkoutTimerPanel: View {
    let elapsedSeconds: Int
    let isPaused: Bool
    let plannedName: String
    let exerciseCount: Int
    let completedExerciseCount: Int
    let setCount: Int
    let onPauseToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(isPaused ? "Workout paused" : "Workout running")
                        .font(.headline)
                        .foregroundStyle(isPaused ? Color.secondary : Color.orange)
                    Text(timeString)
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("\(plannedName) • \(completedExerciseCount)/\(exerciseCount) done • \(setCount) sets")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(action: onPauseToggle) {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.title2.bold())
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.borderedProminent)
                .tint(isPaused ? .green : .orange)
                .accessibilityLabel(isPaused ? "Resume workout" : "Pause workout")
            }
        }
        .padding(18)
        .background(
            LinearGradient(colors: [Color.orange.opacity(0.20), Color.green.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 8)
        )
    }

    private var timeString: String {
        let hours = elapsedSeconds / 3600
        let minutes = (elapsedSeconds % 3600) / 60
        let seconds = elapsedSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

private struct MotivationStat: View {
    let title: String
    let value: String
    let suffix: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.title3.bold())
                    .monospacedDigit()
                Text(suffix)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct ActiveWorkoutBanner: View {
    let exerciseCount: Int
    let completedExerciseCount: Int
    let setCount: Int
    let caloriesBurned: Int
    let volume: Double

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "bolt.heart.fill")
                .font(.title.bold())
                .foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text("Workout in motion")
                    .font(.headline)
                Text("\(completedExerciseCount)/\(exerciseCount) exercises done • \(setCount) sets • \(Int(volume.rounded())) lb-vol • \(caloriesBurned) kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
    }
}

private struct ExercisePicker: View {
    @EnvironmentObject private var store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    let onPick: (Exercise) -> Void

    private var filtered: [Exercise] {
        guard !searchText.isEmpty else { return store.exercises }
        return store.exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText) ||
            $0.primaryMuscles.map(\.name).joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { exercise in
                Button {
                    onPick(exercise)
                } label: {
                    ExerciseRow(exercise: exercise)
                }
                .buttonStyle(.plain)
            }
            .searchable(text: $searchText, prompt: "Search exercise or muscle")
            .navigationTitle("Add Exercise")
            .toolbar {
                Button("Done") { dismiss() }
            }
        }
    }
}
