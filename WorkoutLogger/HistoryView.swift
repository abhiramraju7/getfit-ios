import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: WorkoutStore

    var body: some View {
        NavigationStack {
            List {
                if store.workouts.isEmpty {
                    EmptyStateView(icon: "chart.line.uptrend.xyaxis", title: "No workouts saved", message: "Finish a workout from the Log tab and your history will show progress here.")
                        .listRowSeparator(.hidden)
                } else {
                    ForEach(store.workouts) { workout in
                        NavigationLink(value: workout) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(workout.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.headline)
                                Text(workout.isRestDay ? "Rest day" : "\(workout.entries.count) exercises • \(workout.totalSets) sets • \(workout.caloriesBurned) kcal cardio")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .onDelete(perform: store.deleteWorkouts)
                }
            }
            .navigationTitle("History")
            .navigationDestination(for: WorkoutSession.self) { workout in
                WorkoutDetailView(workout: workout)
            }
        }
    }
}

private struct WorkoutDetailView: View {
    @EnvironmentObject private var store: WorkoutStore
    let workout: WorkoutSession

    var body: some View {
        List {
            Section {
                LabeledContent("Exercises", value: "\(workout.entries.count)")
                LabeledContent("Sets", value: "\(workout.totalSets)")
                LabeledContent("Volume", value: "\(Int(workout.totalVolume.rounded())) lb-vol")
                LabeledContent("Cardio", value: "\(workout.caloriesBurned) kcal")
                if workout.isRestDay {
                    LabeledContent("Status", value: "Rest day")
                }
            }

            ForEach(workout.entries) { entry in
                if let exercise = store.exercise(for: entry.exerciseID) {
                    Section(exercise.name) {
                        ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                            HStack {
                                Text("Set \(index + 1)")
                                Spacer()
                                Text("\(set.isDropSet ? "Drop • " : "")\(set.side == .bilateral ? "" : "\(set.side.label) • ")\(set.displayWeight) \(set.unit.label) x \(set.reps)")
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            }

            if !workout.cardioEntries.isEmpty {
                Section("Cardio") {
                    ForEach(workout.cardioEntries) { cardio in
                        HStack {
                            Text(cardio.activity)
                            Spacer()
                            Text("\(cardio.minutes) min • \(cardio.caloriesBurned) kcal")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(workout.date.formatted(date: .abbreviated, time: .omitted))
    }
}
