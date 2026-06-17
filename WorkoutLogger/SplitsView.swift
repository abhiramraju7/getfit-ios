import SwiftUI

struct SplitsView: View {
    @EnvironmentObject private var store: WorkoutStore
    @State private var editingSplit: WorkoutSplit?
    @State private var creatingSplit = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.splits) { split in
                    NavigationLink(value: split) {
                        SplitRow(split: split)
                    }
                    .swipeActions {
                        Button {
                            editingSplit = split
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
                }
                .onDelete(perform: store.deleteSplits)
            }
            .navigationTitle("GetFit Plans")
            .toolbar {
                Button {
                    creatingSplit = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Create workout plan")
            }
            .navigationDestination(for: WorkoutSplit.self) { split in
                SplitDetailView(split: split, onEdit: { editingSplit = split })
            }
            .sheet(item: $editingSplit) { split in
                PlanEditorView(split: split)
                    .environmentObject(store)
            }
            .sheet(isPresented: $creatingSplit) {
                PlanEditorView(split: WorkoutSplit(id: UUID().uuidString, name: "New Workout", focus: "Custom focus", exerciseIDs: []))
                    .environmentObject(store)
            }
        }
    }
}

private struct SplitRow: View {
    let split: WorkoutSplit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(split.name)
                .font(.headline)
            Text(split.focus)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("\(split.exerciseIDs.count) exercises")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.orange)
        }
        .padding(.vertical, 6)
    }
}

private struct SplitDetailView: View {
    @EnvironmentObject private var store: WorkoutStore
    let split: WorkoutSplit
    let onEdit: () -> Void

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(split.focus)
                        .font(.headline)
                    Text("Use the clipboard button in the Log tab to start this workout, or edit this plan whenever your program changes.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section("Exercises") {
                ForEach(split.exerciseIDs, id: \.self) { id in
                    if let exercise = store.exercise(for: id) {
                        NavigationLink(value: exercise) {
                            VStack(alignment: .leading, spacing: 5) {
                                ExerciseRow(exercise: exercise)
                                Text(exercise.formCues.first ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .padding(.leading, 46)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(split.name)
        .toolbar {
            Button("Edit", action: onEdit)
        }
        .navigationDestination(for: Exercise.self) { exercise in
            ExerciseDetailView(exercise: exercise)
        }
    }
}

private struct PlanEditorView: View {
    @EnvironmentObject private var store: WorkoutStore
    @Environment(\.dismiss) private var dismiss
    @State private var split: WorkoutSplit
    @State private var searchText = ""

    init(split: WorkoutSplit) {
        _split = State(initialValue: split)
    }

    private var filteredExercises: [Exercise] {
        guard !searchText.isEmpty else { return store.exercises }
        return store.exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.localizedCaseInsensitiveContains(searchText) ||
            $0.equipment.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Plan") {
                    TextField("Name", text: $split.name)
                    TextField("Focus", text: $split.focus)
                }

                Section("Exercises") {
                    ForEach(filteredExercises) { exercise in
                        Button {
                            toggle(exercise.id)
                        } label: {
                            HStack {
                                ExerciseRow(exercise: exercise)
                                Spacer()
                                Image(systemName: split.exerciseIDs.contains(exercise.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(split.exerciseIDs.contains(exercise.id) ? .orange : .secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .onMove { source, destination in
                        split.exerciseIDs.move(fromOffsets: source, toOffset: destination)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search exercises")
            .navigationTitle("Edit Plan")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.saveSplit(split)
                        dismiss()
                    }
                    .disabled(split.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || split.exerciseIDs.isEmpty)
                }
            }
        }
    }

    private func toggle(_ exerciseID: String) {
        if let index = split.exerciseIDs.firstIndex(of: exerciseID) {
            split.exerciseIDs.remove(at: index)
        } else {
            split.exerciseIDs.append(exerciseID)
        }
    }
}
