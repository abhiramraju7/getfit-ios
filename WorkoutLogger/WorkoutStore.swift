import Foundation

@MainActor
final class WorkoutStore: ObservableObject {
    @Published private(set) var workouts: [WorkoutSession] = []
    @Published private(set) var macroEntries: [MacroEntry] = []
    @Published private(set) var splits: [WorkoutSplit] = []
    @Published private(set) var macroGoal = MacroGoal()
    @Published private(set) var progressPhotos: [ProgressPhoto] = []

    private let database: DatabaseManager
    private var activeUserID: String?

    let exercises = ExerciseLibrary.exercises

    init(database: DatabaseManager = .shared) {
        self.database = database
        resetToSignedOutState()
    }

    func activateUser(_ userID: String) {
        guard activeUserID != userID else { return }
        activeUserID = userID
        loadDatabase()
    }

    func clearActiveUser() {
        activeUserID = nil
        resetToSignedOutState()
    }

    func exercise(for id: String) -> Exercise? {
        ExerciseLibrary.byID[id]
    }

    func save(_ workout: WorkoutSession) {
        guard workout.totalSets > 0 || !workout.cardioEntries.isEmpty || workout.isRestDay else { return }
        var completedWorkout = workout
        completedWorkout.isCompleted = true
        completedWorkout.entries = completedWorkout.entries.map { entry in
            var completedEntry = entry
            completedEntry.isCompleted = true
            return completedEntry
        }

        if let index = workouts.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: completedWorkout.date) }) {
            workouts[index] = completedWorkout
        } else {
            workouts.insert(completedWorkout, at: 0)
        }
        workouts.sort { $0.date > $1.date }
        persistWorkouts()
    }

    func deleteWorkouts(at offsets: IndexSet) {
        workouts.remove(atOffsets: offsets)
        persistWorkouts()
    }

    func saveMacroEntry(_ entry: MacroEntry) {
        macroEntries.insert(entry, at: 0)
        persistMacros()
    }

    func completeDietDay(date: Date = Date()) {
        let calendar = Calendar.current
        macroEntries.removeAll { calendar.isDate($0.date, inSameDayAs: date) && $0.isDietDayComplete }
        macroEntries.insert(
            MacroEntry(
                date: date,
                mealName: "Diet Day Complete",
                calories: 0,
                protein: 0,
                carbs: 0,
                fat: 0,
                isDietDayComplete: true
            ),
            at: 0
        )
        persistMacros()
    }

    func deleteMacroEntries(at offsets: IndexSet) {
        macroEntries.remove(atOffsets: offsets)
        persistMacros()
    }

    func updateMacroGoal(calories: Int) {
        macroGoal.calories = calories
        persistMacroGoal()
    }

    func saveSplit(_ split: WorkoutSplit) {
        if let index = splits.firstIndex(where: { $0.id == split.id }) {
            splits[index] = split
        } else {
            splits.insert(split, at: 0)
        }
        persistSplits()
    }

    func deleteSplits(at offsets: IndexSet) {
        splits.remove(atOffsets: offsets)
        persistSplits()
    }

    func saveProgressPhoto(_ photo: ProgressPhoto) {
        progressPhotos.insert(photo, at: 0)
        persistProgressPhotos()
    }

    func deleteProgressPhotos(at offsets: IndexSet) {
        progressPhotos.remove(atOffsets: offsets)
        persistProgressPhotos()
    }

    func macroTotals(for date: Date = Date()) -> (calories: Int, protein: Int, carbs: Int, fat: Int) {
        let calendar = Calendar.current
        let entries = macroEntries.filter { calendar.isDate($0.date, inSameDayAs: date) }
        return entries.reduce((0, 0, 0, 0)) { totals, entry in
            (totals.0 + entry.calories, totals.1 + entry.protein, totals.2 + entry.carbs, totals.3 + entry.fat)
        }
    }

    func caloriesBurned(for date: Date = Date()) -> Int {
        let calendar = Calendar.current
        return workouts.filter { calendar.isDate($0.date, inSameDayAs: date) }.reduce(0) { $0 + $1.caloriesBurned }
    }

    func hasWorkoutLog(for date: Date = Date()) -> Bool {
        let calendar = Calendar.current
        return workouts.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func completedWorkout(for date: Date = Date()) -> WorkoutSession? {
        let calendar = Calendar.current
        return workouts.first { calendar.isDate($0.date, inSameDayAs: date) && $0.isCompleted }
    }

    func isWorkoutComplete(for date: Date = Date()) -> Bool {
        completedWorkout(for: date) != nil
    }

    func hasMacroLog(for date: Date = Date()) -> Bool {
        let calendar = Calendar.current
        return macroEntries.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func isCheatDay(for date: Date = Date()) -> Bool {
        let calendar = Calendar.current
        return macroEntries.contains { calendar.isDate($0.date, inSameDayAs: date) && $0.isCheatDay }
    }

    func isDietDayComplete(for date: Date = Date()) -> Bool {
        let calendar = Calendar.current
        return macroEntries.contains { calendar.isDate($0.date, inSameDayAs: date) && $0.isDietDayComplete }
    }

    func isUnderCalorieGoal(for date: Date = Date()) -> Bool {
        guard hasMacroLog(for: date) || isDietDayComplete(for: date) else { return false }
        if isCheatDay(for: date) { return true }
        let totals = macroTotals(for: date)
        let netCalories = totals.calories - caloriesBurned(for: date)
        return netCalories <= macroGoal.calories
    }

    func loggedDayStreak() -> Int {
        streak { [weak self] date in
            guard let self else { return false }
            return isWorkoutComplete(for: date) && isDietDayComplete(for: date) && isUnderCalorieGoal(for: date)
        }
    }

    func macroStreak() -> Int {
        streak { [weak self] date in
            guard let self else { return false }
            return isDietDayComplete(for: date) && isUnderCalorieGoal(for: date)
        }
    }

    func workoutStreak() -> Int {
        streak { [weak self] date in
            self?.isWorkoutComplete(for: date) ?? false
        }
    }

    private func streak(where dayQualifies: (Date) -> Bool) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var cursor = calendar.startOfDay(for: Date())

        while dayQualifies(cursor) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = previous
        }

        return streak
    }

    func previousPerformance(for exerciseID: String) -> PreviousPerformance {
        var lastSet: LoggedSet?
        var lastDate: Date?
        var bestVolume = 0.0

        for workout in workouts {
            for entry in workout.entries where entry.exerciseID == exerciseID {
                let entryBest = entry.sets.map(\.estimatedVolumeInPounds).max() ?? 0
                bestVolume = max(bestVolume, entryBest)
                if lastSet == nil {
                    lastSet = entry.sets.last
                    lastDate = workout.date
                }
            }
        }

        return PreviousPerformance(lastSet: lastSet, bestVolume: bestVolume, lastWorkoutDate: lastDate)
    }

    func prPoints(for exerciseID: String) -> [PRPoint] {
        workouts
            .flatMap { workout in
                workout.entries.filter { $0.exerciseID == exerciseID }.flatMap { entry in
                    entry.sets.map {
                        PRPoint(date: workout.date, weight: $0.weight, reps: $0.reps, volume: $0.estimatedVolumeInPounds, unit: $0.unit)
                    }
                }
            }
            .sorted { $0.date < $1.date }
    }

    func bestPR(for exerciseID: String) -> PRPoint? {
        prPoints(for: exerciseID).max { $0.volume < $1.volume }
    }

    private func load() {
        loadDatabase()
    }

    private func loadDatabase() {
        guard let activeUserID else {
            resetToSignedOutState()
            return
        }

        let userDatabase = database.loadDatabase(for: activeUserID)
        workouts = userDatabase.workouts
        macroEntries = userDatabase.macroEntries
        splits = userDatabase.splits.isEmpty ? ExerciseLibrary.splits : userDatabase.splits
        macroGoal = userDatabase.macroGoal
        progressPhotos = userDatabase.progressPhotos
    }

    private func resetToSignedOutState() {
        workouts = []
        macroEntries = []
        splits = ExerciseLibrary.splits
        macroGoal = MacroGoal()
        progressPhotos = []
    }

    private func persistDatabase() {
        guard let activeUserID else { return }
        database.saveDatabase(
            UserDatabase(
                workouts: workouts,
                macroEntries: macroEntries,
                splits: splits,
                macroGoal: macroGoal,
                progressPhotos: progressPhotos
            ),
            for: activeUserID
        )
    }

    private func persistWorkouts() {
        persistDatabase()
    }

    private func persistMacros() {
        persistDatabase()
    }

    private func persistSplits() {
        persistDatabase()
    }

    private func persistMacroGoal() {
        persistDatabase()
    }

    private func persistProgressPhotos() {
        persistDatabase()
    }
}
